# Known issues and design notes

This file records usage-derived issues without including any real chat, person, or credential data.

## Review follow-up (2026-12-07)
## Neon review follow-up (2026-12-07)
## GPT second review follow-up (2026-12-07)

A follow-up review of `a3bb516` found 2 P2 items. This repository now addresses them:

- Read-only allowlist vs raw API: `lark-cli api` is now disabled entirely; typed `drive metas batch_query` is the only metadata path. This removes the “Risk: write exception” contradiction.
- Backup failure propagation: `backup_file` now checks `mktemp` and `cp`; if either fails, it returns non-zero and the caller refuses to overwrite the target.
- The preflight comment now says it only runs read-only `auth status` / `whoami`, not login/init.


A second external review found 1 P0, 4 P1, 5 P2, and 2 P3 items. This repository now addresses them:

- P0: shell-injection and indirect-prompt-injection rules; external values validated (`oc_`/`ou_`/`om_`, Feishu domains) and safely quoted.
- P1: `lark-cli api` is disabled; typed metadata uses `drive metas batch_query`. Member list prefers `im +chat-members-list`, raw fallback uses `--params`. Preflight propagates failures; HTML output escapes data and sets CSP.
- P2: sheets/diagnostics added to the allowlist; message examples use a 100-page budget; install scripts reject empty/self/symlink targets, use unique backups, and delegate legacy logic; README/INSTALL/AGENTS trigger names aligned; `commands/scout.md` drift fixed; template order aligned with report-format.
- P3: `data.chats` added to envelope notes; HOME guards added; default report path `reports/`; local HTML report patterns gitignored.


An external review of commit `736d61b` found 1 P1 and 9 P2 items. This repository now addresses them:

- P1: untrusted-content instruction isolation in `SKILL.md`, `commands/scout.md`, `AGENTS.md`, and `references/responsible-use.md`.
- Approval example uses `--instance-code`.
- Metadata example uses typed `lark-cli drive metas batch_query` (Risk: read).
- Version baseline documented (`1.0.100`, with feature minimums).
- Pagination examples include explicit `--page-limit`; budget/truncation semantics documented.
- Auth guidance is user-run only; agents stop when not authenticated.
- `scripts/preflight.sh` propagates auth/core-command failures via exit code.
- Skill install uses `scripts/install-skill.sh` and copies directory contents, avoiding nested `references/references`.
- README skill path documents `/lark-scout` and separates it from `/scout`.
- Backup names use `mktemp`; identical installs are skipped.
- `.gitignore` covers `*.bak`, `*.bak.*`, `*.log`, and `config.json`.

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
| `im chat-members list` | `im chat.members get` or `im +chat-members-list` |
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
lark-cli sheets +cells-get --spreadsheet-token <token> --sheet-id <id> --range A1:H10
lark-cli sheets +cells-search --spreadsheet-token <token> --sheet-name "<name>" --find "<term>"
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

- `im +chat-messages-list`: page size 50
- `docs +search`: page size 20
- `contact +search-user`: page size 30

`--page-all` has a default page limit; set it explicitly when you need more. Do not assume “page-all = unlimited”.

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
