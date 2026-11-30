#!/bin/sh
# gather.sh [YYYY-MM-DD]
# Prints a compact digest of one day's work across every project repo:
# commits on ALL branches, and docs/log.md entries dated that day (from every
# local branch + the working tree, because log entries are usually written on
# feature branches that aren't checked out).
#
# A "day" runs 04:00 -> 04:00 next day, so a late-night session counts as the
# day you started it. With no argument: today, or yesterday if it's before 04:00.
set -u
ROOT="${ENGINE_PROJECTS:-$HOME/Desktop/projects}"

# --- pick the day (BSD date on macOS, GNU date on Linux) ---
shift_day() { date -j -v"$2"d -f %F "$1" +%F 2>/dev/null || date -d "$1 $2 day" +%F; }
day="${1:-}"
if [ -z "$day" ]; then
  day="$(date +%F)"
  [ "$(date +%H)" -lt 4 ] && day="$(shift_day "$day" -1)"
fi
next="$(shift_day "$day" +1)"
since="$day 04:00"; until="$next 04:00"

# --- project status from INDEX.md (table rows: | name | status | line |) ---
index_status() {
  awk -F'|' -v p="$1" '{n=$2; s=$3; gsub(/ /,"",n); gsub(/ /,"",s); if (n==p) print s}' "$ROOT/INDEX.md" 2>/dev/null
}

# --- log.md sections whose heading starts with "## <day>", deduped by block ---
log_entries() {  # reads log.md text on stdin
  awk -v d="## $day" '
    /^## / { if (blk != "") out[++n]=blk; blk=""; keep = (index($0, d) == 1) }
    keep   { blk = blk $0 "\n" }
    END    { if (blk != "") out[++n]=blk; for (i=1;i<=n;i++) if (!seen[out[i]]++) printf "%s", out[i] }'
}

echo "# Digest for $day  (window: $since -> $until)"
idle=""
for dir in "$ROOT"/*/; do
  p="$(basename "$dir")"
  [ -d "$dir/.git" ] || continue
  status="$(index_status "$p")"; status="${status:-not-in-index}"

  commits="$(git -C "$dir" log --all --since="$since" --until="$until" \
    --format='  %h %ad %s  (%D)' --date=format:%H:%M 2>/dev/null | sed 's/  ()$//')"

  entries="$(
    { for b in $(git -C "$dir" for-each-ref --format='%(refname:short)' refs/heads); do
        git -C "$dir" show "$b:docs/log.md" 2>/dev/null; echo; done
      cat "$dir/docs/log.md" 2>/dev/null; } | log_entries)"

  # unique files changed that day on any branch: concrete material for the quiz
  files="$(git -C "$dir" log --all --since="$since" --until="$until" --name-only --format= 2>/dev/null |
    awk 'NF && !seen[$0]++' | head -15 | sed 's/^/  /')"

  briefs="$(ls "$dir"/docs/briefs/"$day"-*.md 2>/dev/null | sed "s|$dir||")"

  if [ -z "$commits" ] && [ -z "$entries" ]; then
    case "$status" in active|side-quest) idle="$idle $p" ;; esac
    continue
  fi

  echo
  echo "## $p  [$status]  on branch: $(git -C "$dir" branch --show-current)"
  echo "### commits"
  echo "${commits:-  (none)}"
  [ -n "$files" ] && { echo "### files touched (max 15)"; echo "$files"; }
  echo "### log.md entries"
  if [ -n "$entries" ]; then echo "$entries"; else echo "  (none: ask me what happened)"; fi
  [ -n "$briefs" ] && { echo "### briefs dated today"; echo "$briefs"; }
  dirty="$(git -C "$dir" status --short | head -5)"
  [ -n "$dirty" ] && { echo "### uncommitted (first 5)"; echo "$dirty"; }
done

echo
echo "## idle active projects:${idle:- none}"
