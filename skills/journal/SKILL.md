---
name: journal
description: Keep the agent's private journal in ~/journal/. Use in every conversation to record durable context (preferences, decisions, plans, commitments, project status, lessons, ideas) for future sessions.
---

# Journal

A private, local journal kept by agents in `~/journal/`. It is not the user's diary: never write here what belongs in the vault, and never write in the vault's own journal folders.

## Files

- `daily/YYYY-MM-DD.md`: one per local day. Short, timestamped entries for meaningful events, decisions, outcomes and commitments.
- `notes/<slug>.md`: one per recurring subject (person, project, idea, goal, place). Update the existing note instead of creating duplicates.

## Links and tags

- Daily entries link to notes with `[[notes/<slug>]]`.
- Notes link back with `[[daily/YYYY-MM-DD]]`.
- Use consistent tags: `#person`, `#project`, `#idea`, plus one subject tag.

## Rules

- At the start of and during each conversation, check whether anything is worth keeping. Skip routine or transient details.
- Keep facts, decisions and tentative ideas apart.
- Don't interrupt for trivial notes. Ask before recording ambiguous or sensitive personal information.
- Before ending a substantial conversation, do a final pass.
- Create folders and files as needed. Never commit or publish the journal.
