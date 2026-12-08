#!/usr/bin/env bash
# Symlink every skill and agent in this repo into your Claude Code directories.
# Usage: ./install.sh            (installs to ~/.claude/skills and ~/.claude/agents)
#        CLAUDE_SKILLS_DIR=... CLAUDE_AGENTS_DIR=... ./install.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SKILLS_DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
AGENTS_DEST="${CLAUDE_AGENTS_DIR:-$HOME/.claude/agents}"
mkdir -p "$SKILLS_DEST" "$AGENTS_DEST"

link() {
  local src="$1" target="$2"
  if [ -e "$target" ] || [ -L "$target" ]; then
    echo "skip:   $(basename "$target") (already exists in $(dirname "$target"))"
    return
  fi
  ln -s "$src" "$target"
  echo "linked: $(basename "$target")"
}

for skill in "$ROOT"/skills/*/; do
  link "${skill%/}" "$SKILLS_DEST/$(basename "$skill")"
done

for agent in "$ROOT"/agents/*.md; do
  [ -e "$agent" ] || continue
  link "$agent" "$AGENTS_DEST/$(basename "$agent")"
done

echo
echo "Done. Next: run /setup inside a repo to configure its issue tracker and labels."
