# Review 0001 — TinyBoard MVP Code Review

- **Task**: [task-0001-mvp-implementation.md](../task/task-0001-mvp-implementation.md)
- **Scope**: Initial architecture, Swift 6 strict concurrency, coordinate systems, and security hygiene

## Findings & Mitigations

1. **Coordinate space alignment (macOS AppKit vs Quartz vs SwiftUI Canvas)**
   - **Check**: `NSScreen` uses bottom-left origin; `SCStreamConfiguration.sourceRect` and `CGContext` composite rendering use top-left origin.
   - **Mitigation**: `ScreenCaptureService.captureRegion` explicitly flips `localY = screen.frame.height - (globalRect.origin.y - screen.frame.origin.y) - globalRect.height`. `ImageExportService.renderComposite` flips the `CGContext` once so drawing matches SwiftUI `Canvas` coordinates, and flips back locally for `CTLineDraw` baselines and `baseImage`.
2. **Global hotkeys without Accessibility permission**
   - **Check**: Using `NSEvent.addGlobalMonitorForEvents` or `CGEventTap` requires Accessibility permissions and adds friction.
   - **Mitigation**: `GlobalHotKeyManager` uses `Carbon.HIToolbox` `RegisterEventHotKey` with signature `'TNBD'`.
3. **Shortcut suppression during text box editing**
   - **Check**: Single-key tool shortcuts (`V`, `P`, `H`, `L`, `A`, `R`, `O`, `T`, `E`) must not switch tools while typing into an inline text box.
   - **Mitigation**: `WhiteboardEditorView.installLocalKeyMonitor()` checks `document.editingTextItemID != nil || (NSApp.keyWindow?.firstResponder is NSTextView)` and passes events through untouched.
4. **Lint self-match**
   - **Check**: `scripts/lint.sh` initially matched its own grep pattern.
   - **Mitigation**: Added `--exclude=lint.sh` to both grep checks in `scripts/lint.sh`.
5. **External dependency & footprint hygiene**
   - **Check**: Zero third-party SPM dependencies; uses pure Apple frameworks only.
