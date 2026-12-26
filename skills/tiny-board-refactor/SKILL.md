---
name: tiny-board-refactor
description: Safely refactor TinyBoard modules while preserving Swift 6 strict concurrency, shared rendering geometry, and hit-test parity.
---

# TinyBoard Refactor Skill

## Invariants

1. Keep `Sources/TinyBoard/Models/` free of AppKit/SwiftUI imports so tests and headless renderers stay fast and portable.
2. Maintain a single source of truth for drawing (`ImageExportService.draw(item:in:)`) — live `WhiteboardCanvasView` and PNG/JPEG export must never diverge.
3. Keep `AnnotationItem.hitTest(point:tolerance:)` synchronized with every shape added or modified in `AnnotationPayload`.
4. All `@Observable` state classes remain `@MainActor`.
5. Record non-trivial refactors in `.agents/plan/`, `.agents/task/`, and `.agents/review/`, then verify with `./scripts/verify.sh` and `./scripts/eval.sh`.
