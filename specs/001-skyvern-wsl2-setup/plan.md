# Implementation Plan: WSL2 Native Setup & vLLM Connectivity

**Branch**: `001-skyvern-wsl2-setup` | **Date**: 2026-03-23 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/001-skyvern-wsl2-setup/spec.md`

## Summary

Set up Skyvern as a native Python application in WSL2 on Windows 11,
configured to use a private vLLM cluster (OpenAI-compatible API at
`http://192.168.200.12:8000/v1`) as its sole LLM provider. Scaffold
the project repository with the constitution-defined directory
structure, environment configuration, and helper scripts. Validate the
full stack with an end-to-end smoke test that navigates to
`https://as-1.ai` and captures a screenshot visible in the Skyvern
monitoring UI.

## Technical Context

**Language/Version**: Python 3.11+ (3.11, 3.12, or 3.13 supported by Skyvern SDK)
**Primary Dependencies**: Skyvern (pip), Playwright (browser automation), LiteLLM (LLM routing, bundled with Skyvern)
**Storage**: SQLite (Phase 1 native mode); PostgreSQL deferred to Phase 5 (Docker)
**Testing**: Manual acceptance tests via Skyvern UI and shell scripts; pytest for future phases
**Target Platform**: WSL2 Ubuntu on Windows 11
**Project Type**: Automation framework (scripts + configuration + YAML task definitions)
**Performance Goals**: Smoke test task completes within 60 seconds; setup completes in under 15 minutes
**Constraints**: No cloud LLM providers; all inference via private vLLM cluster; no Docker in Phase 1
**Scale/Scope**: Single developer, single target application (as-1.ai), 5 tasks + 2 workflows by end of Phase 2–3

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Principle | Status | Evidence |
|---|-----------|--------|----------|
| I | WSL2-Native Development | ✅ PASS | All scripts use bash/POSIX; no Windows paths in any artifact |
| II | Private vLLM as Sole LLM Provider | ✅ PASS | `ENABLE_OPENAI_COMPATIBLE=true` with vLLM endpoint; no cloud LLM keys |
| III | Environment Variable Configuration | ✅ PASS | All config via `.env`; `.env.example` maintained; no hardcoded values |
| IV | Tasks/Workflows as Versioned Artifacts | ✅ PASS | Task YAML lives in `apps/as-1-ai/tasks/` (Phase 2, but structure created now) |
| V | Per-Application Isolation | ✅ PASS | `apps/as-1-ai/` directory with own `README.md`, `tasks/`, `workflows/` |
| VI | Credential Security | ✅ PASS | `.env` in `.gitignore`; `.env.example` committed with placeholders |
| VII | Phase-Gated Development | ✅ PASS | Phase 1 acceptance test defined; Phase 2 blocked until it passes |
| VIII | Simplicity and YAGNI | ✅ PASS | SQLite for Phase 1; no premature Docker/PostgreSQL setup |

**Gate result**: ✅ ALL PASS — proceed to implementation.

## Project Structure

### Documentation (this feature)

```text
specs/001-skyvern-wsl2-setup/
├── plan.md              # This file
├── spec.md              # Feature specification
├── research.md          # Phase 0 research decisions
├── data-model.md        # Entity and configuration model
├── quickstart.md        # Developer setup guide
├── contracts/
│   └── cli-contracts.md # Script interface definitions
├── checklists/
│   └── requirements.md  # Spec quality checklist
└── tasks.md             # Task breakdown (created by /speckit.tasks)
```

### Source Code (repository root)

```text
web_app_driver/
├── .env                          # Secrets (gitignored)
├── .env.example                  # Placeholder values (committed)
├── .gitignore                    # Includes .env, excludes .env.example
│
├── config/
│   └── skyvern/                  # Skyvern-specific config notes
│       └── README.md             # Documents config approach (.env based)
│
├── apps/                         # Per-application task libraries
│   └── as-1-ai/
│       ├── README.md             # App overview, base URL, auth notes
│       ├── tasks/                # Atomic task YAML files (Phase 2)
│       │   └── .gitkeep
│       └── workflows/            # Composed workflow YAML files (Phase 3)
│           └── .gitkeep
│
├── scripts/
│   ├── setup_wsl.sh              # Automated WSL2 setup
│   ├── verify_vllm.sh            # vLLM endpoint validation
│   └── run_task.sh               # Task execution wrapper
│
├── docker/                       # Phase 5 containerization
│   └── volumes/
│       └── .gitkeep
│
├── specs/                        # SpecKit specification artifacts
│   └── 001-skyvern-wsl2-setup/   # This feature's docs
│
└── .specify/                     # SpecKit project configuration
    ├── memory/
    │   └── constitution.md
    ├── scripts/
    └── templates/
```

**Structure Decision**: This project uses a custom layout — not a
standard src/tests library or frontend/backend web app. The primary
artifacts are shell scripts, environment configuration, and YAML task
definitions. The `apps/` directory provides per-application isolation
per Principle V. Source code (Python) is minimal in Phase 1 and does
not warrant a `src/` directory yet.

## Complexity Tracking

> No constitution violations. No complexity justification needed.

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|--------------------------------------|
| — | — | — |
