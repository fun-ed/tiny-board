# Test & Eval

## Automated Test Suite (Swift Testing)

Run all tests:

```bash
./scripts/verify.sh
```

Current suites in `Tests/TinyBoardTests/TinyBoardTests.swift` (**19 tests in 4 suites**):
- **AnnotationDocument**: add/undo/redo, erase & undo, move item, empty text removal, undoable clear.
- **HitTesting & Geometry**: Shift-lock square geometry, hollow rectangle hit-test, filled circle & hollow ellipse hit-test, case-insensitive tool shortcut lookup, `Codable` round-trip.
- **KeyCombo & Settings**: macOS symbol formatting (`⌃⇧5`, `⌃⇧4`, `⌃⇧6`, `⌃⇧W`, `⌃⇧D`, `⌃⇧X`), required modifier validation, `AppInfo` version & repo URL, `MonitorInfo` `Screen N` label formatting, `SettingsStore` persistence (`targetDisplayID`) & conflict detection.
- **ImageExportService**: Retina 2× composite PNG/JPEG encoding & pixel dimensions, timestamped filename format, 2560×1440 / 100-annotation render benchmark.

## Eval Thresholds

Run `./scripts/eval.sh` to enforce:

| Metric | Budget | Latest Measured (`v0.3.2`) |
|---|---|---|
| Swift Testing suite | 100% pass | `19/19` pass (`0.019s`) |
| 2560×1440 render (100 annotations) | `< 500 ms` | `~9–13 ms` |
| PNG / JPEG export non-empty & exact dimensions | 100% pass | Pass (`1280×720` @ 2×) |
| Release `.app` bundle size | `< 25 MB` | `2,652 KB (~2.6 MB)` |
| AI attribution / secret scan | `0` hits | `0` hits |
