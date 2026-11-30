# engine log

## Status
- Phase: v0 being built (feat/engine-v0)
- Last done: /eod v0 + /sod v0, tests, README (PR #1, draft)
- Next: first real /eod run, then /sod; tune both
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

## 2026-11-30: /eod ramble step
- Built: Step 3b in /eod: after the quiz, one light prompt and then I ramble uninterrupted. The Daily note,
  concept notes and open questions are now written from quiz answers + ramble. New Daily sections:
  "In my words" (ramble cleaned up, first person) and an Ideas line. README updated.
- Decisions: the ramble is cleaned up in my voice, not stored raw (my choice); light prompt + at most one
  follow-up so it stays a ramble, not a second quiz; `quick` skips the quiz but keeps the ramble;
  fact corrections are listed before writing so the notes never silently change what I said;
  stacked on feat/engine-v0 because PR #1 is still in review.
- Concepts: stacked PRs, prompt design (open vs guided prompts), source material vs generated text
- Didn't understand:
- Next: tonight's real /eod: check that "In my words" sounds like me

## 2026-11-30: /eos end-of-session check
- Built: /eos skill + scripts/session.sh (what this branch did vs main; exit 2 on main). Recap, 2 explain-back
  questions, one "what confused you" prompt, then it fills the session's log entry (Concepts, In my words,
  Didn't understand, Checked) and commits it on the feature branch. /eod skips concepts /eos marked solid;
  /sod's hand-off and the brief template remind me to run it. 6 new fixture checks + mutation check.
- Decisions: tiny on purpose (2 questions, no vault writes) so I actually run it; explain-back while it's fresh
  beats a quiz hours later; logs on the branch so it travels with the PR; usable as a gate before squash-merging
  unattended PRs; stacked on feat/eod-ramble since both edit eod's SKILL.md.
- Concepts: Retrieval practice, Branch diff (main...HEAD vs main..HEAD), exit codes as signals
- Didn't understand:
- Next: use /eos for real at the end of the next session; see if 2 questions is the right size

## 2026-11-29: project tooling in engine (newproj, scaffold, hook)
- Built: fish functions + global pre-push hook moved into engine/ (imported unchanged first, so the
  diff shows the real changes). Scaffold now adds requirements.md, docs/briefs/, Status block,
  .claude/settings.json (denies .env), .env.example, a Test line. newproj/promote add an INDEX row
  (never --uni). newproj --gh creates a private repo and pushes. install.sh links fish + hook too.
  scripts/test-tooling.sh: 31 checks in a fake HOME.
- Decisions: hook allows *creating* main (all-zero remote SHA) but never updating it, so new repos can
  get their first push without --no-verify; install.sh refuses to replace real files, so nothing in
  ~/.config changes until I move the old copies away myself; stacked on feat/engine-v0 (needs its install.sh).
- Concepts: git pre-push hook stdin (local ref, local sha, remote ref, remote sha), zero SHA,
  fish argparse, .gitkeep, Claude Code permission deny rules, stacked PRs
- Didn't understand:
- Next: after merging #1 and this, run ./install.sh and move the old ~/.config copies to .bak
