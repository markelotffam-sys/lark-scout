#!/usr/bin/env bash
set -euo pipefail

# Install Lark Scout as a Claude Code skill.
# Trigger is /lark-scout (the skill name), not /scout.
# Safe by default: no auth, no credential reads, no Feishu writes.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT_REAL="$(cd "$ROOT" && pwd -P)"
SOURCE_SKILL="$ROOT/SKILL.md"
SKILL_DIR="${CLAUDE_SKILL_DIR:-}"

if [ -z "$SKILL_DIR" ]; then
  if [ -z "${HOME:-}" ]; then
    echo "HOME is not set; pass CLAUDE_SKILL_DIR explicitly" >&2
    exit 1
  fi
  SKILL_DIR="$HOME/.claude/skills/lark-scout"
fi

case "$SKILL_DIR" in
  -*) echo "CLAUDE_SKILL_DIR must not start with '-'" >&2; exit 2 ;;
esac
if [ ! -f "$SOURCE_SKILL" ]; then
  echo "source not found: $SOURCE_SKILL" >&2
  exit 1
fi

if [ -L "$SKILL_DIR" ]; then
  echo "refuse to install into a symlink: $SKILL_DIR" >&2
  exit 2
fi
mkdir -p "$SKILL_DIR"
SKILL_DIR_REAL="$(cd "$SKILL_DIR" && pwd -P)"
if [ "$SKILL_DIR_REAL" = "$ROOT_REAL" ]; then
  echo "refuse to install into the repository root" >&2
  exit 2
fi

if [ -L "$SKILL_DIR/references" ] || [ -L "$SKILL_DIR/templates" ]; then
  echo "refuse to install through a symlinked references/ or templates/ directory" >&2
  exit 2
fi
mkdir -p "$SKILL_DIR/references" "$SKILL_DIR/templates"

if [ -L "$SKILL_DIR/SKILL.md" ]; then
  echo "refuse to overwrite a symlink: $SKILL_DIR/SKILL.md" >&2
  exit 2
fi

check_dest_symlinks() {
  local src_dir="$1"
  local dst_dir="$2"
  local src
  local dst
  for src in "$src_dir"/*.md; do
    [ -e "$src" ] || continue
    dst="$dst_dir/$(basename "$src")"
    if [ -L "$dst" ]; then
      echo "refuse to overwrite a symlink: $dst" >&2
      exit 2
    fi
  done
}

check_dest_symlinks "$ROOT/references" "$SKILL_DIR/references"
check_dest_symlinks "$ROOT/templates" "$SKILL_DIR/templates"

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

copy_dir_contents() {
  local src_dir="$1"
  local dst_dir="$2"
  local src
  local dst
  for src in "$src_dir"/*.md; do
    [ -e "$src" ] || continue
    dst="$dst_dir/$(basename "$src")"
    if [ -L "$dst" ]; then
      echo "refuse to overwrite a symlink: $dst" >&2
      exit 2
    fi
    cp "$src" "$dst"
  done
}

copy_dir_contents "$ROOT/references" "$SKILL_DIR/references"
copy_dir_contents "$ROOT/templates" "$SKILL_DIR/templates"

echo "installed references/templates into: $SKILL_DIR"
echo "trigger: /lark-scout (skill name)"
