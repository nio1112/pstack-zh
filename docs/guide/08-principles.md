# 用原则名称引导代理

pstack 把 24 条原则各自写成一项技能。`/poteto-mode` 开始处理多步骤任务时，会先读原则索引，应用当前任务触发的原则，并在回复中写明用了哪一条、它改变了哪个决策。

使用原则时，直接说出名称来引导代理，不用像调用技能一样另起一条命令。每个名字对应代理读过的一条完整规则，所以一句话就能比一长段指示更准确地纠偏。

## 怎么用原则纠偏

假设代理准备在三个现有适配器上再叠一个新的：

```text
use subtract before you add. delete the obsolete adapters first, then design what's left.
```

假设代理看到构建通过，就说工作完成了：

```text
apply prove it works. run the real import flow and show me the written records.
```

假设两路并行方案准备往同一分支写入：

```text
separate before serializing shared state. give each attempt its own worktree, no locks.
```

这些短句之所以管用，是因为背后的规则足够具体。代理仍然要在回复里说明，规则究竟改变了哪个决策。如果只是引用原则名称，没说决策有何变化，那就没有真正用上它。

## 24 条原则速览

核心原则决定要做多少，以及什么时候重新考虑设计：

- [Laziness Protocol](../../skills/principle-laziness-protocol/SKILL.md)：优先考虑删减，再找能解决问题的最小改动。
- [Foundational Thinking](../../skills/principle-foundational-thinking/SKILL.md)：先选定核心数据结构，再写业务逻辑。
- [Redesign from First Principles](../../skills/principle-redesign-from-first-principles/SKILL.md)：融入新需求时，按它从第一天就已存在的情况来设计。
- [Attack the Premise](../../skills/principle-attack-the-premise/SKILL.md)：两次或更多修复失败时，写下它们共有的前提假设，直接验证，再做下一次修复。
- [Subtract Before You Add](../../skills/principle-subtract-before-you-add/SKILL.md)：先去掉已无用的部分，再在剩下的基础上扩展。
- [Minimize Reader Load](../../skills/principle-minimize-reader-load/SKILL.md)：减少层级和隐含状态，别让读者同时在脑子里记太多东西。
- [Outcome-Oriented Execution](../../skills/principle-outcome-oriented-execution/SKILL.md)：重写时让各项改动向目标设计收敛，不把用完即弃的临时兼容状态留下来。
- [Experience First](../../skills/principle-experience-first/SKILL.md)：优先考虑用户能得到什么，不为实现方便牺牲体验。
- [Exhaust the Design Space](../../skills/principle-exhaust-the-design-space/SKILL.md)：没有先例时，做两三个不同方案的原型来比较。
- [Build the Lever](../../skills/principle-build-the-lever/SKILL.md)：把操作或验证写成脚本，方便审查者复跑。代理反复手动做同一件事时，就让它写出自己最想要的工具或技能。能靠脚本稳定完成的步骤交给脚本，把需要判断的工作留给代理。

架构原则决定状态、校验与兼容处理应放在哪里：

- [Model the Domain](../../skills/principle-model-the-domain/SKILL.md)：把反复出现的规则放进同一个结构里，不散落在各处的条件分支里。
- [Boundary Discipline](../../skills/principle-boundary-discipline/SKILL.md)：在边界校验数据，到了内部就信任类型。
- [Type System Discipline](../../skills/principle-type-system-discipline/SKILL.md)：让类型无法表达非法状态。
- [Make Operations Idempotent](../../skills/principle-make-operations-idempotent/SKILL.md)：不论重试几次，操作最终都进入同一个状态。
- [Migrate Callers Then Delete Legacy APIs](../../skills/principle-migrate-callers-then-delete-legacy-apis/SKILL.md)：在同一轮改动里完成调用方迁移并删掉旧 API。
- [Separate Before Serializing Shared State](../../skills/principle-separate-before-serializing-shared-state/SKILL.md)：先拆掉不必要的共享，再考虑同步协调。

验证原则说明什么才算证据：

- [Prove It Works](../../skills/principle-prove-it-works/SKILL.md)：验证实际交付物，不拿间接指标代替。
- [Fix Root Causes](../../skills/principle-fix-root-causes/SKILL.md)：先复现问题并追到根因，再改代码。
- [Sequence Work into Verifiable Units](../../skills/principle-sequence-verifiable-units/SKILL.md)：把工作拆成可验证的小步；验证完一步再做下一步。
- [Test Behavior, Not Implementation](../../skills/principle-test-behavior-not-implementation/SKILL.md)：测试代码使用方可以观察到的行为。行为变坏时测试该失败，只换内部实现时测试仍应通过。
- [Explain the Number](../../skills/principle-explain-the-number/SKILL.md)：在采信或汇报一个实测数字前，说清楚限制因素，并排除测错对象的可能。[`/benchmark-checklist`](../../skills/benchmark-checklist/SKILL.md) 将它拆成七个问题，每项都靠实测回答。

委派原则让并行工作有条不紊：

- [Guard the Context Window](../../skills/principle-guard-the-context-window/SKILL.md)：大量阅读交给子代理，主聊天保留结论。
- [Never Block on the Human](../../skills/principle-never-block-on-the-human/SKILL.md)：可撤销的工作先推进，再把结果交给人看。

最后还有一条用于落实其他原则的原则：

- [Encode Lessons in Structure](../../skills/principle-encode-lessons-in-structure/SKILL.md)：一条建议说了两次，就把它写成 lint 规则、检查或脚本。[`/correct`](../../skills/correct/SKILL.md) 会把这个做法应用到整个仓库，见[按你的习惯定制](./09-make-it-yours.md#fix-the-environment-with-correct)。

不用背这张表。先浏览一遍，等你发现代理做错了，而这里有一条原则本可以制止它，再回来找名字。多用几次，自然记得住。

下一篇：[按你的习惯定制](./09-make-it-yours.md)。
