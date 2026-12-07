# Known issues and design notes

This file records usage-derived issues without including any real chat, person, or credential data.

## Review follow-up — 736d61b (2026-12-07)

First external review: 1 P1 + 9 P2. Addressed: untrusted-content rule, approval `--instance-code`, typed metadata, version baseline, page-limit, user-run auth, preflight exit code, skill install without nesting, README trigger split, unique backups.

## Review follow-up — 736d61b (second external, 2026-12-07)

Second external review: 1 P0 + 4 P1 + 5 P2 + 2 P3. Addressed: shell-injection and untrusted-content rules, raw API disabled, member shortcut/fallback, preflight exit code, HTML escaping/CSP, allowlist sheets/diagnostics, page budget (`+chat-messages-list` 100; `+messages-search` max 40), install edge cases, doc consistency, template order, `data.chats`, HOME guards.

## Review follow-up — a3bb516 (2026-12-07)

Follow-up review: 2 P2. Addressed: raw API disabled entirely; `backup_file` checks `mktemp`/`cp` and refuses overwrite on failure; preflight comment corrected.

## Review follow-up — 429a025 (2026-12-07)

Latest review: 4 P1 + 6 P2 + 4 P3. Addressed: backup failure propagation; `install-skill.sh` rejects directory and per-file symlinks; shell validation uses anchored ID/token regexes, Feishu domain allowlist, leading-`-` rejection, and single-quoted examples; raw API remains disabled; unauthenticated MCP fallback unified; self-copy checks use `pwd -P`; YAML `argument-hint` quoted; preflight parses `whoami` identity/tokenStatus and checks more commands; HTML CSP adds `base-uri`/`form-action` and drops the `textContent` claim; doc drift fixed; known-issues reordered; HOME checks moved after `--help`; skill install/uninstall documented; `--install-lark-cli` uses `npx -y` and continues on failure; blanket `--yes` ban.

## Review follow-up — 970e300 (2026-12-07)

Final GPT review: 1 P2 (messages-search page budget). Addressed: every `im +messages-search` example now uses `--page-limit 40 --page-size 50`; `im +chat-messages-list` keeps the legal 100-page budget. Pagination notes distinguish the two.

## Review follow-up — 29fbe6f (2026-12-07)

Final freeze review: 0 P0 / 0 P1 / 0 P2, 4 P3. Cleanup applied: removed unused `ROOT_REAL`; unknown-argument usage now goes to stderr; `--command-dir /` is rejected; `raw fallback` wording unified to `typed resource fallback`; `whoami` added to the manual preflight blocks; AGENTS URL rule now lists userinfo/control-character/dangerous-protocol rejection.

## 1. Command drift between the prompt and `lark-cli`

**Symptom:** the agent tries command names that no longer exist, then spends several turns on `--help`.

**Observed failures:**

- `im +search-chat` → unknown subcommand
- `im chat-members list` → unknown subcommand
- `contact users search` → unknown subcommand
- `lark-cli doc ...` → unknown command (the domain is `docs`)
- `docs +fetch --url` → unknown flag (use `--doc`)

**Current mapping:**

| Old / intuitive form | Current form |
|---|---|
| `im chats search` | `im +chat-search` |
| `im messages list` | `im +chat-messages-list` |
| `im chat-members list` | `im +chat-members-list` (fallback: `im chat.members get`) |
| `contact users search` | `contact +search-user` |
| `contact users get` | `contact +get-user` |
| `doc documents get` | `docs +fetch --doc` |
| `drive files search` | `docs +search` (docs/wiki) or `drive +search` (drive) |
| `wiki nodes search` | `docs +search` (wiki results included) |
| `calendar events list` | `calendar +agenda` (verify with `--help`) |

**Mitigation:** run `lark-cli <domain> --help` before a scouting task, and treat the mapping above as a starting point, not a contract.

## 2. `lark-cli` not on PATH

**Symptom:** `lark-cli: command not found` even though it is installed.

**Cause:** npm global installs may land in `~/.npm-global/bin`, which is not always on the shell PATH.

**Mitigation:**

```bash
export PATH="$HOME/.npm-global/bin:$PATH"
```

or invoke `~/.npm-global/bin/lark-cli` directly. The preflight script checks both.

## 3. Same-name ambiguity

**Symptom:** a name search returns many people with the same name; document search returns namesakes.

**Mitigation:**

- Resolve to `open_id` first.
- Prefer exact `open_id` matches in document mentions; do not rely on plain-text name hits.
- Show department / email / `open_id` when asking the user to choose.
- Use `--exclude-external-users` for internal scouting.
- State that a namesake was excluded; do not silently merge records.

