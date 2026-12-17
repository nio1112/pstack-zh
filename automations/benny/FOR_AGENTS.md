# benny 自动化需求

## 我想自动化的工作

我希望两个 Cursor 自动化任务在同一个 Slack 问题频道中协作。

### 任务 1：分诊问题报告

- 触发：有人在配置的 Slack 来源频道发布新的顶层报告时，从该报告开始处理，并保存原讨论串的定位信息。
- 行为：阅读讨论串和附件，将报告归为缺陷或性能问题、功能请求、提问或反馈、需转交其他渠道这几类。分派前先追查可能负责的系统层。
- 问题跟踪：在配置的问题跟踪系统中查重。有把握确认重复的就更新已有工单，只有确定是全新缺陷才创建工单。
- 工具：Slack 讨论串的读取与回复权限、已配置的问题跟踪系统集成、可选的分派表。
- 结果：在来源讨论串中回复且仅回复一次，给出简短判断，并附上 `[benny:bug]`、`[benny:performance]` 或 `[benny:other]` 之一。缺陷或性能标记可以附带工单 URL。
- 边界：此任务绝不能在来源频道新发顶层消息。

### 任务 2：复现并修复已确认的缺陷

- 触发：以同一条新顶层报告为起点，或采用设置时选择的其他受支持的触发器，然后在原讨论串等待可信的分诊标记。
- 前置检查：已有明确修复负责人时停止。若某个现有拉取请求或已合并的提交可能修复了此问题，就验证它，不要另做一份竞争性修改。
- 行为：使用配置的操控适配器和功能映射，通过真实界面将报告中的准确症状复现两次，并留存截图、视频和只读状态交叉核验结果。
- 修复：已有拉取请求只做验证，不在其上另写修改。确认复现后，可以尝试一次范围有限的根因修复；测试成本低时使用 TDD；对受影响范围做冒烟检查。仅在修复前后证据都通过验证时创建草稿拉取请求。
- 工具：Slack 讨论串的读取与回复权限、仓库及历史记录的访问权限、草稿拉取请求的创建权限、已配置的问题跟踪系统及操控适配器。
- 结果：在来源讨论串或可选的运维讨论串中提供证据和经核实的结果；可附加草稿拉取请求。进展更新应简洁。
- 边界：此任务绝不能在来源频道新发顶层消息。

### 共用规则

- 在整个运行过程中，来源频道和讨论串根消息的定位信息都不可变更。
- 工具型和调试型机器人的消息只能作为证据，不表示已委派工作或已有修复负责人。
- 可以让子代理协助，但不得让它们向 Slack 发消息，也不得把 Slack 凭据交给它们。
- 将完整工具包提交到目标仓库的 `.cursor/automations/benny/`。其中的 `SKILL.md` 是供自动化任务直接读取的操作说明，不是已注册的插件技能。
- 通过目标仓库已提交的 `.cursor/settings.json` 启用 pstack，仅用于提供 `why`、`tdd`、`unslop` 和必需的原则技能等共享依赖。
- 每个正式运行的自动化提示词都要直接读取已提交的相应操作文件。不要使用插件缓存路径、复制的片段或斜杠技能发现机制。
- 将用户自己的配置、功能映射、分派表和密钥放在 `.cursor/automations/benny/` 之外，防止更新工具包时被覆盖。
- 频道定位信息、问题跟踪系统的访问权限、操控适配器或功能映射只要缺失或存疑，两个任务都应停止，不能冒险继续。
- 只可创建草稿拉取请求，禁止合并或部署。

### 我的配置

- Slack 来源频道：`<channel>`
- 可选运维频道：`<channel or none>`
- 仓库及默认分支：`<repo>`、`<branch>`
- 问题跟踪系统（类型、团队、项目、标签、受理状态）：`<type, team, project, labels, intake status>`
- 分派表：`<path or none>`
- 分诊身份：`<slack identity>`
- 操控技能：`<configured skill or adapter>`
- 功能映射（同一仓库中工具包之外的已提交路径，或待转述的行为）：`<committed same-repo path outside the copied pack, or behavior to paraphrase>`
- 模型（分诊、复现、编写代码、审阅媒体）：`<triage, reproduce, code, media review>`
- 状态表情符号字符串（已阅、复现中、已复现、受阻、修复中、失败、已创建拉取请求）：`<seen, reproducing, reproduced, blocked, fixing, failed, pull request opened>`
- 预算（轮询、等待判定、跟进、复现、驳回、修复）：`<polling, verdict wait, follow-up, repro, rejection, fix>`
- 可选的机器人令牌权限（无、文件下载或允许运维状态编辑）：`<none, file download, or editable operations status>`

从 [`configuration.example.yaml`](./templates/configuration.example.yaml) 和 [`feature-map.example.md`](./skills/reproduce-and-fix-issues/references/feature-map.example.md) 开始。复制到本工具包之外再填写，例如放在 `.cursor/benny/` 下。密钥值应存放在密钥管理器或环境变量中。

## 给智能体的说明

用户让 Cursor 读取本文件，便是进入设置流程。不要搜索或调用经技能发现机制找到的 benny 斜杠技能。

1. 询问要在哪个仓库运行自动化任务。
2. 将此 `FOR_AGENTS.md` 所在的目录视为源工具包。
3. 将整个源工具包合入 `<target-repository>/.cursor/automations/benny/`。
4. 保留所有仅在目标端存在的文件。绝不删除无关文件，也不覆盖用户自己的配置、功能映射或分派表。
5. 如果源工具包管理的路径下已有不同内容的目标文件，检查差异，合并时不得丢弃本地修改。若无法判断归属，先停下询问，不能擅自替换。
6. 核实目标仓库中存在已复制的 `FOR_AGENTS.md` 和 `skills/setup-benny/SKILL.md`。
7. 直接读取并遵循目标仓库中的 `.cursor/automations/benny/skills/setup-benny/SKILL.md`。

请将下列配置项合入目标仓库的 `.cursor/settings.json`：

```json
{
	"plugins": {
		"pstack": { "enabled": true }
	}
}
```

保留所有无关设置及插件。已有文件使用 JSONC 时，保留注释并确保 JSONC 语法有效。

请从目标仓库根目录启动一个全新的智能体来验证。确认在项目范围内可以解析 pstack 的 `why`、`tdd`、`unslop` 以及 benny 使用的原则技能。当前会话加载的技能和用户级安装均不算数。

如果项目级插件不可用，或有任一共享依赖无法解析，停下并说明原因。不要把 `.cursor/automations/benny/skills/` 加入插件清单，也不要期待这些文件出现在斜杠技能列表中。

告知我在启用任一自动化任务之前，必须先提交 `.cursor/settings.json`、`.cursor/automations/benny/` 和引用的所有不含密钥的配置。在我明确提出要求前，不得创建或更新自动化任务。

首次创建时，分诊与复现修复各调用一次内置的 `/automate`。先完成第一个自动化任务的草稿审阅、批准、就绪检查和 Automations 编辑器交接，再开始第二个。

用自己的话将以上需求与填好的配置写入各自的草稿。分诊提示词必须读取并遵循 `.cursor/automations/benny/skills/triage-issue-reports/SKILL.md`。复现提示词必须读取并遵循 `.cursor/automations/benny/skills/reproduce-and-fix-issues/SKILL.md`。先由 `/automate` 确认这些文件已提交到运行相应自动化任务的仓库，之后才能使用这些仓库相对路径。

对于已有的自动化任务，不要使用 `/automate` 检查或更新。验证配置后，按复制过来的设置文件中的简明字段清单，让我在每个自动化任务自己的编辑器中直接修改。不要重复创建。
