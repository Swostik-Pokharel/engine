---
name: sod
description: Start-of-day routine. Reads projects/INDEX.md and each active project's Status from the vault, talks with me for ~15 minutes, then writes 1–3 feature briefs, each on its own fresh feature branch, ready for a Claude session to build. Run with /sod.
argument-hint: "[project or idea to focus on]"
disable-model-invocation: true
---

# /sod: start of day (sod = start of day, pairs with /eod)

Paths (change here for the ThinkPad move):
- PROJECTS = `~/Desktop/projects`
- VAULT = `~/Desktop/brain`
- This skill's files: `~/.claude/skills/sod/` (scripts/, templates/)

Goal: in ~15 minutes, turn "where things stand" into 1–3 briefs I'd trust Claude to build without me.
A brief is good when a fresh Claude session could build it with zero chat history.

## Hard rules
- Never commit to or push `main`. Never merge. Briefs go on new `feat/<slug>` branches.
- `homelab/`: ask me before creating a branch or writing anything there.
- Uni coursework never becomes a brief.
- Don't read code or explore repos beyond what a brief needs. The snapshot is the input.
- At most ~8 questions in the whole session. One question at a time, short (I answer by voice).

## Step 1: snapshot
Run `~/.claude/skills/sod/scripts/status.sh`. If I gave an argument, focus on that project or idea.
DATE = today, but if it's after 18:00 I'm planning **tomorrow**: use tomorrow's date and say so in one line.

## Step 2: show the morning (one screen max)
Per active project: one line "Next: …" + any open PRs. Then open questions (newest 3).
**Open PRs come first:** if a project has an unreviewed PR, say so. Don't pile new work on top of
an unreviewed branch unless I say it's fine.

## Step 3: the talk
Ask, one at a time, skipping what's already obvious:
1. "How much time today, and are you watching or at work?" → attended vs unattended, and how many briefs (1 if unsure).
2. Propose candidates: usually each project's **Next** line; maybe one open question turned into a tiny
   learning task. Give 2–4 options in one list, each with a size (S/M) and one line on why now. I pick.
3. For each pick, ask only what you need to fill the brief: what "done" looks like if it's fuzzy,
   anything out of scope, decisions I want to make myself. Propose answers so I can just say yes.

Sizing: one brief = one branch = one draft PR = one Claude session. If it needs "and then", split it,
keep the first half, and put the rest in the brief's Out of scope.
Unattended briefs need a checkable "Done when" (a command, a test, a URL), not "looks good".

## Step 4: write each brief
For each agreed brief, in `PROJECTS/<project>`:
1. `git status --porcelain`. If dirty: stop and ask (stash, commit to its branch, or skip this project).
2. Remember the current branch. `git fetch -q origin` then `git switch -c feat/<slug> origin/main`
   (repos with no remote: branch from local `main`). `<slug>`: 2–4 words, kebab-case.
3. Write `docs/briefs/DATE-<slug>.md` from `templates/brief.md`. Fill every section; delete a hint line
   rather than leave `{{…}}`. Keep it under ~50 lines.
4. `git add docs/briefs/DATE-<slug>.md && git commit -m "Brief: <title>"`, then `git push -u origin feat/<slug>`.
5. `git switch -` back to where I was.

## Step 5: hand-off
Print, per brief:
- the brief path and branch,
- a one-line kick-off I can paste:
  `cd ~/Desktop/projects/<project> && git switch feat/<slug> && claude "Read docs/briefs/DATE-<slug>.md and build it. Plan first."`
- a reminder: when the session ends (or when reviewing its PR), run `/eos` on that branch.

Then stop. Building happens in a fresh session per brief, not in this one.
