---
name: tiny-board-debug
description: Debug TinyBoard capture permissions, transparent overlay drawing/click-through, coordinate flips, multi-monitor detection, Carbon global hotkeys, text box focus, and CoreGraphics rendering issues.
---

# TinyBoard Debug Skill

## Common Issue Playbook

1. **Screen Recording capture fails or returns blank**
   - Check `ScreenCaptureService.hasPermission()` (`CGPreflightScreenCaptureAccess()`).
   - macOS ties Screen Recording permission to the app bundle path & signature; re-grant after moving or rebuilding `/Applications/TinyBoard.app` if prompted.
2. **Transparent overlay (`⌃⇧D`) ignores drawing drags**
   - Never drop `TransparentOverlayCanvasView` backing alpha below `0.02`; macOS WindowServer treats near-zero alpha (`< 0.01`) as click-through.
   - Confirm `acceptsFirstMouse(for:) -> true`, `hitTest(_:) -> self`, and `isDrawingEnabled == true` (not stuck in Click-Through mode).
   - See `.agents/judge/judge-0002-screen-overlay-not-drawing.md`.
3. **Click-Through (`⌃⇧X` / `Tab`) does not toggle back**
   - Only the global Carbon hotkey (`⌃⇧X`, `carbonID = 6`) fires when another app holds focus; verify no shortcut conflict in Settings → Shortcuts.
4. **Region capture offset on multi-monitor or Retina setups**
   - Inspect `ScreenCaptureService.captureRegion(globalRect:on:)` and `MonitorService.resolveScreen(preferredDisplayID:)`: AppKit `NSScreen` uses bottom-left origin; `SCStreamConfiguration.sourceRect` uses display top-left origin.
5. **Tool shortcut triggers while typing text**
   - Check `WhiteboardEditorView.installLocalKeyMonitor()` and `ScreenOverlayController.installKeyMonitor()` guards: `document.editingTextItemID != nil || (NSApp.keyWindow?.firstResponder is NSTextView)`.
6. **Text or base image renders upside-down in exported PNG/JPEG**
   - Verify local vertical flips inside `ImageExportService.drawBackground(.image, ...)` and `ImageExportService.draw(item: .text, ...)`.
