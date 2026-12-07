# Capability map — lark-cli

All commands below are read-only. Verify flags with `lark-cli <command> --help`; the CLI surface evolves.

## 0. Identity and health

```bash
lark-cli --version
lark-cli auth status
lark-cli whoami
```

Do not print tokens or full scope strings in reports.

## 1. Group chat

| Need | Command |
|---|---|
| Search by name | `lark-cli im +chat-search --query "<name>" --format json` |
| Chat info | `lark-cli im chats get --chat-id <chat_id> --format json` |
| Member list | `lark-cli im chat.members get --chat-id <chat_id> --page-all --format json` |
| Member list (shortcut) | `lark-cli im +chat-members-list --chat-id <chat_id> --page-all --format json` |

Notes:

- `chat_type: private` means an internal private group; do not confuse it with a P2P chat.
- Member list may include bots; separate humans from bots in the report.
- `user_count` in chat info may differ from the fetched member list if access is restricted.

## 2. Messages

| Need | Command |
|---|---|
| Chat history | `lark-cli im +chat-messages-list --chat-id <chat_id> --start <ISO8601> --end <ISO8601> --order desc --page-all --page-size 50 --format json` |
| Search across chats | `lark-cli im +messages-search --query "<keyword>" --start <ISO8601> --end <ISO8601> --page-all --format json` |
| Search by sender | `lark-cli im +messages-search --sender <open_id> --start <ISO8601> --end <ISO8601> --page-all --format json` |
| Fetch known message IDs | `lark-cli im +messages-mget --message-ids <om_id,...> --format json` |
| Search by @mention | `lark-cli im +messages-search --at-chatter-ids <open_id> --start <ISO8601> --end <ISO8601> --page-all --format json` |

Notes:

- `--order desc` is usually right for trend analysis; switch to `asc` for chronology.
- Message content may be Markdown, post rich text, or system JSON. Normalize before analysis.
- `system` messages are useful for join/leave events; do not count them as human activity.
- The result schema uses `data.messages` for some commands and `data.items` for others; inspect the first record.

## 3. People

| Need | Command |
|---|---|
| Search by name | `lark-cli contact +search-user --query "<name>" --exclude-external-users --format json` |
| Search multiple names | `lark-cli contact +search-user --queries "<name1>,<name2>" --format json` |
| Resolve known IDs | `lark-cli contact +search-user --user-ids "<open_id>" --format json` |
| User detail | `lark-cli contact +get-user --user-id <open_id> --format json` |

Notes:

- `+search-user` is user-identity only; `+get-user` supports bot identity but may be limited by the bot's availability.
- The search result includes department, email, `open_id`, and chat recency hints. It does **not** include HR fields such as hire date, level, or performance.
- Same-name people are common. Always show department / email / `open_id` and let the user choose.
- Do not infer protected attributes or private HR data from incomplete records.

## 4. Documents and wiki

| Need | Command |
|---|---|
| Search docs / wiki / sheets | `lark-cli docs +search --query "<keyword>" --page-size 20 --format json` |
| Fetch document | `lark-cli docs +fetch --doc "<url_or_token>" --doc-format markdown --scope full` |
| Outline only | `lark-cli docs +fetch --doc "<url_or_token>" --doc-format markdown --scope outline` |
| Keyword context | `lark-cli docs +fetch --doc "<url_or_token>" --doc-format markdown --scope keyword --keyword "<term>" --context-before 2 --context-after 3` |
| Inspect URL | `lark-cli drive +inspect --url "<url>" --format json` |
| Document metadata | `lark-cli api POST /open-apis/drive/v1/metas/batch_query --data '{"request_docs":[{"doc_token":"<token>","doc_type":"docx"}],"with_url":true}'` |

Notes:

- Prefer `outline` and `keyword` scopes first; fetch full content only when needed.
- The metadata endpoint returns `owner_id`, `latest_modify_user`, `create_time`, and `latest_modify_time` — useful for authorship and recency.
- `docs +search` may support `--filter '{"creator_ids":["<open_id>"]}'`; this is version-dependent. Verify before relying on it.
- Do not download attachments or export documents unless the user asks.

## 5. Optional: calendar / approval

```bash
lark-cli calendar +agenda
lark-cli approval instances get --instance-id <id>
```

Only include these when the user explicitly asks or when the scouting question requires scheduling/approval context.

## 6. Pagination and limits

- Use `--page-all` with a page limit to avoid runaway reads.
- Default caps: 5,000 messages, 100 documents, 50 people.
- If truncated, say so in the report and record the cap under `risks_and_gaps`.
- Add a small delay between pages if the API rate-limits you (`--page-delay` where supported).
- `--page-all` may print `[page N] fetching...` to stderr. Keep it out of the JSON file (`> out.json`, not `2>&1`).

## 7. Schema drift

If a command does not exist:

1. Run `lark-cli <domain> --help` to see current subcommands.
2. Run `lark-cli schema <service.resource.method>` for parameters.
3. Fall back to `lark-cli api GET/POST <path>` only if the endpoint is read-only and the user is authorized.
4. If the capability is unavailable, degrade and report it.
