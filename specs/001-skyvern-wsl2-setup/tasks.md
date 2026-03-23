# Tasks: WSL2 Native Setup & vLLM Connectivity

**Input**: Design documents from `/specs/001-skyvern-wsl2-setup/`
**Prerequisites**: plan.md (required), spec.md (required), research.md, data-model.md, contracts/, quickstart.md

**Tests**: No test tasks generated — not explicitly requested in the feature specification. Acceptance tests are manual (shell scripts + Skyvern UI verification).

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization, directory structure, and configuration files shared across all stories.

- [x] T001 Create project directory structure per plan.md: `config/skyvern/`, `apps/as-1-ai/tasks/`, `apps/as-1-ai/workflows/`, `scripts/`, `docker/volumes/`
- [x] T002 [P] Create `.gitignore` at repository root — include `.env`, `__pycache__/`, `*.pyc`, `.skyvern/`, `docker/volumes/postgres-data/`, `docker/volumes/screenshots/`, `docker/volumes/task-runs/`; exclude `.env.example`
- [x] T003 [P] Create `.env.example` at repository root with all placeholder variables: `ENABLE_OPENAI_COMPATIBLE`, `OPENAI_COMPATIBLE_API_BASE`, `OPENAI_COMPATIBLE_MODEL_NAME`, `OPENAI_COMPATIBLE_SUPPORTS_VISION`, `OPENAI_COMPATIBLE_API_KEY`, `SKYVERN_PORT`, `SKYVERN_LOG_LEVEL`, `SKYVERN_BROWSER_TYPE`, `AS1AI_USERNAME`, `AS1AI_PASSWORD`, `AS1AI_BASE_URL`, `DOCKER_VOLUME_PATH`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`
- [x] T004 [P] Create `config/skyvern/README.md` documenting that Skyvern configuration is handled via `.env` environment variables (not config.toml) and listing the relevant variable names
- [x] T005 [P] Create `apps/as-1-ai/README.md` with application overview: base URL (`https://as-1.ai`), authentication method (username/password via env vars), and placeholder notes for task library
- [x] T006 [P] Create `apps/as-1-ai/tasks/.gitkeep` and `apps/as-1-ai/workflows/.gitkeep`
- [x] T007 [P] Create `docker/volumes/.gitkeep`

**Checkpoint**: Repository structure complete — all directories and configuration templates exist.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Install Skyvern, Playwright, and browser dependencies. These MUST complete before any user story can be validated.

**⚠️ CRITICAL**: No user story work can begin until this phase is complete.

- [x] T008 Create `scripts/setup_wsl.sh` — automated setup script that: (1) checks Python version ≥ 3.11, (2) runs `pip install skyvern`, (3) runs `pip install playwright`, (4) runs `playwright install chromium`, (5) runs `sudo playwright install-deps chromium`, (6) creates directory structure if missing, (7) copies `.env.example` to `.env` if `.env` does not exist. Script MUST use `set -e` and source variables from `.env` when present. See contracts/cli-contracts.md for interface spec.
- [x] T009 Make all scripts executable: `chmod +x scripts/setup_wsl.sh scripts/verify_vllm.sh scripts/run_task.sh`

**Checkpoint**: Foundation ready — Skyvern and Playwright installable via `scripts/setup_wsl.sh`. User story implementation can now begin.

---

## Phase 3: User Story 1 — Install and Launch Skyvern in WSL2 (Priority: P1) 🎯 MVP

**Goal**: Skyvern server starts in WSL2 and the monitoring UI is accessible at `http://localhost:8501` from Windows Chrome.

**Independent Test**: Run `skyvern start` in WSL2, open `http://localhost:8501` in Windows Chrome. Dashboard loads.

### Implementation for User Story 1

- [ ] T010 [US1] Run `pip install skyvern` in WSL2 and verify installation with `python -c "import skyvern; print('OK')"`
- [ ] T011 [US1] Run `skyvern init` to generate initial Skyvern configuration and SQLite database. During init, select SQLite for database and accept defaults.
- [ ] T012 [US1] Verify Skyvern starts with `skyvern start` — confirm server listens on port 8501 and no errors in startup logs
- [ ] T013 [US1] Open `http://localhost:8501` in Windows Chrome and confirm the Skyvern monitoring dashboard loads

