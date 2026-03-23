# Research: WSL2 Native Setup & vLLM Connectivity

**Branch**: `001-skyvern-wsl2-setup`
**Date**: 2026-03-23

## R1: Skyvern Installation Method

**Decision**: Install via `pip install skyvern` (Python SDK) followed
by `skyvern init` to run the interactive setup wizard.

**Rationale**: The pip-based install is the official lightweight path
that avoids Docker overhead. The `skyvern init` command generates the
`.env` configuration file and sets up the local database.
`skyvern quickstart` is an alias that combines init + start.

**Alternatives considered**:
- Docker-based install (`docker-compose` from Skyvern repo): Rejected
  per constitution — Phase 1 MUST be native WSL2. Docker is Phase 5.
- Building from source: Unnecessary complexity; pip package is
  maintained and current.

## R2: LLM Provider Configuration for vLLM

**Decision**: Use Skyvern's OpenAI-compatible provider configuration
via environment variables in `.env`:

```bash
ENABLE_OPENAI_COMPATIBLE=true
OPENAI_COMPATIBLE_API_BASE=http://192.168.200.12:8000/v1
OPENAI_COMPATIBLE_MODEL_NAME=Qwen/Qwen2.5-VL-7B-Instruct
OPENAI_COMPATIBLE_SUPPORTS_VISION=true
OPENAI_COMPATIBLE_API_KEY=dummy
```

**Rationale**: Skyvern uses LiteLLM under the hood, which supports
any OpenAI-compatible API. The `ENABLE_OPENAI_COMPATIBLE` flag
activates this pathway. vLLM serves an OpenAI-compatible API natively,
so no adapter is needed. The API key can be set to `dummy` since the
vLLM cluster does not require authentication.

**Alternatives considered**:
- `config.toml` approach: Not the standard Skyvern pattern. Skyvern
  primarily uses `.env` files for LLM configuration, not TOML.
- Direct OpenAI provider (`ENABLE_OPENAI=true`): This assumes the
  OpenAI API specifically; the `OPENAI_COMPATIBLE` variant is the
  correct path for third-party endpoints.

## R3: Browser Dependencies in WSL2

**Decision**: Install Playwright's Chromium browser and its system
dependencies using:

```bash
pip install playwright
playwright install chromium
sudo playwright install-deps chromium
```

**Rationale**: Skyvern uses Playwright internally for browser
automation. Playwright manages its own Chromium binary, but requires
system-level libraries (GTK, NSS, ALSA, etc.) to be installed on
Linux. The `install-deps` command handles this automatically.

**Alternatives considered**:
- System-installed Chromium: Playwright requires its own specific
  Chromium build for compatibility; system Chromium would not work.
- Firefox/WebKit: Skyvern's default and best-tested browser is
  Chromium.

## R4: WSL2 Network Accessibility

**Decision**: Rely on WSL2's default localhost forwarding. Skyvern
binds to `0.0.0.0:8080` inside WSL2 and is automatically accessible
from Windows at `http://localhost:8080`.

**Rationale**: Modern WSL2 (Windows 11) includes automatic port
forwarding from the Windows host to WSL2 guests. No additional
configuration is required for localhost access.

**Alternatives considered**:
- Manual port forwarding with `netsh`: Only needed for older WSL2
  versions or accessing from non-localhost addresses.
- Bridged networking: Unnecessary complexity for local development.

## R5: WSL2 to vLLM Network Path

**Decision**: The vLLM cluster at `192.168.200.12` is on the local
network. WSL2 can reach this address through its default NAT
networking, provided the Windows host has network access to that
subnet.

**Rationale**: WSL2's NAT networking allows outbound connections to
the host's network. The verification script (`verify_vllm.sh`) will
confirm connectivity before Skyvern starts.

**Alternatives considered**:
- WSL2 mirrored networking mode: Would give WSL2 its own IP on the
  LAN, but is more complex to configure and not needed for outbound
  connections.

## R6: Python Version

**Decision**: Python 3.11+ (3.11, 3.12, or 3.13 are all supported).
Use system Python or pyenv.

**Rationale**: Skyvern SDK officially supports Python 3.11, 3.12, and
3.13. The user's WSL2 environment already has conda installed
(observed `(base)` prompt), which likely provides a compatible Python.

**Alternatives considered**:
- Python 3.10 or earlier: Not supported by Skyvern SDK.
- Docker-based Python: Violates Phase 1 native requirement.

## R7: Skyvern Database for Native Mode

**Decision**: Use SQLite for Phase 1 (native mode). PostgreSQL is
deferred to Phase 5 (Docker).

**Rationale**: Skyvern's `init` wizard allows choosing SQLite for
local development, which requires no additional services. This aligns
with the constitution's Phase 1 simplicity principle. PostgreSQL adds
operational complexity that is not needed until containerization.

**Alternatives considered**:
- PostgreSQL in Phase 1: Over-engineering per Principle VIII (YAGNI).
  Adds a service dependency that must be managed outside Docker.
