---
name: eos
description: End-of-session check, ~3 minutes. Recaps what this branch built, asks me to explain it back (2 questions max), lets me say what confused me, then writes that into the session's docs/log.md entry on the feature branch, so /eod tonight knows what's solid and what's shaky. Run with /eos at the end of a work session or while reviewing a PR branch.
argument-hint: "[path to repo, default: current folder]"
disable-model-invocation: true
---

# /eos: end of session

Why this exists: in a session I end up saying "yes yes yes" without understanding.
This is the 3-minute gate that makes me explain it back **while it's fresh**.
Keep it short. It is not a second `/eod`: no vault writes, no long quiz, no lecture.

## Hard rules
- Only on a feature branch. On `main`/`master`: say so in one line and stop.
- Writes exactly one thing: this session's entry in `docs/log.md`, committed on the current branch.
- At most 2 questions + 1 ramble prompt. Under 25 words each. One at a time, wait for my answer.

## Step 1: gather
Run `~/.claude/skills/eos/scripts/session.sh [path]`. Exit code 2 / `ON_MAIN` → tell me and stop.
If this conversation built the work, you may use what you remember too; the script is the ground truth.

## Step 2: recap (3 lines max)
What got built, in plain words, and the 1–2 concepts that matter most. Name each concept plainly,
the way it would be titled as a note (`Symlink`, `Zero SHA`), so `/eod` can link it.

## Step 3: explain-back (2 questions)
1. "In a sentence or two: what does <the main change> do?"
2. "Why <decision> instead of <obvious alternative>?" (pick the decision I'm most likely to have nodded through)

I answer by voice / Wispr, so rambly is fine: judge the idea. After each answer, 1–2 lines:
what was right, what was missing, the core idea in one sentence. Mark it **solid**, **shaky** or **missed**.
"don't know" → missed, give the answer in 2–3 lines, move on.

## Step 4: one ramble prompt
"Anything that confused you or felt like magic?" Then listen, no interrupting. "nah" is a fine answer.

## Step 5: update the log entry
In `docs/log.md`, find this session's entry (the newest `## YYYY-MM-DD: <task>` this branch added);
if there is none, append one in this exact format:
```
## YYYY-MM-DD: <task>
- Built: <one or two lines>
- Decisions: <what and why>
- Concepts: <the plain concept names>
- In my words: <my explain-back answers, cleaned up, first person, my phrasing>
- Didn't understand: <shaky/missed concepts + what I said confused me; "—" if nothing>
- Checked: /eos <solid n · shaky n · missed n>
- Next: <one line>
```
For an existing entry: fill or extend `Concepts`, add `In my words` and `Checked`, and **append** to
`Didn't understand` (keep anything I wrote there). Don't touch other entries.
Then `git add docs/log.md && git commit -m "eos: <task>"` and `git push` (skip the push if there's no remote).

## Step 6: done
One line: `Logged on <branch>. Tonight's /eod will focus on: <shaky/missed concepts or "nothing shaky">.`
