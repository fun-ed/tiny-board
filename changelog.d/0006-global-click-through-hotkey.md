# 0006 — Global Click-Through Hotkey for Screen Overlay

## Summary

- Added global Carbon hotkey **`⌃⇧X`** (`HotKeyAction.toggleOverlayClickThrough`, customizable in Settings → Shortcuts) to toggle Click-Through mode on the transparent screen overlay from any focused app.
- Added local **`Tab`** shortcut while drawing to instantly pass clicks through to underlying windows without hiding annotations.
- Updated Click-Through toolbar button tooltip to show active shortcut key.
- Added unit test verifying `KeyCombo.defaultToggleClickThrough.displayString == "⌃⇧X"`.
- Bumped version to `0.3.2` (build `6`).
