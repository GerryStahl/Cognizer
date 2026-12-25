#!/usr/bin/env bash
# End-of-day routine for Cognizer: clean up, lint, test, check docs, commit, push.
# Usage: scripts/end_of_day.sh [-m "commit message"] [-n]   (-n = dry run, no commit/push)
# Stops at the first failing step, so nothing broken gets pushed.
# Lint and tests run only when src/ holds Python files or tests/ holds test files.
set -euo pipefail

cd "$(dirname "$0")/.."
MESSAGE="End-of-day update $(date +%Y-%m-%d)"
DRY_RUN=0
while getopts "m:n" opt; do
  case $opt in
    m) MESSAGE=$OPTARG ;;
    n) DRY_RUN=1 ;;
    *) echo "Usage: $0 [-m message] [-n]"; exit 2 ;;
  esac
done

# Tools from the project's .venv if there is one, else from the PATH
tool() { if [ -x ".venv/bin/$1" ]; then echo ".venv/bin/$1"; else command -v "$1" || true; fi; }
has_files() { [ -n "$(find "$1" -name "$2" -type f -not -path '*/.venv/*' 2>/dev/null | head -1)" ]; }

echo "== 1/6 Clean up"
find . \( -path ./.venv -o -path ./.git -o -path ./reasoning-from-scratch \) -prune -o \
  \( -name __pycache__ -type d -exec rm -rf {} + \) -o \( -name .DS_Store -type f -delete \)
rm -rf .pytest_cache .ruff_cache

echo "== 2/6 Lint and format (src, tests)"
if has_files src "*.py" || has_files tests "*.py"; then
  RUFF=$(tool ruff)
  if [ -n "$RUFF" ]; then
    targets=(); for d in src tests; do [ -d "$d" ] && targets+=("$d"); done
    "$RUFF" check --fix "${targets[@]}"
    "$RUFF" format "${targets[@]}"
  else
    echo "ruff not found; skipped."
  fi
else
  echo "No Python files in src/ or tests/; skipped."
fi

echo "== 3/6 Tests"
if has_files tests "test_*.py"; then
  PYTEST=$(tool pytest)
  [ -n "$PYTEST" ] || { echo "pytest not found."; exit 1; }
  "$PYTEST" -q
else
  echo "No tests yet; skipped."
fi

echo "== 4/6 Documentation check"
if [ -n "$(git status --porcelain -- src scripts)" ] && [ -z "$(git status --porcelain -- README.md)" ]; then
  echo "WARNING: code changed but README.md did not. Does the documentation need updating?"
fi
# reasoning-from-scratch/ is its own git clone (Raschka's repository) and is not part of this commit.
if [ -d reasoning-from-scratch/.git ]; then
  pending=$(git -C reasoning-from-scratch status --porcelain | wc -l | tr -d ' ')
  [ "$pending" = 0 ] || echo "NOTE: reasoning-from-scratch has $pending uncommitted change(s); commit them there (git -C reasoning-from-scratch ...)."
fi

echo "== 5/6 Changes to commit"
git add -A
git status --short
if git diff --cached --quiet; then
  echo "Nothing to commit."
  exit 0
fi

if [ "$DRY_RUN" = 1 ]; then
  git reset -q
  echo "Dry run: nothing committed."
  exit 0
fi

echo "== 6/6 Commit and push"
git commit -q -m "$MESSAGE" ${COMMIT_TRAILER:+-m "$COMMIT_TRAILER"}
git push
git --no-pager log --oneline -1
