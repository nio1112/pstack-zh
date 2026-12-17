---
name: poteto-help
description: 指导用户完成 pstack 设置、使用 /poteto-mode，并为任务选择合适的技能、操作手册或原则。输入 /poteto-help 并附上问题即可。
disable-model-invocation: true
---

# Poteto help

回答用户关于 pstack 的问题，给出一条他们可以直接发送的提示词，并链接到答案所依据的文件。用户只是来求助时，不要直接开工。他们问的是怎么做，而运行 pstack 确实会消耗 token，所以让他们自行发送提示词。

如果消息是在要求执行工作，例如「用 pstack 修复这个缺陷」，就不属于求助问题。阅读 [`poteto-mode`](../poteto-mode/SKILL.md)，按它的规范完成任务，并提一句使用自定义模式（Custom Mode）可以让它持续生效。

本文件把各类问题对应到提供答案的技能和指南页面。细节以对应文件为准。引用前先读你选中的文件，与本索引不一致时信任该文件。这里的链接指向已安装的插件，用户不一定能打开；给用户提供公开版本，地址为 `https://github.com/cursor/plugins/blob/main/pstack/` 加上文件路径。

## 弄清用户需要什么

根据消息和上下文推断需求。若用户已指明场景，如「哪个技能可以评审 PR？」，直接跳到相应章节。若仍不清楚，提一个包含下列选项的选择题，然后只回答用户选中的部分：

- 安装和设置
- 用 `/poteto-mode` 启动任务
- 按场景选择技能
- 排查执行出错的原因
- 按自己的需要定制 pstack

检查可能改变答案的状态，只有确实影响答案时才提及：

- 没有 `~/.cursor/rules/pstack-models.mdc`，说明这位用户还没运行过 `/setup-pstack`，因此每个角色仍使用默认模型。
- 项目中没有 `verify-*` 技能，也没有其他应用驱动工具，说明代理没有脚本化手段来操作应用。若用户问如何证明改动有效，提及 `/create-verification-skill`。
- 项目没有形式化验证技能，说明没有哪项性质在测试可及范围之外得到检查。若问题涉及竞态、不变量或测试很少触及的情况，提及 `/create-formal-verification-skill`。若技能已存在，且覆盖的代码在所记录的最后同步提交之后又有改动，当问题涉及这些代码时，提及 `/maintain-formal-verification-skill`。

若缺少模型规则且这会影响答案，询问用户现在是否要为每个角色选模型并设置推理预算。用户是新手、问题涉及设置或成本，或答案取决于实际运行哪些模型时，这项设置都有影响。每次聊天最多问一次。如果需求也不明确，就把两个问题一起问。给出两个选择：

- 现在：告诉用户输入 `/setup-pstack`，同时回答其问题。
- 稍后：回答问题，并补充一句，在运行 `/setup-pstack` 之前各角色会沿用默认模型。

## 安装和设置

1. 在聊天中用 `/add-plugin pstack` 安装，或从侧边栏的 Customize（自定义）安装。
2. 运行 [`/setup-pstack`](../setup-pstack/SKILL.md)。它会询问推理预算，为每个角色分配模型，并写入一条规则。该规则对新聊天生效。随后，它会分别询问一次是否要为项目生成验证技能和形式化验证技能，若项目已有相应技能则跳过。
3. 用 `/poteto-mode` 开始一项真实任务，写明目标，并给出一个结果可判为通过或失败的检查条件。

安装本身不会改变行为，直到用户调用技能。仅 `/setup-pstack` 会根据用户自然语言自行加载。详见 [README](../../README.md) 和[指南第 1 页](../../docs/guide/01-setup.md)。可依据 [`references/prompting.md`](references/prompting.md)，提议与用户一起写好第一条提示词。

若用户担心成本，说明 token 花在哪里、如何节省。pstack 在子代理和评审组上会额外消耗 token。重新运行 `/setup-pstack`，选较小的预算或更便宜的模型。设为 `auto` 或 `inherit-parent` 的角色会使用当前聊天的模型，聊天使用 Auto 或较便宜模型时，就能节省 token。评审组列表每个条目会启动一个子代理，缩短列表可减少子代理数量。将 `/poteto-mode` 留给需要严谨处理的工作。

pstack 为 Cursor 而设计，也可以在 Claude Code 中安装：先运行 `/plugin marketplace add cursor/plugins`，再运行 `/plugin install pstack@cursor-plugins`。在 Claude Code 中，每条命令都需要 `pstack:` 前缀，例如 `/pstack:poteto-mode`。[Claude Code 适配器](../../docs/harness/claude-code.md) 给出了 Cursor 名称的对应关系。遇到依赖 Bugbot、Automations 等 Cursor 专属功能的步骤，就跳过并用一行说明。

