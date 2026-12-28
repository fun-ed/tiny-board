---
name: tiny-board-dev
description: Local-only build, test, eval, icon/GIF generation, and macOS .app packaging workflows for TinyBoard.
---

# TinyBoard Dev Skill

## Toolchain

- macOS 26.x (arm64)
- Apple Swift 6.4.4 (strict concurrency enabled via `.swiftLanguageMode(.v6)`)
- Xcode 27.3
- Pure Apple frameworks only (no external SPM packages required)

## Reusable Scripts

1. `./scripts/lint.sh` — Checks for accidental attribution strings, secret patterns, and Swift source presence.
2. `./scripts/verify.sh` — Runs `lint.sh`, `swift build`, and `swift test` (19 Swift Testing tests).
3. `./scripts/eval.sh` — Runs render latency (`< 500ms` for 2560×1440 / 100 annotations), PNG/JPEG export checks, and `.app` bundle size budget (`< 25 MB`).
4. `./scripts/build-app.sh` — Generates `Resources/AppIcon.icns`, builds release binary, and assembles ad-hoc signed `build/TinyBoard.app`.
5. `./scripts/checkpoint-check.sh` — Validates `docs/plan.md`, `changelog.d/*.md`, worktree cleanliness, and `lint.sh`.
6. `swift scripts/generate-icon.swift Resources` — Pure Swift `.icns` icon generator (16→1024px).
7. `swift scripts/generate-demo-gif.swift docs/assets/overlay-click-through-demo.gif` — Pure Swift tutorial GIF generator.

## Workflow Records

- Single source of truth: `.agents/{plan,task,review,judge}/` (indexed by `docs/plan.md`).
