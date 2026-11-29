# engine

## What it is
Claude Code skills for my daily loop: `/plan-day` (start of day) and `/eod` (end of day).
Full vision in docs/vision.md. How they work: README.md.

## Layout
- `skills/<name>/SKILL.md`: one folder per skill (frontmatter `name` + `description`, then instructions).
- `skills/<name>/templates/`: files the skill copies or fills in (briefs, Daily notes).
- `install.sh`: symlinks each `skills/<name>` into `~/.claude/skills/<name>`. Re-run after adding a skill.

## Run / test
- `./install.sh` then start a fresh `claude` session; the skills show up in `/` autocomplete.
- `./scripts/check.sh`: lints every SKILL.md (frontmatter present, name matches folder, templates exist).

## Conventions
- Skills are instructions for Claude, written in plain imperative steps. Keep each SKILL.md under ~150 lines;
  push detail into templates or reference files the skill reads only when needed.
- Skills never commit to the vault or to main. They show what they changed and stop.
- Paths: projects root `~/Desktop/projects`, vault `~/Desktop/brain`. Both are set once at the top of each
  SKILL.md so the ThinkPad move is a one-line change.

## Docs
- docs/vision.md: why and what
- docs/log.md: session log (append an entry after each task)
