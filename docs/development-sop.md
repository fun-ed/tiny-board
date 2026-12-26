# Development SOP

## Prerequisites

- macOS 15.0+ (developed & verified on macOS 26.7.3 arm64)
- Xcode 27.3 / Apple Swift 6.4.4

## Daily Workflow

1. Check latest state and plan:
   - `docs/plan.md`
   - `.agents/plan/` and `.agents/task/`
2. Edit code under `Sources/TinyBoard/` keeping:
   - Models pure `Sendable` value types
   - UI/state `@MainActor`-isolated
   - Zero third-party dependencies unless explicitly approved
   - No AI attribution in code, comments, or commit messages
3. Add or update unit tests in `Tests/TinyBoardTests/`.
4. Run verification before committing:
   ```bash
   ./scripts/verify.sh
   ```
5. For performance or packaging changes, also run:
   ```bash
   ./scripts/eval.sh
   ./scripts/checkpoint-check.sh
   ```
6. Add a changelog fragment in `changelog.d/xxxx-<slug>.md` and update `.agents/` records (`plan/`, `task/`, `review/`, `judge/`).
