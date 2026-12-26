# TinyBoard Architecture

TinyBoard is a native macOS 26 (arm64) menu bar screenshot and vector whiteboard app built with Swift 6.4 strict concurrency and zero third-party runtime dependencies.

## High-Level Data Flow

```mermaid
flowchart LR
    HK["GlobalHotKeyManager\n(Carbon RegisterEventHotKey)"] --> AC["AppController\n(@MainActor @Observable)"]
    MB["MenuBarContentView\n(MenuBarExtra)"] --> AC
    AC --> OV["SelectionOverlayController\n(Multi-screen NSPanel)"]
    AC --> SC["ScreenCaptureService\n(ScreenCaptureKit)"]
    SC --> DOC["AnnotationDocument\n(@MainActor @Observable)"]
    OV --> SC
    DOC --> WC["WhiteboardCanvasView\n(SwiftUI Canvas)"]
    DOC --> IE["ImageExportService\n(CoreGraphics / CoreText / ImageIO)"]
    IE --> OUT["PNG / JPEG / Clipboard"]
```

## Module Layers

1. **Models (`Sources/TinyBoard/Models/`)**: Pure `Sendable`, `Codable`, `Equatable` value types (`RGBAColor`, `CanvasPoint`, `CanvasRect`, `DrawingTool`, `WhiteboardBackground`, `AnnotationPayload`, `AnnotationItem`, `KeyCombo`, `HotKeyAction`, `AppSettings`). Zero UI framework coupling.
2. **State (`Sources/TinyBoard/State/`)**: `@MainActor @Observable` state containers:
   - `AnnotationDocument` — items, immutable snapshot undo/redo stacks (capped at 100), active tool/style, selection/editing IDs.
   - `SettingsStore` — `UserDefaults` JSON persistence, conflict detection, recent saved files list.
   - `AppController` — orchestrates global hotkeys, capture flows, countdown, alerts, whiteboard window, and exports.
3. **Services (`Sources/TinyBoard/Services/`)**:
   - `ScreenCaptureService` — `ScreenCaptureKit` (`SCScreenshotManager`) for region, full-screen, and window capture.
   - `SelectionOverlayController` — borderless `.screenSaver`-level `NSPanel` per screen with crosshair and live dimension badge.
   - `GlobalHotKeyManager` — `Carbon.HIToolbox` `RegisterEventHotKey` (signature `'TNBD'`), no Accessibility permission needed.
   - `ImageExportService` — shared `CGContext` / `CoreText` vector renderer, PNG/JPEG encoding, atomic save, `NSPasteboard` copy.
4. **Views (`Sources/TinyBoard/Views/`)**: SwiftUI views + `WhiteboardWindowController` (`NSWindowDelegate`) + `ShortcutRecorderView`.

## Coordinate Spaces

- **AppKit (`NSScreen`, `NSEvent.mouseLocation`)**: bottom-left origin.
- **Quartz / ScreenCaptureKit (`SCStreamConfiguration.sourceRect`, `SCWindow.frame`)**: top-left origin.
- **Whiteboard Canvas (`Canvas`, `CGContext` composite)**: top-left origin; `ImageExportService.renderComposite` flips the context once so live rendering and exported images share identical geometry.

## Concurrency Model

- Swift 6 language mode (`.swiftLanguageMode(.v6)`) enabled for both `TinyBoard` and `TinyBoardTests`.
- All UI and observable state types are `@MainActor`-isolated.
- Models and rendering inputs are `Sendable` value types.