**Checkpoint**: User Story 1 complete — Skyvern is running and accessible. This is the MVP.

---

## Phase 4: User Story 2 — Connect Skyvern to Private vLLM Cluster (Priority: P1)

**Goal**: Skyvern uses the private vLLM cluster at `http://192.168.200.12:8000/v1` for all LLM inference. A verification script validates connectivity.

**Independent Test**: Run `scripts/verify_vllm.sh` — shows model available. Submit a Skyvern task requiring inference — returns a result.

### Implementation for User Story 2

- [x] T014 [US2] Create `scripts/verify_vllm.sh` that: (1) sources `.env` for `OPENAI_COMPATIBLE_API_BASE` and `OPENAI_COMPATIBLE_MODEL_NAME`, (2) curls `${OPENAI_COMPATIBLE_API_BASE}/models`, (3) parses JSON response to check if expected model is listed, (4) exits 0 on success with `✓` message or exits 1 on failure with specific error (unreachable vs model-not-found vs host-unreachable). Must handle: endpoint unreachable, model not loaded, JSON parse errors. See contracts/cli-contracts.md.
- [ ] T015 [US2] Configure `.env` file with vLLM provider settings: set `ENABLE_OPENAI_COMPATIBLE=true`, `OPENAI_COMPATIBLE_API_BASE=http://192.168.200.12:8000/v1`, `OPENAI_COMPATIBLE_MODEL_NAME=Qwen/Qwen2.5-VL-7B-Instruct`, `OPENAI_COMPATIBLE_SUPPORTS_VISION=true`, `OPENAI_COMPATIBLE_API_KEY=dummy`
- [ ] T016 [US2] Restart Skyvern (`skyvern stop && skyvern start`) to pick up the new vLLM configuration from `.env`
- [ ] T017 [US2] Run `scripts/verify_vllm.sh` and confirm it reports the vLLM endpoint as reachable and model as available
- [ ] T018 [US2] Submit a simple inference task via Skyvern UI (prompt: "Describe what you see on this page", URL: `https://example.com`) and confirm Skyvern delegates to vLLM and returns a text response

**Checkpoint**: User Story 2 complete — Skyvern uses vLLM exclusively. Verification script works.

---

## Phase 5: User Story 3 — Scaffold Project Repository (Priority: P2)

**Goal**: Repository has the complete directory structure, `.env.example` with all variables, and a validated `.gitignore`.

**Independent Test**: Run `scripts/setup_wsl.sh` on a fresh clone. Verify all directories exist. Verify `.env.example` has all required variables.

### Implementation for User Story 3

- [ ] T019 [US3] Update `scripts/setup_wsl.sh` to include directory creation logic: create `config/skyvern/`, `apps/as-1-ai/tasks/`, `apps/as-1-ai/workflows/`, `scripts/`, `docker/volumes/`, `specs/` if they don't exist (use `mkdir -p`). Also copy `.env.example` to `.env` if `.env` is missing.
- [ ] T020 [US3] Validate `.env.example` completeness — confirm it contains all 15 environment variables defined in data-model.md with descriptive comments for each section (vLLM, Skyvern, as-1.ai, Docker)
- [ ] T021 [US3] Validate `.gitignore` — confirm `.env` is listed (blocked) and `.env.example` is NOT listed (tracked). Also confirm `__pycache__/`, `*.pyc`, `.skyvern/` are gitignored.
- [ ] T022 [US3] Run `scripts/setup_wsl.sh` on the current repo and confirm no errors. Verify all directories exist using `find . -type d | sort`.

**Checkpoint**: User Story 3 complete — repository structure validated and reproducible via setup script.

---

## Phase 6: User Story 4 — End-to-End Smoke Test (Priority: P1)

