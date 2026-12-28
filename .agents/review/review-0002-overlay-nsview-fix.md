# Review 0002 — Transparent Overlay NSView Fix & Click-Through (`v0.3.1`–`v0.3.2`)

- **Task**: [task-0002-overlay-click-through.md](../task/task-0002-overlay-click-through.md)
- **Judge**: [judge-0002-screen-overlay-not-drawing.md](../judge/judge-0002-screen-overlay-not-drawing.md)

## Verified Checks

1. **WindowServer Hit-Test Threshold**: `TransparentOverlayCanvasView` paints `NSColor(white: 0, alpha: 0.02)` while active, preventing click pass-through drops seen at `alpha = 0.004`.
2. **First-Mouse Delivery**: `acceptsFirstMouse(for:) -> true` and `hitTest(_:) -> self` ensure the very first drag draws immediately after dismissing the menu bar.
3. **Global Click-Through Switching**: Carbon `RegisterEventHotKey` (`⌃⇧X`, `carbonID = 6`) toggles Click-Through even when an underlying app holds focus; `Tab` works locally while drawing.
4. **Coordinate Parity**: `isFlipped = true` matches `ImageExportService.draw(item:in:)` top-left coordinates directly.
5. **Screenshot Export Cleanliness**: Both overlay panels are hidden for `90 ms` before capturing the underlying screen and compositing annotations at `screen.backingScaleFactor`.
