# Build SOP

## Debug Build & Tests

```bash
./scripts/verify.sh
```

Uses SwiftPM with `.swiftLanguageMode(.v6)` and local module caches (`CLANG_MODULE_CACHE_PATH`, `SWIFTPM_MODULECACHE_OVERRIDE`) to stay compatible with sandboxed environments.

## Release `.app` Bundle

```bash
./scripts/build-app.sh
```

Steps performed by `scripts/build-app.sh`:
1. Generates `Resources/AppIcon.icns` (10 Retina sizes, 16→1024px) via pure Swift `scripts/generate-icon.swift`.
2. Builds release binary with `swift build --disable-sandbox -c release`.
3. Assembles `build/TinyBoard.app/Contents/{MacOS,Resources}` including `AppIcon.icns`.
4. Generates `Contents/Info.plist` (`CFBundleIconFile = AppIcon`, `LSUIElement = true`, `NSHighResolutionCapable = true`, `NSScreenCaptureUsageDescription`).
5. Ad-hoc codesigns with `codesign --force --deep --sign - build/TinyBoard.app`.

## Install & Launch Locally

```bash
pkill -x TinyBoard 2>/dev/null || true
rm -rf /Applications/TinyBoard.app
cp -R build/TinyBoard.app /Applications/TinyBoard.app
open /Applications/TinyBoard.app
```

> First capture triggers the macOS Screen Recording permission prompt. Enable **TinyBoard** in **System Settings → Privacy & Security → Screen Recording**.
