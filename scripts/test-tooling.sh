#!/bin/sh
# Tests for fish/ (newproj, scaffold, INDEX line), git-hooks/pre-push and install.sh.
# Runs in a temp dir with a fake HOME and PROJ_ROOT, so nothing real is touched.
set -u
repo="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
export PROJ_ROOT="$tmp/projects"
fails=0
ok()   { echo "pass $1"; }
bad()  { echo "FAIL $1"; fails=$((fails+1)); }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

# --- newproj + scaffold + INDEX ---
mkdir -p "$PROJ_ROOT"
printf '%s\n' '# Projects' '' '| project | status | one line |' '|---|---|---|' '| old | done | x |' '' 'Not projects:' '- scratch/' >"$PROJ_ROOT/INDEX.md"
fish -N -c "for f in $repo/fish/*.fish; source \$f; end; newproj demo" >/dev/null 2>&1
d="$PROJ_ROOT/demo"
for f in README.md CLAUDE.md docs/vision.md docs/requirements.md docs/log.md docs/briefs/.gitkeep .env.example .claude/settings.json .gitignore; do
  check "scaffold creates $f" "[ -e '$d/$f' ]"
done
check "log.md has Status block"      "grep -q '^## Status' '$d/docs/log.md'"
check "settings.json is valid JSON"  "python3 -m json.tool '$d/.claude/settings.json' >/dev/null"
check "settings denies .env"         "grep -q 'Read(./.env)' '$d/.claude/settings.json'"
check "first commit on main"         "[ \"\$(git -C '$d' branch --show-current)\" = main ] && git -C '$d' log --oneline | grep -q 'Start demo'"
check "briefs/ tracked by git"       "git -C '$d' ls-files | grep -q 'docs/briefs/.gitkeep'"
check "INDEX row added"              "grep -q '^| demo ' '$PROJ_ROOT/INDEX.md'"
check "row lands inside the table"   "[ \"\$(grep -n '^| demo ' '$PROJ_ROOT/INDEX.md' | cut -d: -f1)\" -lt \"\$(grep -n 'Not projects' '$PROJ_ROOT/INDEX.md' | cut -d: -f1)\" ]"
fish -N -c "for f in $repo/fish/*.fish; source \$f; end; _proj_index_add demo" >/dev/null 2>&1
check "INDEX add is idempotent"      "[ \"\$(grep -c '^| demo ' '$PROJ_ROOT/INDEX.md')\" -eq 1 ]"
echo 'mine' >"$d/README.md"
fish -N -c "for f in $repo/fish/*.fish; source \$f; end; cd $d; _proj_scaffold demo" >/dev/null 2>&1
check "scaffold never overwrites"    "[ \"\$(cat '$d/README.md')\" = mine ]"
mkdir -p "$tmp/uni"
UNI_ROOT="$tmp/uni" fish -N -c "for f in $repo/fish/*.fish; source \$f; end; newproj --uni course1" >/dev/null 2>&1
check "uni project created"         "git -C '$tmp/uni/course1' log --oneline | grep -q 'Start course1'"
check "uni project NOT in INDEX"     "! grep -q 'course1' '$PROJ_ROOT/INDEX.md'"

# --- pre-push hook ---
z=0000000000000000000000000000000000000000; s=1111111111111111111111111111111111111111
hook="$repo/git-hooks/pre-push"
run_hook() { (cd "$d" && printf '%s\n' "$1" | sh "$hook" 2>/dev/null); }
check "hook: create main allowed"    "run_hook 'refs/heads/main $s refs/heads/main $z'"
check "hook: update main blocked"    "! run_hook 'refs/heads/main $s refs/heads/main $s'"
check "hook: update master blocked"  "! run_hook 'refs/heads/master $s refs/heads/master $s'"
check "hook: delete main blocked"    "! run_hook '(delete) $z refs/heads/main $s'"
check "hook: feature branch allowed" "run_hook 'refs/heads/feat/x $s refs/heads/feat/x $s'"
vh="$tmp/vaulthome"; mkdir -p "$vh/Desktop/brain"; git -C "$vh/Desktop/brain" init -q
vh="$(cd "$vh" && pwd -P)"   # resolve /var -> /private/var on macOS, as git does
check "hook: vault may update main"  "(cd '$vh/Desktop/brain' && printf '%s\n' 'refs/heads/main $s refs/heads/main $s' | HOME='$vh' sh '$hook')"

# --- install.sh with a fake HOME ---
fake="$tmp/home"; mkdir -p "$fake/.config/fish/functions"
echo 'real' >"$fake/.config/fish/functions/scratch.fish"
HOME="$fake" "$repo/install.sh" >/dev/null 2>"$tmp/err"
check "install links skills"         "[ -L '$fake/.claude/skills/eod' ] && [ -L '$fake/.claude/skills/sod' ] && [ -L '$fake/.claude/skills/eos' ]"
check "install links fish fns"       "[ -L '$fake/.config/fish/functions/newproj.fish' ]"
check "install links hook"           "[ -L '$fake/.config/git/hooks/pre-push' ]"
check "install skips real files"     "[ ! -L '$fake/.config/fish/functions/scratch.fish' ] && grep -q SKIPPED '$tmp/err'"
HOME="$fake" "$repo/install.sh" >/dev/null 2>&1
check "install is re-runnable"       "[ -L '$fake/.claude/skills/eod' ]"

echo; [ "$fails" -eq 0 ] && echo "ALL PASS" || echo "$fails FAILED"
exit "$fails"
