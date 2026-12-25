## 1. Test

- [x] 1.1 Requirement "Plugin hooks run from any install path": a test runs every command hook of every plugin from a path with a space, and carries the marker of the Example "SessionStart hook of che-creative-suite". Verified by `tests/plugin-hooks/test.sh` failing on the hook as it was.

## 2. Fix

- [x] 2.1 [after: 1.1] The SessionStart hook of che-creative-suite runs from a path with a space. Verified by `tests/plugin-hooks/test.sh` passing.
- [x] 2.2 `claude plugin validate` reports no warning for the marketplace manifest and the hooks file. Verified by running it on the repository root.
- [x] 2.3 [after: 2.1] The change log of che-creative-suite lists the fix under Unreleased. Verified by content review.

## 3. Real run

- [x] 3.1 [after: 2.1] A real Claude Code session whose settings and marketplace lie under a path with a space runs the hook with status 0. Verified by the debug log of that session.
