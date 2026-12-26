# macreate

原生 macOS **創作／媒體**工具集與 Claude Code plugin marketplace，涵蓋 2D 圖形、3D、音訊的自動化 MCP server。macdoc（文件處理）的創作側雙生子。

> 現在可以安裝三個 2D 圖形 plugin（Phase 1）。3D 與音訊（Phase 2）還在準備，進度見 [#1](https://github.com/PsychQuant/macreate/issues/1)。

## 定位

| | macdoc | **macreate** |
|--|--------|--------------|
| 主題 | 文件處理（Word / PDF / PowerPoint + OCR） | 創作／媒體（2D 圖形 / 3D / 音訊） |
| 品牌軸 | mac + doc | mac + create |

## 成員（全媒體）

| Plugin | 領域 | 狀態 |
|--------|------|------|
| `che-pixel-mcp` | 點陣影像（用 Core Image 編輯與套濾鏡） | Phase 1，可安裝 |
| `che-svg-mcp` | 向量圖形（SVG 編輯／路徑／形狀） | Phase 1，可安裝 |
| `che-creative-suite` | 協調 pixel + svg 的圖形工作流（router + agent，無 binary） | Phase 1，可安裝 |
| `che-blender-mcp` | 3D（Blender） | Phase 2（尚無 release，待 onboarding） |
| `che-logic-pro-mcp` | 音訊（Logic Pro） | Phase 2（尚無 release，待 onboarding） |

## 安裝

```bash
claude plugin marketplace add PsychQuant/macreate
claude plugin install che-pixel-mcp@macreate
claude plugin install che-svg-mcp@macreate
claude plugin install che-creative-suite@macreate
```

MCP plugins 的 wrapper 會自動從各 repo 的 GitHub Releases 下載 universal binary，並比對 release 公布的 SHA-256：不符就不安裝；讀不到公布的值時照裝，並在 stderr 註明未檢查。wrapper 不驗證 Developer ID 簽章，v0.2.0 起的 binary 有 Developer ID 簽章，並經 Apple 公證。

> 遷移註記：`che-pixel-mcp` / `che-svg-mcp` / `che-creative-suite` 原先發布於 `psychquant-claude-plugins` marketplace，自遷移完成起以本 marketplace 為準。從那邊裝過的人請先解除舊的安裝，例如 `claude plugin uninstall che-pixel-mcp@psychquant-claude-plugins`：兩份 wrapper 共用 `~/bin` 裡的同一個 binary，新舊並存時會輪流重新下載。
