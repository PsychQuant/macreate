## Problem

The SessionStart hook of `che-creative-suite` does not run when the plugin is installed under a path that contains a space. Reproduced with Claude Code 2.1.358: the hook ends with status 127 and `/bin/sh` reports that the first word of the path does not exist.

## Root Cause

The hook command in `plugins/che-creative-suite/hooks/hooks.json` is the bare placeholder `${CLAUDE_PLUGIN_ROOT}` followed by the script path. Claude Code runs the command through `/bin/sh`, which splits an unquoted path at every space.

## Proposed Solution

Put the whole path in double quotes, so the shell reads it as one word. This removes the root cause: no part of the path is split any more. A test runs every hook command of every plugin in the marketplace from a path with a space.

The unknown top-level field `homepage` leaves `.claude-plugin/marketplace.json`. Claude Code ignores it, so behaviour stays the same and `claude plugin validate` stops warning about it.

## Non-Goals

- The exec form of a hook (`args`), which the Claude Code documentation prefers. A Claude Code that does not know `args` runs the command through the shell and would still split the path. Double quotes work in both.
- A new plugin version. Installed copies get the fix with the next version.
- The MCP server commands in `.mcp.json`.

## Success Criteria

- `tests/plugin-hooks/test.sh` fails on the hook as it was and passes with the fix.
- `claude plugin validate` reports no warning for the marketplace manifest and for the hooks file.
- A real Claude Code session from a path with a space prints the dependency check.

## Impact

- Affected specs: plugin-hooks
- Affected code:
  - Modified: plugins/che-creative-suite/hooks/hooks.json, plugins/che-creative-suite/CHANGELOG.md, .claude-plugin/marketplace.json
  - New: tests/plugin-hooks/test.sh
  - Removed: (none)
