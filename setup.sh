#!/usr/bin/env bash
# Amber — WP-0 bootstrap
# Creates repo structure, git/GitHub remote, and uv environment per
# Implementation Spec v1.0 §3.1/§3.2 and WP-0 tasks.
#
# Run from the directory that should become the repo root, e.g.:
#   mkdir amber && cd amber && bash setup.sh
#
# Requires: git, gh (authenticated — run `gh auth login` first if needed), uv

set -euo pipefail

echo "== Amber WP-0 bootstrap =="

# --- 1. Folder structure (§3.2) ---
mkdir -p ingest/parsers
mkdir -p detect
mkdir -p notebook
mkdir -p embed
mkdir -p render
mkdir -p tests/ingest
mkdir -p tests/notebook
mkdir -p data/raw
mkdir -p data/derived

# .gitkeep for dirs that would otherwise be empty and untracked by git
touch detect/.gitkeep
touch embed/.gitkeep

# --- 2. Root files ---
touch amber.py
touch prepare.py
touch publish.sh
chmod +x publish.sh

touch promoted.yaml
touch parked.md

touch ingest/schema_inspect.py
touch ingest/parsers/json_export.py
touch ingest/validate.py
touch ingest/build_ledger.py

touch notebook/queries.py

touch render/template.html

touch tests/test_prepare.py

# config.yaml seeded with the two settled thresholds (Implementation Spec §6)
cat > config.yaml << 'EOF'
# Amber config registry — Implementation Spec §6
# Entries hold no authority until status: promoted (Dev Spec §2 promotion bar)

meaningful_play_threshold_seconds:
  value: 30
  status: promoted
  version: 1
  promoted_in_loop: 0

session_gap_minutes:
  value: 30
  status: promoted
  version: 1
  promoted_in_loop: 0
EOF

# .gitignore (Implementation Spec §3.1)
cat > .gitignore << 'EOF'
data/
__pycache__/
.venv/
*.pyc
EOF

echo "-- folder structure and stub files created --"

# --- 3. Git init + first commit ---
if [ ! -d .git ]; then
  git init
fi
git add .
git commit -m "WP-0: repo skeleton" || echo "-- nothing to commit (already committed?) --"

echo "-- git initialised --"

# --- 4. GitHub remote (public repo does not yet exist) ---
if ! command -v gh &> /dev/null; then
  echo "!! gh CLI not found — install it, then run:"
  echo "   gh repo create amber --public --source=. --remote=origin --push"
else
  gh repo create amber --public --source=. --remote=origin --push
  echo "-- GitHub repo 'amber' created and pushed --"
fi

# --- 5. uv environment ---
if ! command -v uv &> /dev/null; then
  echo "!! uv not found — install it (https://docs.astral.sh/uv/), then re-run this script"
  exit 1
fi

if [ ! -f pyproject.toml ]; then
  uv init --no-readme --no-workspace .
fi

uv add pandas pyarrow
uv add --dev marimo ruff pytest

# Ruff config block (Implementation Spec §3.1) appended to pyproject.toml if not present
if ! grep -q "\[tool.ruff\]" pyproject.toml; then
  cat >> pyproject.toml << 'EOF'

[tool.ruff]
line-length = 100
target-version = "py312"
EOF
fi

uv sync

echo "-- uv environment ready --"
echo ""
echo "== Bootstrap complete =="
echo "Next: uv run marimo edit notebook/explore.py"