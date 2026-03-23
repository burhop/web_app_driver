Implementation Plan: Skyvern UI Automation Framework
Connected to vLLM Cluster · WSL2 Native → Docker Migration Path

1. Project Constitution (Architectural Principles)
These are the immutable constraints your coding AI must respect throughout:

WSL2 is the canonical development environment. All paths, scripts, and configs use Linux conventions. No Windows-native paths anywhere in source.
vLLM is the only LLM provider. No OpenAI, Anthropic, or other cloud LLM keys. The endpoint is http://192.168.200.12:8000/v1 (OpenAI-compatible).
Docker-readiness from day one. Every config value that will differ between native and containerized is an environment variable from the start. No hardcoded values.
Tasks and Workflows are first-class, versioned artifacts. They live in the repo under tasks/ and workflows/ as YAML, not in any database that isn't also backed by the repo.
Applications are isolated registries. Each target web app has its own subdirectory. New apps are added by contributing to that directory, never by modifying core infrastructure.
Credentials are never committed. All secrets live in .env (gitignored). A .env.example with placeholder values is always kept up to date.
Phases are respected. Phase 1 must be verified working before Phase 2 begins. Each phase has an explicit acceptance test.


2. Repository Structure
skyvern-ui-agent/
│
├── .env                          # ← gitignored; real secrets
├── .env.example                  # ← committed; placeholder values
├── .gitignore
│
├── specs/                        # ← SpecKit artifacts live here
│   ├── constitution.md
│   └── 001-initial-setup/
│       ├── spec.md
│       ├── plan.md
│       └── tasks.md
│
├── config/
│   └── skyvern/
│       └── skyvern_config.toml   # Skyvern server config (vLLM endpoint)
│
├── apps/                         # Per-application task libraries
│   └── as-1-ai/
│       ├── README.md             # App overview, base URL, auth notes
│       ├── tasks/
│       │   ├── login.yaml
│       │   ├── create_schema.yaml
│       │   ├── upload_data.yaml
│       │   ├── convert_data.yaml
│       │   └── verify_output.yaml
│       └── workflows/
│           ├── smoke_test.yaml
│           └── full_data_pipeline.yaml
│
├── scripts/
│   ├── setup_wsl.sh              # Phase 1: native WSL2 setup
│   ├── verify_vllm.sh            # Confirms DB10 endpoint is reachable
│   └── run_task.sh               # Wrapper: skyvern run task <name>
│
└── docker/                       # Phase 5: containerization
    ├── docker-compose.yml
    ├── Dockerfile
    └── volumes/                  # Mounted into container at runtime
        └── .gitkeep

3. Environment Variables (.env.example)
bash# vLLM Cluster
VLLM_BASE_URL=http://192.168.200.12:8000/v1
VLLM_MODEL_NAME=Qwen/Qwen2.5-VL-7B-Instruct   # override for Nemotron
VLLM_SUPPORTS_VISION=true

# Skyvern
SKYVERN_PORT=8080
SKYVERN_LOG_LEVEL=INFO
SKYVERN_BROWSER_TYPE=chromium

# as-1.ai credentials (per-app secrets)
AS1AI_USERNAME=your_username
AS1AI_PASSWORD=your_password
AS1AI_BASE_URL=https://as-1.ai

# Docker phase (leave blank for native)
DOCKER_VOLUME_PATH=               # e.g. /home/user/repos/skyvern-ui-agent/docker/volumes
POSTGRES_USER=skyvern
POSTGRES_PASSWORD=changeme
POSTGRES_DB=skyvern

4. Phased Implementation Plan
Phase 1 — WSL2 Native Setup & vLLM Connectivity
Goal: Skyvern running in WSL2, talking to the DB10 vLLM cluster, browser opens and takes a screenshot.
Steps:

Install Python 3.11+ in WSL2 (via pyenv or system Python)
pip install skyvern
Run skyvern quickstart — choose no Docker (native mode)
Edit ~/.skyvern/config.toml to point to vLLM:

toml   [llm]
   provider = "openai_compatible"
   base_url = "http://192.168.200.12:8000/v1"
   model = "Qwen/Qwen2.5-VL-7B-Instruct"
   supports_vision = true
```
5. Run `scripts/verify_vllm.sh` — curl the `/v1/models` endpoint, confirm model is listed
6. Start Skyvern: `skyvern start`
7. Open `http://localhost:8080` in Windows Chrome — confirm UI loads with screenshot monitoring

