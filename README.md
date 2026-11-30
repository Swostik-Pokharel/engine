# engine

Three Claude Code skills that run my day:

| command      | when           | reads                                               | writes                                                 |
|--------------|----------------|-----------------------------------------------------|--------------------------------------------------------|
| `/sod`       | morning (~15m) | `projects/INDEX.md`, vault `Projects/*.md` Status   | `<project>/docs/briefs/DATE-<slug>.md` on `feat/<slug>` |
| `/eos`       | session end ~3m| this branch vs `main`                               | the session's `docs/log.md` entry, on the branch         |
| `/eod`       | evening        | today's commits + `docs/log.md` entries, all repos  | vault: Daily note, concept notes, open questions, Status |

They feed each other: **`/eod` writes each project's "Next" line, and `/sod` turns it into a brief.**
`/eos` sits in between: right after a session, I explain the work back, and that goes into the log for `/eod`.

```
            ┌───────────── vault: Projects/<p>.md  (## Status → Next: …) ◄──────────┐
            ▼                                                                       │
  /sod ──► docs/briefs/DATE-x.md on feat/x ──► claude builds it ──► draft PR        │
                                                  │                                 │
                                                  └─► /eos: log entry ────────► /eod
                                                                                 (quiz me,
                                                                                  write vault)
```

## Install

```sh
git clone git@github.com:Swostik-Pokharel/engine.git ~/Desktop/projects/engine
cd ~/Desktop/projects/engine && ./install.sh
```

