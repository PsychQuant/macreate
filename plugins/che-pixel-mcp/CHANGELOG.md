# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

> ⚠ This file was bootstrapped by `changelog-tools:changelog-init` from the
> `plugin.json` description field. Section categorization is best-effort —
> review and refine `Added` / `Changed` / `Fixed` etc. as needed.

## [Unreleased]

### Fixed
- wrapper 換成 PsychQuant/psychquant-claude-plugins 修好的版本，兩邊內容相同（#3）：直接從 github.com 的 release 下載，不再向 `api.github.com` 查網址；下載後比對 release 公布的 SHA-256，不符就不裝，讀不到公布的 SHA-256 時照裝並註明未檢查；下載到的不是程式（例如網路的登入頁）就不裝；更新前就開著的 session 不再把 binary 換回舊版；要裝的 binary 版本寫在 wrapper 裡（0.1.0），不再讀 `plugin.json` 的版本。對應 PsychQuant/psychquant-claude-plugins#170、PsychQuant/psychquant-claude-plugins#176、PsychQuant/psychquant-claude-plugins#179、PsychQuant/psychquant-claude-plugins#181 的修正。

## [0.1.1] - (date unknown — please fill in)

### Changed
- Pixel MCP Server — Swift 原生 Core Image 操作，36 個工具，200+ 濾鏡，Session-based 點陣圖形編輯