这些技能采用 Agent Skills 格式，所以其他工具也能读取。不过，大多数工作流技能（包括 `/poteto-mode`、`/how` 和 `/teach`）会启动 Cursor 子代理，其中一些还会按角色指定模型。自定义模式和 `/loop` 也属于 Cursor 功能，因此这些部分在其他工具中可能不可用。

## 用 `/poteto-mode` 启动任务

`/poteto-mode` 会为任务匹配一份操作手册，把手册步骤复制到待办清单，再按各步骤的需要运行其他技能。好的提示词会说明目标和完成判据，而不会罗列技能。自行编排顺序容易漏掉或打乱手册原本保留的步骤。帮用户写之前，先读 [`references/prompting.md`](references/prompting.md)。[指南第 2 页](../../docs/guide/02-poteto-mode.md) 有示例。

`/poteto-mode` 能否持续生效，取决于用户如何启动它：

- 在 `/poteto-mode` 上按 Enter，只会把技能附加到一条消息。随着聊天继续，它的影响会逐渐减弱。
- 在 Mac 上按 Option+Enter、Windows 上按 Alt+Enter，或从技能条目选择 Use as Mode（用作模式），即可设为自定义模式。退出该模式之前，每一轮的上下文都会保留它；日常闲聊时则不会介入。
- Cursor 的文档列出 Agents Window（代理窗口）和 CLI 支持自定义模式。在其他地方，每次开始新任务时都先输入 `/poteto-mode`。

