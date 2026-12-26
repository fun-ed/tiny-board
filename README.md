# TinyBoard

輕量級 macOS 選單列截圖與白板標註工具，參考 [jamesmontemagno/tiny-clips](https://github.com/jamesmontemagno/tiny-clips) 的核心截圖體驗，並客製化完整向量 **Whiteboard** 標註、橡皮擦、文字框與全域 / 單鍵 shortcut keys。

Built with **Swift 6.4** (strict concurrency), **SwiftUI**, **AppKit**, **ScreenCaptureKit**, **CoreGraphics**, **CoreText**, and **Carbon.HIToolbox** — **zero third-party runtime dependencies**.

## Features

- **Screenshot Capture** (`ScreenCaptureKit` / `SCScreenshotManager`):
  - **Capture Region**（多螢幕半透明框選、`W × H px` 即時尺寸、`Space`/`Enter` 全螢幕、`Esc` 取消）
  - **Capture Full Screen**（游標所在螢幕）
  - **Capture Window**（游標下視窗）
  - 可選倒數計時（0s / 3s / 5s）與快門音效
- **Customizable Whiteboard Editor**:
  - 可直接標註截圖，或開啟空白白板（`White`, `Dark`, `Grid`, `Dot Grid`）
  - 向量工具與單鍵快速鍵：
    - `V` Select / Move（拖曳移動、`Delete` 刪除）
    - `P` Pen（白板筆，二次貝茲平滑曲線）
    - `H` Highlighter（螢光筆）
    - `L` Line（直線）
    - `A` Arrow（箭頭）
    - `R` Rectangle / Square（矩形 / 按住 `⇧` 鎖定正方形，支援 Fill）
    - `O` Circle / Ellipse（圓形 / 按住 `⇧` 鎖定正圓，支援 Fill）
    - `T` Text Box（文字框，行內編輯、雙擊重編、字級/顏色/底色膠囊）
    - `E` Eraser（橡皮擦，點擊或拖曳 hit-test 移除，支援 Undo）
  - 完整 Undo / Redo（`⌘Z` / `⇧⌘Z`）、Clear Annotations、色票 + `ColorPicker`、筆刷粗細預設與滑桿
- **Export as Screenshot**:
  - Quick Save (`⌘S`)、Save As (`⇧⌘S`)、Copy to Clipboard (`⌘C`)、Quick Save & Close (`⌘↵`)
  - PNG / JPEG 輸出（保留高解析度 Retina 像素）
- **Global Shortcuts**（可在 **Settings → Shortcuts** 自訂、偵測衝突、一鍵還原）：
  - `⌃⇧5` — Capture Region
  - `⌃⇧4` — Capture Full Screen
  - `⌃⇧6` — Capture Window
  - `⌃⇧W` — New Blank Whiteboard

## Quick Commands

```bash
./scripts/lint.sh              # Static hygiene, attribution & secret checks
./scripts/verify.sh            # Lint + Swift 6 build + Swift Testing suite
./scripts/eval.sh              # Render performance & bundle size budget check
./scripts/build-app.sh         # Build & ad-hoc sign build/TinyBoard.app
./scripts/checkpoint-check.sh  # Docs, worktree & lint check
open build/TinyBoard.app       # Launch packaged macOS menu bar app
```

## Documentation & Workflow Index

- **Docs**: [Architecture](docs/architecture.md) · [User Manual](docs/user-manual.md) · [Development SOP](docs/development-sop.md) · [Build SOP](docs/build-sop.md) · [Test & Eval](docs/test-eval.md) · [Living Plan](docs/plan.md)
- **Project Skills**: `skills/tiny-board-{dev,maintain,debug,release,refactor,patch,user-manual}/SKILL.md`
- **Agent Records**: `.agents/plan/` · `.agents/task/` · `.agents/review/` · `.agents/judge/`
- **Changelog**: `changelog.d/0001-tiny-board-mvp.md`
