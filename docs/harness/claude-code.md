# 在 Claude Code 中使用 pstack

pstack 技能采用 Cursor 的名称。在 Claude Code 中，每个会话先读一次本文件，再按下表映射技能中的各个 Cursor 名称。`<pstack>` 指包含 `skills/` 和 `docs/` 的文件夹。若表中没有某个 Cursor 字段，就省略该字段并说明。切勿传入工具架构不接受的字段或值。

## 工具

| Cursor | Claude Code |
| --- | --- |
| `Task` | `Agent` |
| `AskQuestion` | `AskUserQuestion`。`-p` 模式下没有此工具，改为用纯文本提问。 |
| 打开待办清单，或将步骤复制到待办工具 | 会话提供 `TodoWrite` 时使用它。否则在回复中列出清单，并在每个阶段更新。 |
| 运行另一项 pstack 技能（`/name` 或“**name** 技能”） | 用 `Read` 读取 `<pstack>/skills/<name>/SKILL.md` 并按其中的说明操作。`Skill` 工具会拒绝大多数 pstack 技能。告诉用户如何输入时，写成 `/pstack:<name>`。 |
| `Grep`、`Glob` | 会话中没有 `Grep` 或 `Glob` 时，通过 `Bash` 运行 `rg`。 |

## 子代理字段

| Cursor | Claude Code |
| --- | --- |
| `subagent_type: generalPurpose` | `subagent_type: "general-purpose"` |
| `poteto-agent`, `comment-sicko` | `pstack:poteto-agent`, `pstack:comment-sicko` |
| `poteto-agent` 文件中的 `model:` 行 | 其中是 Cursor 模型标识符。每次调用 `Agent` 启动 `pstack:poteto-agent` 时，都要按下方模型表映射并传入 `model` 和 `effort`，防止原标识符被传给 API。 |
| `readonly: true` | `subagent_type: "Explore"`。它仍可使用 `Bash`，因此任务说明中还要写明“不要编辑文件”，事后检查 `git status`。 |
| `readonly: false` | `general-purpose`。它会保留本次会话的 MCP 服务器。 |
| `environment: "cloud"` | `isolation: "worktree"`。注明执行者要检出的分支或提交。 |
| `environment: "local"` | 省略。 |
| `cloud_base_branch: <b>` | 告诉执行者先检出 `<b>`。 |
| `run_in_background: true` | 省略。子代理默认在后台运行，完成后会通知你。 |
| `resume` | 启动一个新智能体，将先前的结果粘贴到其任务说明中。 |
| `file_attachments` | 在任务说明中列出路径。 |

## 模型

| Cursor | Claude Code |
| --- | --- |
| `claude-<family>-<version>-<effort>[-fast]`，例如 `claude-opus-5-5-xhigh` | `model: "opus"` 和 `effort: "xhigh"`。`model` 只接受 `opus`、`sonnet`、`haiku`、`fable`。去掉 `-fast`。 |
| `gemini-*` 或其他非 Claude 模型标识符 | 省略 `model`，让智能体使用当前会话的模型，并说明这一点。 |
| `auto` 或 `inherit-parent` | 省略 `model`。 |
| `pstack-models.mdc` 规则，`~/.cursor/rules/pstack-models.mdc` | `~/.claude/rules/pstack-models.md`。Claude Code 每次新建会话都会加载该文件，所以角色配置行已经在上下文中。若没有，读取该文件。若文件或对应角色行缺失，使用技能默认的模型标识符。 |
| 角色配置值 `<model> <effort>`，例如 `opus high` | `model: "opus"` 和 `effort: "high"`。 |

## setup-pstack

Claude Code 会将 `~/.claude/rules/` 下的每个 `.md` 文件加载到新会话中，因此 `setup-pstack` 将规则写在这里。按原步骤执行，并作以下调整：

- 检测。可检测模型是 `Agent` 工具架构列出的 `model` 取值，分别搭配允许的 `effort` 取值。实际模型写成 `<model> <effort>`，例如 `opus xhigh`。推理强度是最后一个词，因此预算步骤仍按原样执行。
- 默认值。按上表转换默认标识符：`claude-opus-5-5-xhigh-fast` 对应 `opus xhigh`，`claude-opus-5-5-high-fast` 对应 `opus high`，`claude-fable-5-2-high` 对应 `fable high`，`gemini-4-neon-xhigh` 对应 `inherit-parent`。
- 写入。写入 `~/.claude/rules/pstack-models.md`，不带前置元数据，依次写入注释行、`# budget` 行，再按第 5 步为每个角色写一行。覆盖整个文件。绝不将角色行写入 `CLAUDE.md` 或 `AGENTS.md`。

## 路径

| Cursor | Claude Code |
| --- | --- |
| `.cursor/skills/`, `~/.cursor/skills/` | `.claude/skills/`, `~/.claude/skills/` |
| `~/.cursor/plugins/`, `.cursor-plugin/plugin.json` | `~/.claude/plugins/`, `.claude-plugin/plugin.json` |
| `.cursor/rules/*.mdc`、始终生效的规则 | `CLAUDE.md`，若不存在 `CLAUDE.md` 则用 `AGENTS.md`。Claude Code 从不读取 `.mdc` 文件。模型规则的映射例外，见“模型”。 |
| `https://github.com/cursor/plugins/blob/main/pstack/<path>` | 若文件存在，使用 `<pstack>/<path>`。插件随附技能、`docs/guide/` 和 `README.md`。读取本地副本，绝不在线抓取。用户需要链接时提供 URL。 |
| `~/.cursor/projects/<slug>/agent-transcripts/` 中的会话记录 | `~/.claude/projects/<slug>/<session>.jsonl`。将工作区路径中的每个 `/` 和 `.` 改成 `-` 即得到标识，例如 `/Users/you/proj` 变成 `-Users-you-proj`。该文件夹直属的最新 `.jsonl` 是当前会话。其 `<session>/subagents/` 文件夹存放子代理记录。只读取此工作区的文件夹。 |

## Cursor 专属功能

Claude Code 没有 Cursor Automations、Bugbot、Cursor 云端智能体或内置 PR 工具。若某一步需要其中一项，在回复中单列一行 `Skipped in Claude Code: <step>. <reason>.`，然后继续下一步。不要停下、询问或重试。后续步骤若需要已跳过步骤的产物（例如 URL 或密钥），保留一个占位符，并在该行注明。

| Cursor | Claude Code |
| --- | --- |
| Cursor Automations：例程、`update_state` 例程调用、`api2.cursor.sh/automations` Webhook、例程唤醒和 `SendToUser` 密钥请求 | 跳过并写明上述提示行。 |
| Bugbot | GitHub PR 中的 Bugbot 评论是普通审阅讨论串，按该步骤给出的托管平台命令进行分诊。若 PR 没有 Bugbot 检查或评论，跳过需要启动、等待或配置 Bugbot 的步骤。 |
| Cursor 云端智能体 | 如“子代理字段”所述，将 `environment: "cloud"` 映射为工作树。若步骤依赖云端智能体本身，例如看板状态或专属机器，则跳过。 |
| 内置 PR 工具 | 使用该步骤给出的托管平台命令，例如 `gh pr create`。这不算跳过，无须写提示行。 |
