# 0005 — Fix Transparent Screen Overlay Drawing

## Summary

- Replaced SwiftUI `TransparentDrawingSurface` (`Color.black.opacity(0.004)` + `DragGesture`) with native AppKit `TransparentOverlayCanvasView` (`NSView` with `isFlipped = true`, `acceptsFirstMouse = true`, `hitTest` returning `self`, and direct `mouseDown`/`mouseDragged`/`mouseUp`).
- Fixed macOS WindowServer dropping pointer events due to sub-threshold alpha (`0.004` → `0.02`).
- Added subtle blue screen border and crosshair cursor when drawing mode is active (automatically cleared in Click-Through mode and excluded from saved screenshots).
- Recorded root-cause verdict in `.agents/judge/judge-0002-screen-overlay-not-drawing.md`.
- Bumped version to `0.3.1` (build `5`).
