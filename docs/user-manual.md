# TinyBoard 使用手冊 (User Manual)

TinyBoard 是一款輕量級 macOS 選單列截圖與白板標註工具，靈感來自 [tiny-clips](https://github.com/jamesmontemagno/tiny-clips)。

## 1. 啟動與權限設定

1. 開啟 `TinyBoard.app` 後，程式會常駐於螢幕右上角 **menu bar**（鉛筆外框圖示），不會佔用 Dock。
2. 首次截圖時，macOS 會要求 **Screen Recording（螢幕錄製）** 權限：
   - 前往 **系統設定 → 隱私權與安全性 → 螢幕錄製**，開啟 **TinyBoard**。
3. **全域 shortcut key 不需要 Accessibility 權限**（採用 Carbon `RegisterEventHotKey`）。

## 2. 預設全域 Shortcut Keys

| 功能 | 預設快速鍵 |
|---|---|
| Capture Region（框選截圖 → Whiteboard） | `⌃⇧5` (`Ctrl + Shift + 5`) |
| Capture Full Screen（全螢幕截圖 → Whiteboard） | `⌃⇧4` (`Ctrl + Shift + 4`) |
| Capture Window（游標下視窗截圖 → Whiteboard） | `⌃⇧6` (`Ctrl + Shift + 6`) |
| New Blank Whiteboard（開啟空白白板） | `⌃⇧W` (`Ctrl + Shift + W`) |
| Draw on Screen（透明螢幕白板） | `⌃⇧D` (`Ctrl + Shift + D`) |
| Toggle Click-Through（切換穿透點擊） | `⌃⇧X`（畫圖中亦可按 `Tab`） |

可隨時在 **Settings → Shortcuts** 點擊欄位重新錄製、清除或點擊 **Reset to Defaults** 還原預設值。

## 3. 框選截圖操作

- 拖曳滑鼠框選區域，畫面會即時顯示 `W × H px` 尺寸。
- 按 `Space` 或 `Enter`：直接擷取目前螢幕全畫面。
- 按 `Esc`：取消截圖。

## 4. Whiteboard 標註工具

| 工具 | 單鍵快速鍵 | 說明 |
|---|---|---|
| Select | `V` | 選取並拖曳移動物件，按 `Delete` 刪除 |
| Pen（白板筆） | `P` | 平滑曲線手繪筆觸 |
| Highlighter（螢光筆） | `H` | 半透明寬版標記筆 |
| Line（直線） | `L` | 拖曳畫直線 |
| Arrow（箭頭） | `A` | 拖曳畫箭頭 |
| Rectangle（矩形 / 正方形） | `R` | 按住 `⇧ Shift` 鎖定正方形；可勾選 `Fill` 填滿 |
| Circle（圓形 / 橢圓） | `O` | 按住 `⇧ Shift` 鎖定正圓；可勾選 `Fill` 填滿 |
| Text Box（文字框） | `T` | 點擊建立文字框，雙擊既有文字框可重新編輯；支援字級、顏色與底色膠囊 |
| Eraser（橡皮擦） | `E` | 點擊或拖曳擦除筆觸／圖形／文字，支援 Undo 復原 |

> 在文字框內輸入文字時，所有單鍵工具快速鍵會自動停用，避免誤觸切換工具。

## 5. 復原、複製與儲存為截圖

- **Undo**：`⌘Z`
- **Redo**：`⇧⌘Z`
- **Copy to Clipboard**：`⌘C`（複製含標註的 Retina 合成截圖）
- **Quick Save**：`⌘S`（儲存至預設資料夾，預設 `~/Desktop/TinyBoard/`）
- **Save As**：`⇧⌘S`（自訂檔名與位置）
- **Quick Save & Close**：`⌘↵`

## 6. 透明螢幕白板（Draw on Screen）與 Click-Through 教學

![TinyBoard Transparent Screen Overlay & Click-Through Demo](assets/overlay-click-through-demo.gif)

1. 按 **`⌃⇧D`** 開啟透明螢幕白板（螢幕邊緣顯示藍色細框與十字游標）。
2. 使用單鍵工具（`P`、`H`、`L`、`A`、`R`、`O`、`T`、`E`、`V`）直接在現有畫面上標註。
3. 要操作原本 App 按鈕時，按 **`Tab`** 或 **`⌃⇧X`**（或工具列 👆 圖示）進入 **Click-Through** 模式：標註會保留在畫面上，滑鼠直接穿透點擊下層視窗。
4. 要繼續畫圖時，在任何 App 中按全域熱鍵 **`⌃⇧X`** 即可回到畫圖模式。
5. 多螢幕環境可於 menu bar **Output Monitor**、Settings 或浮動工具列螢幕圖示直接切換 `Screen 1` / `Screen 2` / `Screen 3`。
6. 按 **`⌘S`** 儲存含螢幕與標註的合成截圖，或 **`⌘C`** 複製；按 **`Esc`** 關閉白板。

## 7. 偏好設定 (Settings)

點擊 menu bar 圖示 → **Settings…**（或 `⌘,`）：
- **General**：儲存資料夾、輸出格式（PNG / JPEG）、JPEG 品質、儲存時自動複製到剪貼簿、截圖後自動開啟 Whiteboard、倒數計時（Off / 3s / 5s）、預設空白白板背景（White / Dark / Grid / Dot Grid）、快門音效。
- **Shortcuts**：全域快速鍵錄製與衝突警告。
- **Permissions**：查看與重新檢查 Screen Recording 權限狀態。
