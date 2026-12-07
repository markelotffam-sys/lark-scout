#!/usr/bin/env bash
set -euo pipefail

# Read-only preflight for Lark Scout.
# This script does not read or print tokens, cookies, or credential files.
# It only runs read-only auth status / whoami; it does not run login or config init.

if [ -z "${HOME:-}" ]; then
  echo "HOME is not set; cannot resolve ~/.npm-global/bin" >&2
  exit 1
fi

LARK_CLI="${LARK_CLI_BIN:-}"

if [ -z "$LARK_CLI" ]; then
  if command -v lark-cli >/dev/null 2>&1; then
    LARK_CLI="lark-cli"
  elif [ -x "$HOME/.npm-global/bin/lark-cli" ]; then
    LARK_CLI="$HOME/.npm-global/bin/lark-cli"
  fi
fi

if [ -z "$LARK_CLI" ]; then
  echo "lark-cli: not found"
  echo "Install: npx @larksuite/cli@latest install"
  echo "Auth:    the user runs 'lark-cli config init --new' and 'lark-cli auth login' manually"
  exit 1
fi

if ! VERSION="$("$LARK_CLI" --version 2>/dev/null)"; then
  echo "lark-cli: found but not runnable at $LARK_CLI"
  exit 1
fi
echo "lark-cli: $VERSION"

AUTH_OK=0
if "$LARK_CLI" auth status >/dev/null 2>&1 && "$LARK_CLI" whoami >/dev/null 2>&1; then
  AUTH_OK=1
  echo "auth: ready (identity verified by whoami; do not print the full status)"
else
  echo "auth: NOT ready"
  echo "  stop data collection; the user should run auth commands manually"
fi

CORE_FAIL=0
check_cmd() {
  local label="$1"
  shift
  if "$LARK_CLI" "$@" --help >/dev/null 2>&1; then
    echo "ok: $label"
  else
    echo "missing: $label (check '$LARK_CLI --help' for the current command name)"
    CORE_FAIL=$((CORE_FAIL + 1))
  fi
}

check_cmd "im +chat-search" im +chat-search
check_cmd "im +chat-messages-list" im +chat-messages-list
check_cmd "im +chat-members-list" im +chat-members-list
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

if [ "$AUTH_OK" -eq 1 ] && [ "$CORE_FAIL" -eq 0 ]; then
  echo "preflight: READY (command presence + identity only; scope/resource permissions not verified)"
  exit 0
fi

echo "preflight: NOT READY"
exit 1
