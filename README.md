# cofiswarm-models

Model catalog manifest and download scripts.

| Path | Purpose |
|------|---------|
| `catalog/manifest.json` | per server group: engine, port, model (`${MATRIX_MODEL_DIR}/…`), agents, and for llama the `server` tuning |
| `catalog/README.md` | model management guide |
| `scripts/download/` | `curl-model-download-36GB.sh` |

## llama `server` tuning

Each llama group carries the llama-server settings the host launcher
(`cofiswarm-deploy/scripts/start-host-inference.sh`) applies; there are no defaults.

| Key | Flag |
|-----|------|
| `parallel` | `--parallel` (slots) |
| `ctx_per_slot`, `ctx_cap` | `-c` = `ctx_per_slot × parallel`, capped at `ctx_cap` |
| `flash_attn` | `--flash-attn on/off` (required `true` for a quantized V cache) |
| `kv_unified` | `--kv-unified` / `--no-kv-unified`. `true`: the slots share one `-c` pool, so a single request can use all of it. `false` splits `-c` evenly per slot — with `ctx_per_slot` 1024, orchestration prompts (2.5–3k tokens with RAG) fail. llama.cpp unifies only when slots are auto, so set it explicitly. |
| `cache_type_k`, `cache_type_v` | `--cache-type-k/-v` (optional; llama.cpp default `f16`) |

Check output quality before quantizing the K cache: `q4_0` K breaks
qwen2.5-coder-7b (garbled answers), so coder7b uses `q8_0`; Llama 3.1 8B is fine
with `q4_0`.
