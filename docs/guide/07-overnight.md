# 睡觉时让工作继续

前面那些准备，到这里就派上用场了。代理能可靠地验证自己的工作，你才能放心让它独立处理难题。关键是验收条件可检查、工作在隔离的工作树或云端代理中进行，而且第二天能查到决策日志。

![她站在门口挥手道晚安，机器人继续维持工厂运转。告示牌显示构建循环正在运行，一台机器人在更新墙上的决策日志。](./images/overnight.jpg)

## 先建立信任，再让任务循环运行

不可信的循环只会更快产出未经检查的改动，而且跑一轮就多积一层。放手前，先确认它满足这些条件：

- 你亲自做过这项任务，或看代理做过一遍，知道什么结果才算合格。
- 代理有你自己也会用的工具和判断信号，例如验证技能、性能分析器和日志。
- 每个阶段都会拿出证据，达不到要求时可以叫停后续流程。
- 你读过几份会话记录，并把反复出现的问题变成工具、技能或检查项。

四项都满足后再让它自主循环。在那之前，先看着它跑。

## 过夜任务的交接约定

好的交接应写明目标、验收条件、权限，以及在什么情况下可以主动退出。几行就够：

```text
/poteto-mode im going to bed. migrate every caller to the new parser in a fresh worktree off <base>.
done means zero old callers, all parser fixtures pass, old api deleted.
keep a decision log. don't ask me before committing.
/loop until done. if you're truly stuck after a few hours, stop and write up why.
```

每一行各自解决什么问题：

- “我去睡觉了”覆盖本次会话的默认询问行为。代理不再停下来提问，而是接着做。
- “完成意味着……”把目标变成每轮都能执行的检查。
- “从 `<base>` 新建工作树”把这次运行与你正在做的其他工作隔开。
- “提交前不用问我”提前授权提交，避免代理等着你确认。
- `/loop` 是 Cursor 自带的唤醒机制，不是 pstack 技能。[Autonomous run 工作流程](../../skills/poteto-mode/playbooks/autonomous-run.md) 用它在事件发生或周期信号到来时复查验收条件。
- 如果确实走到了死胡同，退出条件允许它停下来写明原因，免得花八个小时重新解释目标。

你离开一段时间才会回来复核这项工作，因此 `/poteto-mode` 会将它交给 [`/figure-it-out`](../../skills/figure-it-out/SKILL.md)，先划分各阶段，再开始写代码，同时建立决策日志。

如果你想主动叫停，就告诉代理暂停，或者说你即将离线或重启 Cursor。[Pause safely 工作流程](../../skills/poteto-mode/playbooks/pause-safely.md) 会完成或撤销当前步骤，提交一个进行中的检查点，并写下继续工作所需的说明。新聊天可通过 Session pickup 工作流程读取这份说明接着做。说“继续”不会触发暂停。

## 循环在夜里怎么跑

```mermaid
flowchart TD
    A[Check the finish condition] --> B[Make the smallest justified change]
    B --> C[Verify against the real artifact]
    C --> D{Progress?}
    D -->|Yes| E[Commit]
    D -->|No| F[Discard]
    E --> G[Log one decision row]
    F --> G
    G --> A
```

每轮只做一项改动、做一次验证、记一条决策。没带来进展的改动应丢弃，不留在分支里碰运气。卡在瓶颈时换个办法，不是立刻停下来，也不能悄悄降低验收条件来宣布完成。

## 第二天怎么核查

[`/show-me-your-work`](../../skills/show-me-your-work/SKILL.md) 让事后审查有据可依。每条记录包含时间、阶段、决策、原因、证据位置与结果，写到 `decisions.tsv`；同一个目录里有多次运行时，写到 `.audit/<task-slug>.tsv`。日志默认留在本地。改动规模大到审查者需要查看决策过程才能放心时，再把它一起提交。

回来后，可以请代理按便于审查的方式回顾：

```text
/show-me-your-work catch me up on what you did last night
```

这项技能汇总前，会选用另一个模型系列启动审查代理，阅读决策记录和会话。回复末尾的 Attention 章节会列出值得你留意的事项。先看这部分，再查它指向的日志行。你要审查的是决策，不必把一整夜的记录重读一遍。

如果只想快速了解进度，不做审计，就在执行任务的聊天里运行 [`/ketchup`](../../skills/ketchup/SKILL.md)。它只读，用明白话告诉你自上条消息以来的变化，附上工作产出的截图和小图表。接着列出等你拍板的事项，例如合并、批准或选择方案，同时给出建议、证据和风险，让你直接根据回复作决定。

