#!/usr/bin/env bash
# Symlink every skill, agent and hook in this repo into your Claude Code directories.
# Hooks are only linked, never registered: enabling one is an explicit edit of settings.json.
# Usage: ./install.sh   (installs to ~/.claude/skills, ~/.claude/agents and ~/.claude/hooks)
#        CLAUDE_SKILLS_DIR=... CLAUDE_AGENTS_DIR=... CLAUDE_HOOKS_DIR=... ./install.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SKILLS_DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
AGENTS_DEST="${CLAUDE_AGENTS_DIR:-$HOME/.claude/agents}"
HOOKS_DEST="${CLAUDE_HOOKS_DIR:-$HOME/.claude/hooks}"
mkdir -p "$SKILLS_DEST" "$AGENTS_DEST" "$HOOKS_DEST"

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

for hook in "$ROOT"/hooks/*.pl; do
  [ -e "$hook" ] || continue
  link "$hook" "$HOOKS_DEST/$(basename "$hook")"
done

echo
echo "Hooks are linked, not enabled. To enable one, see README.md (Hooks)."
echo "Done. Next: run /setup inside a repo to configure its issue tracker and labels."
