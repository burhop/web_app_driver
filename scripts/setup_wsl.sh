#!/usr/bin/env bash
# =============================================================================
# Skyvern UI Automation Framework — WSL2 Setup Script
# =============================================================================
# Usage: ./scripts/setup_wsl.sh
#
# Automates the installation and configuration of Skyvern in WSL2.
# Requires: sudo access (for Playwright system dependencies)
# =============================================================================

set -e

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info()  { echo -e "${GREEN}✓${NC} $1"; }
warn()  { echo -e "${YELLOW}⚠${NC} $1"; }
error() { echo -e "${RED}✗${NC} $1" >&2; }

# Determine script and repo root directories
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "=================================================="
echo "  Skyvern UI Automation Framework — WSL2 Setup"
echo "=================================================="
echo ""

# ---- Step 1: Check Python version ----
echo "Step 1/7: Checking Python version..."
PYTHON_VERSION=$(python3 --version 2>/dev/null | grep -oP '\d+\.\d+' | head -1)
if [ -z "$PYTHON_VERSION" ]; then
    error "Python 3 is not installed. Please install Python 3.11+."
    exit 1
fi

PYTHON_MAJOR=$(echo "$PYTHON_VERSION" | cut -d. -f1)
PYTHON_MINOR=$(echo "$PYTHON_VERSION" | cut -d. -f2)

if [ "$PYTHON_MAJOR" -lt 3 ] || { [ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -lt 11 ]; }; then
    error "Python 3.11+ required. Found: Python $PYTHON_VERSION"
    exit 1
fi
info "Python $PYTHON_VERSION detected (≥ 3.11)"

# ---- Step 2: Install Skyvern ----
echo ""
echo "Step 2/7: Installing Skyvern..."
pip install skyvern 2>&1 | tail -1
info "Skyvern installed"

# ---- Step 3: Install Playwright ----
echo ""
echo "Step 3/7: Installing Playwright..."
pip install playwright 2>&1 | tail -1
info "Playwright installed"

# ---- Step 4: Install Chromium browser ----
echo ""
echo "Step 4/7: Installing Chromium browser..."
playwright install chromium 2>&1 | tail -1
info "Chromium browser installed"

# ---- Step 5: Install system dependencies for Chromium ----
echo ""
echo "Step 5/7: Installing system dependencies (requires sudo)..."
sudo playwright install-deps chromium 2>&1 | tail -1
info "System dependencies installed"

# ---- Step 6: Create directory structure ----
echo ""
echo "Step 6/7: Creating project directory structure..."
mkdir -p "$REPO_ROOT/config/skyvern"
mkdir -p "$REPO_ROOT/apps/as-1-ai/tasks"
mkdir -p "$REPO_ROOT/apps/as-1-ai/workflows"
mkdir -p "$REPO_ROOT/scripts"
mkdir -p "$REPO_ROOT/docker/volumes"
mkdir -p "$REPO_ROOT/specs"
info "Directory structure created"

# ---- Step 7: Copy .env.example to .env if needed ----
echo ""
echo "Step 7/7: Checking environment configuration..."
if [ ! -f "$REPO_ROOT/.env" ]; then
    if [ -f "$REPO_ROOT/.env.example" ]; then
        cp "$REPO_ROOT/.env.example" "$REPO_ROOT/.env"
        info "Copied .env.example to .env — please edit with your actual values"
    else
        warn ".env.example not found — skipping .env creation"
    fi
else
    info ".env already exists — skipping copy"
fi

# ---- Source .env if present ----
if [ -f "$REPO_ROOT/.env" ]; then
    set -a
    # shellcheck disable=SC1091
    source "$REPO_ROOT/.env"
    set +a
    info "Loaded environment variables from .env"
fi

# ---- Final connectivity check ----
echo ""
if [ -x "$REPO_ROOT/scripts/verify_vllm.sh" ]; then
    echo "Running vLLM connectivity check..."
    if "$REPO_ROOT/scripts/verify_vllm.sh"; then
        info "vLLM connectivity verified"
    else
        warn "vLLM connectivity check failed — Skyvern will start but LLM tasks may not work"
    fi
else
    warn "verify_vllm.sh not found or not executable — skipping connectivity check"
fi

echo ""
echo "=================================================="
echo "  Setup complete!"
echo ""
echo "  Next steps:"
echo "    1. Edit .env with your actual credentials"
echo "    2. Run: skyvern init"
echo "    3. Run: skyvern start"
echo "    4. Open: http://localhost:8501 in Windows Chrome"
echo "=================================================="
