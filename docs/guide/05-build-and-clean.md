# 实现改动，清理差异

各份实现流程手册遵循同一个原则：你说清楚自己观察到了什么，让流程手册来要求证据。本页说明常见实现任务的提示词该写什么，以及怎样清理差异，让别人容易审查。

## 按任务类型给出已有线索

缺陷修复的提示词要描述症状，并要求先复现：

```text
/poteto-mode 这条命令重试后会输出两条记录。先复现，再修复并验证。
```

功能开发要写清楚想要的行为，以及哪些行为不能改变：

```text
/poteto-mode 增加 --json 选项。原有文本输出逐字节保持不变。两种输出都要验证。
```

重构要在调整结构之前固定行为基线：

```text
/poteto-mode 把解析逻辑移到一个模块里，行为必须完全不变。先记录当前输出，再证明改动后它没有变化。
```

性能任务要给具体测量值，不要只说主观感受：

```text
/poteto-mode 在这组测试数据下，启动耗时 1.8 秒。追踪耗时，修复实测确认的原因，并展示改动前后的数据。
```

这些任务各自会匹配对应的流程：[缺陷修复（Bug fix）](../../skills/poteto-mode/playbooks/bug-fix.md)、[功能开发（Feature）](../../skills/poteto-mode/playbooks/feature.md)、[重构（Refactoring）](../../skills/poteto-mode/playbooks/refactoring.md)和[性能问题（Perf issue）](../../skills/poteto-mode/playbooks/perf-issue.md)。流程会补上你没写的步骤：先复现再修复、先明确数据结构再实现、先确定行为基线再调整结构，以及先剖析性能再优化。

如果要持续改善单个指标，用[逐步优化（Hillclimb）流程](../../skills/poteto-mode/playbooks/hillclimb.md)。给出指标、目标和最低尝试次数，它便用固定不变的测量环境循环验证，每次只验证一个假设。只保留实测有收益的改动，其余全部撤回。

两个性能流程都会用 [`/benchmark-checklist`](../../skills/benchmark-checklist/SKILL.md) 审查数据。Perf issue 审查基线以及此后得到的每个数值；Hillclimb 则在锁定测量环境前验证该环境。[验证与交付](./06-verify-and-ship.md#vet-a-measured-number-with-benchmark-checklist)说明什么时候该手动使用它。

有时你只需要知道原因，还不想马上修。对于运行中的症状，如内存泄漏、空闲时 CPU 空转或显示异常，[运行时取证（Runtime forensics）流程](../../skills/poteto-mode/playbooks/runtime-forensics.md)会对运行中的进程加上观测手段。有现成的性能剖析文件时，用[跟踪取证（Trace forensics）流程](../../skills/poteto-mode/playbooks/trace-forensics.md)读取该文件，并把耗时的栈帧对应到源代码。两者都只给诊断，不做修复：

```text
/poteto-mode 这是启动缓慢时录下的 cpuprofile。告诉我时间花在哪里，对应哪几行源码。先不要修。
```

## 用 `/tdd` 先写一个会失败的测试

如果缺陷能用成本很低的本地测试复现，只需很短的提示词：

```text
/tdd 实现
```

上下文清楚时，这就够了。[`/tdd`](../../skills/tdd/SKILL.md) 会先写最小的测试，确保它确实因预期中的问题而失败，再修复并重新运行测试。如果必须搭建大套测试环境，或使用容易失效的模拟对象，技能会说明情况，并改用最接近的可执行检查。如果运行真实命令能提供更扎实的证据，不要硬写测试。

## 按名称加载 TypeScript 规则

[`typescript-best-practices`](../../skills/typescript-best-practices/SKILL.md) 把类型系统原则变成可执行的规则：使用可辨识联合类型、在边界使用 `unknown`、穷尽处理各个分支、从 schema 派生类型。它不会自动加载，任务涉及 `.ts` 或 `.tsx` 时，请输入 `/typescript-best-practices`。

## 提交前清理

[开 PR（Opening a PR）流程](../../skills/poteto-mode/playbooks/opening-a-pr.md)会在每次提交前对差异运行 `/deslop`，pstack 的 poteto-mode 则会用 [`/unslop`](../../skills/unslop/SKILL.md) 清理 PR 描述和提交说明正文。`/deslop` 随 `cursor-team-kit` 插件提供，不包含在 pstack 中。如果没有它，可以直接用自然语言要求同样的结果：删掉复述代码行为的注释、缺乏依据的防御性检查、已经失效的兼容路径，以及与任务无关的修改。

对文案用 `/unslop` 时，只要给出清理对象和额外规则：

```text
/unslop 清理 README 中的改动，不要用长破折号
```

你可以逐渐形成自己的简写，比如 `unslop that, tighten it`（清理并精简那段内容），虽然很短，技能也能理解你的意思。

## 用 `/no-comments` 审查并删减注释

注释要单独检查，而且不要让写注释的代理来审自己的。它也会像你维护自己的注释一样，为自己写的内容辩护。所以正式评审前，先请另一个代理从头看看：

```text
/no-comments 审查这次改动
```

[`/no-comments`](../../skills/no-comments/SKILL.md) 会启动 [Comment Sicko](../../agents/comment-sicko.md)，一位只读审查员。它只允许保留少数几类注释：许可证头部、公开 API 的文档注释、解释了代码本身无法说明的问题的链接，以及说明某项行为为何不得不迁就无法更改的外部依赖的注释。其他注释全部去掉。即使代码是你自己写的，某个地方出人意料，也不能成为保留注释的理由；那条注释会以重构标记的形式退回，由 `/no-comments` 从根因修复它认可的问题。如果注释声称存在某种约束，比如“不要删除”，技能会建议把限制写进类型、测试或静态检查规则。不管选哪种方式，原注释都会移除。

记清分工：`/deslop` 清除代码里的冗余，`/unslop` 清理文案，`/no-comments` 则把注释交给没写过它们的人审查。

**常见误区：** 清理不是可有可无的润色。如果差异里还堆着复述代码的注释和没用的防御性代码，评审者会认为工作还没做完；下一个缺陷也容易藏在那堆额外代码里。感觉差异被不必要的内容撑大了，提交前就说 `deslop it`（清理一下），不要等评审指出来。

下一页：[验证与交付](./06-verify-and-ship.md)。
