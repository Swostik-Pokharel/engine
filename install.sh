#!/bin/sh
# Symlink this repo's pieces to where the tools look for them:
#   skills/<name>/      -> ~/.claude/skills/<name>          (Claude Code skills)
#   fish/<fn>.fish      -> ~/.config/fish/functions/<fn>.fish (newproj, scratch, ...)
#   git-hooks/pre-push  -> ~/.config/git/hooks/pre-push      (global, via core.hooksPath)
# Why symlinks: files stay in this repo (git history, PRs), but each tool finds
# them where it expects. Editing here = live immediately.
# Never replaces a real file: move it away first (the message says how).
set -eu

repo="$(cd "$(dirname "$0")" && pwd)"

link() {  # link <source> <destination>
  src="$1"; dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    ln -sfn "$src" "$dst"; echo "updated  $dst"
  elif [ -e "$dst" ]; then
    echo "SKIPPED  $dst is a real file. Compare, then: mv '$dst' '$dst.bak' && $0" >&2
  else
    ln -s "$src" "$dst"; echo "linked   $dst"
  fi
}

for dir in "$repo"/skills/*/; do
  link "${dir%/}" "$HOME/.claude/skills/$(basename "$dir")"
done

for f in "$repo"/fish/*.fish; do
  link "$f" "$HOME/.config/fish/functions/$(basename "$f")"
done

link "$repo/git-hooks/pre-push" "$HOME/.config/git/hooks/pre-push"
