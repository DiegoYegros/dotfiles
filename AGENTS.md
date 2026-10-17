# dotfiles

Agent setup for the user's machines. No install script: each agent sets itself up for the system it runs on.

## Public repo

This repo is public. Never commit private data: names of people, tax IDs, amounts, accounts, paths to private files, journal or vault contents. Private data lives in the user's vault (see `global/AGENTS.md`).

## Setup

1. Clone this repo to `~/repos/dotfiles`.
2. Link each folder in `skills/` into `~/.agents/skills/`.
3. Make the skills visible to every agent on the machine (Claude Code, Codex, others) the way that agent expects, preferably with symlinks to `~/.agents/skills/`.
4. Link `global/AGENTS.md` as each agent's user-level instructions (for example `~/AGENTS.md`, `~/.codex/AGENTS.md`, `~/.claude/CLAUDE.md`).
5. Never overwrite existing files without asking. Report what you linked.

## Standards

- Instructions: `AGENTS.md`.
- Skills: Agent Skills format (`skills/<name>/SKILL.md`).
- Prefer open standards over agent-specific features.

## Layout

- `global/AGENTS.md`: user-level instructions for every agent.
- `skills/`: durable skills, one folder each.
