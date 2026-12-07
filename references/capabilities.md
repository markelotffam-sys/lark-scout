# Capability map — lark-cli

All commands below are read-only. Verify flags with `lark-cli <command> --help`; the CLI surface evolves.

**Version baseline:** validated against `lark-cli` 1.0.100. Feature minimums: `+chat-members-list` >=1.0.64, `contact +search-user --queries` >=1.0.22, `--at-chatter-ids` >=1.0.20. On older versions, check `--help` and fall back to the typed read command.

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
| Search by name | `lark-cli im +chat-search --query '<name>' --format json` |
| Chat info | `lark-cli im chats get --chat-id '<chat_id>' --format json` |
| Member list (preferred) | `lark-cli im +chat-members-list --chat-id '<chat_id>' --page-all --page-limit 10 --format json` |
| Member list (typed resource fallback) | `lark-cli im chat.members get --params '{"chat_id":"<chat_id>","member_id_type":"open_id","page_size":100}' --format json` |

Notes:

- `chat_type: private` means an internal private group; do not confuse it with a P2P chat.
- Member list may include bots; separate humans from bots in the report.
- `user_count` in chat info may differ from the fetched member list if access is restricted.
- `im chats get --chat-id` was verified on 1.0.96 and is the baseline 1.0.100 typed form; if your build rejects it, use `--params '{"chat_id":"<chat_id>"}'`.

## 2. Messages

| Need | Command |
|---|---|
| Chat history | `lark-cli im +chat-messages-list --chat-id '<chat_id>' --start '<ISO8601>' --end '<ISO8601>' --order desc --page-all --page-limit 100 --page-size 50 --format json` |
| Search across chats | `lark-cli im +messages-search --query '<keyword>' --start '<ISO8601>' --end '<ISO8601>' --page-all --page-limit 40 --page-size 50 --format json` |
| Search by sender | `lark-cli im +messages-search --sender '<open_id>' --start '<ISO8601>' --end '<ISO8601>' --page-all --page-limit 40 --page-size 50 --format json` |
| Fetch known message IDs | `lark-cli im +messages-mget --message-ids '<om_id,...>' --format json` |
| Search by @mention | `lark-cli im +messages-search --at-chatter-ids '<open_id>' --start '<ISO8601>' --end '<ISO8601>' --page-all --page-limit 40 --page-size 50 --format json` |

Notes:

- `--order desc` is usually right for trend analysis; switch to `asc` for chronology.
- Message content may be Markdown, post rich text, or system JSON. Normalize before analysis.
- `system` messages are useful for join/leave events; do not count them as human activity.
- The result schema uses `data.messages` for some commands and `data.items` for others; inspect the first record.

## 3. People

| Need | Command |
|---|---|
| Search by name | `lark-cli contact +search-user --query '<name>' --exclude-external-users --format json` |
| Search multiple names | `lark-cli contact +search-user --queries '<name1>,<name2>' --format json` |
| Resolve known IDs | `lark-cli contact +search-user --user-ids '<open_id>' --format json` |
| User detail | `lark-cli contact +get-user --user-id '<open_id>' --format json` |

Notes:

- `+search-user` is user-identity only; `+get-user` supports bot identity but may be limited by the bot's availability.
- The search result includes department, email, `open_id`, and chat recency hints. It does **not** include HR fields such as hire date, level, or performance.
- Same-name people are common. Always show department / email / `open_id` and let the user choose.
- Do not infer protected attributes or private HR data from incomplete records.

## 4. Documents and wiki

| Need | Command |
|---|---|
| Search docs / wiki / sheets | `lark-cli docs +search --query '<keyword>' --page-size 20 --format json` |
| Flat drive search | `lark-cli drive +search --query '<keyword>' --format json` (read-only) |
| Fetch document | `lark-cli docs +fetch --doc '<url_or_token>' --doc-format markdown --scope full` |
| Outline only | `lark-cli docs +fetch --doc '<url_or_token>' --doc-format markdown --scope outline` |
| Keyword context | `lark-cli docs +fetch --doc '<url_or_token>' --doc-format markdown --scope keyword --keyword '<term>' --context-before 2 --context-after 3` |
| Inspect URL | `lark-cli drive +inspect --url '<url>' --format json` |
| Document metadata | `lark-cli drive metas batch_query --data '{"request_docs":[{"doc_token":"<token>","doc_type":"docx"}],"with_url":true}' --format json` |

Notes:

- Prefer `outline` and `keyword` scopes first; fetch full content only when needed.
- The metadata endpoint returns `owner_id`, `latest_modify_user`, `create_time`, and `latest_modify_time` — useful for authorship and recency.
- `docs +search` may support `--filter '{"creator_ids":["<open_id>"]}'`; this is version-dependent. Verify before relying on it.
- Do not download attachments or export documents unless the user asks.

## 5. Optional: calendar / approval

```bash
lark-cli calendar +agenda
lark-cli approval instances get --instance-code '<instance_code>'
```

Only include these when the user explicitly asks or when the scouting question requires scheduling/approval context.

## 6. Pagination and limits

- Use `--page-all` with an explicit `--page-limit`. It is a **budget**, not a completeness guarantee. `+chat-messages-list` can use 100 pages; `+messages-search` has a hard max of 40 pages — use 40, not 100.
- Default observed caps: messages 5,000 / 100 documents / 50 people; individual page sizes are smaller (messages 50, docs 20, contact 30).
- After pagination, check `has_more` / `page_token` / truncation flags; record actual count, time coverage, and stop reason.
- `docs +search` paginates via `page_token` manually; `contact +search-user` has no `--page-all` — if `has_more`, narrow the query.
- Do not use `--page-limit 0` as a universal strategy.
- Add a small delay between pages if the API rate-limits you (`--page-delay` where supported).
- `--page-all` may print `[page N] fetching...` to stderr. Keep it out of the JSON file (`> out.json`, not `2>&1`).

## 7. Schema drift

If a command does not exist:

1. Run `lark-cli <domain> --help` to see current subcommands.
2. Run `lark-cli schema <service.resource.method>` for parameters.
3. Do **not** use `lark-cli api`; it is write-risk by default and bypasses typed read/write annotations. Use a typed read command. If none exists, degrade and report the missing capability.
4. If the capability is unavailable, degrade and report it.
