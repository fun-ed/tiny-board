# Plan 0002 — Icon, Header Fix, Transparent Screen Overlay & Multi-Monitor (`v0.2.0`–`v0.3.2`)

- **Status**: `completed`
- **Date**: 2026-12-27
- **Repository**: `https://github.com/fun-ed/tiny-board` (**public**)

## Delivered Scope

1. **`v0.2.0` — App Icon, Version & Repo Link**:
   - Pure Swift `.icns` generator (`scripts/generate-icon.swift` → `Resources/AppIcon.icns`, 10 Retina sizes).
   - `AppInfo` single-source constants (`TinyBoard v0.3.2`, `https://github.com/fun-ed/tiny-board`) shown in menu bar (`MenuBarExtra`) and Settings → **About**.
   - Installed directly to `/Applications/TinyBoard.app`.
2. **`v0.2.1` — Whiteboard Header Top Margin Fix**:
   - Fixed macOS 26 window title bar clipping `topToolbar` buttons (`top: 16pt`, `bottom: 10pt`, `horizontal: 14pt`, button frame `36×38pt`).
3. **`v0.3.0` — Transparent Screen Overlay & Multi-Monitor Auto-Detection**:
   - Full-screen transparent overlay (`⌃⇧D` / Menu Bar → **Draw on Screen (Transparent)**).
   - `MonitorInfo` + `MonitorService` auto-detecting `Screen 1` / `Screen 2` / `Screen 3` with live `didChangeScreenParametersNotification` updates.
4. **`v0.3.1` — Native AppKit `NSView` Overlay Fix**:
   - Replaced SwiftUI `DragGesture` surface with `TransparentOverlayCanvasView` (`isFlipped = true`, `acceptsFirstMouse = true`, `hitTest -> self`, `alpha = 0.02`, blue border + crosshair cursor). See [judge-0002-screen-overlay-not-drawing.md](../judge/judge-0002-screen-overlay-not-drawing.md).
5. **`v0.3.2` — Global Click-Through Hotkey**:
   - Global Carbon hotkey `⌃⇧X` (`HotKeyAction.toggleOverlayClickThrough`) + local `Tab` to toggle Click-Through mode while keeping annotations visible.
6. **Docs & Animated Tutorial**:
   - Pure Swift GIF generator (`scripts/generate-demo-gif.swift` → `docs/assets/overlay-click-through-demo.gif`, `960×580`, `85.7 KB`) embedded in `README.md` and `docs/user-manual.md`.
   - Repository switched to **public** on 2026-12-28.
