#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

./scripts/lint.sh

echo "[verify] Building debug binary (Swift 6 strict concurrency)..."
export CLANG_MODULE_CACHE_PATH="${CLANG_MODULE_CACHE_PATH:-/tmp/tinyboard-clang-cache}"
export SWIFTPM_MODULECACHE_OVERRIDE="${SWIFTPM_MODULECACHE_OVERRIDE:-/tmp/tinyboard-swiftpm-cache}"
swift build --disable-sandbox

echo "[verify] Running Swift Testing suite..."
swift test --disable-sandbox

echo "[verify] OK"
