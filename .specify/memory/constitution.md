<!--
  === Sync Impact Report ===
  Version change: 0.0.0 → 1.0.0
  Bump rationale: MAJOR — initial ratification of all governing principles

  Modified principles: N/A (first version)

  Added sections:
    - 8 Core Principles (I–VIII)
    - Technology Stack (Section 2)
    - Development Workflow (Section 3)
    - Governance

  Removed sections: None

  Templates requiring updates:
    ✅ plan-template.md — Constitution Check section aligns; no changes needed
    ✅ spec-template.md — scope/requirements structure compatible; no changes needed
    ✅ tasks-template.md — phase-gated structure matches Principle VII; no changes needed

  Deferred items: None
  ===========================
-->

# Skyvern UI Automation Framework Constitution

## Core Principles

### I. WSL2-Native Development

All development, scripts, and configuration files MUST use Linux path
conventions and POSIX-compatible tooling. No Windows-native paths
(e.g., `C:\...` or `\\wsl$\...`) are permitted anywhere in source code,
configuration, or scripts. WSL2 on Windows 11 is the canonical
development environment.

**Rationale**: A single path convention eliminates an entire class of
cross-environment bugs and ensures seamless migration to Docker and
CI/CD environments.

### II. Private vLLM as Sole LLM Provider

The project MUST use the private vLLM cluster
(`http://192.168.200.12:8000/v1`, OpenAI-compatible API) as its only
LLM backend. No OpenAI, Anthropic, Google, or other cloud LLM API
keys are permitted in the codebase or configuration. Supported models
include Qwen2.5-VL-7B-Instruct (vision) and Nemotron variants.

**Rationale**: Data sovereignty, cost control, and latency
predictability require all inference to stay on-premises.

### III. Environment Variable Configuration

Every configuration value that differs (or may differ) between native
WSL2 and containerized deployment MUST be an environment variable from
day one. No hardcoded URLs, ports, credentials, model names, or
deployment-specific values are permitted in source files. All
environment variables MUST be documented in `.env.example` with
placeholder values.

**Rationale**: Docker-readiness from day one prevents costly
refactoring during containerization and enables per-environment
configuration without code changes.

### IV. Tasks and Workflows as Versioned Artifacts

All Skyvern tasks and workflows MUST be defined as YAML files stored
in the repository under `apps/<app-name>/tasks/` and
`apps/<app-name>/workflows/`. These artifacts are version-controlled,
code-reviewed, and treated as first-class deliverables — never stored
solely in a database or runtime state.

**Rationale**: Versioned artifacts enable reproducibility, rollback,
peer review, and audit trails for all automation behavior.

### V. Per-Application Isolation

Each target web application MUST have its own isolated directory under
`apps/`. New applications are added by creating a new subdirectory
with its own `README.md`, `tasks/`, and `workflows/` structure. Core
infrastructure MUST NOT be modified to onboard a new application.

**Rationale**: Isolation prevents cross-application interference,
enables independent development of automation for different
applications, and keeps the repository navigable as it scales.

### VI. Credential Security

Credentials, API keys, tokens, and other secrets MUST NOT be committed
to the repository under any circumstances. All secrets MUST reside in
`.env` (which MUST be listed in `.gitignore`). A `.env.example` file
with placeholder values MUST be maintained and kept in sync with every
new environment variable added.

**Rationale**: Prevents credential leakage and establishes a clear
contract for required secrets when onboarding contributors or
deploying to new environments.

### VII. Phase-Gated Development

Implementation is divided into sequential phases (Phase 1 through
Phase 5). Each phase MUST have an explicit, documented acceptance test.
A phase's acceptance test MUST pass before work on the subsequent
phase begins. No phase-skipping is permitted.

**Rationale**: Phase gates prevent integration of unstable foundations
and ensure each layer of the system is proven before adding complexity.

### VIII. Simplicity and YAGNI

Start with the simplest implementation that satisfies the acceptance
test. Do not add speculative abstractions, unused configuration
options, or premature optimizations. Every architectural decision MUST
be justified by a current, concrete requirement — not a hypothetical
future need.

**Rationale**: Reduces cognitive load, accelerates delivery, and
avoids maintaining code that may never be needed.

## Technology Stack

- **Runtime**: Python 3.11+ (via pyenv or system Python in WSL2)
- **Automation Engine**: Skyvern (pip install, not Docker-based)
- **LLM Backend**: vLLM cluster at `http://192.168.200.12:8000/v1`
  (OpenAI-compatible); models include Qwen2.5-VL-7B-Instruct and
  Nemotron variants
- **Browser**: Chromium (managed by Skyvern)
- **Persistence**: PostgreSQL (Docker phase only; not required for
  native WSL2 development in early phases)
- **Containerization**: Docker Compose (Phase 5)
- **Configuration**: Environment variables via `.env`; no hardcoded
  values
- **Task/Workflow Format**: YAML, stored in `apps/<app-name>/`

## Development Workflow

1. **Spec-Driven Development**: All features begin with a specification
   (`/speckit.specify`) before any code is written. Specs are reviewed
   and approved before planning begins.

2. **Plan Before Build**: Each spec produces a technical plan
   (`/speckit.plan`) and task breakdown (`/speckit.tasks`) before
   implementation starts.

3. **Phase-Sequential Execution**: Work proceeds phase by phase.
   Within a phase, tasks may be parallelized where marked `[P]`.
   Cross-phase work is prohibited until the current phase's acceptance
   test passes.

4. **Acceptance-Test-Driven Completion**: Every phase and every atomic
   task defines an explicit acceptance test. "Done" means the
   acceptance test passes — not that the code compiles or looks right.

5. **Commit Discipline**: Commit after each completed task or logical
   group of tasks. Commit messages reference the task ID
   (e.g., `T001: scaffold project structure`).

## Governance

- This constitution supersedes all other development practices and
  conventions in the project. In case of conflict, this document wins.
- Amendments require: (1) a written proposal describing the change and
  rationale, (2) review of impact on existing phases and artifacts,
  (3) a version bump following semantic versioning, and (4) update of
  the Sync Impact Report at the top of this file.
- All code reviews and pull requests MUST verify compliance with these
  principles. Non-compliance MUST be flagged and resolved before merge.
- Complexity beyond what the current phase requires MUST be justified
  in writing (see plan.md Complexity Tracking table).
- Runtime development guidance is maintained in the project README.md
  and per-phase spec documents under `specs/`.

**Version**: 1.0.0 | **Ratified**: 2026-03-23 | **Last Amended**: 2026-03-23