**Acceptance test:** Create a one-line task — "Navigate to https://as-1.ai and take a screenshot" — and confirm a screenshot appears in the Skyvern UI.

---

### Phase 2 — Atomic Task Library for as-1.ai

**Goal:** Five atomic, parameterized, reusable tasks defined as YAML, each runnable independently.

For each task, define:
- `name` — machine-readable identifier
- `description` — human-readable intent  
- `url` — starting URL (uses `AS1AI_BASE_URL` env var)
- `prompt` — the natural language instruction to the agent
- `input_schema` — typed parameters this task accepts
- `output_schema` — typed data this task returns
- `error_codes` — conditions under which to stop and report failure

Tasks to implement in order:
1. `login` — inputs: username, password; outputs: session confirmation, dashboard URL
2. `create_schema` — inputs: schema name, field definitions; outputs: schema ID
3. `upload_data` — inputs: file path, dataset name; outputs: dataset ID, row count
4. `convert_data` — inputs: dataset ID, schema ID, conversion type; outputs: job ID, status
5. `verify_output` — inputs: job ID, expected fields; outputs: pass/fail, diff report

**Acceptance test:** Each task runs standalone and returns a valid typed output.

---

### Phase 3 — Composed Workflows

**Goal:** Two composed workflows that chain atomic tasks, proving parameter passing works end to end.

Workflows:
1. **`smoke_test.yaml`** — runs `login` then `verify_output` on the dashboard. Validates the app is up and the user can authenticate.
2. **`full_data_pipeline.yaml`** — chains `login → create_schema → upload_data → convert_data → verify_output`. Parameters flow: schema ID from step 2 feeds into step 4; job ID from step 4 feeds into step 5.

**Acceptance test:** `full_data_pipeline` completes end-to-end with a green status and all intermediate outputs visible in the Skyvern screenshot timeline.

---

### Phase 4 — UI Discovery Pass

**Goal:** Enumerate undiscovered user stories in as-1.ai automatically.

Steps:
1. Create a discovery task with an open-ended prompt: *"Explore this application as a new user. Navigate through all visible menus and pages. For each page, list: the page name, all interactive elements you can see, and the likely user action each element enables. Return this as a structured JSON list."*
2. Review the output and cross-reference against the existing task library
3. Add any gaps as new atomic tasks in `apps/as-1-ai/tasks/`

**Acceptance test:** At least 3 new candidate tasks identified that weren't in the original library.

---

### Phase 5 — Docker Containerization

**Goal:** Everything from Phases 1–4 runs identically inside Docker, with state persisted to the repo volume path.

Steps:
1. Write `docker/docker-compose.yml` with services: `skyvern`, `postgres`, `browser`
2. Mount `docker/volumes/` as the Skyvern data directory (tasks, screenshots, workflow runs)
3. All `.env` values pass through to the container via `env_file`
4. The vLLM endpoint remains the external DB10 cluster — it is never containerized
5. Add `scripts/docker_start.sh` and `scripts/docker_stop.sh`

**Acceptance test:** `full_data_pipeline` runs identically inside Docker, screenshots appear in `docker/volumes/screenshots/`, and data survives a container restart.

---

## 5. SpecKit `/specify` Prompts

Use these in sequence. Run `/speckit.constitution` first, then each `/speckit.specify` in phase order, followed by `/speckit.plan` and `/speckit.tasks` before implementing each phase.

---

### Constitution Prompt
```
/speckit.constitution

This project builds a general-purpose AI-driven browser automation framework 
using Skyvern, running natively in WSL2 on Windows 11 and later in Docker. 
The LLM backend is a private vLLM cluster (OpenAI-compatible API at 
http://192.168.200.12:8000/v1) running Qwen2.5-VL and Nemotron models. 
No cloud LLM providers are used.

Core principles:
- WSL2 Linux conventions everywhere; no Windows paths in source
- All config via environment variables; nothing hardcoded
- Docker-readiness from day one even in native mode
- Tasks and Workflows as versioned YAML artifacts in the repo
- Per-application isolation: each target app has its own task library
- Credentials never committed; .env.example always maintained
- Each phase has an explicit acceptance test before the next begins
- Python 3.11+, Skyvern pip install (not Docker-based Skyvern), 
  PostgreSQL for persistence in Docker phase
```

