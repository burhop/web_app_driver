# Feature Specification: WSL2 Native Setup & vLLM Connectivity

**Feature Branch**: `001-skyvern-wsl2-setup`
**Created**: 2026-03-23
**Status**: Draft
**Input**: User description: "Set up Skyvern natively in WSL2 on Windows 11, connected to a vLLM cluster at http://192.168.200.12:8000/v1 serving vision-capable models (Qwen2.5-VL and Nemotron 3) via an OpenAI-compatible API."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Install and Launch Skyvern in WSL2 (Priority: P1)

A developer working on Windows 11 with WSL2 installs Skyvern via pip
inside their WSL2 environment and starts the Skyvern server. After
starting, they open their Windows browser and see the Skyvern
monitoring UI, confirming the server is running and ready to accept
automation tasks.

**Why this priority**: Without a running Skyvern instance, no other
feature in the project can function. This is the foundational
prerequisite for all subsequent phases.

**Independent Test**: Can be fully tested by running `skyvern start`
in WSL2 and opening `http://localhost:8080` in Windows Chrome. Success
means the Skyvern UI loads and displays a ready state.

**Acceptance Scenarios**:

1. **Given** a fresh WSL2 Ubuntu environment with Python 3.11+
   installed, **When** the developer runs `pip install skyvern` and
   then `skyvern start`, **Then** the Skyvern server starts without
   errors and listens on port 8080.

2. **Given** the Skyvern server is running in WSL2, **When** the
   developer opens `http://localhost:8080` in Windows Chrome, **Then**
   the Skyvern monitoring UI loads and displays the dashboard.

---

### User Story 2 - Connect Skyvern to Private vLLM Cluster (Priority: P1)

A developer configures Skyvern to use their organization's private
vLLM cluster as the sole LLM provider. The vLLM cluster serves
vision-capable models (Qwen2.5-VL-7B-Instruct and Nemotron variants)
via an OpenAI-compatible API. After configuration, Skyvern uses this
endpoint for all inference — no cloud LLM providers are involved.

**Why this priority**: Equal to P1 because Skyvern without an LLM
backend cannot perform any browser automation. This is equally
foundational.

**Independent Test**: Can be tested by running a verification script
that queries the vLLM `/v1/models` endpoint and confirms the expected
model is listed, then running a simple Skyvern task that requires LLM
inference.

**Acceptance Scenarios**:

1. **Given** the vLLM cluster is running at `http://192.168.200.12:8000/v1`,
   **When** the developer runs the verification script
   (`scripts/verify_vllm.sh`), **Then** the script confirms the
   endpoint is reachable and lists the available model(s).

