#!/usr/bin/env bash
set -euo pipefail

# Lark Scout bootstrap for a local Claude Code command.
# Safe by default: no auth, no credential reads, no Feishu writes.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMMAND_DIR="${CLAUDE_COMMAND_DIR:-$HOME/.claude/commands}"
INSTALL_LARK=0
INSTALL_COMMAND=1

backup_file() {
  local target="$1"
  local backup
  backup="$(mktemp "${target}.bak.$(date +%Y%m%d%H%M%S).XXXXXX")"
  cp "$target" "$backup"
  echo "$backup"
}

usage() {
  cat <<'EOF'
Usage: bash scripts/agent-bootstrap.sh [options]

Options:
  --command-dir <dir>   Target command directory (default: ~/.claude/commands)
  --no-command          Do not install the /scout command
  --install-lark-cli    Run `npx @larksuite/cli@latest install` if missing (opt-in)
  -h, --help            Show this help

This script does not authenticate, read credential files, or write to Feishu.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --command-dir)
      COMMAND_DIR="${2:?missing value for --command-dir}"
      shift 2
      ;;
    --command-dir=*)
      COMMAND_DIR="${1#*=}"
      shift
      ;;
    --no-command)
      INSTALL_COMMAND=0
      shift
      ;;
    --install-lark-cli)
      INSTALL_LARK=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown option: $1" >&2
      usage
      exit 2
      ;;
  esac
done

echo "== Lark Scout bootstrap =="
echo "repo: $ROOT"

# 1. Detect lark-cli
LARK_CLI=""
if command -v lark-cli >/dev/null 2>&1; then
  LARK_CLI="lark-cli"
elif [ -x "$HOME/.npm-global/bin/lark-cli" ]; then
  LARK_CLI="$HOME/.npm-global/bin/lark-cli"
fi

if [ -n "$LARK_CLI" ]; then
  echo "lark-cli: $("$LARK_CLI" --version)"
else
  echo "lark-cli: not found"
  echo "  install: npx @larksuite/cli@latest install"
  if [ "$INSTALL_LARK" -eq 1 ]; then
    echo "  running install (opt-in)..."
    npx @larksuite/cli@latest install
    if command -v lark-cli >/dev/null 2>&1; then
      LARK_CLI="lark-cli"
    elif [ -x "$HOME/.npm-global/bin/lark-cli" ]; then
      LARK_CLI="$HOME/.npm-global/bin/lark-cli"
    fi
  fi
fi

# 2. Install /scout command
if [ "$INSTALL_COMMAND" -eq 1 ]; then
  mkdir -p "$COMMAND_DIR"
  if [ -f "$COMMAND_DIR/scout.md" ] && cmp -s "$COMMAND_DIR/scout.md" "$ROOT/commands/scout.md"; then
    echo "already up to date: $COMMAND_DIR/scout.md"
  else
    if [ -f "$COMMAND_DIR/scout.md" ]; then
      BACKUP="$(backup_file "$COMMAND_DIR/scout.md")"
      echo "backup: $BACKUP"
    fi
    cp "$ROOT/commands/scout.md" "$COMMAND_DIR/scout.md"
    echo "installed: $COMMAND_DIR/scout.md"
  fi
  echo "trigger: /scout"
else
  echo "command install: skipped"
fi

# 3. Next steps
cat <<'EOF'

Next steps:
  1) Authenticate lark-cli (interactive; the user should run this):
       lark-cli config init --new
       lark-cli auth login
  2) Verify read-only capabilities:
       bash scripts/preflight.sh
  3) Use:
       /scout 调研群 <group_name_or_chat_id>，最近 30 天
       /scout 调研 <person_name_or_open_id>，最近 90 天

Safety:
  - Do not paste tokens, App IDs, App Secrets, or auth headers.
  - Do not call send / create / update / delete commands.
  - Platform audit logs may still exist; do not claim invisibility.

If you are not using Claude Code:
  - Use SKILL.md as a system prompt, or install it as a skill.
  - A skill named lark-scout triggers as /lark-scout unless renamed.
EOF
