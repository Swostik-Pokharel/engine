# engine: vision

## Problem
I build with Claude Code while working full time. Without a routine, mornings start with
"what was I doing?" and evenings end without me actually learning what got built.

## Who it is for
Me. One person, a few active projects in `~/Desktop/projects`, an Obsidian vault in `~/Desktop/brain`.

## What done looks like
Two skills that feed each other:
- `/plan-day`: reads `projects/INDEX.md` + each active project's Status block, talks with me
  for ~15 minutes, writes 1–3 feature briefs into `<project>/docs/briefs/`.
- `/eod`: reads today's `docs/log.md` entries + today's git log, quizzes me, writes a Daily note
  and concept notes into the vault, then refreshes each project's Status block
  (which tomorrow's `/plan-day` reads).

Done when I've run plan-day → work → eod once end to end and the notes needed little editing.

## Out of scope (for v0)
- Running unattended (Stage 3), the ThinkPad move (Stage 4).
- Extra `/eod` sources (reading, fitness data). The skill leaves a slot for them.
- Committing or pushing the vault. I do that after reading the diff.
