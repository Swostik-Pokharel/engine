# engine

## What it is
Claude Code skills for my daily loop: `/plan-day` (start of day) and `/eod` (end of day).
Full vision in docs/vision.md. How they work: README.md.

## Layout
- `skills/<name>/SKILL.md`: one folder per skill (frontmatter `name` + `description`, then instructions).
- `skills/<name>/templates/`: files the skill copies or fills in (briefs, Daily notes).
- `fish/`: project tooling (newproj, promote, scratch, scaffold). `git-hooks/pre-push`: global hook.
- `install.sh`: symlinks skills, fish functions and the hook into place. Re-run after adding any of them.

## Run / test
- `./install.sh` then start a fresh `claude` session; the skills show up in `/` autocomplete.
- Test: `scripts/check.sh && scripts/test.sh` (lint + fixture tests incl. test-tooling.sh). Run before every commit.

## Conventions
- Skills are instructions for Claude, written in plain imperative steps. Keep each SKILL.md under ~150 lines;
  push detail into templates or reference files the skill reads only when needed.
- Skills never commit to the vault or to main. They show what they changed and stop.
- Paths: projects root `~/Desktop/projects`, vault `~/Desktop/brain`. Both are set once at the top of each
  SKILL.md so the ThinkPad move is a one-line change.

## Docs
- docs/vision.md: why and what
- docs/log.md: session log (append an entry after each task)