`install.sh` symlinks `skills/sod`, `skills/eos` and `skills/eod` into `~/.claude/skills/`, which is where
Claude Code looks for personal skills. It also links the project fish functions and the global git
hook (see [Project tooling](#project-tooling)). It never replaces a real file: it prints `SKIPPED`
and the `mv` command to run once you've compared the two.

Because they're symlinks, editing a file in this repo changes the
live skill straight away, and git tracks every change. Start a **new** `claude` session to pick up new skills.

Both skills have `disable-model-invocation: true`: they only run when I type the command, so Claude
can't decide to write to my vault on its own.

## `/sod`: start of day

`sod` = start of day, the pair to `eod`.

```
/sod              # normal morning
/sod homelab      # focus on one project or idea
```

1. **Snapshot** (`scripts/status.sh`, no tokens spent searching): for every `active`/`side-quest` project
   in INDEX.md it prints the Status (from the vault, or from `docs/log.md` if `/eod` hasn't seen the
   project yet), the current branch, uncommitted files, open PRs and the latest briefs. Then the 3 newest
   open questions.
2. **Show the morning** in one screen. Unreviewed PRs come first: it won't pile new work on them unless I say so.
3. **Talk**, at most ~8 short questions: how much time and attended or unattended, then 2–4 sized
   candidates (mostly each project's Next line), and only the details a brief needs.
4. **Write briefs**: for each pick it cuts `feat/<slug>` from `origin/main`, writes
   `docs/briefs/DATE-<slug>.md` from `templates/brief.md`, commits, pushes the branch, then switches back.
   Asks first if the repo is dirty or if it's `homelab/`.
5. **Hand-off**: one paste-able line per brief:
   `cd … && git switch feat/<slug> && claude "Read docs/briefs/… and build it. Plan first."`

Run after 18:00, it plans **tomorrow**. A brief is sized so one Claude session builds it into one draft PR.
"Done when" has to be checkable (a command, a test, a URL) so unattended work can verify itself.

## `/eos`: end of session

```
/eos                   # in the project folder, on the feature branch
/eos ~/Desktop/projects/netpulse
```

The 3-minute fix for saying "yes yes yes" to Claude without understanding. Run it when a session ends,
or in the evening while reviewing an unattended PR, before you squash-merge it.

1. `scripts/session.sh` shows only what **this branch** did vs `main`: commits, files, the log lines it added.
   On `main` it refuses (exit 2), because there's no session to compare and the log commit would land on main.
2. A 3-line recap: what got built and the 1–2 concepts that matter.
3. **Two** explain-back questions ("what does X do?", "why X instead of Y?"), each marked solid, shaky or missed
   with a one-line correction.
4. One ramble prompt: "anything that confused you or felt like magic?"
5. It fills the session's log entry: `Concepts`, `In my words` (my answers, my voice), `Didn't understand`
   (no longer always empty) and `Checked: /eos solid n · shaky n · missed n`. Then it commits and pushes that
   on the feature branch.

`/eod` uses this: it doesn't re-quiz concepts that `/eos` marked solid, it spends its questions on the shaky ones,
and it reuses the `In my words` lines in the vault notes.

## `/eod`: end of day

```
/eod                   # today (before 04:00 counts as yesterday)
/eod quick             # no quiz (still asks for the ramble)
/eod 2026-11-28        # a specific day
```

1. **Gather** (`scripts/gather.sh`): for every repo it lists commits on **all branches**, the files touched,
   and every `docs/log.md` entry dated that day, read from every local branch plus the working tree.
   That last part matters: log entries are written on feature branches that usually aren't checked out.
   A day runs 04:00 → 04:00. It also lists every vault note **name** (never contents) to spot duplicates.
2. **Show the day**, then one question: "anything you did today that isn't in the logs?"
3. **Quiz**: 3–5 short questions, one at a time, on the day's Concepts and Decisions plus one "predict
   what happens" question. Each answer gets marked solid, shaky or missed with a one-line correction.
   Things I logged as "Didn't understand" get **taught**, not quizzed.
4. **Ramble**: one light prompt ("what clicked, what bugged you, ideas, how today felt"), then it just
   listens. At most one follow-up if I say very little. Runs with `quick` too; I can say "skip".
5. **Draft, show, wait for "go"**, all written from **quiz answers + ramble, in my voice**. Any facts it
   corrected get listed ("ramble said X, wrote Y"):
   - `Daily/DATE.md`: per project Built / Learned / Shaky / Didn't understand / Ideas, then
     `## In my words` (the ramble cleaned up into first-person paragraphs, my phrasing kept).
   - Concept notes in `Coding/`, `Maths/` or `Philosophy/`: new ones from a template (`status/seed`, ≥2 links,
     added to the hub note), with a body in my words; existing ones get one line under `## Log`.
   - `Questions/open.md`: misses, "didn't understand" items and questions I raised while rambling.
   - `Projects/<p>.md`: `## Status` replaced (this is what `/sod` reads), one History line appended.
6. **Write and report** every file touched plus the git commit command. **I** edit the "Learned" lines
   and commit the vault myself. The skill never commits.

Vault rules it follows (from `docs/plans.md` §5): append only, unique concept-named notes, links
over tags, tags only from the fixed set in frontmatter.

## Where state lives

| what                          | where                                   | written by               |
|-------------------------------|-----------------------------------------|--------------------------|
| which projects are in play    | `~/Desktop/projects/INDEX.md`           | me                       |
| each project's Status / Next  | `~/Desktop/brain/Projects/<p>.md`       | `/eod`                   |
| what happened in a session    | `<p>/docs/log.md` dated entries         | Claude + `/eos`          |
| the day's work order          | `<p>/docs/briefs/DATE-<slug>.md`        | `/sod`              |
| what I learned / didn't       | `~/Desktop/brain/Daily`, concept notes, `Questions/open.md` | `/eod` |

The Status used to sit at the top of each project's `docs/log.md`. It moved to the vault because `/eod`
can't commit to `main` in project repos, so edits there would sit uncommitted and drift between branches.
The old log.md blocks are only read once, to seed a project's vault note the first time.

## Project tooling

The fish functions that make projects also live here (`fish/`, linked into `~/.config/fish/functions/`),
so changes to them get a PR like everything else.

| command                          | does                                                                  |
|----------------------------------|-----------------------------------------------------------------------|
| `scratch <name>`                 | `projects/scratch/<name>`, no git, no ceremony                        |
| `newproj [--py] [--gh] <name>`   | repo + scaffold + first commit + INDEX row; `--gh` makes a private GitHub repo and pushes |
| `newproj --uni [--py] <path>`    | same under `~/Desktop/uni`, **no** INDEX row (uni work never becomes a brief) |
| `promote <name>`                 | scratch → full project (scaffold + commit + INDEX row)                |

The scaffold (never overwrites existing files) creates: `README.md`, `CLAUDE.md` (with a one-command
Test line so unattended work can check itself), `docs/{vision,requirements,log}.md` (log starts with a
Status block that seeds the vault note), `docs/briefs/`, `.env.example`, `.gitignore`, and
`.claude/settings.json` (denies Claude reading or editing `.env`).

**Global pre-push hook** (`git-hooks/pre-push`): blocks every push that *updates* `main`/`master`.
Two exceptions: the vault (`~/Desktop/brain`, which I push myself), and *creating* `main` on a brand-new
remote. Git sends an all-zero SHA for a branch the remote doesn't have yet, which is what lets
`newproj --gh` do its first push.

## Repo layout

```
skills/
  sod/       SKILL.md  scripts/status.sh  templates/brief.md
  eod/       SKILL.md  scripts/gather.sh  templates/{daily,concept,project}.md
  eos/       SKILL.md  scripts/session.sh
fish/        newproj, promote, scratch, _proj_scaffold, _proj_index_add, _proj_root
git-hooks/   pre-push
scripts/
  check.sh         lint: frontmatter, name = folder, referenced files exist, length
  test.sh          fixture test: fake projects + vault in a temp dir, asserts what both scripts print
  test-tooling.sh  newproj/scaffold/INDEX, hook rules and install.sh, in a fake HOME
install.sh   symlink skills, fish functions and the hook into place
```

Before committing: `scripts/check.sh && scripts/test.sh` (it runs test-tooling.sh too).

## Moving to the ThinkPad

Clone, run `./install.sh`, and change the two paths at the top of each SKILL.md (or set
`ENGINE_PROJECTS` / `ENGINE_VAULT` for the scripts). The scripts handle both macOS (BSD) and Linux (GNU) `date`.

## Known limits (v0)

- A log entry written after midnight gets a next-day heading, so `/eod` picks it up the following
  evening instead. It's late, not lost.
- `/eod` relies on Claude writing `docs/log.md` entries after each task. With no entry, it falls back
  to commits, the files touched, and asking me.
- Extra `/eod` sources (reading, fitness) aren't wired up yet: each will be one more script printing a
  `## <source>` section.
