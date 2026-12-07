# MCP fallback

Any Feishu / Lark MCP server with read-only tools can replace `lark-cli`. Tool names differ by vendor, so discover them at runtime instead of hardcoding.

## Discovery

1. List the MCP server's tools.
2. Read each tool's name and description.
3. Build a capability map:

| Capability | Look for tool names / descriptions containing |
|---|---|
| Chat search | search chat, list chats, find chat |
| Chat info | get chat, chat info, chat detail |
| Member list | members, member list, chat members |
| Message history | messages, message list, chat messages, history |
| Message search | search messages, message search |
| User search | search user, find user, user lookup |
| User profile | get user, user info, profile |
| Doc search | search docs, search wiki, search files |
| Doc fetch | get doc, fetch doc, document content, wiki content |
| Calendar (optional) | calendar, events, agenda |
| Approval (optional) | approval, instances |

## Rules

- Use only tools that are clearly read-only.
- Do not call a write tool even if it is available.
- If a tool's read/write nature is ambiguous, ask the user or skip it.
- If the MCP server uses a bot identity, confirm the bot is already in the target chat before reading messages.
- Do not place MCP credentials in this repository or in the prompt.

## Degradation

If a capability is missing:

- **No message history** → chat info + members + documents only; mark message analysis unavailable.
- **No message search** → limit to the target chat; no cross-chat footprint.
- **No user profile** → use display name and message behavior; label role inference as low confidence.
- **No document access** → message text and links only; do not guess contents.
- **No calendar/approval** → skip that phase and say so.

Record every skipped capability under `risks_and_gaps`.
