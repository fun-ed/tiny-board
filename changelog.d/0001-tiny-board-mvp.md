# 0001 — TinyBoard MVP

## Summary

Initial native macOS menu bar screenshot and whiteboard annotation app built with Swift 6.4 strict concurrency and zero third-party runtime dependencies:

- ScreenCaptureKit capture flows (region overlay, full screen, window under cursor, optional countdown).
- Vector Whiteboard editor supporting Select (`V`), Pen (`P`), Highlighter (`H`), Line (`L`), Arrow (`A`), Rectangle/Square (`R`), Circle/Ellipse (`O`), Text Box (`T`), and Eraser (`E`), with Shift-lock for square/circle, color palette + ColorPicker, stroke width/font size controls, fill toggle, background switcher, and full Undo/Redo.
- High-DPI CoreGraphics/CoreText composite rendering for PNG/JPEG export and clipboard copy.
- Carbon global hotkeys (`⌃⇧5`, `⌃⇧4`, `⌃⇧6`, `⌃⇧W`) with interactive shortcut recorder, conflict detection, and persistence.
- Swift Testing suite and local reusable scripts (`lint.sh`, `verify.sh`, `eval.sh`, `build-app.sh`, `checkpoint-check.sh`).

## Verification

- Swift 6.4.4 strict concurrency build: 0 errors, 0 warnings.
- Swift Testing suite: 17/17 tests passed (0.013s).
- Render benchmark (2560×1440, 100 annotations): 0.008s (8 ms, budget < 500 ms).
- Release bundle `build/TinyBoard.app`: 1,512 KB (~1.5 MB, ad-hoc signed).
