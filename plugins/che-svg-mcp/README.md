# che-svg-mcp

**SVG MCP Server** — Swift 原生 XML 操作，33 個工具，Session-based 向量圖形編輯。

## Session 生命週期

```
create_svg / open_svg → 取得 doc_id
add_rect / add_circle / ... → 編輯
save_svg → 寫入檔案
close_svg → 釋放記憶體
```

## 工具一覽（33 個）

### 文件管理 (5)
`create_svg`, `open_svg`, `save_svg`, `close_svg`, `list_documents`

### 元素建立 (10)
`add_rect`, `add_circle`, `add_ellipse`, `add_line`, `add_polyline`, `add_polygon`, `add_path`, `add_text`, `add_image`, `add_group`

### 元素操作 (6)
`list_elements`, `get_element`, `modify_element`, `delete_element`, `move_element`, `duplicate_element`

### 變形 (1)
`transform` — translate, rotate, scale, skewX, skewY

### 樣式 (1)
`set_style` — fill, stroke, opacity, font 等

### 漸層 (2)
`add_linear_gradient`, `add_radial_gradient`

### 匯出 (2)
`export_png`, `export_pdf`

### 預覽與資訊 (2)
`get_preview`, `get_svg_info`

### 批次操作 (2)
`batch_style`, `batch_transform`

### 工具 (2)
`set_viewbox`, `get_svg_text`

## 技術細節

- **語言**: Swift
- **XML**: Foundation XMLDocument/XMLElement
- **匯出**: AppKit (NSImage → PNG, CGContext → PDF)
- **平台**: macOS 15.0+（更舊的系統會裝 0.1.0）
- **GitHub**: https://github.com/PsychQuant/che-svg-mcp
