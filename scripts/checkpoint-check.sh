#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "[checkpoint] Checking required docs..."
test -f docs/plan.md
ls changelog.d/*.md >/dev/null 2>&1

echo "[checkpoint] Checking worktree list..."
wt_count="$(git worktree list | wc -l | tr -d ' ')"
if [[ "$wt_count" -ne 1 ]]; then
  echo "[checkpoint] WARNING: extra worktrees detected ($wt_count)" >&2
  git worktree list
fi

./scripts/lint.sh
echo "[checkpoint] OK"
