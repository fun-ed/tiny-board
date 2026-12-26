# Plan 001 — TinyBoard MVP

## Scope

Build a lightweight native macOS menu bar utility inspired by `tiny-clips` that combines:

1. **Screenshot Capture** (`ScreenCaptureKit` / `SCScreenshotManager`):
   - Region capture with multi-screen translucent crosshair overlay, live `W × H` badge, `Esc` cancel, `Enter`/`Space` full-screen fallback
   - Full-screen capture (display under cursor)
   - Window capture (window under cursor / interactive highlight)
   - Optional countdown timer (0s / 3s / 5s)
   - Graceful Screen Recording permission check and System Settings deep link
2. **Customizable Whiteboard & Annotation Editor**:
   - Opens directly on a captured screenshot **or** a blank whiteboard (White / Dark / Grid / Dot Grid)
   - Vector-based annotations (crisp at 1x/2x/3x Retina, non-destructive editing):
     - Select / Move (`V`)
     - Pen / 白板筆 (`P`) with smooth quadratic Bézier curves
     - Highlighter / 螢光筆 (`H`) translucent wide stroke
     - Line (`L`)
     - Arrow (`A`)
     - Rectangle / Square (`R`, hold `Shift` for square) with optional fill
     - Circle / Ellipse (`O`, hold `Shift` for circle) with optional fill
     - Text Box (`T`) inline editable, font size, color, optional background pill
     - Eraser (`E`) click/drag hit-test object removal with Undo support
   - Color palette + native `ColorPicker`, stroke width presets & slider, fill toggle
   - Full immutable snapshot Undo / Redo (`⌘Z` / `⇧⌘Z`) and Clear Annotations
3. **Export / Save as Screenshot**:
   - Quick Save (`⌘S`) to configured folder as PNG or JPEG (timestamped filename)
   - Save As (`⇧⌘S`) via `NSSavePanel`
   - Copy to Clipboard (`⌘C`) with Retina-resolution composite image
   - Quick Save & Close (`⌘↵`)
4. **Shortcut Keys (Global + Local)**:
   - Global hotkeys via `Carbon.HIToolbox` (`RegisterEventHotKey`, no Accessibility permission required):
     - Capture Region → Whiteboard: `Ctrl + Shift + 5`
     - Capture Full Screen → Whiteboard: `Ctrl + Shift + 4`
     - Capture Window → Whiteboard: `Ctrl + Shift + 6`
     - New Blank Whiteboard: `Ctrl + Shift + W`
   - Interactive shortcut recorder in Settings with conflict detection and Reset to Defaults
   - Editor single-key tool shortcuts automatically suppressed while editing a text box
5. **Settings & Menu Bar UI**:
   - `MenuBarExtra` (menu bar icon, `LSUIElement = true`)
   - General settings: save folder, file format (PNG/JPEG), JPEG quality, auto-copy on save, auto-open whiteboard after capture, countdown delay, shutter sound
   - Keyboard shortcuts settings + in-editor shortcut cheat sheet
   - Permissions status & request/open System Settings action

## Architecture

| Module | Files | Responsibility |
|---|---|---|
| Models | `Sources/TinyBoard/Models/AnnotationModels.swift`, `KeyCombo.swift`, `AppSettings.swift` | Pure `Sendable` value types for annotations, hit-testing geometry, shortcuts, and settings |
| State | `Sources/TinyBoard/State/AnnotationDocument.swift`, `SettingsStore.swift`, `AppController.swift` | `@MainActor @Observable` state management, undo/redo stack, persistence, capture-to-whiteboard orchestration |
| Services | `Sources/TinyBoard/Services/ScreenCaptureService.swift`, `SelectionOverlayController.swift`, `GlobalHotKeyManager.swift`, `ImageExportService.swift` | ScreenCaptureKit capture, multi-screen selection overlay, Carbon global hotkeys, high-DPI CGContext rendering & export |
| Views | `Sources/TinyBoard/Views/WhiteboardCanvasView.swift`, `WhiteboardEditorView.swift`, `WhiteboardWindowController.swift`, `SettingsView.swift`, `ShortcutRecorderView.swift`, `MenuBarContentView.swift` | Native SwiftUI + AppKit UI |
| App Entry | `Sources/TinyBoard/TinyBoardApp.swift` | `@main` `MenuBarExtra` + `Settings` scene |
| Tests | `Tests/TinyBoardTests/AnnotationDocumentTests.swift`, `HitTestTests.swift`, `KeyComboTests.swift`, `ImageExportTests.swift` | Swift Testing (`@Test`, `#expect`) |

## Numeric Exit Criteria

1. `swift build` succeeds with **0 errors** under Swift 6.4 strict concurrency.
2. `swift test` passes **100%** of unit tests (target: ≥ 20 tests across document, hit-testing, key combos, settings, and image export).
3. `./scripts/lint.sh` exits `0` with no AI attribution or secrets.
4. `./scripts/eval.sh` confirms:
   - Composite 2560×1440 Retina export with 100 annotations completes in **< 500 ms** (p95).
   - PNG & JPEG output are non-empty and match exact target pixel dimensions.
   - Release `.app` bundle size is **< 25 MB** (pure Apple frameworks).
5. `./scripts/build-app.sh` produces a runnable ad-hoc signed `build/TinyBoard.app`.
