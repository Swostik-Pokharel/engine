#!/bin/sh
# Symlink every skills/<name> folder into ~/.claude/skills/<name>.
# Why symlinks: the files stay in this repo (git history, PRs), but Claude Code
# finds them where it looks for personal skills. Editing here = live immediately.
set -eu

repo="$(cd "$(dirname "$0")" && pwd)"
dest="$HOME/.claude/skills"
mkdir -p "$dest"

for dir in "$repo"/skills/*/; do
  name="$(basename "$dir")"
  link="$dest/$name"
  if [ -L "$link" ]; then
    ln -sfn "${dir%/}" "$link"          # already a symlink: repoint it
    echo "updated  $link -> ${dir%/}"
  elif [ -e "$link" ]; then
    echo "SKIPPED  $link exists and is not a symlink (move it away first)" >&2
  else
    ln -s "${dir%/}" "$link"
    echo "linked   $link -> ${dir%/}"
  fi
done
