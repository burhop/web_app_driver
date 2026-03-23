# Skyvern UI Automation Framework

AI-driven browser automation framework using Skyvern, connected to a
private vLLM cluster for on-premises LLM inference.

## Current Status

**Phase 1**: WSL2 Native Setup & vLLM Connectivity — *In Progress*

## Prerequisites

- Windows 11 with WSL2 (Ubuntu)
- Python 3.11+
- Network access to vLLM cluster at `192.168.200.12:8000`

## Quick Start

```bash
# 1. Run the setup script
./scripts/setup_wsl.sh

# 2. Edit your credentials
cp .env.example .env
nano .env

# 3. Verify vLLM connectivity
./scripts/verify_vllm.sh

# 4. Initialize and start Skyvern
skyvern init
skyvern start

# 5. Open in Windows Chrome
# http://localhost:8501
```

For detailed instructions, see the
[Quickstart Guide](specs/001-skyvern-wsl2-setup/quickstart.md).

## Project Principles

See the [Constitution](.specify/memory/constitution.md) for the 8
governing principles of this project.

## Repository Structure

```
├── apps/           Per-application task libraries
├── config/         Configuration documentation
├── scripts/        Setup and utility scripts
├── docker/         Docker containerization (Phase 5)
├── specs/          SpecKit specification artifacts
└── .specify/       SpecKit project configuration
```

## License

Private repository — all rights reserved.
