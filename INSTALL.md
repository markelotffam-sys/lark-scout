# Install Lark Scout

Lark Scout is a read-only Feishu / Lark scouting prompt. The repository is the content; the `/scout` trigger is a local command registration.

## Quick start (Claude Code)

```bash
git clone <repo-url> lark-scout
cd lark-scout
bash scripts/agent-bootstrap.sh
```

Then the **user** runs the interactive auth steps:

```bash
# user-run only; agents must not run these automatically
lark-cli config init --new
lark-cli auth login
bash scripts/preflight.sh
```

Trigger:

```text
/scout 调研群 <group_name_or_chat_id>，最近 30 天
/scout 调研 <person_name_or_open_id>，最近 90 天
```

The bootstrap script:

- detects `lark-cli` (including `~/.npm-global/bin`)
- copies `commands/scout.md` to `~/.claude/commands/scout.md`
- backs up an existing command file
- prints the next steps

It does **not** authenticate, read credentials, or write to Feishu.

## Install matrix

| Environment | What to install | Trigger |
|---|---|---|
| Claude Code | `commands/scout.md` → `~/.claude/commands/scout.md` | `/scout` |
| Claude Code skill | `SKILL.md` + `references/` + `templates/` → `~/.claude/skills/lark-scout/` | `/lark-scout` or auto |
| OpenCode / Crush | `SKILL.md` in the commands dir or as system prompt | tool-dependent |
| Cursor / Windsurf | `SKILL.md` as rules / system prompt | tool-dependent |
| ChatGPT / Claude Web | paste `SKILL.md` | prompt-based |
| Cloud skill platform | install `SKILL.md` | skill name (`lark-scout`) |
| Cloud plugin platform | install repo with `commands/scout.md` | `/scout` |

## Requirements

- `lark-cli` (larksuite/cli) or a Feishu/Lark MCP server with read tools
- Node.js >= 18 for `lark-cli`
- a Feishu/Lark account that can already access the target data

See `references/dependencies.md` and `references/authentication.md`.

## Verify

```bash
bash scripts/preflight.sh
```

Expected checks:

```text
auth: ready (user identity + available token; full status not printed)
ok: im +chat-search
ok: im +chat-messages-list
ok: im +chat-members-list
ok: im chats get
ok: contact +search-user
ok: docs +search
ok: docs +fetch
ok: drive +inspect
ok: drive metas batch_query
```

`tokenStatus` may be `ready`, `valid`, or `needs_refresh`; the CLI refreshes on demand. Explicit `expired` / `invalid` / `revoked` states are treated as not ready.

## Why a GitHub URL alone is not enough

A GitHub URL gives another machine the files. It does not:

- create `~/.claude/commands/scout.md`
- register a slash command
- install `lark-cli`
- authenticate the Feishu account

That is why the bootstrap step exists.

## Install as a skill

```bash
bash scripts/install-skill.sh
```

Trigger: `/lark-scout`. This installs `SKILL.md` plus `references/` and `templates/`.

## Uninstall

Command:

```bash
rm ~/.claude/commands/scout.md
```

Skill:

```bash
rm -rf ~/.claude/skills/lark-scout
```

If you want to restore the previous command, use the `.bak.*` file created by the bootstrap script.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `lark-cli: command not found` | `export PATH="$HOME/.npm-global/bin:$PATH"` |
| `missing_scope` | Skip the phase; report it; do not elevate identity |
| `unknown subcommand` | Check `lark-cli <domain> --help` once |
| JSON parse error | Keep `--page-all` progress lines out of the JSON file |
| Sheet URL rejected | Use `lark-cli sheets +cells-get` / `+cells-search` |
| No `/scout` after install | Confirm `~/.claude/commands/scout.md` exists and restart the session |

For agent-oriented instructions, see `AGENTS.md`.
