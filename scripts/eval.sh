#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "[eval] Running render performance & export accuracy test..."
export CLANG_MODULE_CACHE_PATH="${CLANG_MODULE_CACHE_PATH:-/tmp/tinyboard-clang-cache}"
export SWIFTPM_MODULECACHE_OVERRIDE="${SWIFTPM_MODULECACHE_OVERRIDE:-/tmp/tinyboard-swiftpm-cache}"
swift test --disable-sandbox --filter "renderPerformanceBudget|renderAndEncode"

echo "[eval] Checking Release app bundle footprint..."
if [[ ! -d "build/TinyBoard.app" ]]; then
  ./scripts/build-app.sh
fi

bundle_kb="$(du -sk build/TinyBoard.app | awk '{print $1}')"
bundle_mb=$(( (bundle_kb + 1023) / 1024 ))
echo "[eval] build/TinyBoard.app size: ${bundle_kb} KB (~${bundle_mb} MB)"
if [[ "$bundle_mb" -gt 25 ]]; then
  echo "[eval] FAIL: bundle exceeds 25 MB budget" >&2
  exit 1
fi

echo "[eval] OK"
