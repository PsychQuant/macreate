#!/bin/bash
# Runs the command of every plugin hook in this repository from a directory whose path contains a space.
#
#   bash tests/plugin-hooks/test.sh [<plugins directory>]
#
# Claude Code gives a hook command to /bin/sh as it is written, and the shell reads CLAUDE_PLUGIN_ROOT from the
# environment. Outside quotes the shell splits the path at the space; inside single quotes it does not read the
# variable at all. A hook with "args" starts without a shell, and Claude Code puts the path in itself.
#
# Every hook runs twice, from a path without a space and from one with a space, each time with a new, empty HOME.
# It has to exit with status 0 and print the same text both times. A hook that hides its own error (2>/dev/null
# with || true) and prints nothing passes even if it did not start. Run this only on plugins you trust: the hooks
# run as you.
#
# spectra-scenario: plugin-hooks / Install path with a space / SessionStart hook of che-creative-suite
set -u

REPO="$(cd "$(dirname "$0")/../.." && pwd)"
PLUGINS="$(cd "${1:-$REPO/plugins}" && pwd)" || exit 2
command -v jq >/dev/null || { echo "this test needs jq" >&2; exit 2; }

TMP="$(mktemp -d "${TMPDIR:-/tmp}/plugin-hooks.XXXXXX")" || exit 2
trap 'rm -rf "$TMP"' EXIT
TMP="$(cd "$TMP" && pwd -P)" || exit 2   # the path a hook sees when it asks for its own directory
mkdir -p "$TMP/plain" "$TMP/path with space"

FAILED=0
CHECKED=0
fail() { echo "FAIL $1"; FAILED=$((FAILED + 1)); }

# run_hook <plugin directory> <hook as JSON>: prints what the hook prints, returns its status
run_hook() {
    local root="$1" hook="$2" placeholder='${CLAUDE_PLUGIN_ROOT}' home command arg
    local -a args=()
    home="$(mktemp -d "$TMP/home.XXXXXX")" || return 1
    command="$(jq -r '.command' <<<"$hook")"
    if [[ "$(jq 'has("args")' <<<"$hook")" == true ]]; then
        while IFS= read -r arg; do
            args+=("${arg//"$placeholder"/$root}")
        done < <(jq -r '.args[]' <<<"$hook")
        HOME="$home" CLAUDE_PLUGIN_ROOT="$root" "${command//"$placeholder"/$root}" ${args[@]+"${args[@]}"} </dev/null 2>&1
    else
        HOME="$home" CLAUDE_PLUGIN_ROOT="$root" /bin/sh -c "$command" </dev/null 2>&1
    fi
}

# The example of the spec: with neither binary on this Mac, the dependency check ends with this line. The check also
# looks in /usr/local/bin, which an empty HOME does not hide.
EXAMPLE="che-creative-suite SessionStart"
EXAMPLE_LINE="Creative Suite: no servers installed"
example_applies() { [[ ! -e /usr/local/bin/CheSvgMCP && ! -e /usr/local/bin/ChePixelMCP ]]; }
EXAMPLE_SEEN=false

for source_dir in "$PLUGINS"/*/; do
    source_dir="${source_dir%/}"
    plugin="$(basename "$source_dir")"
    manifest="$source_dir/.claude-plugin/plugin.json"
    hooks_file="$source_dir/hooks/hooks.json"

    if [[ -f "$manifest" && "$(jq 'has("hooks")' "$manifest")" != false ]]; then
        fail "$plugin: plugin.json declares hooks or cannot be read, and this test reads only hooks/hooks.json"
    fi
    [[ -f "$hooks_file" ]] || continue
    if ! hooks="$(jq -c '.hooks | to_entries[] | .key as $event | .value[].hooks[]
                         | select(.type == "command") | . + {event: $event}' "$hooks_file")"; then
        fail "$plugin: hooks/hooks.json cannot be read"
        continue
    fi
    plain="$TMP/plain/$plugin"
    spaced="$TMP/path with space/$plugin"
    cp -R "$source_dir" "$plain"
    cp -R "$source_dir" "$spaced"

    while IFS= read -r hook; do
        [[ -n "$hook" ]] || continue
        CHECKED=$((CHECKED + 1))
        name="$plugin $(jq -r '.event' <<<"$hook")"
        want="$(run_hook "$plain" "$hook")"; want_status=$?
        got="$(run_hook "$spaced" "$hook")"; got_status=$?
        # a slash written inside the pattern would end it early in the bash 3.2 of macOS, so the paths are in variables
        want="${want//"$plain"/<plugin>}"
        got="${got//"$spaced"/<plugin>}"

        if [[ $want_status -ne 0 ]]; then
            fail "$name: status $want_status even without a space in the path — $want"
        elif [[ $got_status -ne 0 ]]; then
            fail "$name: status $got_status from a path with a space — $got"
        elif [[ "$got" != "$want" ]]; then
            fail "$name: prints something else from a path with a space — $got"
        elif [[ "$name" == "$EXAMPLE" ]] && example_applies && [[ "${got##*$'\n'}" != "$EXAMPLE_LINE" ]]; then
            fail "$name: the last line is not \"$EXAMPLE_LINE\" — ${got##*$'\n'}"
        else
            echo "PASS $name"
        fi
        [[ "$name" == "$EXAMPLE" ]] && EXAMPLE_SEEN=true
    done <<<"$hooks"
done

[[ $CHECKED -gt 0 ]] || fail "no hook was found under $PLUGINS"
if [[ -d "$PLUGINS/che-creative-suite" && $EXAMPLE_SEEN == false ]]; then
    fail "the hook of the spec's example is gone: $EXAMPLE"
fi
example_applies || echo "NOTE a binary in /usr/local/bin: the last line of $EXAMPLE was not compared"
echo "$CHECKED hook(s) checked, $FAILED failure(s)"
[[ $FAILED -eq 0 ]]