## 4. Department scouting is not a first-class target

**Symptom:** a user asks to scout a department; the prompt only defines group and person targets. The agent improvises, often hitting missing scopes on department APIs.

**Mitigation:**

- Treat department scouting as best-effort.
- Use chat search + member hints + visible org maps first.
- Do not promise a complete roster unless the account has explicit department read access.
- If department APIs are unavailable, say so and fall back to the groups/people the user can see.

## 5. HR fields are usually unavailable

The contact search API exposes name, department, email, `open_id`, and status. It usually does **not** expose:

- hire date / tenure
- job level
- performance
- reporting line beyond what is visible in org maps

Do not promise these. If the user needs them, point to HR / People systems with proper access.

## 6. Sheets are not documents

`docs +fetch` does not accept a sheet URL. Route spreadsheets to the sheets domain:

```bash
lark-cli sheets +cells-get --spreadsheet-token '<token>' --sheet-id '<id>' --range 'A1:H10'
lark-cli sheets +cells-search --spreadsheet-token '<token>' --sheet-name '<name>' --find '<term>'
```

## 7. Document owner lookup

`drive +inspect` returns type/token/title but not always the owner. For owner / last editor / timestamps, use the metadata endpoint:

```bash
lark-cli drive metas batch_query \
  --data '{"request_docs":[{"doc_token":"<token>","doc_type":"docx"}],"with_url":true}' --format json
```

## 8. Message search coverage

`im +messages-search --sender` and `im +chat-search --member-ids` only cover chats visible to the current account. A person with zero message hits may still have a rich document footprint.

**Mitigation:** combine messages, group memberships, document creation/editing, and org maps. Label “no footprint found” as a limitation, not a conclusion.

## 9. Output shape inconsistency

Different commands return different envelopes:

- `im +chat-messages-list` → `data.messages`
- `im +chat-search` → `data.chats`
- some search commands → `data.items`
- `docs +search` → `data.results` plus a nested `page_token`
- every response includes a `_notice` block

**Mitigation:** inspect the first record; ignore `_notice`; normalize to a local structure before analysis.

## 10. Pagination progress lines break JSON parsing

`--page-all` may print a progress line such as `[page 1] fetching...` to stderr. If you write both stdout and stderr to the same file (`> out.json 2>&1`), the file is no longer valid JSON.

**Mitigation:**

- Keep stderr separate: `> out.json` (not `2>&1`).
- Or strip leading non-JSON lines before `json.loads`.
- Or use `--page-limit` and parse each page separately.

## 11. Pagination limits

Typical maxima observed:

- `im +chat-messages-list`: page size 50; `--page-limit 100` is allowed (≈ 5,000 messages).
- `im +messages-search`: page size 50; **hard max 40 pages** (≈ 2,000 messages per query). Use 40, not 100.
- `docs +search`: page size 20; page-token loop.
- `contact +search-user`: page size 30; no auto-pagination.

`--page-all` has a default page limit; set it explicitly when you need more. Check `has_more` / `page_token` / truncation and record the actual count, time coverage, and stop reason. Do not assume “page-all = unlimited”.

## 12. Read-only vs write contradiction (fixed in this repo)

Older prompts said “read-only” but then offered to create a Feishu document. That is a write. This repo keeps output local (Markdown / JSON / optional HTML) and treats any Feishu write as a separate, explicit workflow.

## 13. “No access logs” overclaim (fixed in this repo)

Read APIs generally do not send notifications, but platform-side audit logs may still exist. This repo says “low interference”, not “invisible”.

## 14. MCP config scanning (fixed in this repo)

Older prompts told the agent to read MCP config files such as `settings.json`, `mcp.json`, or `~/.config`. Those files can contain environment secrets. This repo uses the runtime tool list instead and explicitly says not to dump config contents.

## 15. Over-asking (fixed in this repo)

Older prompts asked five questions on every run. This repo asks only for missing information and uses sensible defaults.

## 16. Privacy of historical reports

Older reports sometimes included raw emails, `open_id`s, `chat_id`s, and personal details. This repo:

- redacts identifiers by default
- separates facts, inference, and unknowns
- advises keeping reports local and out of Git

## 17. Recommended test checklist

Before publishing a change:

1. `bash scripts/preflight.sh`
2. Resolve a group by name and by `chat_id`.
3. Resolve a person by name and by `open_id`.
4. Pull a small message window and normalize the envelope.
5. Fetch one document by outline and one by keyword.
6. Inspect one sheet if the workflow touches sheets.
7. Verify that no write command is called.
8. Grep the repo for names, emails, IDs, and tokens.
