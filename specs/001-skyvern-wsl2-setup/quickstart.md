# Quickstart: WSL2 Native Setup & vLLM Connectivity

**Branch**: `001-skyvern-wsl2-setup`
**Date**: 2026-03-23

## Prerequisites

- Windows 11 with WSL2 enabled (Ubuntu distribution)
- Python 3.11+ available in WSL2
- Network access to vLLM cluster at `192.168.200.12:8000`

## Setup (5–15 minutes)

### 1. Clone the repository

```bash
git clone <repo-url> ~/repos/web_app_driver
cd ~/repos/web_app_driver
```

### 2. Run the setup script

```bash
chmod +x scripts/setup_wsl.sh
./scripts/setup_wsl.sh
```

This script will:
- Install system dependencies for Playwright/Chromium
- Install Skyvern and Playwright via pip
- Install the Chromium browser binary
- Create the project directory structure
- Copy `.env.example` to `.env` if no `.env` exists

### 3. Configure your environment

```bash
cp .env.example .env
# Edit .env with your actual values:
nano .env
```

Required edits:
- `AS1AI_USERNAME` — your as-1.ai username
- `AS1AI_PASSWORD` — your as-1.ai password
- Verify `OPENAI_COMPATIBLE_API_BASE` points to your vLLM cluster

### 4. Verify vLLM connectivity

```bash
./scripts/verify_vllm.sh
```

Expected output:
```
✓ vLLM endpoint reachable at http://192.168.200.12:8000/v1
✓ Model 'Qwen/Qwen2.5-VL-7B-Instruct' is available
```

### 5. Initialize and start Skyvern

```bash
skyvern init
skyvern start
```

During `skyvern init`, choose:
- Database: SQLite (for local development)
- LLM: The `.env` file handles this automatically

### 6. Verify Skyvern is running

Open in Windows Chrome: **http://localhost:8501**

You should see the Skyvern monitoring dashboard.

## End-to-End Smoke Test

Run the Phase 1 acceptance test:

```bash
# Via Skyvern CLI or UI, create a task:
# Prompt: "Navigate to https://as-1.ai and take a screenshot"
# URL: https://as-1.ai
```

**Success**: A screenshot of the as-1.ai page appears in the Skyvern
monitoring UI timeline.

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `verify_vllm.sh` says endpoint unreachable | Check that WSL2 can ping `192.168.200.12`. Verify the vLLM server is running on DB10. |
| Port 8501 already in use | Change `SKYVERN_PORT` in `.env` or stop the conflicting service. |
| Chromium fails to launch | Run `sudo playwright install-deps chromium` to install system libraries. |
| Model not found in vLLM | Check the model name in `.env` matches what's loaded on the vLLM cluster (`curl http://192.168.200.12:8000/v1/models`). |
| `pip install skyvern` fails | Ensure Python 3.11+ is active: `python --version`. |
