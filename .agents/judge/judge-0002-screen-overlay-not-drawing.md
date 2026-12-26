# Judge 0002 — Transparent Screen Overlay Not Drawing

- **Date**: 2026-12-27
- **Affected Version**: `v0.3.0` (`ScreenOverlayController.swift`)
- **Verdict**: `FAIL_CONFIRMED -> FIXED_IN_V0_3_1`

## Root Causes

1. **P0 — Sub-threshold alpha (`0.004`) drops mouse events in macOS WindowServer**
   - `TransparentDrawingSurface` used `Color.black.opacity(0.004)` (`~1.02 / 255`). macOS WindowServer treats near-zero alpha backing stores (`< 0.01`) as click-through, sending drag/mouse-down events to the app behind the overlay instead of TinyBoard.
2. **P0 — SwiftUI `DragGesture` inside borderless `.accessory` `NSPanel` drops first drag**
   - Because `TinyBoard` runs as an `.accessory` menu bar app, opening the overlay right as `MenuBarExtra` closes leaves SwiftUI `DragGesture` inside an `NSHostingController` unreliable on the first mouse press.
3. **P1 — No visual feedback distinguishing drawing mode vs normal desktop**
   - Without a subtle scrim (`alpha: 0.02`), crosshair cursor, or thin active screen border, users could not tell whether Draw on Screen was capturing input or in Click-Through mode.

## Architectural Fix (`v0.3.1`)

- Replace `TransparentDrawingSurface` (SwiftUI `Canvas` + `DragGesture`) with a native AppKit `NSView` subclass (`TransparentOverlayCanvasView`):
  - `acceptsFirstMouse(for:) -> true` (first drag draws immediately without extra focus click).
  - `hitTest(_:) -> self` (always captures pointer events when not in Click-Through mode).
  - Direct `mouseDown` / `mouseDragged` / `mouseUp` handling + `isFlipped = true` (native top-left coordinates matching `ImageExportService.draw(item:in:)` with zero Y-flip drift).
  - Subtle `rgba(0, 0, 0, 0.015)` backing fill + thin `3pt` blue frame border when active + `.crosshair` cursor.
  - Inline `NSTextField` for Text Box (`T`) tool with Enter to commit and Esc to cancel.
- Toolbar panel stays at `.statusBar` level above the `.floating` canvas panel so buttons always receive clicks.
- Re-focus/redraw live whenever `AnnotationDocument` changes (Undo/Redo/Clear/Tool switch).
