# TinyBoard

輕量級 macOS 選單列截圖與白板標註工具，參考 [jamesmontemagno/tiny-clips](https://github.com/jamesmontemagno/tiny-clips) 的核心截圖體驗，並客製化完整向量 **Whiteboard**、**透明螢幕白板（Draw on Screen）**、**Click-Through** 穿透操作與**多螢幕自動偵測（Screen 1 / 2 / 3）**。

Built with **Swift 6.4** (strict concurrency), **SwiftUI**, **AppKit**, **ScreenCaptureKit**, **CoreGraphics**, **CoreText**, and **Carbon.HIToolbox** — **zero third-party runtime dependencies**.

> **需要螢幕錄影、麥克風錄音或 Webcam 錄影？**
> TinyBoard 專注於輕量級截圖與白板標註。如果需要 **screen recorder、mic record、webcam record**（含 Webcam + Screen 子母畫面），請使用 **[QuickRecorderNext](https://github.com/fun-ed/QuickRecorderNext)**。

## 教學動畫：透明螢幕白板與 Click-Through

![TinyBoard Transparent Screen Overlay & Click-Through Demo](docs/assets/overlay-click-through-demo.gif)

```mermaid
stateDiagram-v2
    [*] --> Desktop
    Desktop --> DrawingMode: ⌃⇧D / Menu Bar
    DrawingMode --> DrawingMode: 畫筆 / 圖形 / 文字 / 橡皮擦
    DrawingMode --> ClickThrough: Tab 或 ⌃⇧X（或點 👆）
    ClickThrough --> DrawingMode: ⌃⇧X（全域熱鍵）
    DrawingMode --> Saved: ⌘S 儲存 / ⌘C 複製
    DrawingMode --> Desktop: Esc 關閉
```

### 快速上手（5 步驟）

1. 按 **`⌃⇧D`**（或點擊 menu bar → **Draw on Screen (Transparent)**）開啟透明螢幕白板，螢幕四周會出現**藍色細框**與十字游標。
2. 直接在現有畫面上標註：
   - `P` 白板筆、`H` 螢光筆、`L` 直線、`A` 箭頭、`R` 矩形（按住 `⇧` 正方形）、`O` 圓形（按住 `⇧` 正圓）、`T` 文字框、`E` 橡皮擦、`V` 選取移動。
3. 需要點擊原本螢幕上的 App 按鈕時，按 **`Tab`** 或 **`⌃⇧X`**（或點擊浮動工具列 👆）：
   - 藍色細框消失，**所有標註留在畫面上**，滑鼠可直接點擊操作下層視窗。
4. 操作完畢後，在任何 App 中直接按全域熱鍵 **`⌃⇧X`**：
   - 立刻回到畫圖模式（藍色細框重新出現），繼續標註。
5. 按 **`⌘S`** 儲存含螢幕與標註的合成截圖（PNG/JPEG），或 **`⌘C`** 複製到剪貼簿；按 **`Esc`** 關閉。

## Features

- **Screenshot Capture** (`ScreenCaptureKit` / `SCScreenshotManager`):
  - **Capture Region**（多螢幕半透明框選、`W × H px` 即時尺寸、`Space`/`Enter` 全螢幕、`Esc` 取消）
  - **Capture Full Screen**（依 **Output Monitor** 設定擷取）
  - **Capture Window**（游標下視窗）
  - 可選倒數計時（0s / 3s / 5s）與快門音效
- **Transparent On-Screen Whiteboard Overlay (`⌃⇧D`)**:
  - 直接在現有螢幕上繪製，支援 **Click-Through** 穿透操作（`Tab` / `⌃⇧X`）與浮動工具列切換螢幕
- **Auto-Detect Output Monitor**:
  - 自動偵測 `Screen 1` / `Screen 2` / `Screen 3`，熱插拔即時更新，可於 Menu Bar、Settings 與 Overlay 工具列切換
- **Customizable Whiteboard Editor**:
  - 可標註截圖或開啟空白白板（`White`, `Dark`, `Grid`, `Dot Grid`）
  - 完整 Undo / Redo（`⌘Z` / `⇧⌘Z`）、Clear Annotations、色票 + `ColorPicker`、筆刷粗細預設與滑桿
- **Export as Screenshot**:
  - Quick Save (`⌘S`)、Save As (`⇧⌘S`)、Copy to Clipboard (`⌘C`)、Quick Save & Close (`⌘↵`)
  - PNG / JPEG 輸出（保留高解析度 Retina 像素）
- **Global Shortcuts**（可在 **Settings → Shortcuts** 自訂、偵測衝突、一鍵還原）：

| 功能 | 預設快速鍵 |
|---|---|
| Capture Region | `⌃⇧5` |
| Capture Full Screen | `⌃⇧4` |
| Capture Window | `⌃⇧6` |
| New Blank Whiteboard | `⌃⇧W` |
| Draw on Screen (Transparent Overlay) | `⌃⇧D` |
| Toggle Click-Through (Overlay) | `⌃⇧X`（畫圖中亦可用 `Tab`） |

## Quick Commands

```bash
./scripts/lint.sh              # Static hygiene, attribution & secret checks
./scripts/verify.sh            # Lint + Swift 6 build + Swift Testing suite
./scripts/eval.sh              # Render performance & bundle size budget check
./scripts/build-app.sh         # Generate icon, build & ad-hoc sign build/TinyBoard.app
./scripts/checkpoint-check.sh  # Docs, worktree & lint check
swift scripts/generate-demo-gif.swift docs/assets/overlay-click-through-demo.gif
open /Applications/TinyBoard.app
```

## Documentation & Workflow Index

- **Docs**: [Architecture](docs/architecture.md) · [User Manual](docs/user-manual.md) · [Development SOP](docs/development-sop.md) · [Build SOP](docs/build-sop.md) · [Test & Eval](docs/test-eval.md) · [Living Plan](docs/plan.md)
- **Project Skills**: `skills/tiny-board-{dev,maintain,debug,release,refactor,patch,user-manual}/SKILL.md`
- **Agent Records**: `.agents/plan/` · `.agents/task/` · `.agents/review/` · `.agents/judge/`
- **Changelog**: `changelog.d/`