## 当一晚要跑的是任务队列

上面的交接约定围绕一项任务和一组验收条件。有时要做的是一队彼此独立的改动，或者整个项目。下面两种工作流程和一项技能，可以把同样的验证要求扩展到这些场景。

[Autopilot-full](../../skills/poteto-mode/playbooks/autopilot-full.md) 将一队独立 PR 推进到合并。每个 PR 都有一个负责代理，从开发跟到合并，但它不能根据自己的结论批准合并。一组新启动的验证代理会检查负责人标为可审的分支最新提交。后续如果只是 rebase 或小改动，交给一个新验证代理重查；只有新增行为或较大 diff 才重新派出整组。最终要合并的那份改动必须通过独立验证：

```text
/poteto-mode full autopilot on this queue. each item is independent. i want them merged by morning.
```

[Autopilot-stack](../../skills/poteto-mode/playbooks/autopilot-stack.md) 沿用 Autopilot-full 的验证流程，但不合并。早上你会看到已经验证好的 PR 和各自的结论；接下来由你审查和合并。一个 PR 只应叠在它实际依赖的 PR 上。你希望合并前自己看一遍时，就选这个流程：

```text
/poteto-mode autopilot these five changes, but don't merge. i'll land them in the morning.
```

跨多个包的迁移这类整项工程，没有一套专用流程。`/poteto-mode` 会把规模大或横跨多个模块的工作交给 [`/figure-it-out`](../../skills/figure-it-out/SKILL.md)，由它设计一套完整的执行方案：

```text
/poteto-mode migrate every package to the new store. own it until each one is converted and merged. i'll check in twice a day.
```

<a id="run-many-projects-in-parallel"></a>
## 并行推进多个项目

[Cursor Project](https://cursor.com/blog/projects) 为一位协调代理提供持续保留的会话。协调代理不写代码，而是指挥子代理；子代理默认在云端运行，所以即使合上笔记本也能继续。发给协调代理的提示以 `/poteto-mode` 开头，这样它派出的子代理都会按工作流程执行。每个子代理会先读 [`worker.md`](../../skills/poteto-mode/worker.md)，遵守启动时定下的要求，对可逆决策自行处理而不来问你，并提交可供审查的 PR。

几个实用习惯：

- 每项独立工作用一个 Project，例如新功能、迁移、性能改进或清理技术债。多个 Project 可以同时跑。
- 把相关聊天都拖进 Project，已完成的也算，供项目里的每个代理参考。
- 每个 PR 合并前由一组代理独立验证，队列可以交给 Autopilot-stack 或 Autopilot-full 处理。
- 让协调代理拿出有数据支撑的计划；有问题未决时，先做原型回答，再来找你确认。

一条提示也可以交代整个 Project，从调研一直到执行：

```text
/poteto-mode refactor this repo so its architecture is more agent friendly. use /correct and /architect on past commits and review comments to find the mistakes agents make most here. use /recall for context from past chats. answer open questions with prototypes instead of asking me. come back with a plan backed by real data. once i approve it, run it with autopilot-stack or autopilot-full, and ask me which.
```

## 让循环自动启动

上面的每个循环都得你先启动。定时或事件触发的自动化可以省掉这一步。软件维护很适合按阶段组织：先分诊报告，再复现、修复、验证。要信任这样的流水线，守住两条规则：

- 每个阶段都能叫停。分诊可能判定报告描述的是预期行为，复现可能失败，修复也可能因风险过高而不继续。每种停下的结果都有用，能避免不合格的工作流入更难返工的后续阶段。
- 每个阶段都应交接证据。复现阶段附上故障时的截图和视频，修复阶段提供前后对比。这样审查者不用先读代码，就能确认代理有没有修对问题。

pstack 为 Slack 问题报告提供了一套默认未启用的[自动化包](../../automations/benny/README.md)。一项自动化负责分诊每份报告，另一项复现已确认的问题，并可起草小范围修复。要设置它，可以让代理参阅 [`FOR_AGENTS.md`](../../automations/benny/FOR_AGENTS.md)，并说明目标仓库。

**常见误区：**工作时长不是验收条件。“做四小时”没有可检查的目标，醒来时你只知道任务跑了四小时，不知道达成了什么。给 `/loop` 一个能判定通过或不通过的条件。

下一篇：[用原则名称引导代理](./08-principles.md)。
