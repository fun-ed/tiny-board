# 0004 — Transparent Screen Overlay & Multi-Monitor Auto-Detection

## Summary

- Added **Transparent On-Screen Whiteboard Overlay** (`⌃⇧D` / Menu Bar → **Draw on Screen (Transparent)**):
  - Full-screen transparent floating `NSPanel` allowing live annotation directly over existing screen content.
  - Floating translucent capsule toolbar with all drawing tools (`V/P/H/L/A/R/O/T/E`), quick color palette, Undo/Redo/Clear, **Click-Through** toggle, **Monitor Switcher**, **Copy** (`⌘C`), **Save** (`⌘S` compositing underlying screen + annotations), and **Close** (`Esc`).
- Added **Auto-Detect Output Monitor** (`MonitorInfo` / `MonitorService`):
  - Automatically discovers connected displays (`Screen 1`, `Screen 2`, `Screen 3`, …) with live `didChangeScreenParametersNotification` updates.
  - Selectable from Menu Bar → **Output Monitor**, **Settings → General**, and the overlay toolbar (with `Auto (Under Cursor)` fallback).
- Added unit tests for `MonitorInfo`, `defaultScreenOverlay` hotkey (`⌃⇧D`), and `targetDisplayID` persistence.
- Bumped version to `0.3.0` (build `4`).
