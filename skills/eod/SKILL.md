---
name: eod
description: End-of-day routine. Digests today's commits and docs/log.md entries across all projects, quizzes me on what I learned, lets me ramble, then writes (from both) a Daily note, concept notes, open questions and project Status into the Obsidian vault. Run with /eod, /eod quick (no quiz) or /eod YYYY-MM-DD.
argument-hint: "[quick] [YYYY-MM-DD]"
disable-model-invocation: true
---

# /eod: end of day

Paths (change here for the ThinkPad move):
- PROJECTS = `~/Desktop/projects`
- VAULT = `~/Desktop/brain`
- This skill's files: `~/.claude/skills/eod/` (scripts/, templates/)

Goal: I can explain what got built today, and tomorrow's `/sod` knows where every project stands.
Source material is the digest below, **never the chat transcript**.

## Hard rules
- Never commit, push or `git add` anything in the vault or in any project. I commit the vault myself.
- Vault notes are **append only**. The one exception: the `## Status` section of `Projects/<name>.md`, which you replace.
- Find existing notes by **filename only** (`find`/`ls`). Never open note contents to look for duplicates.
- Tags only from this fixed set, only in frontmatter: `type/concept type/book type/lecture type/daily status/seed status/growing status/solid todo`. Never invent tags; never tag concepts with their topic.
- Note names are unique vault-wide and named by concept (`Symlink`, `Entropy (information)`), never by date or place.
- Uni coursework never goes in here unless I bring it up.

## Step 1: gather (no thinking yet)
Run `~/.claude/skills/eod/scripts/gather.sh [DATE]` (pass DATE only if I gave one).
In the same turn, run `find VAULT -name '*.md' -not -path '*/.obsidian/*' | sed "s|.*/||; s|\.md$||" | sort` to get every existing note name.

## Step 2: show the day (short)
For each project in the digest, 2–3 lines: what was built, which concepts appeared.
List idle active projects in one line. Then ask **one** question:
"Anything you did today that isn't in the logs?" (reading, a fix on the server, something you learned at work).
Add the answer as extra source material. If a project has commits but no log entry, ask what it was for.

## Step 3: quiz (skip if I said `quick`)
Pick **3–5 questions in total** across all projects, best first:
1. Concepts from the log's `Concepts:` lines (explain it in your own words).
2. Decisions (why X instead of Y? what breaks if we hadn't?).
3. A "predict" question about today's code (what happens if I run/delete/change …?).
Never quiz on items listed under "Didn't understand"; **teach** those instead in 3–5 lines after the quiz.
Entries with a `Checked: /eos …` line were already explained back in the session: don't re-ask those concepts
unless they were shaky/missed. Spend the questions on shaky ones and on sessions that had no `/eos`.
Their `In my words:` lines are my own explanations: reuse them as source text for the notes.

Rules: one question at a time, under 25 words, wait for my answer. I talk through Wispr Flow / voice,
so answers are rambly: judge the idea, not the wording. After each answer give 1–2 lines:
what was right, what was missing, the correct core idea in one sentence. Mark it **solid**, **shaky** or **missed**.
Don't move on with a wrong idea uncorrected. If I say "skip" or "don't know", mark missed and give the answer.

## Step 3b: ramble (also with `quick`; I can say "skip")
Ask once: *"Ramble time: what clicked, what bugged you, ideas, how today felt, anything."*
Then just listen. No interrupting, no correcting, no grading: rambly is the point.
If the answer is under ~2 sentences, ask **one** follow-up picked from the day
("anything about <concept> you'd explain differently now?"), then move on.
Keep the ramble as source material for Step 4, together with the quiz answers.

## Step 4: draft every change, then show it before writing
Work out all of these first, then show me one compact list (file → what changes) and wait for "go" (or edits).
Write from **my quiz answers + my ramble**, in my voice: first person, my phrasing, my opinions.
Fix wrong facts, but list every fix in the summary ("ramble said X, wrote Y") so I see it.

1. **Daily note** `VAULT/Daily/DATE.md` from `templates/daily.md`. If it exists, append only the project
   sections that aren't there yet.
   - "Learned": from quiz answers **and** ramble. With `quick` and no ramble: the log's Concepts + "(not quizzed)".
   - "Ideas": things I said I want to try or build. If one fits a project's Next, **ask** before using it.
   - `## In my words`: the ramble cleaned up into short first-person paragraphs. Keep my wording, opinions,
     jokes and tangents that carry an idea; drop filler, repeats and "um, like". Don't summarise it into your voice.
     Omit the section if I skipped the ramble.
2. **Concept notes**, one per real concept (not every buzzword; 0–4 a day is normal):
   - Name exists in the filename list → append one line under its `## Log`.
   - Near-duplicate exists (plural, case, synonym) → use the existing note, don't create a new one.
   - New → create from `templates/concept.md` in `Coding/`, `Maths/` or `Philosophy/`, tagged `status/seed`.
     Its body is what **I** said about it (quiz or ramble), facts corrected, not a textbook definition.
     The `## Log` line may quote a short phrase of mine.
     It must link to ≥2 notes: its hub (`Coding`/`Maths`/`Philosophy`), the project note, plus related existing ones.
   - Add new concepts to the hub note (`VAULT/<Hub>.md`, create it as a plain list if missing): `- [[Concept]]`.
   - Concepts marked **shaky/missed** get listed under Daily "Shaky".
3. **Open questions** `VAULT/Questions/open.md`: append `- [ ] <question> ([[project]], [[DATE]])` for each
   "Didn't understand" item, each **missed** quiz answer, and each question I raised while rambling. Create the file with a `# Open questions` heading if missing.
4. **Project note** `VAULT/Projects/<project>.md` for each project in the digest:
   - Missing → create from `templates/project.md`, seeding Status from the `## Status` block at the top of
     `PROJECTS/<project>/docs/log.md` if one exists.
   - Replace the `## Status` section: Phase, Last done (today), **Next** (one session-sized feature),
     Blocked/don't understand. Update the `_Updated … by /eod_` line. Append one line to `## History`.
   - Default "Next" = the `Next:` line of the project's latest log entry today. If there is none or it's
     vague ("keep going"), ask me. `/sod` builds tomorrow's briefs from this line.

## Step 5: write and report
Write the files. Then run `git -C VAULT status --short` and print:
- every file touched (new / appended / status replaced),
- the quiz score line,
- "Edit the Learned lines if they don't sound like you, then:
  `cd ~/Desktop/brain && git add -A && git commit -m 'eod DATE' && git push`".

Stop there. Don't commit.

## Later (not v0)
Extra sources (Audiobookshelf reading, life-app data) plug in as more scripts next to `gather.sh`,
each printing a `## <source>` section into the digest.
