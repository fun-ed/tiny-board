---
name: tiny-board-dev
description: Local-only build, test, eval, and macOS .app packaging workflows for TinyBoard.
---

# TinyBoard Dev Skill

## Toolchain

- macOS 26.x (arm64)
- Apple Swift 6.4.4 (strict concurrency enabled via `.swiftLanguageMode(.v6)`)
- Xcode 27.3
- Pure Apple frameworks only (no external SPM packages required)

## Reusable Scripts

1. `./scripts/lint.sh` — Checks for accidental attribution strings, secret patterns, and Swift source presence.
2. `./scripts/verify.sh` — Runs `lint.sh`, `swift build`, and `swift test`.
3. `./scripts/eval.sh` — Runs render latency (`< 500ms` for 2560×1440 / 100 annotations), PNG/JPEG export checks, and `.app` bundle size budget (`< 25 MB`).
4. `./scripts/build-app.sh` — Builds release binary and assembles ad-hoc signed `build/TinyBoard.app`.
5. `./scripts/checkpoint-check.sh` — Validates `docs/plan.md`, `changelog.d/*.md`, worktree cleanliness, and `lint.sh`.
