#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
[[ -f "${ROOT}/catalog/README.md" ]] || exit 1
[[ -f "${ROOT}/catalog/manifest.json" ]] || exit 1
python3 - "${ROOT}/catalog/manifest.json" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
assert m.get("server_groups"), "server_groups missing"
assert len(m["server_groups"]) >= 1
print("ok: manifest", len(m["server_groups"]), "server_groups")
PY
FHS="${COFISWARM_FHS:-$HOME/cofiswarm/fhs}"
for link in llama mlx; do
  p="${FHS}/var/lib/cofiswarm/models/${link}"
  if [[ -e "$p" ]]; then
    echo "ok: FHS models/${link} -> $(readlink "$p" 2>/dev/null || echo present)"
  else
    echo "warn: missing ${p} (symlink in sprint 5)"
  fi
done
echo "ok: models gate"
