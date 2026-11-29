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
  if [ ! -f "$f" ]; then echo "FAIL $name: no SKILL.md"; fail=1; continue; fi

  [ "$(head -n1 "$f")" = "---" ] || { echo "FAIL $name: SKILL.md must start with --- frontmatter"; fail=1; }
  fm_name="$(sed -n '2,10p' "$f" | sed -n 's/^name: *//p' | head -n1)"
  [ "$fm_name" = "$name" ] || { echo "FAIL $name: frontmatter name '$fm_name' != folder '$name'"; fail=1; }
  sed -n '2,10p' "$f" | grep -q '^description: ' || { echo "FAIL $name: no description"; fail=1; }

  for t in $(grep -oE '(templates|scripts)/[A-Za-z0-9_.-]+' "$f" | sort -u); do
    [ -f "$dir/$t" ] || { echo "FAIL $name: mentions $t but it does not exist"; fail=1; }
  done

  lines="$(wc -l <"$f" | tr -d ' ')"
  [ "$lines" -le 150 ] || echo "WARN $name: SKILL.md is $lines lines (aim for <=150)"
  [ "$fail" -eq 0 ] && echo "ok   $name ($lines lines)"
done
exit "$fail"
