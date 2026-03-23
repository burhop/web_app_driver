#!/usr/bin/env bash
# =============================================================================
# Skyvern UI Automation Framework — Task Runner Script
# =============================================================================
# Usage: ./scripts/run_task.sh <task_name> [--app <app_name>]
#
# Arguments:
#   task_name    Name of the task YAML file (without .yaml extension)
#   --app        Application name (default: as-1-ai)
#
# Exit codes:
#   0 — Task submitted successfully
#   1 — Task file not found or Skyvern not running
# =============================================================================

set -e

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# Determine repo root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Parse arguments
TASK_NAME=""
APP_NAME="as-1-ai"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --app)
            APP_NAME="$2"
            shift 2
            ;;
        --help|-h)
            echo "Usage: $0 <task_name> [--app <app_name>]"
            echo ""
            echo "Arguments:"
            echo "  task_name    Name of the task YAML file (without .yaml extension)"
            echo "  --app        Application name (default: as-1-ai)"
            echo ""
            echo "Examples:"
            echo "  $0 login"
            echo "  $0 create_schema --app as-1-ai"
            exit 0
            ;;
        *)
            TASK_NAME="$1"
            shift
            ;;
    esac
done

if [ -z "$TASK_NAME" ]; then
    echo -e "${RED}✗${NC} No task name provided" >&2
    echo "Usage: $0 <task_name> [--app <app_name>]" >&2
    exit 1
fi

# Source .env if present
if [ -f "$REPO_ROOT/.env" ]; then
    set -a
    # shellcheck disable=SC1091
    source "$REPO_ROOT/.env"
    set +a
fi

# Locate task YAML
TASK_FILE="$REPO_ROOT/apps/$APP_NAME/tasks/${TASK_NAME}.yaml"

if [ ! -f "$TASK_FILE" ]; then
    echo -e "${RED}✗${NC} Task file not found: $TASK_FILE" >&2
    echo "" >&2
    echo "Available tasks for '$APP_NAME':" >&2
    if ls "$REPO_ROOT/apps/$APP_NAME/tasks/"*.yaml 2>/dev/null; then
        ls "$REPO_ROOT/apps/$APP_NAME/tasks/"*.yaml | sed 's/.*\///; s/\.yaml$//' | sed 's/^/  - /' >&2
    else
        echo "  (none)" >&2
    fi
    exit 1
fi

# Check if Skyvern is running
SKYVERN_PORT="${SKYVERN_PORT:-8501}"
if ! curl -s --max-time 3 "http://localhost:${SKYVERN_PORT}" >/dev/null 2>&1; then
    echo -e "${RED}✗${NC} Skyvern does not appear to be running on port ${SKYVERN_PORT}" >&2
    echo "Start Skyvern first: skyvern start" >&2
    exit 1
fi

# Submit task
echo "Submitting task: $TASK_NAME (app: $APP_NAME)"
echo "Task file: $TASK_FILE"
echo ""

# Read task YAML and submit via Skyvern
# Note: The exact submission mechanism depends on Skyvern's CLI or API.
# This is a placeholder that will be refined once Skyvern is running.
if command -v skyvern >/dev/null 2>&1; then
    skyvern run "$TASK_FILE"
    echo -e "${GREEN}✓${NC} Task '$TASK_NAME' submitted successfully"
else
    echo -e "${RED}✗${NC} Skyvern CLI not found. Is Skyvern installed?" >&2
    exit 1
fi