**Goal**: A Skyvern task navigates to `https://as-1.ai`, captures a screenshot, and the screenshot is visible in the Skyvern monitoring UI. This is the Phase 1 acceptance test.

**Independent Test**: Create the task in Skyvern UI or CLI. Check screenshot appears in task timeline.

### Implementation for User Story 4

- [x] T023 [US4] Create `scripts/run_task.sh` wrapper script that: (1) accepts a task name and optional `--app` argument (default: `as-1-ai`), (2) locates the task YAML file in `apps/<app>/tasks/`, (3) submits the task to the running Skyvern instance. See contracts/cli-contracts.md for interface spec.
- [ ] T024 [US4] Create the smoke test task via Skyvern UI or CLI with prompt "Navigate to https://as-1.ai and take a screenshot" targeting URL `https://as-1.ai`
- [ ] T025 [US4] Verify the task completes within 60 seconds (per SC-003) — check task status in Skyvern UI shows "completed"
- [ ] T026 [US4] Verify the screenshot is visible in the Skyvern monitoring UI task timeline — take a screenshot of the Skyvern UI showing the captured screenshot as evidence

**Checkpoint**: Phase 1 acceptance test PASSED — full stack validated. Ready to proceed to Phase 2.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Documentation, cleanup, and readiness validation for Phase 2.

- [x] T027 [P] Create `README.md` at repository root with: project name, one-line description, prerequisites list, link to `specs/001-skyvern-wsl2-setup/quickstart.md`, link to constitution, current phase status
- [x] T028 [P] Update `scripts/setup_wsl.sh` to run `scripts/verify_vllm.sh` as a final connectivity check after all installations complete
- [ ] T029 Commit all Phase 1 artifacts with message `feat: Phase 1 complete — Skyvern native WSL2 setup with vLLM connectivity`
- [ ] T030 Verify SC-001 through SC-005 from spec.md are met — document results in a comment on the commit or in a Phase 1 completion note

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — can start immediately
- **Foundational (Phase 2)**: Depends on Setup — creates install script
- **User Story 1 (Phase 3)**: Depends on Foundational — needs Skyvern installed
- **User Story 2 (Phase 4)**: Depends on User Story 1 — needs running Skyvern to configure
- **User Story 3 (Phase 5)**: Can start after Setup (Phase 1) — independent of US1/US2
- **User Story 4 (Phase 6)**: Depends on User Stories 1 + 2 — needs full stack running
- **Polish (Phase 7)**: Depends on all user stories complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2)
- **User Story 2 (P1)**: Depends on User Story 1 (needs running Skyvern)
- **User Story 3 (P2)**: Independent — can run in parallel with US1/US2
- **User Story 4 (P1)**: Depends on US1 + US2 (needs full stack)

### Within Each Phase

- Tasks without [P] marker must execute sequentially
- Tasks with [P] marker can run in parallel within the same phase

### Parallel Opportunities

```bash
# Phase 1 (Setup) — all config files can be created in parallel:
T002, T003, T004, T005, T006, T007  # All [P], different files

# Phase 7 (Polish) — documentation tasks in parallel:
T027, T028  # Different files, no dependencies
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001–T007)
2. Complete Phase 2: Foundational (T008–T009)
3. Complete Phase 3: User Story 1 (T010–T013)
4. **STOP and VALIDATE**: Skyvern starts and UI loads
5. Proceed only if MVP works

### Full Phase 1 Delivery

1. Setup (T001–T007) → 7 tasks
2. Foundational (T008–T009) → 2 tasks
3. User Story 1 (T010–T013) → 4 tasks → validate
4. User Story 2 (T014–T018) → 5 tasks → validate
5. User Story 3 (T019–T022) → 4 tasks → validate (can parallel with US1/US2)
6. User Story 4 (T023–T026) → 4 tasks → **PHASE 1 GATE**
7. Polish (T027–T030) → 4 tasks → commit

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- US3 (repo scaffolding) can run in parallel with US1/US2 since it only involves file creation
- US4 (smoke test) is the final gate — it cannot proceed until US1 + US2 are validated
