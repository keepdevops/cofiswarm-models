#!/usr/bin/env bash
# Functional gate: the model catalog this repo ships is well-formed. It checks only the
# repo's own files — where model weights live on a host (and any symlinks to them) is a
# deployment concern owned by cofiswarm-deploy, not something this repo can assert.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

fail() { echo "fail: $*" >&2; exit 1; }
[[ -f "${ROOT}/catalog/README.md" ]] || fail "missing catalog/README.md"
[[ -f "${ROOT}/catalog/manifest.json" ]] || fail "missing catalog/manifest.json"

python3 - "${ROOT}/catalog/manifest.json" <<'PY' || fail "catalog/manifest.json is invalid"
import json, sys

ENGINES = {"llama", "mlx", "ollama", "sglang", "vllm"}  # one per cofiswarm-infer-* repo
KV_TYPES = {"f32", "f16", "bf16", "q8_0", "q4_0", "q4_1", "iq4_nl", "q5_0", "q5_1"}  # llama-server --cache-type-*
m = json.load(open(sys.argv[1]))
assert isinstance(m.get("model_dir_env"), str) and m["model_dir_env"], "model_dir_env missing"
groups = m.get("server_groups")
assert isinstance(groups, list) and groups, "server_groups missing or empty"

names, ports, errors = set(), set(), []
for i, g in enumerate(groups):
    name = g.get("server_group")
    where = f"server_groups[{i}] ({name or '?'})"
    if not isinstance(name, str) or not name:
        errors.append(f"{where}: server_group missing")
    elif name in names:
        errors.append(f"{where}: duplicate server_group")
    names.add(name)
    if g.get("engine") not in ENGINES:
        errors.append(f"{where}: engine {g.get('engine')!r} not in {sorted(ENGINES)}")
    port = g.get("port")
    if not isinstance(port, int) or not 1024 <= port <= 65535:
        errors.append(f"{where}: port {port!r} not an int in 1024-65535")
    elif port in ports:
        errors.append(f"{where}: port {port} reused")
    ports.add(port)
    if not isinstance(g.get("model"), str) or not g["model"]:
        errors.append(f"{where}: model missing")
    agents = g.get("agents")
    # An empty list is a model no agent is assigned to (kept available, e.g. gemma9b).
    if not isinstance(agents, list) or not all(isinstance(a, str) and a for a in agents):
        errors.append(f"{where}: agents must be a list of names")
    elif len(set(agents)) != len(agents):
        errors.append(f"{where}: duplicate agent in group")
    # llama groups carry their llama-server tuning; the host launcher has no defaults for it.
    if g.get("engine") == "llama":
        srv = g.get("server")
        if not isinstance(srv, dict):
            errors.append(f"{where}: llama group needs a 'server' tuning object")
        else:
            for k in ("parallel", "ctx_per_slot", "ctx_cap"):
                v = srv.get(k)
                if not isinstance(v, int) or isinstance(v, bool) or v < 1:
                    errors.append(f"{where}: server.{k} {v!r} not a positive int")
            for k in ("flash_attn", "kv_unified"):
                if not isinstance(srv.get(k), bool):
                    errors.append(f"{where}: server.{k} must be true or false")
            for k in ("cache_type_k", "cache_type_v"):
                if k in srv and srv[k] not in KV_TYPES:
                    errors.append(f"{where}: server.{k} {srv[k]!r} not in {sorted(KV_TYPES)}")
            if srv.get("cache_type_v", "f16") != "f16" and srv.get("flash_attn") is not True:
                errors.append(f"{where}: a quantized V cache needs server.flash_attn true")
            extra = set(srv) - {"parallel", "ctx_per_slot", "ctx_cap", "flash_attn", "kv_unified", "cache_type_k", "cache_type_v"}
            if extra:
                errors.append(f"{where}: unknown server keys {sorted(extra)}")
if errors:
    sys.exit("\n".join(errors))
print(f"ok: manifest — {len(groups)} server_groups, ports {sorted(ports)}")
PY
echo "ok: models gate"
