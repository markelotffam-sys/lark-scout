#!/usr/bin/env bash
set -euo pipefail

# Install the /scout slash command for Claude Code.
# Keeps the existing command as a timestamped .bak file.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${CLAUDE_COMMAND_DIR:-$HOME/.claude/commands}"
TARGET="$TARGET_DIR/scout.md"
SOURCE="$ROOT/commands/scout.md"

if [ ! -f "$SOURCE" ]; then
  echo "source not found: $SOURCE"
  exit 1
fi

mkdir -p "$TARGET_DIR"

backup_file() {
  local target="$1"
  local backup
  backup="$(mktemp "${target}.bak.$(date +%Y%m%d%H%M%S).XXXXXX")"
  cp "$target" "$backup"
  echo "$backup"
}

if [ -f "$TARGET" ] && cmp -s "$TARGET" "$SOURCE"; then
  echo "already up to date: $TARGET"
else
  if [ -f "$TARGET" ]; then
    BACKUP="$(backup_file "$TARGET")"
    echo "backup: $BACKUP"
  fi
  cp "$SOURCE" "$TARGET"
  echo "installed: $TARGET"
fi
echo "trigger: /scout"
