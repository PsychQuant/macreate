# plugin-hooks Specification

## Purpose

The hooks that plugins of this marketplace declare for Claude Code, and what a user can rely on when Claude Code runs them.

## Requirements

### Requirement: Plugin hooks run from any install path

Every command hook that a plugin of this marketplace declares SHALL start its program when the path of the plugin's directory contains a space.

#### Scenario: Install path with a space

- **WHEN** Claude Code runs a declared hook command of a plugin whose directory path contains a space
- **THEN** the hook's program runs, exits with status 0, and prints the same text as from a path without a space

##### Example: SessionStart hook of che-creative-suite

- **GIVEN** `che-creative-suite` in a directory named `path with space`, and a home directory without the two binaries
- **WHEN** its SessionStart hook command runs through `/bin/sh -c`
- **THEN** the exit status is 0 and the last line is `Creative Suite: no servers installed`
