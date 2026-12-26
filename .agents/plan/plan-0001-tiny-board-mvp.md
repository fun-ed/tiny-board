# Plan 0001 — TinyBoard MVP

- **Status**: `completed`
- **Target Date**: 2026-12-27
- **Toolchain**: Apple Swift 6.4.4 (strict concurrency), Xcode 27.3, macOS 26.7.3 (arm64)
- **Reference**: `https://github.com/jamesmontemagno/tiny-clips`

## Goals

1. Native macOS menu bar screenshot capture utility (`ScreenCaptureKit` / `SCScreenshotManager`):
   - Region capture (multi-screen overlay, live `W × H px`, `Space`/`Enter` full screen, `Esc` cancel)
   - Full-screen capture (display under cursor)
   - Window capture (window under cursor)
   - Optional countdown timer (0s / 3s / 5s)
2. Customizable vector Whiteboard editor:
   - Opens on captured screenshot or blank canvas (`White`, `Dark`, `Grid`, `Dot Grid`)
   - Tools: Select (`V`), Pen (`P`), Highlighter (`H`), Line (`L`), Arrow (`A`), Rectangle/Square (`R`), Circle/Ellipse (`O`), Text Box (`T`), Eraser (`E`)
   - `Shift` lock for exact square / circle, fill toggle, color palette + native `ColorPicker`, stroke width / font size controls
   - Immutable snapshot Undo / Redo (`⌘Z` / `⇧⌘Z`) and Clear Annotations
3. Export as screenshot:
   - Quick Save (`⌘S`), Save As (`⇧⌘S`), Copy to Clipboard (`⌘C`), Quick Save & Close (`⌘↵`)
   - PNG / JPEG output via `CGContext` + `CoreText` + `ImageIO`
4. Global & local shortcut keys:
   - Carbon `RegisterEventHotKey` global shortcuts (`⌃⇧5`, `⌃⇧4`, `⌃⇧6`, `⌃⇧W`) — no Accessibility permission required
   - Interactive recorder in Settings with conflict detection and Reset to Defaults
5. Local-only reusable workflow scripts, docs, SOPs, skills, and private GitHub repository (`fun-ed/tiny-board`).

## Exit Criteria

- `swift build` succeeds with 0 errors under Swift 6 strict concurrency.
- `swift test` passes 100% of unit tests.
- `./scripts/lint.sh` exits 0 (no AI attribution, no secrets).
- `./scripts/eval.sh` passes render latency (< 500 ms for 2560×1440 / 100 annotations) and bundle size (< 25 MB).
- `./scripts/build-app.sh` produces ad-hoc signed `build/TinyBoard.app`.
- Private repo `fun-ed/tiny-board` created, committed, pushed, and tagged with release `v0.1.0`.
