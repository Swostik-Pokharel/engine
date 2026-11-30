#!/bin/sh
# session.sh [repo-dir]
# What THIS branch did compared to main: commits, files changed, uncommitted
# files, and the docs/log.md lines this branch added. That's all /eos reads.
# Exit 2 (and print ON_MAIN) when on main/master: /eos only logs on feature branches.
set -u
dir="${1:-.}"
cd "$dir" 2>/dev/null || { echo "not a folder: $dir"; exit 1; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo: $(pwd)"; exit 1; }

branch="$(git branch --show-current)"
case "$branch" in main|master|"")
  echo "ON_MAIN: on '${branch:-detached HEAD}'. /eos logs on feature branches only."; exit 2 ;; esac

# compare against origin/main if there is one, else local main/master
base=""
for b in origin/main origin/master main master; do
  git rev-parse -q --verify "$b" >/dev/null && { base="$b"; break; }
done

echo "# Session on $(basename "$(pwd)") : $branch  (vs ${base:-nothing})"
echo "## commits on this branch"
if [ -n "$base" ]; then git log --format='  %h %s' "$base..HEAD"; else git log --format='  %h %s' -10; fi
echo "## files changed"
[ -n "$base" ] && git diff --stat "$base...HEAD" | tail -15 | sed 's/^/ /'
dirty="$(git status --short)"
[ -n "$dirty" ] && { echo "## uncommitted"; echo "$dirty" | head -10 | sed 's/^/  /'; }
echo "## log.md lines this branch added"
added=""
[ -n "$base" ] && added="$(git diff "$base...HEAD" -- docs/log.md | grep '^+' | grep -v '^+++' | sed 's/^+//')"
uncommitted_log="$(git diff HEAD -- docs/log.md 2>/dev/null | grep '^+' | grep -v '^+++' | sed 's/^+//')"
if [ -n "$added$uncommitted_log" ]; then printf '%s\n%s\n' "$added" "$uncommitted_log" | sed '/^$/d'
else echo "  (none: /eos will write the entry)"; fi
