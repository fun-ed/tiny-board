---
name: tiny-board-debug
description: Debug TinyBoard capture permissions, coordinate flips, Carbon global hotkeys, text box focus, and CoreGraphics rendering issues.
---

# TinyBoard Debug Skill

## Common Issue Playbook

1. **Screen Recording capture fails or returns blank**
   - Check `ScreenCaptureService.hasPermission()` (`CGPreflightScreenCaptureAccess()`).
   - Remember macOS ties Screen Recording permission to the app bundle path & signature; re-grant after moving or rebuilding `TinyBoard.app` if prompted.
2. **Region capture offset on multi-monitor or Retina setups**
   - Inspect `ScreenCaptureService.captureRegion(globalRect:on:)`: AppKit `NSScreen` uses bottom-left origin; `SCStreamConfiguration.sourceRect` uses display top-left origin.
3. **Global hotkey does not fire**
   - Confirm `KeyCombo.hasRequiredModifier` is true (must include `⌃`, `⌥`, or `⌘`).
   - Check conflict with macOS system shortcuts (e.g., `⌘⇧4` / `⌘⇧5`) — defaults use `⌃⇧` to avoid conflicts.
4. **Tool shortcut triggers while typing text**
   - Check `WhiteboardEditorView.installLocalKeyMonitor()` guard: `document.editingTextItemID != nil || (NSApp.keyWindow?.firstResponder is NSTextView)`.
5. **Text or base image renders upside-down in exported PNG/JPEG**
   - Verify local vertical flips inside `ImageExportService.drawBackground(.image, ...)` and `ImageExportService.draw(item: .text, ...)`.
