# Lark Scout

一个**只读**的飞书 / Lark 信息侦察 Skill：给定一个群聊或人物，收集当前账号本来就能访问的消息、成员、文档与公开资料，输出结构化的关系图、话题趋势、氛围判断和沟通建议。

> 本仓库只包含提示词、依赖说明和模板。
> **不包含**任何真实群聊、人员、文档、令牌、App ID、Cookie 或授权信息；也不附带真实侦察样例。

## 它是什么

- 一个可移植的 AI Skill / 斜杠命令，适用于 Claude Code、OpenCode、Cursor、Windsurf、ChatGPT 等。
- 默认通过 [`larksuite/cli`](https://github.com/larksuite/cli)（`lark-cli`）读取数据。
- 也可以对接任意具备只读工具的飞书 / Lark MCP Server。
- 输出 Markdown 报告 + 结构化 JSON；可选输出本地 HTML。

## 它不是什么

- 不是权限绕过工具。只能读取当前登录账号本来就能读取的数据。
- 不是监控 / 爬虫 / 批量导出工具。默认限制时间范围、消息量和文档量。
- 不会发消息、建文档、改状态，也不会调用任何写接口。
- 不承诺“平台无感知”。只读接口通常不会触发通知，但平台侧仍可能有访问日志。

## 核心特性

- **只读 allowlist**：只调用读接口，明确拒绝 send / create / update / delete。
- **权限边界**：遇到无权限数据直接跳过并报告，不尝试绕过。
- **低干扰**：不主动发消息、不触发已读回执、不下载附件（除非用户明确要求）。
- **可降级**：没有 lark-cli 时自动探测飞书 MCP；缺少消息历史时降级为群信息 + 成员 + 文档。
- **可解释**：结论区分“事实 / 推断 / 置信度”，不把猜测写成定论。
- **隐私优先**：报告默认脱敏邮箱、手机号、open_id 等标识；本地报告不入库。
- **前史回溯**：支持用“创建者过滤 + 文档提及 + 组织地图 + 群成员关系”交叉还原一个人的前团队/前职责。
- **已知问题**：`references/known-issues.md` 记录了命令漂移、PATH、同名歧义、权限边界等踩坑点。

## 依赖

| 依赖 | 是否必需 | 说明 |
|---|---|---|
| `lark-cli`（larksuite/cli） | 推荐 | 参考实现的读取层；需要用户身份登录 |
| Node.js >= 18 | 使用 lark-cli 时必需 | `npx` / npm 全局安装 |
| 飞书 / Lark 账号 | 必需 | 只能读取该账号可见的数据 |
| 飞书 / Lark MCP Server | 可选 | 任意具备只读工具的 MCP 均可；运行时发现工具 |
| `jq` | 可选 | 仅用于 shell 层过滤 JSON，不是必需 |

安装 `lark-cli`：

```bash
npx @larksuite/cli@latest install
# 以下三条由用户本人在终端手动执行；agent 不应自动运行
lark-cli config init --new
lark-cli auth login
lark-cli auth status
```

如果 `lark-cli` 不在 PATH 上，常见位置是 `~/.npm-global/bin/lark-cli`，可临时：

```bash
export PATH="$HOME/.npm-global/bin:$PATH"
```

## 给别的 AI / 另一台电脑

先把仓库克隆下来，然后运行：

```bash
bash scripts/agent-bootstrap.sh
```

这个脚本会：

- 检测 `lark-cli`（包括 `~/.npm-global/bin`）
- 把 `commands/scout.md` 安装到 `~/.claude/commands/scout.md`
- 自动备份旧命令
- 打印认证、验证和触发步骤

它不会自动登录、不会读取凭据、不会写飞书。

给 AI Agent 的完整安装/操作说明见 [`AGENTS.md`](AGENTS.md) 和 [`INSTALL.md`](INSTALL.md)。

重要：**GitHub 仓库地址本身不等于安装。** 另一台电脑要得到 `/scout`，必须有本地 command 注册；否则只能把 `SKILL.md` 当提示词手动使用。

## 安装

### Claude Code：斜杠命令

```bash
git clone <this-repo> lark-scout
bash lark-scout/scripts/agent-bootstrap.sh
```

脚本会自动备份旧的 `scout.md`，然后安装新版本；触发方式仍然是 `/scout`。允许 `~/.claude/commands` 目录本身是 dotfiles 管理的软链，但会拒绝目标 `scout.md` 本身是软链。

也可以手动复制：

```bash
mkdir -p ~/.claude/commands
cp lark-scout/commands/scout.md ~/.claude/commands/scout.md
```

### Claude Code：Skill

```bash
bash lark-scout/scripts/install-skill.sh
```

触发方式是 **`/lark-scout`**（skill 名称），不是 `/scout`。如果你要 `/scout`，用上面的 command 安装。

手动安装时也要复制目录内容，避免重复安装形成 `references/references`：

```bash
mkdir -p ~/.claude/skills/lark-scout/references ~/.claude/skills/lark-scout/templates
cp lark-scout/SKILL.md ~/.claude/skills/lark-scout/SKILL.md
cp -R lark-scout/references/. ~/.claude/skills/lark-scout/references/
cp -R lark-scout/templates/. ~/.claude/skills/lark-scout/templates/
```

### 其他工具

- **OpenCode / Crush**：把 `SKILL.md` 放进对应 commands 目录，或直接作为 system prompt。
- **Cursor / Windsurf**：把 `SKILL.md` 作为 system prompt / rules。
- **ChatGPT / Claude Web**：直接粘贴 `SKILL.md`。
- **任何支持 system prompt 的工具**：直接使用 `SKILL.md`。

## 使用

Claude Code command 安装（`/scout`）：

```text
/scout 调研群 <群名或 chat_id>，最近 30 天，包含文档
/scout 调研 <姓名或 open_id>，最近 90 天，不需要日程
```

Claude Code skill 安装（`/lark-scout`）：

```text
/lark-scout 调研群 <群名或 chat_id>，最近 30 天，包含文档
/lark-scout 调研 <姓名或 open_id>，最近 90 天，不需要日程
```

首次使用建议先运行：

```bash
bash scripts/preflight.sh
```

它会检查 `lark-cli`、用户身份（`whoami` 的 `identity=user` + `available=true`）和 9 个关键只读命令，不会读取或打印任何令牌。

## 工作方式

1. **Preflight**：探测 lark-cli / MCP，确认只读能力与认证状态。
2. **目标确认**：只询问缺失信息；默认群聊、最近 30 天、包含文档摘要、不含日程/审批。
3. **采集**：群信息、成员、消息、人物扩展、关联文档；严格限制范围。
4. **分析**：关系网络、话题趋势、氛围信号、沟通策略。
5. **输出**：对话摘要 + Markdown 报告 + JSON；可选本地 HTML。
6. **清理**：提醒用户本地报告的敏感性；不把报告提交到仓库。

## 目录结构

```text
lark-scout/
├── SKILL.md                     # Skill 主提示词（可移植）
├── commands/scout.md            # Claude Code 斜杠命令版本
├── AGENTS.md                    # 给 AI Agent 的安装/操作说明
├── INSTALL.md                   # 人类安装矩阵与排错
├── references/
│   ├── dependencies.md          # 依赖与安装
│   ├── authentication.md        # 认证与权限边界
│   ├── capabilities.md          # lark-cli 能力映射与命令
│   ├── mcp-mapping.md           # 对接任意飞书 MCP 的方法
│   ├── agent-onboarding.md      # 环境判断与降级流程
│   ├── report-format.md         # 报告与 JSON 字段说明
│   ├── known-issues.md          # 命令漂移、PATH、同名歧义等已知问题
│   └── responsible-use.md       # 合规与隐私边界
├── scripts/preflight.sh         # 本地只读依赖检查
├── scripts/agent-bootstrap.sh   # 一键安装 /scout（安全默认）
├── scripts/install-claude-code.sh # 兼容旧用法；安装 /scout
├── scripts/install-skill.sh     # 安装 skill（触发 /lark-scout）
├── templates/report-outline.md  # 空白报告模板（无真实数据）
├── LICENSE
└── .gitignore
```

## 安全与合规

- 仅用于你有权访问的工作数据；不要用于骚扰、跟踪或未授权的人肉搜索。
- 不要绕过权限、不要猜测 token、不要把凭据粘贴到对话或提交到仓库。
- 报告默认脱敏；原始消息摘录应尽量少、按需引用。
- 本地报告可能包含敏感信息，请勿提交到 Git，也不要随意外发。
- 使用前请确认符合你所在组织的安全、隐私与数据使用政策。

详见 [`references/responsible-use.md`](references/responsible-use.md)。

## 已知限制

- 只读接口的覆盖范围取决于账号权限和租户策略；无权限数据会被跳过。
- 消息检索通常只覆盖当前账号可见的会话；不同 CLI / MCP 版本的命令名可能变化。
- “员工档案 / 入职日期 / 职级”等字段通常需要额外 HR 权限，本 Skill 不假设可读。
- 不保证平台侧没有访问日志；不要把它当作“隐身模式”。

## License

MIT。见 [`LICENSE`](LICENSE)。
