#!/bin/sh
# Cheap lint for skills: no tokens, run before every commit.
# Checks: SKILL.md exists, has frontmatter with name + description,
# name matches the folder, and every templates/ or scripts/ file it mentions exists.
set -u
repo="$(cd "$(dirname "$0")/.." && pwd)"
fail=0

for dir in "$repo"/skills/*/; do
  name="$(basename "$dir")"
  f="$dir/SKILL.md"
  bad=0   # this skill only; $fail is the overall result
  if [ ! -f "$f" ]; then echo "FAIL $name: no SKILL.md"; fail=1; continue; fi

  [ "$(head -n1 "$f")" = "---" ] || { echo "FAIL $name: SKILL.md must start with --- frontmatter"; bad=1; }
  fm_name="$(sed -n '2,10p' "$f" | sed -n 's/^name: *//p' | head -n1)"
  [ "$fm_name" = "$name" ] || { echo "FAIL $name: frontmatter name '$fm_name' != folder '$name'"; bad=1; }
  sed -n '2,10p' "$f" | grep -q '^description: ' || { echo "FAIL $name: no description"; bad=1; }

  for t in $(grep -oE '(templates|scripts)/[A-Za-z0-9_.-]+' "$f" | sort -u); do
    [ -f "$dir/$t" ] || { echo "FAIL $name: mentions $t but it does not exist"; bad=1; }
  done

  lines="$(wc -l <"$f" | tr -d ' ')"
  [ "$lines" -le 150 ] || echo "WARN $name: SKILL.md is $lines lines (aim for <=150)"
  if [ "$bad" -eq 0 ]; then echo "ok   $name ($lines lines)"; else fail=1; fi
done
exit "$fail"
