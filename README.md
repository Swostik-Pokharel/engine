# engine

Two Claude Code skills that run my day:

| command      | when           | reads                                               | writes                                                 |
|--------------|----------------|-----------------------------------------------------|--------------------------------------------------------|
| `/sod`       | morning (~15m) | `projects/INDEX.md`, vault `Projects/*.md` Status   | `<project>/docs/briefs/DATE-<slug>.md` on `feat/<slug>` |
| `/eod`       | evening        | today's commits + `docs/log.md` entries, all repos  | vault: Daily note, concept notes, open questions, Status |

They feed each other: **`/eod` writes each project's "Next" line, and `/sod` turns it into a brief.**

```
            ┌───────────── vault: Projects/<p>.md  (## Status → Next: …) ◄──────────┐
            ▼                                                                       │
  /sod ──► docs/briefs/DATE-x.md on feat/x ──► claude builds it ──► draft PR        │
                                                  │                                 │
                                                  └─► docs/log.md entry ──────► /eod
                                                                                 (quiz me,
                                                                                  write vault)
```

## Install

```sh
git clone git@github.com:Swostik-Pokharel/engine.git ~/Desktop/projects/engine
cd ~/Desktop/projects/engine && ./install.sh
```

`install.sh` symlinks `skills/sod` and `skills/eod` into `~/.claude/skills/`, which is where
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

## `/eod`: end of day

```
/eod                   # today (before 04:00 counts as yesterday)
/eod quick             # no quiz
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
4. **Draft, show, wait for "go"**:
   - `Daily/DATE.md`: per project Built / Learned (my answers, my wording) / Shaky / Didn't understand.
   - Concept notes in `Coding/`, `Maths/` or `Philosophy/`: new ones from a template (`status/seed`, ≥2 links,
     added to the hub note), existing ones get one line appended under `## Log`.
   - `Questions/open.md`: misses and "didn't understand" items as `- [ ]` lines.
   - `Projects/<p>.md`: `## Status` replaced (this is what `/sod` reads), one History line appended.
5. **Write and report** every file touched plus the git commit command. **I** edit the "Learned" lines
   and commit the vault myself. The skill never commits.

Vault rules it follows (from `docs/plans.md` §5): append only, unique concept-named notes, links
over tags, tags only from the fixed set in frontmatter.

## Where state lives

| what                          | where                                   | written by               |
|-------------------------------|-----------------------------------------|--------------------------|
| which projects are in play    | `~/Desktop/projects/INDEX.md`           | me                       |
| each project's Status / Next  | `~/Desktop/brain/Projects/<p>.md`       | `/eod`                   |
| what happened in a session    | `<p>/docs/log.md` dated entries         | Claude, after each task  |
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
