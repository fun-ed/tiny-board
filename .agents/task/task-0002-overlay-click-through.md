# Task 0002 — Icon, Overlay, Click-Through & Tutorial (`v0.2.0`–`v0.3.2`)

- **Plan**: [plan-0002-overlay-and-multi-monitor.md](../plan/plan-0002-overlay-and-multi-monitor.md)
- **Status**: `completed`

## Checklist

- [x] Generate `Resources/AppIcon.icns` via pure Swift `scripts/generate-icon.swift` (`v0.2.0`)
- [x] Add `AppInfo` version & GitHub URL to Menu Bar and Settings → About (`v0.2.0`)
- [x] Fix top toolbar margin under macOS 26 window title bar (`v0.2.1`)
- [x] Implement `MonitorInfo` / `MonitorService` (`Screen 1/2/3`) & live screen parameter observer (`v0.3.0`)
- [x] Implement `ScreenOverlayController` transparent floating overlay with `⌃⇧D` (`v0.3.0`)
- [x] Fix overlay pointer drop by replacing SwiftUI `DragGesture` with native `TransparentOverlayCanvasView` (`v0.3.1`)
- [x] Add global `⌃⇧X` and local `Tab` Click-Through toggle (`v0.3.2`)
- [x] Generate `docs/assets/overlay-click-through-demo.gif` & update `README.md` / `docs/user-manual.md`
- [x] Verify `19/19` Swift Testing tests, `0.009s–0.013s` render latency, `2,652 KB (~2.6 MB)` `.app` bundle
- [x] Install `/Applications/TinyBoard.app` (`v0.3.2`) and publish releases `v0.2.0` → `v0.3.2`
- [x] Switch `fun-ed/tiny-board` repository visibility to **public** (2026-12-28)
- [x] Consolidate duplicate `docs/plans/` into `.agents/plan/` and align `skills/` + `docs/`
