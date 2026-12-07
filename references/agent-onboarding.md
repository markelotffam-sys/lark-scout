# Agent onboarding

Use this when another AI agent is asked to install or operate Lark Scout on a new machine.

## Decision tree

```text
Is this Claude Code?
├─ yes → install commands/scout.md → /scout
│        (bash scripts/agent-bootstrap.sh)
└─ no
   ├─ OpenCode / Crush / Cursor / Windsurf / ChatGPT
   │   → use SKILL.md as system prompt / rules
   └─ cloud skill or plugin platform
       ├─ skills only → install SKILL.md → trigger = name (default lark-scout)
       └─ plugins with commands → install repo → /scout from commands/scout.md
```

If the environment is unknown, use `SKILL.md` as a prompt first. Tell the user that `/scout` requires a local command install.

## Minimal install runbook

1. Clone or download the repo.
2. Claude Code `/scout` only: run:
   ```bash
   bash scripts/agent-bootstrap.sh
   ```
   For a Claude Code skill (`/lark-scout`), use `bash scripts/install-skill.sh` instead.
3. If `lark-cli` is missing, tell the user:
   ```bash
   npx @larksuite/cli@latest install
   ```
4. Ask the user to authenticate (do not do it for them):
   ```bash
   lark-cli config init --new
   lark-cli auth login
   ```
5. Verify:
   ```bash
   bash scripts/preflight.sh
   ```
6. Smoke test with a target the user provides; do not collect data without a target.
7. Trigger `/scout` (Claude Code) or use `SKILL.md` as a prompt.

## What to tell the user after install

Use a short, concrete handoff:

- where the command was installed
- how to trigger it
- that `lark-cli` must be authenticated
- that the tool is read-only
- what to do if a permission is denied

Do not paste scopes, tokens, or full auth output.

## Environment detection hints

- `~/.claude/commands` exists or `claude` is on PATH → likely Claude Code.
- `~/.opencode.json` exists → OpenCode.
- `~/.cursor/mcp.json` exists → Cursor.
- A cloud platform with a skill registry → follow its install UI; do not assume a local filesystem.

Do not read MCP config contents to detect tools; use the runtime tool list.

## Degradation

- No `lark-cli`, no MCP → cannot read; stop and give install guidance.
- `lark-cli` present but unauthenticated → if a read-only Feishu MCP is available, prefer the MCP fallback; otherwise ask the user to log in. Do not run auth commands.
- Missing scope → skip the phase, record it under `risks_and_gaps`.
- Missing command → check `lark-cli <domain> --help` once; adapt.
- No message history → use chat info + members + docs; label the gap.

## Do not

- Do not run auth flows or paste credentials.
- Do not call write commands.
- Do not claim `/scout` exists just because the repo is cloned.
- Do not promise a complete department roster without department read access.
- Do not treat zero message hits as proof of no activity.
