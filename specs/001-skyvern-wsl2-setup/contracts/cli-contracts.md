# Contracts: WSL2 Native Setup & vLLM Connectivity

**Branch**: `001-skyvern-wsl2-setup`
**Date**: 2026-03-23

## Overview

Phase 1 does not expose any custom APIs or services. The interfaces
in this phase are:

1. **Shell scripts** (CLI contracts) — invoked by the developer
2. **Environment variable contract** — expected by Skyvern and scripts
3. **vLLM API contract** — consumed (not produced) by the project

Since these are consumed or internal contracts, this document serves
as a reference rather than a formal API specification.

## CLI Contracts

### scripts/verify_vllm.sh

```text
Usage: scripts/verify_vllm.sh

Environment variables required:
  VLLM_BASE_URL          Base URL of the vLLM cluster
  VLLM_MODEL_NAME        Expected model name

Exit codes:
  0    Endpoint reachable, expected model found
  1    Endpoint unreachable or expected model not found

Stdout:
  Human-readable status message

Stderr:
  Error details on failure
```

### scripts/setup_wsl.sh

```text
Usage: scripts/setup_wsl.sh

Requires: sudo access (for apt install)

Actions:
  1. Installs system dependencies for Playwright/Chromium
  2. Installs Skyvern via pip
  3. Installs Playwright and Chromium browser
  4. Creates project directory structure
  5. Copies .env.example if .env does not exist
  6. Runs verify_vllm.sh as a connectivity check

Exit codes:
  0    Setup completed successfully
  1    Any step failed (script stops at first error)
```

### scripts/run_task.sh

```text
Usage: scripts/run_task.sh <task_name> [--app <app_name>]

Arguments:
  task_name    Name of the task YAML (without .yaml extension)
  --app        Application name (default: as-1-ai)

Actions:
  Submits the specified task to the running Skyvern instance

Exit codes:
  0    Task submitted successfully
  1    Task file not found or Skyvern not running
```

## Consumed API: vLLM OpenAI-Compatible

The project consumes (does not produce) the vLLM API:

```text
GET  /v1/models
POST /v1/chat/completions

Base URL: ${VLLM_BASE_URL} (default: http://192.168.200.12:8000/v1)
Auth:     None required (API key set to "dummy" for Skyvern compatibility)
```
