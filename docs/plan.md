# TinyBoard Project Plan

Living index for **TinyBoard** — a native macOS 26 (arm64) menu bar screenshot and whiteboard annotation app inspired by [jamesmontemagno/tiny-clips](https://github.com/jamesmontemagno/tiny-clips).

## Target Environment (2026-12-27)

- macOS 26.7.3 (arm64)
- Apple Swift 6.4.4 (strict concurrency enabled)
- Xcode 27.3
- Zero third-party runtime dependencies (pure Apple frameworks: `SwiftUI`, `AppKit`, `ScreenCaptureKit`, `CoreGraphics`, `UniformTypeIdentifiers`, `Carbon.HIToolbox`, `ImageIO`, `Observation`)

## Plans

| ID | File | Status | Summary |
|---|---|---|---|
| 001 | [plan-001-tiny-board-mvp.md](plans/plan-001-tiny-board-mvp.md) | `completed` | Screenshot capture (region/screen/window), customizable Whiteboard (pen, highlighter, line, arrow, rect/square, circle/ellipse, text box, eraser), PNG/JPEG save & clipboard copy, global & local shortcuts, Settings UI, Swift Testing suite, and local `.app` bundle |

## Reusable Scripts

- `./scripts/lint.sh` — Attribution, secret, and static hygiene checks
- `./scripts/verify.sh` — Lint + `swift build` + `swift test`
- `./scripts/eval.sh` — Render benchmark, export accuracy, and bundle size footprint
- `./scripts/build-app.sh` — Release build and ad-hoc signed `TinyBoard.app` bundle
- `./scripts/checkpoint-check.sh` — Worktree cleanliness, plan/changelog presence, and hygiene check
