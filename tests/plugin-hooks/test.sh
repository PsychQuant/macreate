#!/bin/bash
# Checks that every plugin hook in this repository starts when the path of the plugin contains a space.
#
#   bash tests/plugin-hooks/test.sh [<plugins directory>]
#
# Claude Code gives the command of a hook to /bin/sh as it is written, and the shell reads CLAUDE_PLUGIN_ROOT from the
# environment. So this test accepts one form only, the whole command being a path in double quotes:
#
#   "${CLAUDE_PLUGIN_ROOT}/hooks/<script>"
#
# With that form, status 0 means that the script ran. Every other form fails here, also a correct one ("args",
# parameters, "|| true", a hook in plugin.json): extend this test before you use it. An earlier version ran any
# command and compared the output, and passed hooks that had not started.
#
# The scripts get no event on stdin, a small environment and a new, empty HOME. They run as you, so use this only on
# plugins you trust.
#
# spectra-scenario: plugin-hooks / Install path with a space / SessionStart hook of che-creative-suite
set -u

REPO="$(cd "$(dirname "$0")/../.." && pwd)"
PLUGINS="$(cd "${1:-$REPO/plugins}" && pwd)" || exit 2
command -v jq >/dev/null || { echo "this test needs jq" >&2; exit 2; }

TMP="$(mktemp -d "${TMPDIR:-/tmp}/plugin-hooks.XXXXXX")" || exit 2
trap 'rm -rf "$TMP"' EXIT
TMP="$(cd "$TMP" && pwd -P)" || exit 2   # the path a script sees when it asks for its own directory

FORM='^"\$\{CLAUDE_PLUGIN_ROOT\}/[A-Za-z0-9._/-]+"$'

# The example of the spec: with neither binary on this Mac, the dependency check ends with this line. The check also
# looks in /usr/local/bin, which an empty HOME does not hide.
EXAMPLE='che-creative-suite SessionStart "${CLAUDE_PLUGIN_ROOT}/hooks/check-creative-deps.sh"'
EXAMPLE_LINE="Creative Suite: no servers installed"
EXAMPLE_SEEN=false

FAILED=0
CHECKED=0
fail() { echo "FAIL $1"; FAILED=$((FAILED + 1)); }

# run_hook <plugin directory> <command>: prints what the hook prints, returns its status
run_hook() {
    rm -rf "$TMP/run"
    mkdir -p "$TMP/run/home" "$TMP/run/data" "$TMP/run/cwd" && cd "$TMP/run/cwd" || return 1
    env -i PATH="$PATH" HOME="$TMP/run/home" CLAUDE_PLUGIN_DATA="$TMP/run/data" CLAUDE_PLUGIN_ROOT="$1" \
        /bin/sh -c "$2" </dev/null 2>&1
}

mkdir "$TMP/plain" "$TMP/path with space" || exit 2
for source_dir in "$PLUGINS"/*/; do
    source_dir="${source_dir%/}"
    plugin="$(basename "$source_dir")"
    manifest="$source_dir/.claude-plugin/plugin.json"
    hooks_file="$source_dir/hooks/hooks.json"

    if [[ -f "$manifest" ]] && ! jq -e 'has("hooks") | not' "$manifest" >/dev/null; then
        fail "$plugin: plugin.json declares hooks or cannot be read"
    fi
    [[ -f "$hooks_file" ]] || continue
    if ! jq -e '.hooks | type == "object"' "$hooks_file" >/dev/null ||
       ! hooks="$(jq -c '.hooks | to_entries[] | .key as $event | .value[].hooks[]
                         | {event: $event, command,
                            known: (.type == "command" and keys - ["command", "timeout", "type"] == [])}' "$hooks_file")"
    then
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
        command="$(jq -r '.command' <<<"$hook")"
        name="$plugin $(jq -r '.event' <<<"$hook") $command"
        if [[ "$(jq '.known' <<<"$hook")" != true || ! "$command" =~ $FORM ]]; then
            fail "$name: not the one form this test accepts, see the top of the test"
            continue
        fi

        want="$(run_hook "$plain" "$command")"; want_status=$?
        got="$(run_hook "$spaced" "$command")"; got_status=$?
        # a slash written inside the pattern would end it early in the bash 3.2 of macOS, so the paths are in variables
        want="${want//"$plain"/<plugin>}"
        got="${got//"$spaced"/<plugin>}"
        last_line="$EXAMPLE_LINE"
        if [[ "$name" == "$EXAMPLE" ]]; then
            EXAMPLE_SEEN=true
            if [[ -e /usr/local/bin/CheSvgMCP || -e /usr/local/bin/ChePixelMCP ]]; then
                echo "NOTE a binary in /usr/local/bin: the last line of $name is not compared"
            else
                last_line="${got##*$'\n'}"
            fi
        fi

        if [[ $want_status -ne 0 ]]; then
            fail "$name: status $want_status even without a space in the path: $want"
        elif [[ $got_status -ne 0 ]]; then
            fail "$name: status $got_status from a path with a space: $got"
        elif [[ "$got" != "$want" ]]; then
            fail "$name: prints something else from a path with a space: $got"
        elif [[ "$last_line" != "$EXAMPLE_LINE" ]]; then
            fail "$name: the last line is not \"$EXAMPLE_LINE\": $last_line"
        else
            echo "PASS $name"
        fi
    done <<<"$hooks"
done

[[ $CHECKED -gt 0 ]] || fail "no hook was found under $PLUGINS"
if [[ -d "$PLUGINS/che-creative-suite" && $EXAMPLE_SEEN == false ]]; then
    fail "the hook of the spec's example is gone: $EXAMPLE"
fi
echo "$CHECKED hook(s) checked, $FAILED failure(s)"
[[ $FAILED -eq 0 ]]
