# 0002 — App Icon, System Tray Version & GitHub Link

## Summary

- Added reproducible CoreGraphics macOS app icon generator (`scripts/generate-icon.swift`) producing `Resources/AppIcon.icns` with `CFBundleIconFile` wired into `Info.plist`.
- Added `AppInfo` constants (`Sources/TinyBoard/Models/AppInfo.swift`) exposing app version, build number, and `https://github.com/fun-ed/tiny-board`.
- Updated system tray (`MenuBarExtra`) menu to display `TinyBoard v0.2.0` and a clickable **GitHub Repository** link.
- Added **About** tab in Settings showing the app icon, version/build, and repository URL.
- Bumped bundle version to `0.2.0` (build `2`) and installed `/Applications/TinyBoard.app`.
