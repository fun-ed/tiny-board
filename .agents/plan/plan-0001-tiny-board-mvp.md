# Plan 0001 — TinyBoard MVP

- **Status**: `completed` (`v0.1.0` shipped, superseded by `v0.2.0`–`v0.3.2`)
- **Date**: 2026-12-27
- **Toolchain**: Apple Swift 6.4.4 (strict concurrency), Xcode 27.3, macOS 26.7.3 (arm64)
- **Repository**: `https://github.com/fun-ed/tiny-board` (**public**)
- **Reference**: `https://github.com/jamesmontemagno/tiny-clips`

## Goals

1. Native macOS menu bar screenshot capture (`ScreenCaptureKit` / `SCScreenshotManager`): region overlay, full screen, window under cursor, optional countdown (0s / 3s / 5s).
2. Customizable vector Whiteboard editor: Select (`V`), Pen (`P`), Highlighter (`H`), Line (`L`), Arrow (`A`), Rectangle/Square (`R`), Circle/Ellipse (`O`), Text Box (`T`), Eraser (`E`), fill toggle, Shift-lock, color palette + `ColorPicker`, Undo/Redo (`⌘Z` / `⇧⌘Z`).
3. Export as PNG / JPEG (`⌘S` / `⇧⌘S` / `⌘C` / `⌘↵`) via shared `CoreGraphics` / `CoreText` / `ImageIO` renderer.
4. Global Carbon hotkeys (`⌃⇧5`, `⌃⇧4`, `⌃⇧6`, `⌃⇧W`) — no Accessibility permission required.
5. Local reusable scripts (`lint.sh`, `verify.sh`, `eval.sh`, `build-app.sh`, `checkpoint-check.sh`), docs, SOPs, and project skills.
