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
- [x] Pass `./scripts/verify.sh`, `./scripts/eval.sh`, and `./scripts/checkpoint-check.sh` (`17/17` tests at `v0.1.0`, `1,512 KB`)
- [x] Create `fun-ed/tiny-board`, commit, push, and publish `v0.1.0` (later switched to **public** on 2026-12-28)
