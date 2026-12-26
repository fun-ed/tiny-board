---
name: tiny-board-user-manual
description: Keep TinyBoard's Traditional Chinese user manual and README shortcut tables accurate whenever features, shortcuts, or settings change.
---

# TinyBoard User Manual Skill

## Update Rules

1. Keep `docs/user-manual.md` in Taiwan Traditional Chinese with English technical terms retained.
2. Verify every shortcut listed matches `Sources/TinyBoard/Models/KeyCombo.swift` and `DrawingTool.shortcutKey` in `Sources/TinyBoard/Models/AnnotationModels.swift`.
3. Verify every setting listed matches `Sources/TinyBoard/Views/SettingsView.swift`.
4. Update `README.md` Quick Commands whenever scripts under `scripts/` change.
