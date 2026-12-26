# Judge 0001 — TinyBoard MVP Design Verdict

- **Plan**: [plan-0001-tiny-board-mvp.md](../plan/plan-0001-tiny-board-mvp.md)
- **Verdict**: `APPROVE_WITH_GUARDS`

## Evaluation Criteria

| Dimension | Decision | Rationale |
|---|---|---|
| Dependencies | Zero external runtime deps | Faster clean builds, zero supply-chain drift on Swift 6.4, smaller `.app` bundle |
| Rendering Engine | Shared `CoreGraphics` / `CoreText` vector renderer | Single source of truth between live SwiftUI `Canvas` and exported PNG/JPEG at arbitrary Retina scales |
| State Model | Immutable `Sendable` annotation values + `@MainActor @Observable` document | Safe under Swift 6 strict concurrency; trivial snapshot-based Undo/Redo and object-level Eraser |
| Shortcut Architecture | Carbon `RegisterEventHotKey` | Works globally on macOS 26 without Accessibility permission prompts |
| Screen Capture | `ScreenCaptureKit` (`SCScreenshotManager`) | Modern Apple-supported API replacing deprecated `CGWindowListCreateImage` |

## Required Guards

1. Maintain `./scripts/verify.sh` and `./scripts/eval.sh` exit-0 before every release tag.
2. Keep `LSUIElement = true` and `NSScreenCaptureUsageDescription` in `Info.plist`.
3. Never commit build artifacts (`build/`, `.build/`, `*.app`, `*.dmg`) or credentials.
