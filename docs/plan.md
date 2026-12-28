# TinyBoard Project Plan

Living index for **TinyBoard** (`v0.3.2`, [fun-ed/tiny-board](https://github.com/fun-ed/tiny-board) **public**) — a native macOS 26 (arm64) menu bar screenshot and vector whiteboard app inspired by [jamesmontemagno/tiny-clips](https://github.com/jamesmontemagno/tiny-clips).

All detailed plans, tasks, reviews, and judge verdicts live in a **single source of truth under `.agents/`**.

## Target Environment

- macOS 26.7.3 (arm64)
- Apple Swift 6.4.4 (strict concurrency enabled via `.swiftLanguageMode(.v6)`)
- Xcode 27.3
- Zero third-party runtime dependencies (pure Apple frameworks)

## `.agents/` Index

| Type | Records |
|---|---|
| Plans | [plan-0001-tiny-board-mvp.md](../.agents/plan/plan-0001-tiny-board-mvp.md) (`completed`, `v0.1.0`) · [plan-0002-overlay-and-multi-monitor.md](../.agents/plan/plan-0002-overlay-and-multi-monitor.md) (`completed`, `v0.2.0`–`v0.3.2`) |
| Tasks | [task-0001-mvp-implementation.md](../.agents/task/task-0001-mvp-implementation.md) · [task-0002-overlay-click-through.md](../.agents/task/task-0002-overlay-click-through.md) |
| Reviews | [review-0001-mvp-code-review.md](../.agents/review/review-0001-mvp-code-review.md) · [review-0002-overlay-nsview-fix.md](../.agents/review/review-0002-overlay-nsview-fix.md) |
| Judge | [judge-0001-mvp-design-verdict.md](../.agents/judge/judge-0001-mvp-design-verdict.md) · [judge-0002-screen-overlay-not-drawing.md](../.agents/judge/judge-0002-screen-overlay-not-drawing.md) |

## Reusable Scripts

- `./scripts/lint.sh` — Attribution, secret, and static hygiene checks
- `./scripts/verify.sh` — Lint + `swift build` + `swift test`
- `./scripts/eval.sh` — Render benchmark, export accuracy, and bundle size footprint
- `./scripts/build-app.sh` — Generate `Resources/AppIcon.icns`, release build, and ad-hoc signed `build/TinyBoard.app`
- `./scripts/checkpoint-check.sh` — Worktree cleanliness, `docs/plan.md`, `changelog.d/`, and lint check
- `swift scripts/generate-icon.swift Resources` — Pure Swift `.icns` generator (16→1024px)
- `swift scripts/generate-demo-gif.swift docs/assets/overlay-click-through-demo.gif` — Pure Swift animated tutorial GIF generator
