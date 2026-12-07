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

if [ -f "$TARGET" ]; then
  BACKUP="$TARGET.bak.$(date +%Y%m%d%H%M%S)"
  cp "$TARGET" "$BACKUP"
  echo "backup: $BACKUP"
fi

cp "$SOURCE" "$TARGET"
echo "installed: $TARGET"
echo "trigger: /scout"
