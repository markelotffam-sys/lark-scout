#!/usr/bin/env bash
set -euo pipefail

# Install Lark Scout as a Claude Code skill.
# Trigger is /lark-scout (the skill name), not /scout.
# Safe by default: no auth, no credential reads, no Feishu writes.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL_DIR="${CLAUDE_SKILL_DIR:-$HOME/.claude/skills/lark-scout}"
SOURCE_SKILL="$ROOT/SKILL.md"

if [ ! -f "$SOURCE_SKILL" ]; then
  echo "source not found: $SOURCE_SKILL"
  exit 1
fi

mkdir -p "$SKILL_DIR/references" "$SKILL_DIR/templates"

backup_file() {
  local target="$1"
  local backup
  backup="$(mktemp "${target}.bak.$(date +%Y%m%d%H%M%S).XXXXXX")"
  cp "$target" "$backup"
  echo "$backup"
}

if [ -f "$SKILL_DIR/SKILL.md" ] && cmp -s "$SKILL_DIR/SKILL.md" "$SOURCE_SKILL"; then
  echo "already up to date: $SKILL_DIR/SKILL.md"
else
  if [ -f "$SKILL_DIR/SKILL.md" ]; then
    BACKUP="$(backup_file "$SKILL_DIR/SKILL.md")"
    echo "backup: $BACKUP"
  fi
  cp "$SOURCE_SKILL" "$SKILL_DIR/SKILL.md"
  echo "installed: $SKILL_DIR/SKILL.md"
fi

cp "$ROOT"/references/*.md "$SKILL_DIR/references/"
cp "$ROOT"/templates/*.md "$SKILL_DIR/templates/"

echo "installed references/templates into: $SKILL_DIR"
echo "trigger: /lark-scout (skill name)"
