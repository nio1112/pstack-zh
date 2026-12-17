# pstack 中文版

这是 [Lauren Tan / poteto 的 pstack](https://github.com/cursor/plugins/tree/main/pstack) 0.15.51 的简体中文复刻。保留 63 个技能名称、脚本逻辑、上游署名和 [MIT 许可证](LICENSE)。这是非官方中文版本。

- **下载**：[发布页](https://github.com/nio1112/pstack-zh/releases/latest)提供轻量安装包。代码、脚本、资源、测试和依赖锁文件一并保留，不包含预装依赖或工具链。
## 按需安装

- **poteto-mode / watch-pr**：按技能文档在脚本目录使用 Bun，并用现有锁文件执行 `bun install --frozen-lockfile`。真实 PR 查询还要在本机配置官方 GitHub CLI。
- **statechart / TLA+**：需要兼容 Node（如 22.18）和 Java 11+。从 [TLA+ v1.7.4](https://github.com/tlaplus/tlaplus/releases/tag/v1.7.4) 下载 `tla2tools.jar`，把 `TLA2TOOLS` 指向其绝对路径，或给 `docs/feature-analysis/pstack-demo/Run-Demo.ps1` 传入 `-TlaJar`。上游 JAR SHA-256：`936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88`。脚本的两项故障演示出现预期错误，不等于整体失败。
- **Lean 后端**：只在对应形式化验证需要时，从 [Lean v4.34.1](https://github.com/leanprover/lean4/releases/tag/v4.34.1) 安装匹配系统和架构的工具链。在 Windows 可使用 WSL 运行 Linux 版本，确保 Lean 在 `PATH` 上，或将 `LEAN_SYSROOT` 指向正确根目录。
- **Benny**：Slack 及仓库权限必须自行显式配置。下载不会自动启用集成或提交 PR。

保留项目的相对目录布局；迁移时不需要原 pstack 路径。工具链与第三方包各自遵循上游许可。

以下为上游 README 的中文译文，由原作者第一人称叙述。

---

我是 [poteto](https://x.com/poteto)。我不是什么总裁或 CEO，不过在 Meta、Netflix 和 Cursor 都和数百万行代码打过交道。我也是 React 核心团队的一员，参与开发和维护 React Compiler。

越来越多人觉得 AI 写的烂代码太多了。我同意。我可不想像二十个粗制滥造的人组了个队那样交付软件。光有产量、没有质量，不是我追求的目标。想要快，先钻深。

**pstack 就是我的答案。** 这里的技能，正是我每天在 Cursor 用来交付高质量代码的那一套。它让 Cursor 像一支真正的工程团队那样工作。目标不是尽量多写代码，恰恰相反，pstack 要帮你用更少的代码实现更高的质量。

**有了 pstack，你就能放心并行。** 当你能让一个智能体深入处理问题，并相信它会写出优质、可验证的代码时，才真正有底气把工作并行起来。用 `poteto-mode` 同时启动多个智能体，让它们在各自的工作中遵循严谨的工程原则。

**Cursor 让你取各家所长。** 每个前沿模型各有优劣。你可以搭配任意模型使用 pstack。事实上，我的很多技能采用了多模型工作流，正是为了发挥每个模型的独特优势。

欢迎派生这个项目，改进它，让它成为你自己的工具。也欢迎提交 PR！
<a id="install"></a>
## 安装

```bash
/add-plugin pstack
```

在 Claude Code 中：

```bash
/plugin marketplace add cursor/plugins
/plugin install pstack@cursor-plugins
```

Claude Code 默认不为第三方市场开启自动更新，因此 pstack 会停留在安装时的版本。要开启更新，运行 `/plugin`，打开 **marketplaces**（插件市场）选项卡，选中 `cursor-plugins`，再选择 **enable auto-update**（启用自动更新）。若只想手动更新一次，运行 `claude plugin update pstack@cursor-plugins`。

Claude Code 会为插件命令和智能体加上前缀，因此 `/poteto-mode` 要写成 `/pstack:poteto-mode`。其他 Cursor 名称的对应关系见 [Claude Code 适配说明](./docs/harness/claude-code.md)。在 Claude Code 中，`/pstack:setup-pstack` 会把你的模型选择写入 `~/.claude/rules/pstack-models.md`；遇到 Bugbot 或 Automations 等 Cursor 专属功能时，会跳过相应步骤并用一行文字说明。

Claude Code 从仓库根目录下的 [`harness/pstack/`](https://github.com/cursor/plugins/tree/main/harness/pstack) 安装生成的 pstack 副本，其中包含这份 README 和指南。修改 pstack 后，在仓库根目录运行 `node scripts/generate-pstack-harness-trees.mjs`，并提交生成结果。生成副本过期时，CI 不会通过。

## 快速开始

只需两步：

1. 运行 [`/setup-pstack`](./skills/setup-pstack/SKILL.md)，选定推理预算及要使用的模型。
2. 只要任务需要严谨处理，就使用 [`/poteto-mode`](./skills/poteto-mode/SKILL.md)。

第一次用？[pstack 指南](./docs/guide/README.md) 会带你完成第一个真实任务，从设置和撰写提示词，到验证和通宵运行。卡住了，或不确定该用哪个技能？问问 [`/poteto-help`](./skills/poteto-help/SKILL.md)。

就这么简单。其他技能各有适用场景，模式技能会按需帮你调用。安装后的默认配置中，代码委派任务（功能、重构、缺陷修复、性能、爬坡优化）、文字撰写和判断工作均交给 Opus 5.5，推理强度为 xhigh；没有角色高于 xhigh。评审小组之外，仅当你点名要求，或 Opus 5.5 按同一份任务说明执行两次都失败时，才会使用 Fable 5.2。默认评审阵容为 Fable 5.2、Opus 5.5 和 Gemini 4 Neon。这些都可以通过 [`/setup-pstack`](./skills/setup-pstack/SKILL.md) 修改。

## 用法

在任务开始时使用 [`/poteto-mode`](./skills/poteto-mode/SKILL.md)。它会阅读你的请求，从一套行动手册中选择合适的一份，并按各步骤的需要调用其他技能。

输入任务前，先从 `/` 菜单选择 `/poteto-mode`，这样 Cursor 就会将技能附到该条消息。

### 直接用 [`/poteto-mode`](./skills/poteto-mode/SKILL.md)

这是最常用的入口。只要需要智能体严谨地处理工程工作，我就用它。它包含二十二份行动手册：

```
/poteto-mode 这个 PR 有个很隐蔽的缺陷，即使没有操作，滚动位置也会每隔 750ms 漂移一次。
先复现，再修复并验证。
```

```
/poteto-mode 我要睡了。即使 CI 偶尔不稳定，也请把这组有依赖的 PR 合入。
希望明早前全部合并完毕。
```

<details>
<summary>二十二份行动手册</summary>

| 行动手册 | 适用场景 |
|---|---|
| [investigation](./skills/poteto-mode/playbooks/investigation.md) | 只读调查。X 是怎么工作的？为什么 Y 要这样设计？结论有把握吗？ |
| [bug fix](./skills/poteto-mode/playbooks/bug-fix.md) | 复现缺陷，找到根因，用运行时证据指导修复。 |
| [perf](./skills/poteto-mode/playbooks/perf-issue.md) | 追查已测出的性能瓶颈，并对照基线优化。 |
| [hillclimb](./skills/poteto-mode/playbooks/hillclimb.md) | 围绕一个目标持续、科学地优化单项指标。循环提出假设并测量前后差异，每项确认有效的改进各做一次提交。 |
| [runtime forensics](./skills/poteto-mode/playbooks/runtime-forensics.md) | 根据插桩数据诊断正在发生的症状，如泄漏、空闲时 CPU 空转或异常抖动。 |
| [trace forensics](./skills/poteto-mode/playbooks/trace-forensics.md) | 分析已采集的性能剖析材料，如 cpuprofile、trace、spindump 或堆快照。 |
| [feature](./skills/poteto-mode/playbooks/feature.md) | 从明确定义并命名的数据结构出发，新增或改变行为。 |
| [refactoring](./skills/poteto-mode/playbooks/refactoring.md) | 在行为不变的前提下调整代码结构或数据形态。 |
| [prototype](./skills/poteto-mode/playbooks/prototype.md) | 做一个用完即弃的原型，低成本地做出设计或行为决策，或通过实际观察裁定有待实验验证的分歧。 |
| [visual parity](./skills/poteto-mode/playbooks/visual-parity.md) | 让两种实现的界面精确到像素级一致。 |
| [authoring a skill](./skills/poteto-mode/playbooks/authoring-a-skill.md) | 编写或编辑 SKILL.md。 |
| [eval](./skills/poteto-mode/playbooks/eval.md) | 用盲测评估技能或提示词改动对智能体行为的影响。 |
| [babysit](./skills/poteto-mode/playbooks/babysit.md) | 跟进单个 PR 或一组有依赖的 PR，处理冲突、评审讨论和 CI，直至具备合并条件。 |
| [shipping](./skills/poteto-mode/playbooks/shipping.md) | 独立验证一组检查全绿的 PR，再从底层向上依次合入连续通过验证的部分。默认走 GitHub；origin 可用时也可通过它合入。 |
| [autonomous run](./skills/poteto-mode/playbooks/autonomous-run.md) | 不间断推进长任务直至完成。 |
| [autopilot-full](./skills/poteto-mode/playbooks/autopilot-full.md) | 每个独立 PR 交给一名负责人，直至合并。每个代码就绪的最新版本都交给一组智能体验证，补丁后续每次变化均重新检查。 |
| [autopilot-stack](./skills/poteto-mode/playbooks/autopilot-stack.md) | 与 autopilot-full 相同，但不合并。构建并验证 PR，留给操作者审阅、合入；只有真正存在依赖的 PR 才会叠在一起。 |
| [session pickup](./skills/poteto-mode/playbooks/session-pickup.md) | 恢复或接手先前智能体尚未完成的工作。 |
| [pause safely](./skills/poteto-mode/playbooks/pause-safely.md) | 妥善暂停正在进行的工作，确保稍后可恢复。 |
| [multi-phase plan](./skills/poteto-mode/playbooks/multi-phase-plan.md) | 工作分多个阶段完成，或涉及一系列相互依赖的 PR。 |
| [worktree cleanup](./skills/poteto-mode/playbooks/worktree-cleanup.md) | 经安全检查后清除已合并或废弃的工作树和过期的 iOS 模拟器，回收磁盘空间。 |
| [opening a pr](./skills/poteto-mode/playbooks/opening-a-pr.md) | 根据一系列有序的小提交创建可供评审的 PR，标题采用 Conventional Commits 规范，正文采用简报形式。其他每份手册结束时均调用此项。 |

</details>



调用后，它会：

1. 为你的任务匹配一份[行动手册](./skills/poteto-mode/playbooks/)，打开待办清单，把手册步骤逐字复制到清单开头。
2. 执行到相应步骤时，调用所需的其他技能。
3. 分别照顾使用者和维护者的需求，写出去掉 AI 套话的回复。

完整规则和行动手册见 [`skills/poteto-mode/SKILL.md`](./skills/poteto-mode/SKILL.md)。

如果希望 [`/poteto-mode`](./skills/poteto-mode/SKILL.md) 在多轮对话中持续生效，从 `/` 菜单选中它，然后按 Option+Enter（Mac）或 Alt+Enter（Windows），不要只按 Enter。这样它就成了[自定义模式](https://cursor.com/docs/skills#using-a-skill-as-a-custom-mode)，Cursor 的智能体窗口和 CLI 都支持这种模式。退出前，每轮对话都会保留该技能。只按 Enter 则仅附加到一条消息。

[`/poteto-mode`](./skills/poteto-mode/SKILL.md) 和 Cursor 的 `/loop` 命令非常合拍，可让 Cursor 连续工作数小时，同时保持严谨。

## 技能

步骤需要时，[`/poteto-mode`](./skills/poteto-mode/SKILL.md) 会自动运行其中大多数技能（`why`、`architect`、`arena`、`swarm`、`interrogate`、`unslop`、`no-comments`、`technical-writing`、`tdd` 和各项原则技能）。想直接使用某个技能时，可查下表：

```
/how 我们怎么取消运行？逐一查询要取消的每次运行时，会不会有 N+1 问题？
```

```
/interrogate 审阅这个 PR。
```

<details>
<summary>全部技能</summary>

| 技能 | 何时使用 |
|---|---|
| [`/poteto-mode`](./skills/poteto-mode/SKILL.md) | 所有非简单任务的默认入口。 |
| [`/poteto-help`](./skills/poteto-help/SKILL.md) | 第一次使用 pstack，或不确定适合哪项技能、行动手册或原则时。它先弄清你想做什么，解答对应问题，再给你一段可直接输入的提示词。只在你输入 `/poteto-help` 时运行。 |
| [`/in-your-own-words`](./skills/in-your-own-words/SKILL.md) | 希望智能体动手前先复述你的目标和问题。只在你输入 `/in-your-own-words` 时运行。 |
| [`/sharpen`](./skills/sharpen/SKILL.md) | 发送提示词前，想增加深度而非单纯加长。补入顶尖专业人士会主动做而你没有要求的事、他们会从哪些原始资料入手、会用何种方法和工具，以及如何从外部验证结果。改写后的提示词要求智能体用原型解决可由实验决定的问题，把产品和偏好选择留给你。只返回改写稿，不执行任务。仅当你输入 `/sharpen` 时运行。 |
| [`/reframe`](./skills/reframe/SKILL.md) | 说不清自己要做的东西叫什么，因而难以向智能体准确描述时。它从你的文件和原话出发；若存在多种解读，会列出两三个候选问题和各自的辨别特征，选出最可能的一项。然后按对实现方案的影响程度排列 8 到 12 个专业术语，每个术语都关联到你描述中的对应部分和一个已核实链接的真实项目。它还会从 2 或 3 个用其他名称解决过相同问题的相邻领域借用术语，解释每个类比的局限，最后用这些新词重写你的描述。仅在你输入 `/reframe` 时运行。 |
| [`/how`](./skills/how/SKILL.md) | 想逐步了解某个子系统如何运作。 |
| [`/why`](./skills/why/SKILL.md) | 想知道为什么要这么设计。它依据历史记录而不是代码推断来回答：追查最初引入该行为及历次变更的提交和 PR 讨论，线索不足时再查其他来源。引用作者原话，标明自己的推断，并说明现有记录无法回答的问题。 |
| [`/recall`](./skills/recall/SKILL.md) | 开始或恢复工作时，想根据自己的聊天记录和共享记录重建某个主题近期的上下文，得到一份精炼的现状简报。 |
| [`/ketchup`](./skills/ketchup/SKILL.md) | 想用大白话和小图了解自上次发言以来本会话发生了什么。所有等你决定的事项都会列出，仅凭回复即可做决定，哪怕回复因此变长。 |
| [`/ketchup-video`](./skills/ketchup-video/SKILL.md) | 想把 `/ketchup` 进展摘要做成带字幕的幻灯片短视频，并在下方用文字列出待你决定的事项。 |
| [`/blast-radius`](./skills/blast-radius/SKILL.md) | 改动看似很小，想知道还可能破坏哪里。决定其安全性的关键事实要靠运行代码证明，不能只凭断言。 |
| [`/architect`](./skills/architect/SKILL.md) | 即将编写跨函数边界的代码，想先敲定调用方的用法、类型和模块形态。 |
| [`/arena`](./skills/arena/SKILL.md) | 想同时用 N 种方案尝试同一件事，再从各自成果中择优组合。 |
| [`/swarm`](./skills/swarm/SKILL.md) | 想用 N 个执行者并行处理不同切片或展开竞赛，最后汇成一份报告。 |
| [`/interrogate`](./skills/interrogate/SKILL.md) | 有一份代码差异，想让不同模型尝试找出能使它出错的情形，只保留实际运行已证明的发现。 |
| [`/automate-me`](./skills/automate-me/SKILL.md) | 想基于自己真实的工作方式，起草一项专属的 `-mode` 技能。 |
| [`/make-bot-ui`](./skills/make-bot-ui/SKILL.md) | 想要一个页面或仪表盘，点击按钮即可通过 Webhook 唤醒 Grok Bot，包含发送端密钥交接和 Tailscale。 |
| [`/setup-pstack`](./skills/setup-pstack/SKILL.md) | 想给 pstack 的每个角色选用不同的模型。它会检测可用模型并写入配置规则。 |
| [`/reflect`](./skills/reflect/SKILL.md) | 长任务完成后，想把有效的做法沉淀为技能修改。 |
| [`/correct`](./skills/correct/SKILL.md) | 反复纠正智能体犯的同类错误。它从记录中归纳错误类别，在能奏效的最高层级逐类修正：先架构，再类型、静态检查和 CI，然后测试，最后才是文档。并维护一张表，将每条规则与相应的强制执行机制一一对应。 |
| [`/no-prose`](./skills/no-prose/SKILL.md) | 想精简写给智能体看的 Markdown。它盘点文档、规则和技能，将可强制执行的要求改为代码、类型、静态检查或测试，删除已失效的文字，再通过盲法消融实验剔除未证明有用的剩余文字。 |
| [`/teach`](./skills/teach/SKILL.md) | 希望真正理解某个改动或子系统，而非只读摘要。它运行 how 和 why，用一幅接一幅的图串成通俗解释。 |
| [`/tdd`](./skills/tdd/SKILL.md) | 正在修复缺陷，且有成本低的本地测试路径。先写会失败的测试，再修复。 |
| [`/benchmark-checklist`](./skills/benchmark-checklist/SKILL.md) | 已运行基准测试，或测出性能提升或退化。报告或据此行动前，从瓶颈、调优、误差、重复运行和端到端相关性等角度审查数字。 |
| [`/no-comments`](./skills/no-comments/SKILL.md) | 评审前去掉多余注释。它启动 Comment Sicko，处理采纳的问题，并建议如何用代码表达注释所声称的约束。 |
| [`/typescript-best-practices`](./skills/typescript-best-practices/SKILL.md) | 正在阅读或编辑 TypeScript。将 type-system-discipline 原则落实到具体语法。 |
| [`/figure-it-out`](./skills/figure-it-out/SKILL.md) | 没有内置行动手册适合当前任务。它会为任务设计一份严谨、可审计的行动手册。 |
| [`/show-me-your-work`](./skills/show-me-your-work/SKILL.md) | 需要可供审阅的决策轨迹。它会把决策记录到可提交的 TSV 文件中。 |
| [`/create-verification-skill`](./skills/create-verification-skill/SKILL.md) | 项目没有脚本化的应用行为验证办法。它会在项目内生成带功能映射的验证技能，适用于任何语言或平台。 |
| [`/maintain-verification-skill`](./skills/maintain-verification-skill/SKILL.md) | 验证技能的功能映射已与应用不符。先批量检查源码，再实际验证一次，最多为已证实的更正提交一个 PR。 |
| [`/create-formal-verification-skill`](./skills/create-formal-verification-skill/SKILL.md) | 测试无法触及能使竞态、重试、状态机、解析器或不安全代码出错的情形。它选择合适的工具验证一条性质，并在项目内生成技能，以便每次改动时重新检查。 |
| [`/maintain-formal-verification-skill`](./skills/maintain-formal-verification-skill/SKILL.md) | 形式化验证所覆盖的代码在上次检查后已有变化。它更新模型、验证框架或性质以匹配代码，重新运行，并区分每项失败是验证与实现脱节还是代码缺陷。 |
| [`/statechart`](./skills/statechart/SKILL.md) | 负责相关行为或证明的人需要看图，而不是阅读规格说明。它检查 TLA+ 模型或 Lean 4 证明，绘制 Mermaid 图，标明每处违反规则或尚未证明的缺口，并给出到达各处的最短路径。 |
| [`/unslop`](./skills/unslop/SKILL.md) | 润色文字，去掉 AI 写作痕迹。 |
| [`/bro`](./skills/bro/SKILL.md) | 想让人用不带行话的大白话重述上一条消息。 |
| [`/technical-writing`](./skills/technical-writing/SKILL.md) | 为文档、RFC、README、PR 描述和提交消息提供分层写作标准，结合 Diátaxis、Google 开发者写作风格、STE 和 Global English。 |

</details>



### 示例

多数时候，我会在任务开头输入 [`/poteto-mode`](./skills/poteto-mode/SKILL.md)，让它选择合适的行动手册。需要用到其他技能时，相应步骤会触发它们。有几项我也会直接调用。


<details>
<summary>全部示例</summary>

```
修复缺陷：         /poteto-mode 这个 PR 有个很隐蔽的缺陷，即使没有操作，滚动位置也会
                   每隔 750ms 漂移一次。先复现，再修复并验证。
性能：             /poteto-mode 这个大列表做了虚拟化，但加载还是要一两秒。
                   追踪一下 CPU，告诉我原因。
功能：             /poteto-mode 在功能开关后实现一个小功能。验证它确实能用。
原型：             /poteto-mode 给 Markdown 渲染器做两份原型供我们对比。
                   每份各启动一个智能体。
多阶段：           /poteto-mode 把这些技能作为插件开源。不得泄露任何内部内容，在临时目录中
                   工作。先给我看依赖图。
通宵运行：         /poteto-mode 我要睡了。即使 CI 偶尔不稳定，也请把这组有依赖的 PR 合入。
                   希望明早前全部合并完毕。
跟进 PR：          /poteto-mode 看一下 PR 123，还有什么没解决的？
视觉一致性：       /poteto-mode 打开这个开关后，行距太大了。第二张图才是正确的。
                   复现并修复，直到和它一致。
自拟方案：         /poteto-mode 我要离开一会儿。将同步存储的全部调用方迁到新的异步存储，
                   保持行为完全一致。等我回来时，希望有充分依据让我相信
                   整件事都做对了。
how:               /how 我们怎么取消运行？逐一查询要取消的每次运行时，会不会有 N+1 问题？
why:               /why 为什么这个功能开关还没打开？
architect:         请设计一套信号清晰、不会误报的插桩方案。先用 /architect
                   把这件事设计好。
arena:             /arena 把我的提示词原样拿去比试。我想对比他们的方案
                   和你的方案。
swarm:             /swarm 对照各自的 check.sh 检查 packages/ 下的每个包。每个包交给一名
                   执行者。最后给我一份报告。
interrogate:       /interrogate 审阅这个 PR。
tdd:               /tdd 实现
unslop:            能否把新改动里的套话去掉，再精简些？
reflect:           /reflect 这次耗时太久。把经验记下来，免得下次
                   重蹈覆辙。
correct:           /correct
no-prose:          /no-prose
show-me-your-work: /show-me-your-work 保留一份决策轨迹，等我回来审阅。
automate-me:       /automate-me
帮助：             /poteto-help 我应该用哪个技能来评审这个分支？
```

</details>

## `poteto-agent` 和 Comment Sicko 子代理

[`/poteto-mode`](./skills/poteto-mode/SKILL.md) 在收到命令的会话中运行。该会话负责行动手册、待办清单以及每次子代理的启动。

pstack 还提供 [`subagent_type: "poteto-agent"`](./agents/poteto-agent.md)，作为运行期间受派子代理的封装。它开始任何工作之前都会读完 `poteto-mode`，包括其中的原则索引。若改用 `generalPurpose`，就会跳过这次阅读，导致行为偏离要求。不要为了运行行动手册本身而启动 `poteto-agent`。

[`/poteto-mode`](./skills/poteto-mode/SKILL.md) 和 [`subagent_type: "poteto-agent"`](./agents/poteto-agent.md) 通过同一个封装进行任务分派。

pstack 还附带 [Comment Sicko](./agents/comment-sicko.md)，一个只读的注释审阅者，类型是 `subagent_type: "comment-sicko"`。通常通过 [`/no-comments`](./skills/no-comments/SKILL.md) 调用它，而不直接调用。

## 原则

二十四个短技能，每个对应一条原则。`poteto-mode` 内置了它们的索引，每项任务开始时都会先读索引。单独保留各份文件，方便其他技能按名称引用某条原则，也方便索引指向每条原则的完整规则。

<details>
<summary>全部二十四条原则</summary>

| 原则 | 分组 | 规则 |
|---|---|---|
| [laziness-protocol](./skills/principle-laziness-protocol/SKILL.md) | 核心 | 能删就删，优先采用足以解决问题的最小改动。 |
| [foundational-thinking](./skills/principle-foundational-thinking/SKILL.md) | 核心 | 在写逻辑前应用：选择核心类型和数据结构，安排脚手架与功能实现的先后顺序，弄清并发参与者共享什么。先把数据结构设计对，后续代码自然清晰。 |
| [redesign-from-first-principles](./skills/principle-redesign-from-first-principles/SKILL.md) | 核心 | 把需求当作从第一天起就成立的基本假设来重新设计，不把它生硬地附加在现有方案上。 |
| [attack-the-premise](./skills/principle-attack-the-premise/SKILL.md) | 核心 | 如果基于同一前提的两个或更多修复都没通过同一道检查，写下前提并直接检验它，再考虑继续基于这个前提修复。 |
| [subtract-before-you-add](./skills/principle-subtract-before-you-add/SKILL.md) | 核心 | 先清除无用负担、冗余校验器和对桩代码的引用，再在更简单的基础上开发。 |
| [minimize-reader-load](./skills/principle-minimize-reader-load/SKILL.md) | 核心 | 数一数从问题到答案要穿过几层、读者要在脑中记多少隐藏状态。折叠只有一个调用方的包装层，缩小可变状态的作用域。 |
| [outcome-oriented-execution](./skills/principle-outcome-oriented-execution/SKILL.md) | 核心 | 用于有明确阶段边界的计划内重写和迁移。朝目标架构收敛，不要为维持中间状态平稳而写用完即弃的兼容代码。 |
| [experience-first](./skills/principle-experience-first/SKILL.md) | 核心 | 用户体验优先于实现方便。宁可交付较少但打磨到位的功能，也不要堆砌粗糙的功能。 |
| [exhaust-the-design-space](./skills/principle-exhaust-the-design-space/SKILL.md) | 核心 | 先做 2 到 3 个竞争方案的原型，并排比较后再定案。 |
| [build-the-lever](./skills/principle-build-the-lever/SKILL.md) | 核心 | 适用于所有非简单的工作，不只是批量工作，包括编辑、迁移、分析和检查。构建完成任务或证明结果的工具，如代码变换器、脚本、生成器或供子代理遵循的技能，而非手工处理。工具本身就是评审者可以重新运行的成果。 |
| [model-the-domain](./skills/principle-model-the-domain/SKILL.md) | 架构 | 用结构表达领域模型，而不是把它分散到各处的条件判断中。 |
| [boundary-discipline](./skills/principle-boundary-discipline/SKILL.md) | 架构 | 将防护检查集中在系统边界（CLI、配置、网络、外部 API）；信任内部类型，将业务逻辑放在纯函数中。 |
| [type-system-discipline](./skills/principle-type-system-discipline/SKILL.md) | 架构 | 让非法状态在类型上无法表达，为有特定语义的基本类型加上类型品牌，在边界解析外部数据，穷尽所有变体，并从权威架构定义推导类型。 |
| [make-operations-idempotent](./skills/principle-make-operations-idempotent/SKILL.md) | 架构 | 无论以前的运行只完成了多少，最终都应收敛到同一个状态。 |
| [migrate-callers-then-delete-legacy-apis](./skills/principle-migrate-callers-then-delete-legacy-apis/SKILL.md) | 架构 | 在同一批改动中迁移调用方并删除旧 API，不要保留兼容层。 |
| [separate-before-serializing-shared-state](./skills/principle-separate-before-serializing-shared-state/SKILL.md) | 架构 | 优先消除共享；只有必须始终由唯一的写入者操作共享状态时，才从结构上保证串行执行。 |
| [prove-it-works](./skills/principle-prove-it-works/SKILL.md) | 验证 | 任务做完、宣布完成前应用。对真实成果做验证，例如运行功能、读取实际值、检查差异；代理指标、自述或“编译通过”都不能代替验证。 |
| [fix-root-causes](./skills/principle-fix-root-causes/SKILL.md) | 验证 | 把每个症状追溯到系统最初出错的地方，在那里修复。只有当防护逻辑处理的是合理状态时，添加防护才算修复。 |
| [sequence-verifiable-units](./skills/principle-sequence-verifiable-units/SKILL.md) | 验证 | 适用于多步工作（全面排查、迁移、连续进行同类编辑），以及提交和 PR 的堆叠方式。将工作拆成小单元，每个单元都以可验证状态结束，检查完再继续。按能让评审者逐步验证的顺序交付。 |
| [test-behavior-not-implementation](./skills/principle-test-behavior-not-implementation/SKILL.md) | 验证 | 编写、修改或保留测试时应用。断言代码使用者能观察到的行为，使测试在行为出错时失败，在仅改内部实现时仍通过。 |
| [explain-the-number](./skills/principle-explain-the-number/SKILL.md) | 验证 | 在相信、报告或依据测量数字采取行动前应用，无论数字表示提速、退化、吞吐量、延迟还是评测结果。查明制约因素，排除实际测到的并不是目标工作量的可能。 |
| [guard-the-context-window](./skills/principle-guard-the-context-window/SKILL.md) | 委派 | 将大批工作交给子代理；主会话只保留摘要，不塞入原始载荷。 |
| [never-block-on-the-human](./skills/principle-never-block-on-the-human/SKILL.md) | 委派 | 先推进并展示结果，让人随后纠偏；仅为不可逆操作保留确认步骤。 |
| [encode-lessons-in-structure](./skills/principle-encode-lessons-in-structure/SKILL.md) | 元规则 | 用静态检查、元数据标记、运行时检查或脚本落实规则，而不是增加更多说明文字。 |

</details>

## 本包未提供的内容

`poteto-mode` 引用了以下几项，但没有一并打包：

- `/deslop` 和 `deslop` 技能由 `cursor-team-kit` 插件提供。
- `control-cli`（用于 CLI 和 TUI）和 `control-ui`（用于浏览器、Electron 和 Web）也由 `cursor-team-kit` 提供。
- `/create-skill` 是 Cursor 内置功能。Cursor 还内置了用于跟踪 PR 的 `/autopilot`。在 `poteto-mode` 中，PR 状态查询改由 [babysit 行动手册](./skills/poteto-mode/playbooks/babysit.md) 处理。

如果想使用整套功能，请在安装 pstack 的同时安装 `cursor-team-kit`。

## 为什么没有规划技能？

Cursor 已经提供了很好的规划模式，和 pstack 配合得很好。不过我个人不太相信事先做规划。最好的规格说明就是代码。如果你确实想制定计划，[`/poteto-mode`](./skills/poteto-mode/SKILL.md) 也能处理，只是默认不会这么做。

## 打造自己的版本

`poteto-mode` 体现的是我的工作方式。你未必想完全照搬。

输入 [`/automate-me`](./skills/automate-me/SKILL.md)。它会分析你最近的会话记录，按你的实际工作方式起草一个 `<your-name>-mode` 技能，底层仍通过 pstack 分派工作。你可以继续用 pstack 打底，同时拥有一个和 `poteto-mode` 并列的专属分派技能。

模型同样可以配置。输入 [`/setup-pstack`](./skills/setup-pstack/SKILL.md)，它会检测你有权使用的模型，并写入一条始终生效的简短规则，为每个角色（代码、判断、评审小组）指定模型。每个技能都会读取该规则；规则缺失时则采用合理的默认值，所以只需覆盖你想改的部分。

默认值发生变化后，先前写入的规则仍会固定旧默认值，直到你再次运行 `/setup-pstack`。再次运行会替换能识别的旧默认值，并保留模型不同于默认值的其他角色。若要解除它无法识别的固定设置，先删除该角色对应的行或整个文件。

## 自动化

pstack 还附带一套默认不运行的 [benny 自动化工具包](./automations/benny/)。benny 会对 Slack 问题报告进行分诊，再借助真实界面证据复现并修复已确认的缺陷。它的文件没有注册成斜杠技能。

要设置它，请让 Cursor 读取 [`FOR_AGENTS.md`](./automations/benny/FOR_AGENTS.md)。设置流程会将工具包复制到目标仓库的 `.cursor/automations/benny/` 下，在该仓库中启用 pstack 以提供共享技能，并将用户配置保存在复制的工具包之外。benny 依赖 Cursor Automations，因此仅适用于 Cursor。

## 许可证

MIT
