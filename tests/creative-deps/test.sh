#!/bin/bash
# Checks what the dependency check of che-creative-suite tells a user who lacks the binary of a server.
#
#   bash tests/creative-deps/test.sh
#
# For che-svg-mcp and che-pixel-mcp, each with a new, empty HOME:
#   1. Without the binary, the MISSING line gives "claude plugin install <plugin>@<marketplace>", and marketplace.json
#      has that plugin and that name.
#   2. The same line says that the binary is downloaded when the MCP server first starts: right after the install the
#      line is still there, and installing again would not help.
#   3. With the binary in ~/bin, the line is OK.
#
# It does not install a plugin, start a server or download anything. A binary in /usr/local/bin hides the MISSING line
# of its plugin, and an empty HOME does not hide that directory: then 1 and 2 are skipped for the plugin, with a NOTE.
set -u

REPO="$(cd "$(dirname "$0")/../.." && pwd)"
HOOK="$REPO/plugins/che-creative-suite/hooks/check-creative-deps.sh"
MARKETPLACE_FILE="$REPO/.claude-plugin/marketplace.json"
command -v jq >/dev/null || { echo "this test needs jq" >&2; exit 2; }
marketplace="$(jq -er '.name' "$MARKETPLACE_FILE")" || exit 2

TMP="$(mktemp -d "${TMPDIR:-/tmp}/creative-deps.XXXXXX")" || exit 2
trap 'rm -rf "$TMP"' EXIT

FAILED=0
pass() { echo "PASS $1"; }
fail() { echo "FAIL $1"; FAILED=$((FAILED + 1)); }

# status_line <home> <plugin>: prints the line of the dependency check about the plugin
status_line() { env -i PATH="$PATH" HOME="$1" "$HOOK" </dev/null 2>&1 | grep -E "^[A-Z]+ $2 "; }

check_plugin() {
    local plugin="$1" binary="$2" home="$TMP/$1" line
    mkdir -p "$home/bin" || exit 2

    jq -e --arg plugin "$plugin" 'any(.plugins[]; .name == $plugin)' "$MARKETPLACE_FILE" >/dev/null ||
        fail "$plugin: marketplace.json has no such plugin"

    if [[ -e "/usr/local/bin/$binary" ]]; then
        echo "NOTE $binary is in /usr/local/bin: the MISSING line of $plugin is not checked"
    else
        line="$(status_line "$home" "$plugin")"
        if [[ "$line " == "MISSING $plugin — install: claude plugin install $plugin@$marketplace "* ]]; then
            pass "$plugin: the MISSING line gives the install command of this marketplace"
        else
            fail "$plugin: the MISSING line does not give \"claude plugin install $plugin@$marketplace\": $line"
        fi
        if [[ "$line" == *"the binary is downloaded when its MCP server first starts"* ]]; then
            pass "$plugin: the MISSING line says when the binary is downloaded"
        else
            fail "$plugin: the MISSING line does not say when the binary is downloaded: $line"
        fi
    fi

    printf '#!/bin/sh\n' >"$home/bin/$binary" && chmod +x "$home/bin/$binary" || exit 2
    line="$(status_line "$home" "$plugin")"
    if [[ "$line" == "OK $plugin ($home/bin/$binary)" ]]; then
        pass "$plugin: the line is OK with the binary in ~/bin"
    else
        fail "$plugin: the line is not OK with the binary in ~/bin: $line"
    fi
}

check_plugin che-svg-mcp CheSvgMCP
check_plugin che-pixel-mcp ChePixelMCP

echo "$FAILED failure(s)"
[[ $FAILED -eq 0 ]]
