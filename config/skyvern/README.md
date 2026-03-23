# Skyvern Configuration

## Configuration Approach

Skyvern is configured entirely via **environment variables** stored in
the `.env` file at the repository root. There is no `config.toml` or
other configuration file — all settings are passed through environment
variables.

## How It Works

1. Copy `.env.example` to `.env` at the repository root
2. Fill in your actual values (credentials, endpoints)
3. Skyvern reads these variables automatically on startup

## Relevant Environment Variables

### LLM Provider (vLLM)

| Variable | Purpose |
|----------|---------|
| `ENABLE_OPENAI_COMPATIBLE` | Set `true` to use OpenAI-compatible API |
| `OPENAI_COMPATIBLE_API_BASE` | vLLM cluster URL (e.g., `http://192.168.200.12:8000/v1`) |
| `OPENAI_COMPATIBLE_MODEL_NAME` | Model identifier on the vLLM cluster |
| `OPENAI_COMPATIBLE_SUPPORTS_VISION` | Set `true` for vision-capable models |
| `OPENAI_COMPATIBLE_API_KEY` | API key (`dummy` if vLLM has no auth) |

### Server Settings

| Variable | Purpose |
|----------|---------|
| `SKYVERN_PORT` | Monitoring UI port (default: `8501`) |
| `SKYVERN_LOG_LEVEL` | Logging level (`DEBUG`, `INFO`, `WARNING`, `ERROR`) |
| `SKYVERN_BROWSER_TYPE` | Browser engine (`chromium`) |

## Reference

See `.env.example` at repository root for the complete variable list
with placeholder values and documentation comments.
