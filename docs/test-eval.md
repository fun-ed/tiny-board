# Test & Eval

## Automated Test Suite (Swift Testing)

Run all tests:

```bash
./scripts/verify.sh
```

Current suites in `Tests/TinyBoardTests/TinyBoardTests.swift`:
- **AnnotationDocument**: add/undo/redo, erase & undo, move item, empty text removal, undoable clear.
- **HitTesting & Geometry**: Shift-lock square geometry, hollow rectangle hit-test, filled circle & hollow ellipse hit-test, case-insensitive tool shortcut lookup, `Codable` round-trip.
- **KeyCombo & Settings**: macOS symbol formatting, required modifier validation, `SettingsStore` persistence & conflict detection.
- **ImageExportService**: Retina 2× composite PNG/JPEG encoding & pixel dimensions, timestamped filename format, 2560×1440 / 100-annotation render benchmark.

## Eval Thresholds

Run `./scripts/eval.sh` to enforce:

| Metric | Budget | Baseline (2026-12-27) |
|---|---|---|
| 2560×1440 render (100 annotations) | `< 500 ms` | `~23 ms` |
| PNG / JPEG export non-empty & exact dimensions | 100% pass | Pass (`1280×720` @ 2×) |
| Release `.app` bundle size | `< 25 MB` | Measured by `eval.sh` |
| AI attribution / secret scan | `0` hits | `0` hits |