2. **Given** Skyvern is configured to use the vLLM endpoint with
   vision support enabled, **When** the developer submits a task that
   requires visual understanding (e.g., "describe what you see on this
   page"), **Then** Skyvern successfully delegates inference to the
   vLLM cluster and returns a result.

3. **Given** the vLLM cluster is unreachable (e.g., network down),
   **When** the developer runs `scripts/verify_vllm.sh`, **Then** the
   script exits with a non-zero status and a clear error message
   indicating the endpoint is not available.

---

### User Story 3 - Scaffold Project Repository (Priority: P2)

A developer initializes the project repository with the standardized
directory structure, environment configuration files, and helper
scripts. After scaffolding, the repository is ready for Phase 2 task
development with all required directories, a complete `.env.example`,
and an appropriate `.gitignore`.

**Why this priority**: The repository structure enables organized
development but is not strictly required for Skyvern to function. It
is needed before Phase 2 begins.

**Independent Test**: Can be tested by verifying that all expected
directories and files exist after running the setup script, and that
`.env.example` contains all required variables with placeholder values.

**Acceptance Scenarios**:

1. **Given** an empty or freshly initialized Git repository, **When**
   the developer runs the setup script (`scripts/setup_wsl.sh`),
   **Then** the repository contains the full directory structure:
   `config/skyvern/`, `apps/as-1-ai/tasks/`, `apps/as-1-ai/workflows/`,
   `scripts/`, `docker/volumes/`, and `specs/`.

2. **Given** the scaffolded repository, **When** the developer
   inspects `.env.example`, **Then** it contains placeholder entries
   for all required environment variables: vLLM connection
   (`VLLM_BASE_URL`, `VLLM_MODEL_NAME`, `VLLM_SUPPORTS_VISION`),
   Skyvern settings (`SKYVERN_PORT`, `SKYVERN_LOG_LEVEL`,
   `SKYVERN_BROWSER_TYPE`), application credentials (`AS1AI_USERNAME`,
   `AS1AI_PASSWORD`, `AS1AI_BASE_URL`), and Docker settings
   (`DOCKER_VOLUME_PATH`, `POSTGRES_USER`, `POSTGRES_PASSWORD`,
   `POSTGRES_DB`).

3. **Given** the scaffolded repository, **When** the developer
   inspects `.gitignore`, **Then** `.env` is listed (secrets not
   committed) while `.env.example` is not ignored (committed as
   documentation).

---

### User Story 4 - End-to-End Smoke Test (Priority: P1)

A developer runs a single Skyvern task that navigates to the target
application (`https://as-1.ai`), takes a screenshot, and returns the
screenshot visible in the Skyvern monitoring UI. This proves the full
stack — WSL2, Skyvern, browser automation, vLLM inference, and vision
— all work together.

**Why this priority**: This is the Phase 1 acceptance test. It
validates the entire stack end-to-end and is the gate for proceeding
to Phase 2.

**Independent Test**: Can be tested by submitting the task via the
Skyvern UI or CLI and checking for a screenshot in the task timeline.

**Acceptance Scenarios**:

1. **Given** Skyvern is running in WSL2, connected to the vLLM
   cluster, with a browser configured, **When** the developer creates
   a task with the prompt "Navigate to https://as-1.ai and take a
   screenshot", **Then** Skyvern opens a browser, navigates to the
   URL, captures a screenshot, and the screenshot is visible in the
   Skyvern monitoring UI timeline.

2. **Given** the target application is unreachable (e.g., DNS failure
   or site down), **When** the developer runs the same screenshot
   task, **Then** Skyvern reports a task failure with a meaningful
   error message rather than hanging or crashing silently.

---

### Edge Cases

- What happens when the vLLM cluster is reachable but the specified
  model (`Qwen/Qwen2.5-VL-7B-Instruct`) is not loaded? The
  verification script MUST detect this and report which models are
  available versus which was expected.

- What happens when Skyvern's configured port (8080) is already in
  use? Skyvern MUST report a clear error at startup indicating the
  port conflict.

- What happens when WSL2's network bridge is misconfigured and cannot
  reach the vLLM cluster's IP (`192.168.200.12`)? The verification
  script MUST distinguish between "host unreachable" and "service not
  running on host" errors.

- What happens when the Chromium browser fails to launch inside WSL2
  (e.g., missing display server or dependencies)? Skyvern MUST report
  the browser launch failure clearly, and the setup script SHOULD
  check for browser prerequisites.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST install Skyvern via `pip install skyvern` in
  a WSL2 Ubuntu environment with Python 3.11+, without requiring
  Docker.

- **FR-002**: System MUST configure Skyvern to use the vLLM cluster at
  `http://192.168.200.12:8000/v1` as an OpenAI-compatible LLM
  provider. No other LLM provider configuration is permitted.

- **FR-003**: System MUST enable vision support in Skyvern's LLM
  configuration so that vision-capable models (Qwen2.5-VL) can process
  screenshots and visual page content.

- **FR-004**: System MUST expose the Skyvern monitoring UI on port
  8080, accessible from Windows Chrome at `http://localhost:8080` via
  WSL2's default network forwarding.

- **FR-005**: System MUST provide a verification script
  (`scripts/verify_vllm.sh`) that queries the vLLM `/v1/models`
  endpoint and confirms the expected model is listed before Skyvern
  starts.

- **FR-006**: System MUST scaffold the project repository with the
  directory structure defined in the constitution: `config/skyvern/`,
  `apps/as-1-ai/tasks/`, `apps/as-1-ai/workflows/`, `scripts/`,
  `docker/volumes/`, and `specs/`.

- **FR-007**: System MUST provide a `.env.example` file containing
  placeholder values for all required environment variables (vLLM
  connection, Skyvern settings, per-app credentials, Docker settings).

- **FR-008**: System MUST include a `.gitignore` that prevents `.env`
  (containing real secrets) from being committed while allowing
  `.env.example` to be tracked.

- **FR-009**: System MUST provide a setup script (`scripts/setup_wsl.sh`)
  that automates the installation and configuration steps for a fresh
  WSL2 environment.

- **FR-010**: All configuration values that differ between native WSL2
  and future Docker deployment MUST be sourced from environment
  variables — no hardcoded values in scripts or configuration files.

### Key Entities

- **Skyvern Instance**: The running Skyvern server process in WSL2,
  configured with LLM provider details, browser type, and port.
  Central entity that all other components interact with.

- **vLLM Endpoint**: The remote inference server providing
  OpenAI-compatible API access to vision-capable language models. Used
  by Skyvern for all task reasoning and visual understanding.

- **Task**: A single automation instruction submitted to Skyvern,
  consisting of a URL, a natural language prompt, and expected outputs.
  The atomic unit of work in the framework.

- **Environment Configuration**: The set of environment variables
  (`.env`) that parameterize the system for a specific deployment
  (native vs. Docker, different vLLM endpoints, different target
  applications).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A developer can go from a fresh WSL2 installation to a
  running Skyvern instance in under 15 minutes by following the setup
  script and documentation.

- **SC-002**: The vLLM verification script completes in under 5
  seconds and provides a clear pass/fail result with actionable error
  messages on failure.

- **SC-003**: The end-to-end smoke test (navigate to `https://as-1.ai`
  and capture a screenshot) completes successfully within 60 seconds,
  with the screenshot visible in the Skyvern monitoring UI.

- **SC-004**: All environment-specific values are configurable without
  modifying any source file — verified by changing `.env` values and
  confirming Skyvern picks up the new configuration on restart.

- **SC-005**: The repository structure passes a directory validation
  check confirming all required directories and template files exist
  before Phase 2 begins.