---

### Phase 1 Specify Prompt
```
/speckit.specify

Set up Skyvern natively in WSL2 on Windows 11, connected to a vLLM cluster 
at http://192.168.200.12:8000/v1 serving vision-capable models (Qwen2.5-VL 
and Nemotron 3) via an OpenAI-compatible API.

Requirements:
- Install Skyvern via pip in WSL2 (not Docker-based quickstart)
- Configure Skyvern to use the vLLM endpoint as its sole LLM provider
- Configure vision support (SUPPORTS_VISION=true)
- Skyvern UI accessible at localhost:8080 from Windows Chrome
- A shell script that verifies the vLLM endpoint is reachable before 
  Skyvern starts (curl /v1/models, confirm model is listed)
- Project repo scaffolded with the directory structure defined in the 
  constitution, including .env.example with all required variables
- Acceptance test: a single Skyvern task that navigates to https://as-1.ai 
  and returns a screenshot, visible in the Skyvern monitoring UI
```

---

### Phase 2 Specify Prompt
```
/speckit.specify

Build an atomic task library for the web application at https://as-1.ai 
using Skyvern's task YAML format. Each task must be independently runnable.

Tasks required:
1. login — accepts username and password, returns session confirmation
2. create_schema — accepts schema name and field list, returns schema ID
3. upload_data — accepts file path and dataset name, returns dataset ID 
   and row count
4. convert_data — accepts dataset ID, schema ID, and conversion type; 
   returns job ID and status
5. verify_output — accepts job ID and expected fields, returns pass/fail 
   and a diff report

Each task definition must include: name, description, starting URL 
(from AS1AI_BASE_URL env var), natural language prompt, typed input schema, 
typed output schema, and error codes. Tasks live in apps/as-1-ai/tasks/.

Acceptance test: each task runs standalone and returns a valid typed output.
```

---

### Phase 3 Specify Prompt
```
/speckit.specify

Compose two Skyvern workflows for https://as-1.ai that chain the atomic 
tasks built in Phase 2. Workflows live in apps/as-1-ai/workflows/.

Workflow 1 — smoke_test: 
  Chains login → verify_output. Validates the app is reachable and 
  the user can authenticate. Should complete in under 60 seconds.

Workflow 2 — full_data_pipeline:
  Chains login → create_schema → upload_data → convert_data → verify_output.
  Output of create_schema (schema_id) is passed as input to convert_data.
  Output of convert_data (job_id) is passed as input to verify_output.
  All intermediate outputs must be visible in the Skyvern screenshot timeline.

Acceptance test: full_data_pipeline completes end-to-end with green status 
and typed outputs at each step.
```

---

### Phase 4 Specify Prompt
```
/speckit.specify

Add a UI discovery capability to the framework. This is a special Skyvern 
task that, given a base URL and credentials, autonomously explores the 
application and returns a structured JSON inventory of all discovered pages, 
interactive elements, and candidate user stories.

Requirements:
- Discovery task defined in apps/as-1-ai/tasks/discover_user_stories.yaml
- Output schema: array of objects, each with page_name, url, elements 
  (list of label + action type), and candidate_story (natural language 
  description of what a user would do on this page)
- A script scripts/discover.sh that runs the discovery task and writes 
  output to apps/as-1-ai/discovered_stories.json
- Acceptance test: at least 3 candidate stories discovered that are not 
  already in the task library
```

---

### Phase 5 Specify Prompt
```
/speckit.specify

Containerize the entire Skyvern setup using Docker Compose, with all 
persistent state (task runs, screenshots, workflow history, database) 
stored in docker/volumes/ inside the repo, mounted into the container.

Requirements:
- docker/docker-compose.yml with services: skyvern, postgres, browser
- docker/Dockerfile for the Skyvern service based on the pip-installed 
  version (not the official Skyvern Docker image, to match native setup)
- All environment variables from .env pass through via env_file directive
- vLLM endpoint remains external (http://192.168.200.12:8000/v1); 
  it is NOT containerized
- scripts/docker_start.sh and scripts/docker_stop.sh
- Volume mounts: docker/volumes/postgres-data, docker/volumes/screenshots, 
  docker/volumes/task-runs
- Acceptance test: full_data_pipeline runs identically inside Docker, 
  screenshots appear in docker/volumes/screenshots/, and all data 
  survives a docker compose down && docker compose up cycle