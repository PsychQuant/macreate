# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

> ⚠ This file was bootstrapped by `changelog-tools:changelog-init` from the
> `plugin.json` description field. Section categorization is best-effort —
> review and refine `Added` / `Changed` / `Fixed` etc. as needed.

## [Unreleased]

## [0.2.0] - 2026-12-26

### Changed

- 改用 ChePixelMCP 0.2.0：伺服器閒置時不再耗用 CPU（之前每個 session 每 10 毫秒檢查一次輸入），並支援 MCP 2026-07-28。需要 macOS 15；macOS 13 和 14 會留在 0.1.0。見 [release notes](https://github.com/PsychQuant/che-pixel-mcp/releases/tag/v0.2.0)。

## [0.1.2] - 2026-12-25

### Fixed
- wrapper 換成 PsychQuant/psychquant-claude-plugins 修好的版本，兩邊內容相同（#3）：直接從 github.com 的 release 下載，不再向 `api.github.com` 查網址；下載後比對 release 公布的 SHA-256，不符就不裝，讀不到公布的 SHA-256 時照裝並註明未檢查；下載到的不是程式（例如網路的登入頁）就不裝；之後更新 plugin 時，更新前就開著的 session 不再把 binary 換回舊版（這一次更新前就開著的 session 還在跑舊 wrapper，不受保護）；要裝的 binary 版本寫在 wrapper 裡（0.1.0），不再讀 `plugin.json` 的版本。對應 PsychQuant/psychquant-claude-plugins#170、PsychQuant/psychquant-claude-plugins#176、PsychQuant/psychquant-claude-plugins#179、PsychQuant/psychquant-claude-plugins#181 的修正。

### Changed
- plugin 版本升到 0.1.2，已經裝了 0.1.1 的人更新 plugin 就會拿到新的 wrapper。binary 仍是 v0.1.0：它的版本寫在 wrapper 裡，和 plugin 版本分開（#2、#3）。
- 從舊 wrapper 換過來後，第一次啟動會重新下載一次 binary：舊 wrapper 把 v0.1.0 的 binary 記成 0.1.1（`~/bin/.ChePixelMCP.version`）。舊 wrapper 還在用時，兩邊會輪流重新下載同一個 binary；重新啟動舊的 session、解除 `che-pixel-mcp@psychquant-claude-plugins` 的舊安裝就會停止（#3）。

## [0.1.1] - (date unknown — please fill in)

### Changed
- Pixel MCP Server — Swift 原生 Core Image 操作，36 個工具，200+ 濾鏡，Session-based 點陣圖形編輯
