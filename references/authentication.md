# Authentication and permission boundaries

## Principles

- Use the least-privileged identity that can complete the task.
- Prefer **user identity** for reading; it preserves the user's existing access boundaries.
- Use a **bot identity** only when the user explicitly asks and the bot is already in the target chat.
- Never ask the user to paste a token, cookie, App Secret, or authorization header into the chat.
- Never read or commit credential stores. If `lark-cli` is already authenticated, use its commands; do not inspect its config files.

## lark-cli

Check status:

```bash
lark-cli auth status
lark-cli whoami
```

The status output may include a scope string, user name, and token expiry. Do not paste the full output into a report or commit it. If you need to show status, summarize it as `user identity: ready` / `not ready`.

If authentication is missing:

- First check whether a **read-only Feishu/Lark MCP** is available; if so, prefer it as a fallback.
- Otherwise **stop data collection** and report `user identity: not ready`.
- **Do not run** `lark-cli config init --new` or `lark-cli auth login` on the user's behalf.
- **Do not read** config files or ask the user to paste credentials.
- These commands are for the user to run **manually** in their own terminal:

```bash
# user-run only
lark-cli config init --new
lark-cli auth login
```

If a command fails with a missing-scope error, record the missing capability and skip that phase. Do not attempt to elevate permissions on the user's behalf.

## Read scopes (conceptual)

The exact scope names depend on the Feishu / Lark API version and the endpoint. The reference implementation typically needs read access in these areas:

| Area | Purpose | Examples of scope families |
|---|---|---|
| IM chat | chat info, member list | `im:chat:read`, `im:chat.members:read` |
| IM messages | history, search | `im:message:readonly`, group-message read scopes |
| Contact | user search, basic profile | `contact:user:search`, `contact:user.base:readonly` |
| Docs | document content | `docs:document.content:read`, `docx:document:readonly` |
| Wiki | knowledge base nodes | `wiki:node:read` |
| Drive | metadata | `drive:drive.metadata:readonly` |
| Search | docs / wiki search | `search:docs:read` |
| Calendar (optional) | events | `calendar:calendar.event:read` |
| Approval (optional) | instances | `approval:approval:read`, `approval:instance:read` |

Do not request write scopes for a read-only task. Verify the actual scopes with `lark-cli auth status` and the endpoint documentation.

## MCP servers

- Authentication is managed by the MCP server, not by this repository.
- Do not place MCP credentials in this repo or in a prompt.
- If the MCP server exposes both read and write tools, use only the read tools.
- If the server's identity is a bot, confirm that the bot is already a member of the target chat before reading messages.

## What to do when access is denied

1. Skip the item.
2. Record it under `risks_and_gaps` in the report.
3. Tell the user what was skipped and why.
4. Do not retry with a broader identity, a different token, or a workaround.
