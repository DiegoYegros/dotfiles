# Dotfiles Repository Guide

## Scope

- This repository contains personal shell, terminal, editor, window-manager, and service configuration.
- Preserve existing behavior unless a change is explicitly requested.
- Keep machine-specific values, credentials, tokens, and private paths out of tracked files.

## Shell Changes

- Keep Bash-compatible syntax in `bashrc`, `bash_aliases.sh`, and `bash_functions.sh`.
- Check shell scripts with `bash -n` after editing them.
- Keep scripts executable when they are intended to be run directly.
- Prefer small, composable aliases and functions over broad changes to shell startup behavior.

## Installation

- Review `README.md` and installation scripts before running them.
- Do not run the full install or overwrite files under `$HOME` without explicit user approval.
- Test changes in isolation before applying them system-wide.
- `config/AGENTS.md` is the portable installation-level guidance copied to `~/AGENTS.md`.
- Keep repository-specific instructions in this root `AGENTS.md`; do not duplicate global standards here.

## Git

- Inspect `git status` before editing and do not overwrite unrelated work.
- Do not commit, push, or alter remote history unless explicitly requested.
