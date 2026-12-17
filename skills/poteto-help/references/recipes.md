# 可以直接套用的提示词

将示例中的路径、技能和完成判据替换为实际内容。用日常说法就可以。

## 理解问题

- `/poteto-mode 阅读 <thread>。用你自己的话，以浅显的英语复述根本问题。`
- `/in-your-own-words <long or messy ask>`（在占位符处粘贴冗长或杂乱的需求。）
- `/sharpen <the prompt you're about to send>`（填入你准备发送的提示词。）
- `/reframe <what you're building, in your own words>`（用自己的话填入你正在做的东西。）
- `/poteto-mode 调查为什么会出现 <symptom>。告诉我已知事实、你用了哪些数据，以及你认为最有可能的原因。暂时不要改动任何代码。`
- `用 /how 了解 <subsystem>，再用 /why 找出它最近出问题的原因。`
- `/recall 回顾我上周围绕 <topic> 做过的工作，再阅读 <issue>。`
- `/teach 解释为什么你这样实现，而不采用 <other way>。你做了哪些取舍？`
- `/poteto-mode 接手这个分支（take over this branch）。阅读决策日志，弄清哪些已完成，然后继续。不要重复已完成的工作。`

## 开发

- 修复缺陷：`/poteto-mode <symptom>。先复现，再修复并验证。`
- 应用中的缺陷：`/poteto-mode 用 /verify-<app> 复现这个问题。如果 main 上能复现，就修复并用视频向我证明。`
- 测试成本低的缺陷：`/poteto-mode 先复现 <bug>。如果有低成本测试路径，用 /tdd 处理。然后修复并重新运行。`
- 新增功能：`/poteto-mode 添加 <behavior>。<current output> 必须逐字节保持一致。两者都要验证。`
- 重构：`/poteto-mode 将 <code> 移到同一个模块，行为零变化。先记录当前输出，完成后证明输出不变。`
- 性能：`/poteto-mode 在 <fixture> 上，<operation> 耗时 <time>。追踪执行过程，修复实测确认的原因，并向我展示前后对比。`

## 设计与规划

- `/poteto-mode 为 <feature> 制作几个备选原型。截图或录制视频给我比较。`
- `/poteto-mode 我们需要 <feature>。先用 /architect 设计，再用原型回答未决问题。继续之前先让我评审。`
- `/poteto-mode 先写一份教程，说明我应该如何使用 <new package>，再用 /teach 解释它为什么比现在的方案好。`
- `请 /arena 针对这段讨论和我们的方法给出独立意见。`
- `/poteto-mode 将这个设计转成计划。拆成小而可验证的 PR，每个 PR 都有自己的验证步骤。`
- `/poteto-mode 规划从 <library> 到 <target> 的迁移。拆成小而可验证的 PR。结果必须与原版完全一致，包括已有缺陷。`

## 评审与交付

- `/interrogate 带着质疑审查整个分支。暂时不要改动任何东西。除非是真实缺陷或回退，否则不要挑小毛病。` 也要阅读 Dropped（舍弃项）清单。
- `/no-prose <dir or repo>` 审查指定目录或仓库中面向代理的 Markdown，用代码和静态检查落实可强制执行的规则，再以盲法消融评估精简剩余内容。
- `/create-formal-verification-skill 证明 <module> 中的 <property> 始终成立，即使 <steps> 交错执行或重试也不例外。` 合并或重构该代码后，运行 `/maintain-formal-verification-skill`。
- `/swarm 对 <dir> 下的每一个包运行各自的检查脚本。每个包分派一位执行者。汇成一份报告。`
- `/poteto-mode 创建 PR（open the pr）。按顺序拆成小提交，把证据放在描述里。`
- `/poteto-mode 跟进这个 PR（babysit this pr），让检查全部通过。` 只查状态时：`/poteto-mode 检查 PR <number>（check on pr）。还有未解决的问题吗？`
- `/poteto-mode 按顺序合入整组变更（land the stack）。`

## 离开与回来

- `/poteto-mode 我要睡觉了（im going to bed）。从 <base> 新建工作树，在其中完成 <goal>。完成判据为 <checks>。保留决策日志。提交前不必问我。用 /loop 一直做到完成。如果过了几个小时还是实在无法推进，就停下来写明原因。`
- `/show-me-your-work 告诉我你昨晚做了哪些工作。` 先看 Attention（需要关注）一节。
- `/ketchup` 帮你了解本次聊天中自你上条消息以来的进展，列出所有等你决定的事项。
- `/poteto-mode 全自动处理这个队列（full autopilot on this queue）。各个事项相互独立。`
- `/poteto-mode 自动处理这些改动，但不要合并（autopilot these changes, but don't merge）。由我来合入。`
- `/reflect 记录这次学到的经验，让下次执行时不再重犯。` 只批准能改变未来决策的修改。
- `/bro` 用通俗的话重述上一条回复。