谈到这一点时，附上 [Cursor 技能文档](https://cursor.com/docs/skills)。在对话中途说「新任务」（new task），模式就会重新匹配操作手册。`/poteto-mode` 执行手册步骤时，已经会用 `poteto-agent` 来启动子代理。若自行创建的子代理也要采用同样的风格，启动时设置 `subagent_type: "poteto-agent"`。

## 选择技能

默认推荐 `/poteto-mode`，它会在步骤需要时运行大多数其他技能。只有用户想增加或减少某方面的工作，与操作手册默认安排不同时，才直接点名对应技能。推荐前先阅读技能，并给出一条提示词示例。

| 用户想做什么 | 技能 |
|---|---|
| 严谨地完成任何有一定复杂度的任务 | [`/poteto-mode`](../poteto-mode/SKILL.md) |
| 开始前确认代理理解了目标和问题 | [`/in-your-own-words`](../in-your-own-words/SKILL.md) |
| 发送提示词之前加深而非加长它：补上顶尖专业人士会加入的内容、所用原始材料与方法，以及独立核查。只返回提示词，不执行任务 | [`/sharpen`](../sharpen/SKILL.md) |
| 学习描述自己所做项目的专业术语，包括相邻领域的借用词，逐一核查引用来源，并用这些术语改写描述 | [`/reframe`](../reframe/SKILL.md) |
| 了解代码目前如何运作，或新代码该放在哪里 | [`/how`](../how/SKILL.md) |
| 了解代码为什么这样设计，或某个数字从何而来 | [`/why`](../why/SKILL.md) |
| 用通俗的讲解理解一项变更或一个子系统 | [`/teach`](../teach/SKILL.md) |
| 回顾自己最近围绕某个主题所做的工作 | [`/recall`](../recall/SKILL.md) |
| 用平实的文字和小型图示了解本次聊天中自己上条消息以来的变化；列出所有待决定事项，仅凭回复就能判断 | [`/ketchup`](../ketchup/SKILL.md) |
| 像 `/ketchup` 那样了解进展，但通过带字幕的简短幻灯片视频观看，在视频下方以文字列出待决事项 | [`/ketchup-video`](../ketchup-video/SKILL.md) |
| 了解一个小 diff 可能在变更范围之外破坏什么 | [`/blast-radius`](../blast-radius/SKILL.md) |
| 在编写跨越函数边界的代码前，先确定类型和模块结构 | [`/architect`](../architect/SKILL.md) |
| 让多个执行者按同一份任务说明各自尝试，再将长处融入最佳方案 | [`/arena`](../arena/SKILL.md) |
| 用云代理分片并行检查，或让多个执行者竞速 | [`/swarm`](../swarm/SKILL.md) |
| 请不同模型评审 diff，尝试找出会导致失败的情形 | [`/interrogate`](../interrogate/SKILL.md) |
| 有低成本本地测试可用时，先写测试再修复缺陷 | [`/tdd`](../tdd/SKILL.md) |
| 对 `.ts` 或 `.tsx` 的工作应用 TypeScript 规则 | [`/typescript-best-practices`](../typescript-best-practices/SKILL.md) |
| 正式评审前，让没有参与撰写的评审者清理注释 | [`/no-comments`](../no-comments/SKILL.md) |
| 去除文字中明显的 AI 写作痕迹 | [`/unslop`](../unslop/SKILL.md) |
| 按规范编写文档、RFC、README、PR 描述或提交信息 | [`/technical-writing`](../technical-writing/SKILL.md) |
| 用大白话重述上一条回复 | [`/bro`](../bro/SKILL.md) |
| 为代理提供操作应用并证明行为的脚本化手段 | [`/create-verification-skill`](../create-verification-skill/SKILL.md) |
| 让验证技能和功能地图重新与应用实际表现保持一致 | [`/maintain-verification-skill`](../maintain-verification-skill/SKILL.md) |
| 对竞态、不变量或测试很少触及的其他性质做形式化验证 | [`/create-formal-verification-skill`](../create-formal-verification-skill/SKILL.md) |
| 受检代码变化后重新同步形式化验证，并区分失败是验证过时还是代码缺陷 | [`/maintain-formal-verification-skill`](../maintain-formal-verification-skill/SKILL.md) |
| 用 Mermaid 图展示 TLA+ 模型或 Lean 4 证明，以及通往各项规则违例或未证明缺口的最短路径 | [`/statechart`](../statechart/SKILL.md) |
| 在报告性能数字或据此行动之前审查其可靠性 | [`/benchmark-checklist`](../benchmark-checklist/SKILL.md) |
| 执行大型变更、跨模块变更，或一项需要离开一段时间后再回来评审的工作 | [`/figure-it-out`](../figure-it-out/SKILL.md) |
| 执行中保留决策日志，事后复查 | [`/show-me-your-work`](../show-me-your-work/SKILL.md) |
| 为各角色选择模型并设置推理预算 | [`/setup-pstack`](../setup-pstack/SKILL.md) |
| 将自己的工作习惯转化为个人模式技能 | [`/automate-me`](../automate-me/SKILL.md) |
| 将完成一项任务后学到的经验转化为技能修改 | [`/reflect`](../reflect/SKILL.md) |
| 防止代理在本仓库重复犯同样的错误 | [`/correct`](../correct/SKILL.md) |
| 审查面向代理的文字，用代码和检查替代能强制执行的规则，再通过盲法消融评估精简剩余内容 | [`/no-prose`](../no-prose/SKILL.md) |
| 构建一个点击按钮即可通过 webhook 唤醒 Grok Bot 的页面 | [`/make-bot-ui`](../make-bot-ui/SKILL.md) |
| 熟悉 pstack 的用法 | `/poteto-help` |

若与本技能同级的某个技能目录未列入表格，读取它的文件头，根据描述决定何时使用。`principle-*` 目录由下方的原则部分介绍。

容易混淆的选择：

- `/how` 解释代码做什么。`/why` 解释为什么。`/teach` 调用其中一个或两个，再用大白话讲解结果。
- `/arena` 给每位执行者同一份任务说明，整合各自最好的部分。`/swarm` 把工作分片或让多名执行者竞速，最后返回一份报告。
- `/interrogate` 评审 diff 本身。`/blast-radius` 寻找 diff 以外可能发生的破坏，并证明使变更安全的关键事实。
- `/recall` 从近期多次聊天中重建上下文。`/ketchup` 只看本次聊天里用户上一条消息之后的内容。要恢复某次特定聊天或分支，使用 Session pickup（接续会话）操作手册。
- `/figure-it-out` 设计一次严谨的执行流程。Autonomous run（自主执行）操作手册则推动一项任务一直达到完成条件。
- `/correct` 从代理反复犯的错误出发，把防错措施固化到项目里。`/no-prose` 自上而下审查已有文档、规则和技能，删除未通过盲法消融评估的文字。

以下内容不属于 pstack：

- `/deslop`、`control-cli` 和 `control-ui` 随 `cursor-team-kit` 插件提供。
- `/loop` 与 `/create-skill` 是 Cursor 内置功能。
- pstack 没有 `/orchestrate` 技能。若斜杠菜单中出现 `/orchestrate`，则来自别的插件。

## 操作手册和原则

操作手册是 `/poteto-mode` 内部的步骤清单，不是独立技能，因此没有斜杠命令。在 `/poteto-mode` 中描述任务即可匹配手册，也可以用以下短语直接点名：

- 「跟进这个 PR」（babysit this pr）或「检查 PR 123」（check on pr 123）运行 Babysit。它会推进到 PR 可以合并的状态，然后停下。除非用户要求合并、落地或交付，否则不会自行合并。
- 「按顺序合入整组变更」（land the stack）运行 Shipping。
- 「接手这个分支」（take over this branch）运行 Session pickup。
- 「安全暂停」（pause safely）运行 Pause safely。
- 「全自动处理这个队列」（full autopilot on this queue）运行 Autopilot-full。「自动处理，不要合并」（autopilot, don't merge）运行 Autopilot-stack。
- 「运行评估手册」（run the eval playbook）运行 Eval。

未使用 `/poteto-mode` 时，「跟进这个 PR」（babysit this pr）等短语可能会启动 Cursor 自带的同类技能。[`poteto-mode`](../poteto-mode/SKILL.md) 的「操作手册」（Playbooks）一节列出所有手册。[指南第 6 页](../../docs/guide/06-verify-and-ship.md) 介绍如何创建、跟进和合入 PR。

pstack 没有独立的规划技能。Cursor 的计划模式（Plan Mode）可以配合它使用。针对跨越多个阶段或多个堆叠 PR 的工作，要求 `/poteto-mode` 制定计划，会运行 [Multi-phase plan（多阶段计划）操作手册](../poteto-mode/playbooks/multi-phase-plan.md)，只写计划，不实施。若是设计问题，Prototype（原型）操作手册或 `/architect` 会先通过代码明确设计。

原则是各含一条规则的技能，`/poteto-mode` 会读取它们并在回复中引用。用户很少直接调用这些技能，通常是说出原则名称来调整方向，例如「应用 prove it works，给我看真实输出」（apply prove it works. show me the real output.）。需要时仍可输入 `/principle-<name>` 加载某条原则。[指南第 8 页](../../docs/guide/08-principles.md) 列出了它们。

## 排查执行问题

| 症状 | 解决办法 |
|---|---|
| 过了几轮，模式就不再生效 | 之前是按 Enter 启动的。改用自定义模式，或每项任务都以 `/poteto-mode` 开头。 |
| 提问被当成上一项任务的下一步 | 说「新任务」（new task），或说明这一轮不需要该模式。 |
| 新选择的模型没有生效 | `/setup-pstack` 写入的规则在新聊天中生效。新开一个聊天。 |
| 运行成本高于预期 | 参见「安装和设置」中的成本说明。 |
| 某项技能没有自行加载 | 仅 `/setup-pstack` 能根据用户自然语言加载。其他技能要由用户输入名称，或由 `/poteto-mode` 调用；后者并不会调用所有技能。 |
| 并行代理互相覆盖了对方的工作 | 为每个代理分配独立工作树，或改用云代理，每个云代理都有独立机器。 |
| 跑了一晚上，有进展却什么都没完成 | `/loop` 需要能判定通过或失败的检查，而不是一段时长。参见[指南第 7 页](../../docs/guide/07-overnight.md)。 |
| 回复只因构建成功就宣称任务完成 | 要求展示实际的命令、操作流程、已存储的值或性能剖析结果。这就是 prove-it-works 原则。 |

若执行过程偏离目标，[`references/prompting.md`](references/prompting.md) 有一句话纠偏的示例。[指南第 10 页](../../docs/guide/10-recipes-and-pitfalls.md) 提供了更多常见陷阱和可直接套用的提示词。

## 按自己的需要定制 pstack

- [`/automate-me`](../automate-me/SKILL.md) 根据用户自己的历史起草个人模式技能，与 `/poteto-mode` 搭配使用。
- 一次会话结束后，[`/reflect`](../reflect/SKILL.md) 把经验转成经用户批准的技能修改。
- `/poteto-mode write a skill for <workflow>`（为指定流程编写技能）运行技能编写手册。评估手册可对技能改动进行盲测。
- 某项技能表现异常时，用独立 PR 修复它，不要混入暴露问题的功能开发中。

[指南第 9 页](../../docs/guide/09-make-it-yours.md) 逐一介绍了这些做法。

## 回复

先给答案。最多附一条示例提示词，放在代码块中。若有合适的示例，改编自 [`references/recipes.md`](references/recipes.md)，之后给出该文件的链接。除非用户要求完整索引，否则保持简短。
