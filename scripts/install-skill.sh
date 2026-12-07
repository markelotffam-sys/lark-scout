#!/usr/bin/env bash
set -euo pipefail

# Install Lark Scout as a Claude Code skill.
# Trigger is /lark-scout (the skill name), not /scout.
# Safe by default: no auth, no credential reads, no Feishu writes.

if [ -z "${HOME:-}" ]; then
  echo "HOME is not set; cannot resolve the default skill directory" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL_DIR="${CLAUDE_SKILL_DIR:-$HOME/.claude/skills/lark-scout}"
SOURCE_SKILL="$ROOT/SKILL.md"

if [ -z "$SKILL_DIR" ]; then
  echo "CLAUDE_SKILL_DIR must not be empty" >&2
  exit 2
fi
case "$SKILL_DIR" in
  -*) echo "CLAUDE_SKILL_DIR must not start with '-'" >&2; exit 2 ;;
esac
if [ ! -f "$SOURCE_SKILL" ]; then
  echo "source not found: $SOURCE_SKILL" >&2
  exit 1
fi

mkdir -p "$SKILL_DIR/references" "$SKILL_DIR/templates"

if [ "$(cd "$SKILL_DIR" && pwd)" = "$ROOT" ]; then
  echo "refuse to install into the repository root" >&2
  exit 2
fi
if [ -L "$SKILL_DIR/SKILL.md" ]; then
  echo "refuse to overwrite a symlink: $SKILL_DIR/SKILL.md" >&2
  exit 2
fi

backup_file() {
  local target="$1"
  local backup
  if ! backup="$(mktemp "${target}.bak.$(date +%Y%m%d%H%M%S).XXXXXX")"; then
    echo "failed to create backup path for $target" >&2
    return 1
  fi
  if ! cp "$target" "$backup"; then
    rm -f "$backup"
    echo "failed to copy backup for $target" >&2
    return 1
  fi
  printf '%s\n' "$backup"
}

if [ -f "$SKILL_DIR/SKILL.md" ] && cmp -s "$SKILL_DIR/SKILL.md" "$SOURCE_SKILL"; then
  echo "already up to date: $SKILL_DIR/SKILL.md"
else
  if [ -f "$SKILL_DIR/SKILL.md" ]; then
    if ! BACKUP="$(backup_file "$SKILL_DIR/SKILL.md")"; then
      echo "refusing to overwrite: backup failed" >&2
      exit 1
    fi
    echo "backup: $BACKUP"
  fi
  cp "$SOURCE_SKILL" "$SKILL_DIR/SKILL.md"
  echo "installed: $SKILL_DIR/SKILL.md"
fi

cp "$ROOT"/references/*.md "$SKILL_DIR/references/"
cp "$ROOT"/templates/*.md "$SKILL_DIR/templates/"

echo "installed references/templates into: $SKILL_DIR"
echo "trigger: /lark-scout (skill name)"
