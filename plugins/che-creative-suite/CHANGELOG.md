# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

> ⚠ This file was bootstrapped by `changelog-tools:changelog-init` from the
> `plugin.json` description field. Section categorization is best-effort —
> review and refine `Added` / `Changed` / `Fixed` etc. as needed.

## [Unreleased]

### Fixed
- 缺少 pixel 或 svg 的 binary 時，SessionStart 的依賴檢查給的安裝指令改成 `claude plugin install <plugin>@macreate`，並說明 binary 會在 MCP server 第一次啟動時下載（#12）。原本的指令來自另一個 plugin，從 macreate 安裝的人用不了。

## [0.1.1] - 2026-12-25

### Fixed
- 設定目錄或 plugin 的路徑含空白時，SessionStart 的依賴檢查現在會執行（#8）。原本的路徑沒有引號，會被 shell 切開。
- README 的安裝指令改成從 macreate 安裝（#9）。

## [0.1.0] - (date unknown — please fill in)

### Changed
- Creative Suite — 協調 che-svg-mcp（向量）與 che-pixel-mcp（點陣）的圖形處理工作流
