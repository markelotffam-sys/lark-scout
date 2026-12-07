#!/usr/bin/env bash
set -euo pipefail

# Backward-compatible alias for agent-bootstrap.sh.
# Installs the /scout command for Claude Code.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec bash "$ROOT/scripts/agent-bootstrap.sh" "$@"
