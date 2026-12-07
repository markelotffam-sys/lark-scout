#!/usr/bin/env bash
set -euo pipefail

# Read-only preflight for Lark Scout.
# This script does not read or print tokens, cookies, or credential files.

LARK_CLI=""

if command -v lark-cli >/dev/null 2>&1; then
  LARK_CLI="lark-cli"
elif [ -x "$HOME/.npm-global/bin/lark-cli" ]; then
  LARK_CLI="$HOME/.npm-global/bin/lark-cli"
fi

if [ -z "$LARK_CLI" ]; then
  echo "lark-cli: not found"
  echo "Install: npx @larksuite/cli@latest install"
  echo "Then:    lark-cli config init --new && lark-cli auth login"
  exit 1
fi

echo "lark-cli: $("$LARK_CLI" --version)"

if "$LARK_CLI" auth status >/dev/null 2>&1; then
  echo "auth command: available"
  echo "identity: run 'lark-cli auth status' locally; do not paste the full output into a report"
else
  echo "auth command: unavailable or not authenticated"
  echo "Next: lark-cli config init --new && lark-cli auth login"
fi

check_cmd() {
  local label="$1"
  shift
  if "$LARK_CLI" "$@" --help >/dev/null 2>&1; then
    echo "ok: $label"
  else
    echo "missing: $label (check '$LARK_CLI --help' for the current command name)"
  fi
}

check_cmd "im +chat-search" im +chat-search
check_cmd "im +chat-messages-list" im +chat-messages-list
check_cmd "im chat.members get" im chat.members get
check_cmd "contact +search-user" contact +search-user
check_cmd "docs +search" docs +search
check_cmd "docs +fetch" docs +fetch
check_cmd "drive +inspect" drive +inspect

cat <<'EOF'

Read-only reminder:
  - Use commands marked "Risk: read" in --help.
  - Never call send / create / update / delete / member-add / message-send.
  - Do not print tokens, cookies, App IDs, or full auth status in reports.
  - Platform-side audit logs may still exist; do not claim invisibility.
EOF
