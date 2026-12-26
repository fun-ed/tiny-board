#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "[lint] Checking for accidental AI attribution..."
if grep -rnE --exclude=lint.sh "Co-Authored-by:|Generated with " Sources/ Tests/ scripts/ docs/ README.md 2>/dev/null; then
  echo "[lint] FAIL: found attribution string" >&2
  exit 1
fi

echo "[lint] Checking for common secret patterns..."
if grep -rnE --exclude=lint.sh "(AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|PRIVATE KEY-----)" Sources/ Tests/ scripts/ docs/ README.md 2>/dev/null; then
  echo "[lint] FAIL: found potential secret" >&2
  exit 1
fi

echo "[lint] Checking Swift source files exist..."
swift_count="$(find Sources Tests -name '*.swift' | wc -l | tr -d ' ')"
if [[ "$swift_count" -eq 0 ]]; then
  echo "[lint] FAIL: no Swift files found" >&2
  exit 1
fi

echo "[lint] OK ($swift_count Swift files checked)"
