#!/bin/bash
# Runs the command of every plugin hook in this repository from a directory whose path contains a space.
#
#   bash tests/plugin-hooks/test.sh [<plugins directory>]
#
# Claude Code replaces ${CLAUDE_PLUGIN_ROOT} in the command and runs the result through /bin/sh. A path outside
# quotes is split at the space, so the hook does not start. A hook with "args" starts without a shell.
# HOME is an empty directory for every run, so the result does not depend on what this Mac has installed.
#
# spectra-scenario: plugin-hooks / Install path with a space / SessionStart hook of che-creative-suite
set -u

REPO="$(cd "$(dirname "$0")/../.." && pwd)"
PLUGINS="$(cd "${1:-$REPO/plugins}" && pwd)" || exit 2
command -v jq >/dev/null || { echo "this test needs jq" >&2; exit 2; }

TMP="$(mktemp -d "${TMPDIR:-/tmp}/plugin-hooks.XXXXXX")" || exit 2
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/plain" "$TMP/path with space" "$TMP/home"

FAILED=0
CHECKED=0
fail() { echo "FAIL $1"; FAILED=$((FAILED + 1)); }

# run_hook <plugin directory> <hook as JSON>: prints what the hook prints, returns its status
run_hook() {
    local root="$1" hook="$2" placeholder='${CLAUDE_PLUGIN_ROOT}' command arg
    local -a args=()
    command="$(jq -r '.command' <<<"$hook")"
    command="${command//"$placeholder"/$root}"
    if [[ "$(jq 'has("args")' <<<"$hook")" == true ]]; then
        while IFS= read -r arg; do
            args+=("${arg//"$placeholder"/$root}")
        done < <(jq -r '.args[]' <<<"$hook")
        HOME="$TMP/home" CLAUDE_PLUGIN_ROOT="$root" "$command" ${args[@]+"${args[@]}"} </dev/null 2>&1
    else
        HOME="$TMP/home" CLAUDE_PLUGIN_ROOT="$root" /bin/sh -c "$command" </dev/null 2>&1
    fi
}

for hooks_file in "$PLUGINS"/*/hooks/hooks.json; do
    [[ -f "$hooks_file" ]] || continue
    source_dir="$(dirname "$(dirname "$hooks_file")")"
    plugin="$(basename "$source_dir")"
    cp -R "$source_dir" "$TMP/plain/$plugin"
    cp -R "$source_dir" "$TMP/path with space/$plugin"

    while IFS= read -r hook; do
        CHECKED=$((CHECKED + 1))
        name="$plugin $(jq -r '.event' <<<"$hook")"
        want="$(run_hook "$TMP/plain/$plugin" "$hook")"; want_status=$?
        got="$(run_hook "$TMP/path with space/$plugin" "$hook")"; got_status=$?

        if [[ $want_status -ne 0 ]]; then
            fail "$name: status $want_status even without a space in the path — $want"
        elif [[ $got_status -ne 0 ]]; then
            fail "$name: status $got_status from a path with a space — $got"
        elif [[ "$got" != "$want" ]]; then
            fail "$name: prints something else from a path with a space — $got"
        elif [[ "$plugin" == che-creative-suite && "${got##*$'\n'}" != "Creative Suite: no servers installed" ]]; then
            fail "$name: the last line is not the summary of the dependency check — ${got##*$'\n'}"
        else
            echo "PASS $name"
        fi
    done < <(jq -c '.hooks | to_entries[] | .key as $event | .value[].hooks[]
                    | select(.type == "command") | . + {event: $event}' "$hooks_file")
done

[[ $CHECKED -gt 0 ]] || fail "no hook was found under $PLUGINS"
echo "$CHECKED hook(s) checked, $FAILED failure(s)"
[[ $FAILED -eq 0 ]]
