#!/bin/sh
# status.sh
# Morning snapshot of every active / side-quest project in INDEX.md:
#   - its Status (from the vault's Projects/<name>.md, falling back to the
#     Status block at the top of docs/log.md for projects /eod hasn't seen yet)
#   - open PRs waiting for my review, current branch, uncommitted files
# plus the newest unchecked open questions from the vault.
set -u
ROOT="${ENGINE_PROJECTS:-$HOME/Desktop/projects}"
VAULT="${ENGINE_VAULT:-$HOME/Desktop/brain}"

# print the "## Status" section of a markdown file (up to the next ## or ---)
status_section() {
  awk '/^## Status/{on=1; next} on && (/^## / || /^---/){exit} on && NF' "$1"
}

echo "# Morning snapshot $(date '+%Y-%m-%d %a %H:%M')"
awk -F'|' 'NR>2 && NF>3 {n=$2; s=$3; gsub(/ /,"",n); gsub(/ /,"",s); print n, s}' "$ROOT/INDEX.md" |
while read -r p s; do
  case "$s" in active|side-quest) ;; *) continue ;; esac
  dir="$ROOT/$p"
  echo
  echo "## $p  [$s]"
  if [ -f "$VAULT/Projects/$p.md" ]; then
    echo "(status from vault Projects/$p.md)"; status_section "$VAULT/Projects/$p.md"
  elif [ -f "$dir/docs/log.md" ]; then
    echo "(status from docs/log.md: /eod hasn't run for it yet)"; status_section "$dir/docs/log.md"
  else
    echo "(no status anywhere: ask me)"
  fi
  [ -d "$dir/.git" ] || { echo "(not a git repo)"; continue; }
  echo "- branch: $(git -C "$dir" branch --show-current), uncommitted files: $(git -C "$dir" status --porcelain | wc -l | tr -d ' ')"
  prs="$(cd "$dir" && gh pr list --state open --json number,title,isDraft,headRefName \
        --jq '.[] | "  #\(.number) \(if .isDraft then "draft" else "ready" end) \(.headRefName): \(.title)"' 2>/dev/null)"
  if [ -n "$prs" ]; then echo "- open PRs (review before adding more work):"; echo "$prs"; fi
  briefs="$(ls -t "$dir"/docs/briefs/*.md 2>/dev/null | head -3 | sed "s|$dir/||")"
  [ -n "$briefs" ] && { echo "- latest briefs:"; echo "$briefs" | sed 's/^/  /'; }
done

echo
if [ -f "$VAULT/Questions/open.md" ]; then
  echo "## open questions ($(grep -c '^- \[ \]' "$VAULT/Questions/open.md") unchecked, newest 3)"
  grep '^- \[ \]' "$VAULT/Questions/open.md" | tail -3
else
  echo "## open questions: none yet"
fi
