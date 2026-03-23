#!/usr/bin/env bash
# =============================================================================
# Skyvern UI Automation Framework — vLLM Endpoint Verification Script
# =============================================================================
# Usage: ./scripts/verify_vllm.sh
#
# Verifies that the vLLM cluster is reachable and the expected model is
# available. Sources configuration from .env file.
#
# Exit codes:
#   0 — Endpoint reachable, expected model found
#   1 — Endpoint unreachable or expected model not found
# =============================================================================

set -e

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Determine repo root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Source .env if present
if [ -f "$REPO_ROOT/.env" ]; then
    set -a
    # shellcheck disable=SC1091
    source "$REPO_ROOT/.env"
    set +a
fi

# Get configuration with defaults
API_BASE="${OPENAI_COMPATIBLE_API_BASE:-http://192.168.200.12:8000/v1}"
EXPECTED_MODEL="${OPENAI_COMPATIBLE_MODEL_NAME:-Qwen/Qwen3.5-122B-A10B-FP8}"

# Strip trailing slash from API_BASE
API_BASE="${API_BASE%/}"

echo "Verifying vLLM endpoint..."
echo "  Endpoint: ${API_BASE}"
echo "  Expected model: ${EXPECTED_MODEL}"
echo ""

# ---- Step 1: Check if host is reachable ----
# Extract host and port from URL
HOST_PORT=$(echo "$API_BASE" | sed -E 's|https?://||' | sed 's|/.*||')
HOST=$(echo "$HOST_PORT" | cut -d: -f1)
PORT=$(echo "$HOST_PORT" | cut -d: -f2 -s)
PORT="${PORT:-8000}"

if ! timeout 5 bash -c "echo >/dev/tcp/$HOST/$PORT" 2>/dev/null; then
    # Distinguish between host unreachable and service not running
    if ! ping -c 1 -W 2 "$HOST" >/dev/null 2>&1; then
        echo -e "${RED}✗${NC} Host unreachable: $HOST"
        echo "  The host at $HOST is not responding to ping."
        echo "  Check: Is the vLLM server powered on? Is WSL2 network configured correctly?"
        exit 1
    else
        echo -e "${RED}✗${NC} Service not running on $HOST:$PORT"
        echo "  The host $HOST is reachable but port $PORT is not accepting connections."
        echo "  Check: Is the vLLM server running? Is it listening on port $PORT?"
        exit 1
    fi
fi

# ---- Step 2: Query /v1/models endpoint ----
RESPONSE=$(curl -s --max-time 10 "${API_BASE}/models" 2>/dev/null) || {
    echo -e "${RED}✗${NC} Failed to query ${API_BASE}/models"
    echo "  The endpoint is reachable but did not respond to the API request."
    exit 1
}

# ---- Step 3: Validate JSON response ----
if ! echo "$RESPONSE" | python3 -c "import sys, json; json.load(sys.stdin)" 2>/dev/null; then
    echo -e "${RED}✗${NC} Invalid JSON response from ${API_BASE}/models"
    echo "  Response: $(echo "$RESPONSE" | head -c 200)"
    exit 1
fi

# ---- Step 4: Check if expected model is listed ----
AVAILABLE_MODELS=$(echo "$RESPONSE" | python3 -c "
import sys, json
data = json.load(sys.stdin)
models = [m.get('id', '') for m in data.get('data', [])]
for m in models:
    print(m)
" 2>/dev/null)

if echo "$AVAILABLE_MODELS" | grep -qF "$EXPECTED_MODEL"; then
    echo -e "${GREEN}✓${NC} vLLM endpoint reachable at ${API_BASE}"
    echo -e "${GREEN}✓${NC} Model '${EXPECTED_MODEL}' is available"
    exit 0
else
    echo -e "${RED}✗${NC} Expected model '${EXPECTED_MODEL}' not found"
    echo ""
    echo "  Available models:"
    if [ -z "$AVAILABLE_MODELS" ]; then
        echo "    (none)"
    else
        echo "$AVAILABLE_MODELS" | sed 's/^/    - /'
    fi
    echo ""
    echo "  Check: Is the correct model loaded on the vLLM cluster?"
    echo "  Or update OPENAI_COMPATIBLE_MODEL_NAME in .env to match an available model."
    exit 1
fi
