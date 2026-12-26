# Build SOP

## Debug Build

```bash
./scripts/verify.sh
```

Uses SwiftPM with `.swiftLanguageMode(.v6)` and local module caches (`CLANG_MODULE_CACHE_PATH`, `SWIFTPM_MODULECACHE_OVERRIDE`) to stay compatible with sandboxed environments.

## Release `.app` Bundle

```bash
./scripts/build-app.sh
```

Steps performed by `scripts/build-app.sh`:
1. `swift build --disable-sandbox -c release`
2. Creates `build/TinyBoard.app/Contents/{MacOS,Resources}`
3. Copies release binary to `Contents/MacOS/TinyBoard`
4. Generates `Contents/Info.plist` with `LSUIElement = true`, `NSHighResolutionCapable = true`, and `NSScreenCaptureUsageDescription`
5. Ad-hoc codesigns with `codesign --force --deep --sign - build/TinyBoard.app`

## Local Launch

```bash
open build/TinyBoard.app
```

> First capture triggers the macOS Screen Recording permission prompt. Enable **TinyBoard** in **System Settings → Privacy & Security → Screen Recording**.
