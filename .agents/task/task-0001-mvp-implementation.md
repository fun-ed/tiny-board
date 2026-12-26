# Task 0001 — TinyBoard MVP Implementation

- **Plan**: [plan-0001-tiny-board-mvp.md](../plan/plan-0001-tiny-board-mvp.md)
- **Status**: `completed`

## Checklist

- [x] Initialize Swift 6 package manifest (`Package.swift`) with pure Apple frameworks
- [x] Implement `Sendable` / `Codable` vector annotation models and hit-testing geometry
- [x] Implement `AnnotationDocument` (undo/redo, move, erase, text edit, clear)
- [x] Implement `SettingsStore` (UserDefaults JSON persistence, conflict detection, recent files)
- [x] Implement `ImageExportService` (shared CGContext/CoreText renderer, PNG/JPEG encoding, clipboard)
- [x] Implement `GlobalHotKeyManager` (Carbon `RegisterEventHotKey`)
- [x] Implement `ScreenCaptureService` (`ScreenCaptureKit` / `SCScreenshotManager`) & `SelectionOverlayController`
- [x] Implement `WhiteboardCanvasView`, `WhiteboardEditorView`, `WhiteboardWindowController`
- [x] Implement `SettingsView`, `ShortcutRecorderView`, `MenuBarContentView`, `TinyBoardApp`
- [x] Add Swift Testing unit test suite (`Tests/TinyBoardTests/TinyBoardTests.swift`)
- [x] Add reusable local scripts (`lint.sh`, `verify.sh`, `eval.sh`, `build-app.sh`, `checkpoint-check.sh`)
- [x] Add `.agents/` workflow records, `docs/` SOPs/manual/architecture, and `skills/`
- [x] Pass `./scripts/verify.sh`, `./scripts/eval.sh`, and `./scripts/checkpoint-check.sh`
  - Swift 6.4 strict concurrency: 0 errors, 0 warnings
  - Swift Testing: 17/17 tests passed in 0.013s
  - 2560×1440 / 100-annotation render: 0.008s (8 ms, budget < 500 ms)
  - Release bundle size: 1,512 KB (~1.5 MB, budget < 25 MB)
- [ ] Create private repo `fun-ed/tiny-board`, commit, push, and create GitHub release `v0.1.0`
