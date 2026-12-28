# TinyBoard Architecture

TinyBoard (`v0.3.2`) is a native macOS 26 (arm64) menu bar screenshot and vector whiteboard app built with Swift 6.4 strict concurrency and zero third-party runtime dependencies.

## High-Level Data Flow

```mermaid
flowchart LR
    HK["GlobalHotKeyManager\n(Carbon RegisterEventHotKey)"] --> AC["AppController\n(@MainActor @Observable)"]
    MB["MenuBarContentView\n(MenuBarExtra)"] --> AC
    MS["MonitorService\n(Screen 1 / 2 / 3)"] --> AC
    AC --> OV["SelectionOverlayController\n(Region capture NSPanel)"]
    AC --> SO["ScreenOverlayController\n(Transparent NSView + Toolbar)"]
    AC --> SC["ScreenCaptureService\n(ScreenCaptureKit)"]
    SC --> DOC["AnnotationDocument\n(@MainActor @Observable)"]
    OV --> SC
    SO --> DOC
    DOC --> WC["WhiteboardCanvasView\n(SwiftUI Canvas)"]
    DOC --> IE["ImageExportService\n(CoreGraphics / CoreText / ImageIO)"]
    IE --> OUT["PNG / JPEG / Clipboard"]
```

## Module Layers

1. **Models (`Sources/TinyBoard/Models/`)**: Pure `Sendable`, `Codable`, `Equatable` value types & metadata:
   - `AppInfo` (version, build, GitHub repo URL)
   - `MonitorInfo` (`displayID`, 1-based `index`, `localizedName`, pixel size, `isMain`)
   - `AnnotationModels` (`RGBAColor`, `CanvasPoint`, `CanvasRect`, `DrawingTool`, `WhiteboardBackground`, `AnnotationPayload`, `AnnotationItem`)
   - `KeyCombo` / `HotKeyAction` (`⌃⇧5`, `⌃⇧4`, `⌃⇧6`, `⌃⇧W`, `⌃⇧D`, `⌃⇧X`)
   - `AppSettings` (includes `targetDisplayID: UInt32?` where `nil` = Auto under cursor)
2. **State (`Sources/TinyBoard/State/`)**: `@MainActor @Observable` state containers:
   - `AnnotationDocument` — items, immutable snapshot undo/redo stacks (capped at 100), active tool/style, selection/editing IDs.
   - `SettingsStore` — `UserDefaults` JSON persistence, conflict detection, recent saved files list.
   - `AppController` — orchestrates global hotkeys, live screen parameter observation (`didChangeScreenParametersNotification`), capture flows, whiteboard window, transparent overlay, and exports.
3. **Services (`Sources/TinyBoard/Services/`)**:
   - `MonitorService` — auto-detects connected `NSScreen`s (`Screen 1/2/3`) and resolves preferred/cursor screen.
   - `ScreenCaptureService` — `ScreenCaptureKit` (`SCScreenshotManager`) for region, full-screen, and window capture.
   - `SelectionOverlayController` — borderless `.screenSaver`-level `NSPanel` per screen with crosshair and live dimension badge.
   - `GlobalHotKeyManager` — `Carbon.HIToolbox` `RegisterEventHotKey` (signature `'TNBD'`), no Accessibility permission needed.
   - `ImageExportService` — shared `CGContext` / `CoreText` vector renderer, PNG/JPEG encoding, atomic save, `NSPasteboard` copy.
4. **Views (`Sources/TinyBoard/Views/`)**:
   - `WhiteboardEditorView`, `WhiteboardCanvasView`, `WhiteboardWindowController`
   - `ScreenOverlayController` (native AppKit `TransparentOverlayCanvasView` + floating translucent `OverlayToolbarView` pill with Click-Through mode)
   - `MenuBarContentView`, `SettingsView` (General / Shortcuts / Permissions / About), `ShortcutRecorderView`

## Coordinate Spaces

- **AppKit (`NSScreen`, `NSEvent.mouseLocation`)**: bottom-left origin.
- **Quartz / ScreenCaptureKit (`SCStreamConfiguration.sourceRect`, `SCWindow.frame`)**: top-left origin.
- **Whiteboard Canvas & `TransparentOverlayCanvasView` (`isFlipped = true`)**: top-left origin matching `ImageExportService.draw(item:in:)` directly.

## Concurrency Model

- Swift 6 language mode (`.swiftLanguageMode(.v6)`) enabled for both `TinyBoard` and `TinyBoardTests`.
- All UI and observable state types are `@MainActor`-isolated.
- Models and rendering inputs are `Sendable` value types.
