# Dependencies

This skill is prompt-only. It bundles no SDK, no runtime, no credentials, and no sample data. The read layer is provided by one of the options below.

## Required for the reference implementation

### 1. `lark-cli` (larksuite/cli)

- Install:
  ```bash
  npx @larksuite/cli@latest install
  ```
- Initialize and authenticate (**user-run only**; agents must not run these automatically):
  ```bash
  lark-cli config init --new
  lark-cli auth login
  lark-cli auth status
  ```
- The CLI may install to `~/.npm-global/bin`. If `lark-cli` is not on PATH:
  ```bash
  export PATH="$HOME/.npm-global/bin:$PATH"
  ```
- The reference implementation was validated against `lark-cli` 1.0.100. Feature minimums: `+chat-members-list` >=1.0.64, `contact +search-user --queries` >=1.0.22, `--at-chatter-ids` >=1.0.20. Command names and flags can change; always check:
  ```bash
  lark-cli <domain> --help
  lark-cli schema <service.resource.method>
  ```

### 2. Node.js

- Required for `npx` / npm-based installation.
- Node.js 18 or newer is recommended.

### 3. A Feishu / Lark account

- The account must already have access to the target chat / person / documents.
- This skill never increases permissions; it only reads what the account can already see.

## Optional

### Feishu / Lark MCP server

- Any MCP server that exposes read-only Feishu / Lark tools can be used instead of `lark-cli`.
- Tool names vary by vendor. Discover them at runtime; do not hardcode a vendor's tool names.
- See `mcp-mapping.md`.

### `jq`

- Optional, only for shell-level JSON filtering.
- The skill itself does not require `jq`; an LLM can read JSON directly.

### Python 3

- Optional, only if you want to post-process JSON or render HTML locally.
- Not required by the prompts.

## Platform

- macOS / Linux: expected to work.
- Windows: use WSL or an equivalent shell for the reference commands.
- No external web service is required beyond the Feishu / Lark APIs used by `lark-cli` or the MCP server.

## What is intentionally not included

- No tokens, cookies, App IDs, App Secrets, or auth files.
- No preconfigured tenant / organization.
- No real chat IDs, user IDs, emails, or document tokens.
- No sample reports with real people or messages.
- No `.env` file; never commit one.
