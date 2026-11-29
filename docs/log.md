# engine log

## Status
- Phase: v0 being built (feat/engine-v0)
- Last done: /eod v0 + /plan-day v0, tests, README (PR #1, draft)
- Next: first real /eod run, then /plan-day; tune both
- Blocked / don't understand: —

---
<!-- dated entries go below: ## YYYY-MM-DD: <task> -->

One entry per task. Claude fills Built/Decisions/Concepts; I fill "Didn't understand".
This is the input for the /eod Q&A.

## 2026-11-29: engine v0 (/plan-day + /eod)
- Built: engine repo (private, GitHub-created main), install.sh symlinks skills into ~/.claude/skills,
  /eod (gather.sh digest + quiz + vault notes), /plan-day (status.sh snapshot + talk + briefs on feat/ branches),
  check.sh lint, test.sh fixture tests, README. Global pre-push hook now exempts ~/Desktop/brain.
- Decisions: skills live in their own repo and are symlinked (git history + PRs, ThinkPad = git clone);
  Status moved from each log.md into vault Projects/<p>.md (/eod can't commit to main in project repos);
  shell scripts gather facts so the skill spends tokens on thinking, not searching;
  disable-model-invocation so the skills only run when I type them; a day runs 04:00 -> 04:00;
  briefs live on a fresh feat/<slug> branch, so main is never touched.
- Concepts: Symlink, Claude Code skill frontmatter, git pre-push hook, git log --all, git show branch:path,
  awk, BSD vs GNU date, fixture test, mutation testing
- Didn't understand:
- Next: run /eod tonight for real (first vault notes), then /plan-day tomorrow morning; tune both after the first run
