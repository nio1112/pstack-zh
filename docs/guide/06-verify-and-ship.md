# 验证结果并提交 PR

“能编译”不算验证证据。[Prove It Works 原则](../../skills/principle-prove-it-works/SKILL.md)要求代理在报告成功前检查实际交付物；你要做的是说清楚这个交付物该怎么检查。本页会讲如何提前写清验收条件、核查性能数据、为应用生成验证技能、用形式化方法验证测试不易覆盖的性质，以及如何开 PR、推进到合并。

代理工作最慢的往往是验证，因为这一步通常得等人来做。让代理能自行验证，你就不再是瓶颈。跳过验证，只会让更多代理更快地产出一批需要你重查的结果。

![原型飞机沿真实试飞路线飞行。她用秒表计时，机器人拍摄并逐项记录；终端显示验证通过，证据已保存。](./images/verification.jpg)

## 提前写清验收条件

第一条提示就说清楚怎样才算完成，用你自己的话即可：

```text
/poteto-mode add json output to this command. text output stays byte-identical, the json parses, both run against the sample project. show me the evidence.
```

这样代理就有了三个可以实测的条件，不必猜你的期望。回复应该给出实际运行的命令与输出。如果某项检查跑不了，就明确标为“结论不明”。只给肯定的结论、不附证据，是个警讯。

检查方式应与改动匹配：

- 改 CLI，就运行真实命令。
- 改 UI，就在运行中的应用里走一遍改动的流程。若必须逐像素匹配参考画面，[Visual parity 工作流程](../../skills/poteto-mode/playbooks/visual-parity.md)会把截图与固定基线逐项比对，不凭肉眼判断。
- 改解析器或迁移逻辑，就重放已保存的输入。
- 改性能，就对比改动前后的性能剖析结果。
- 改存储，就把写入的值读回来核对。

要求代理给出你能亲自查看的证据，例如同一个测试修复前失败、修复后通过的结果，前后对照视频、执行轨迹或截图。如果修复已经合并，就请它在 main 上再跑一次同样的检查。证据比听起来合理的解释更有说服力，你不必重跑全程也能复核。

遇到改动很小、影响却不确定的 diff，可用 [`/blast-radius`](../../skills/blast-radius/SKILL.md) 查清它还可能破坏哪里。这项技能会找出决定改动安全与否的关键事实，并通过运行代码来验证，而不只是论证。

<a id="vet-a-measured-number-with-benchmark-checklist"></a>
## 用 `/benchmark-checklist` 核查实测数据

前后对比数字最容易因疏忽而失真。缓存已经预热、一组用了调试构建，或关键工作根本不在计时区间内，这些都能制造看似可信的提速。用数字汇报或做决定前，先输入：

```text
/benchmark-checklist vet the export speedup before it goes in the pr
```

[`/benchmark-checklist`](../../skills/benchmark-checklist/SKILL.md) 会问七个问题，每项都需要实际运行的证据：

1. 数字受什么因素限制？为什么不是现在的两倍？
2. 每组是否都按生产环境的配置调优后再运行？
3. 结果是否超出磁盘带宽、CPU 核数等物理限制？
4. 有没有报错，或者返回了错误的结果？
5. 交替运行多轮能否复现？中位数与波动范围是多少？
6. 在用户实际等待的端到端路径上，这项改动有多大影响？
7. 工作是否真的发生在计时区间内？

结论会标为“更快”“更慢”“无可测差异”或“结论不明”，并附上运行次数、数值范围和限制因素。说不清瓶颈，或者有一组没有按生产配置调优，就标为“结论不明”。`/poteto-mode` 在 Perf issue 和 Hillclimb 流程里已自动执行这张清单；只有你在这两个流程之外做了测量，或别人的数字看上去好得不太可信时，才需要手动调用。这是 [Explain the Number 原则](../../skills/principle-explain-the-number/SKILL.md)的一种具体用法。

<a id="create-a-project-verification-skill"></a>
## 为项目创建验证技能

前面说“在运行中的应用里走一遍”，其实有个前提：代理要能用脚本操作你的应用。如果项目已有这套能力，直接利用；如果没有，就运行：

```text
/create-verification-skill
```

[`/create-verification-skill`](../../skills/create-verification-skill/SKILL.md) 会先调查仓库，而不是把问题都丢给你。它确认用户会操作哪些功能、应用在本地如何启动、哪些工具能驱动应用、怎样的证据能证明行为正确，以及能否同时运行两个实例。它优先选现有测试工具，其次考虑浏览器与 CDP、PTY 或直接发 HTTP 请求。只有代码回答不了的问题才会问你。

生成器会写入 `.cursor/skills/verify-<app>/`，为代理提供具体的 Launch、Doctor、Drive、Evidence 与 Cleanup 章节；如果还配套脚本，则加上 Helpers 章节。它还会在 `features/` 下建功能索引，记录应用有哪些功能、每项功能用什么结果来证明。[完整功能图示例](../../skills/create-verification-skill/references/feature-map-example/) 用 README 作索引，每项功能单独一份文件，并包含四个必需的二级标题。交给你前，生成器会把技能完整走一遍：启动、检查环境、驱动一个功能、保存证据、清理，再确认证据没有被清理掉。如果这一轮没通过，不要用生成结果。

从此，“在应用里验证”就是任何代理都能在这个仓库里执行的一步，不需要再来回问怎么启动。你也可以在提示中指定技能和证据形式：

```text
/poteto-mode build the bulk-archive action. use /verify-<app> to verify your changes and show me a video and screenshots as proof.
```

```text
/poteto-mode repro this with /verify-<app>. if it repros on main, fix it and show me a video as proof.
```

验证技能能正常使用后，就能用 [`/swarm`](../../skills/swarm/SKILL.md) 按功能索引分工做一轮完整验证，再汇总结果。一组验证代理还可以扩大样本来确认性能收益，或者在 PR 发布前用模糊测试寻找回归。

把验证技能当作基础设施维护。将它提交到仓库，让团队里的所有人和代理都用同一种方式操作应用。再应用 [Build the Lever 原则](../../skills/principle-build-the-lever/SKILL.md)：如果代理总要临时写脚本点一遍应用，就做一个小型控制 CLI，供技能统一调用。这样既省 token，也让每次运行都可重复。适合代理使用的 CLI 通常具备以下特点：

- 少量可组合的命令，各自能完成实际工作，避免把功能拆成大量零碎命令。
- 有破坏性的操作都提供 `--dry-run`。
- 用子命令分层展示功能，不一次把所有选项堆出来。
- 报错信息告诉使用者接下来怎么做。
- 提供详细的 `--help`。
- 支持 JSON 等机器可读的输出。

也可以顺手让开发环境可重复搭建：准备预置数据和测试用户，并用一条命令每次以相同方式启动环境。

## 确保验证技能仍然有效

应用会变，功能索引也会过时。下面的命令至少每天跑一次，最好设成定时自动化，不用靠人记：

```text
/maintain-verification-skill
```

[`/maintain-verification-skill`](../../skills/maintain-verification-skill/SKILL.md) 会审查生成的技能：每个功能由一个只读代理并行审阅源码，然后在应用中实跑一次索引列出的全部功能。最终状态只有三种：`clean` 表示各项都已覆盖、不需要提交修改；`changed` 表示有一个只涉及验证技能目录、且修改已验证的 PR；`blocked` 会说清卡点。它不会改产品代码。如果实跑发现产品回归，它会如实报告，不用改文档把问题掩盖过去。

<a id="prove-a-property-with-a-formal-verification-skill"></a>
## 用形式化验证技能证明一条性质

应用验证只能证明实际走过的路径。有些错误藏在平时走不到的路径里，例如两次重试撞在一起、写入一半时锁过期，或状态变更乱序到达。测试很难覆盖这些情况。对于这类错误代价较高的代码，可以运行：

```text
/create-formal-verification-skill
```

[`/create-formal-verification-skill`](../../skills/create-formal-verification-skill/SKILL.md) 会从代码里选择要验证的目标：代码对外承诺的一条性质，违反时会伤害用户，而测试又很难触发相关情形。它选最有分量的目标，而不是最好验证的。也可以先在提示里指定模块或错误：

```text
/create-formal-verification-skill the job lease and retry logic. a job must never run twice at once.
```

要解决的问题决定使用的工具。想知道事件会不会以错误顺序发生，可以在小型设计模型上使用模型检查器；无论原始代码是什么语言，这类问题默认用 TLA+。想知道代码对所有输入是否都正确，就选直接分析代码的验证器。如果语言没有可用的验证器，代理会说明情况，再用自动生成的输入测试真实代码，不手写一个函数模型来代替。某条性质如果要在任意规模下成立，可能还需要证明。代理会说明选了什么工具，以及为什么。

它一次验证一条性质，也会在故意破坏该性质的代码版本上演示检查确实会失败。从没见过检查失败，就不能确定它真能抓到问题。如果现有代码已经违反这条性质，你会收到用项目术语写的简短反例步骤。它不会为了通过检查而改写原先声明的性质，也不会改产品代码，除非你提出要求。

它会写一个项目内的技能，告诉后续代理怎样判断改动是否碰到了已验证的代码、如何用一条命令跑检查，以及怎么区分真实缺陷与模型错误。交付前，生成器会在一个临时版本里故意破坏该性质，再按刚生成的技能跑一遍；检查必须能抓住它。交付说明会列出验证对象、工具、边界条件、发现和未覆盖范围。验证通过只证明模型或指定边界以内的性质，不代表整个系统都已验证。

技能还会记录每项检查覆盖的代码，以及检查最近一次与代码一致时对应的提交。合并或重构如果绕过技能，就可能出现检查通过、验证的却是早已不存在的代码描述。此类改动后，运行 [`/maintain-formal-verification-skill`](../../skills/maintain-formal-verification-skill/SKILL.md)。它根据代码更新验证，再次运行，证明每项更新后的检查仍能失败，并说明失败究竟是验证本身过时，还是代码确实有错。

## 用状态图展示行为

模型术语写出的反例或许能说服工程师，但负责定义产品行为的产品经理或设计师，需要用他们熟悉的方式理解问题。运行：

```text
/statechart what the user sees when they edit a note offline
```

[`/statechart`](../../skills/statechart/SKILL.md) 从 TLA+ 模型生成 Mermaid 状态图，把用户实际能看到的行为画出来。图与检查共用模型，不会各说各话。读者在意的规则，例如“离线时绝不会看到‘已同步’”，会成为不变量。图上会标出违反规则的状态，报告则用读者熟悉的表述给出到达该状态的最短路径。交付前，代理会把每条缺陷路径放回真实代码复现，避免把建模错误当成代码问题。它也可以把 Lean 4 证明编译为引理依赖流程图和证明树，标出未证明的部分、失败的步骤、原生代码和自定义公理。

## 提交 PR

```text
/poteto-mode open the pr. small ordered commits, evidence in the description.
```

[Opening a PR 工作流程](../../skills/poteto-mode/playbooks/opening-a-pr.md) 在独立工作树中开展工作，通过 rebase 将改动整理成可合并的小提交、清理 diff，写一份一分钟能读完的说明作为 PR 正文，并将 PR 标为可审核。后续改动可以叠成新的 PR，比不断往同一分支里塞内容更好。

## 用 Babysit 把 PR 推到可合并

PR 一开就可能遇到新阻塞：检查失败、审查者提出意见、主干有了新提交。把这些后续工作交给 [Babysit 工作流程](../../skills/poteto-mode/playbooks/babysit.md)：

```text
/poteto-mode babysit this pr. get it green.
```

Babysit 通过内置监听器监控 GitHub 上的 PR；在 Origin CLI 可用时，也可以用它。它按冲突、审查讨论串、CI 的顺序处理阻塞。它从不执行 rebase 或强制推送；遇到冲突或基线过时，会指出哪个分支需要你执行 rebase。它会仔细分辨评论，因为真人和机器人都可能把有效问题和噪声放在同一份列表里。有依据的问题会修复；误报会在对应讨论串给出反证。如果你只想看状态，问得具体一点，Babysit 就会只查状态，不启动循环：

```text
/poteto-mode check on pr 123. anything outstanding?
```

Babysit 到“可合并”就停。即使各项全绿也不会替你合并，因为合并是另一个决定。

## 用 Shipping 按顺序合并 PR

所有检查通过，不等于合并是安全的。准备好后，明确告诉代理：

```text
/poteto-mode land the stack.
```

[Shipping 工作流程](../../skills/poteto-mode/playbooks/shipping.md) 会在准备合并前分别验证每个 PR。每个 PR 都由一位新代理实跑验证，且核验人不是改动的作者。合并只从依赖栈底部开始，逐一合并连续通过验证的 PR；默认用 GitHub，有 Origin CLI 时也可以用 Origin。遇到第一个阻断这条链的 PR 就停，并报告具体哪一个。即使上层 PR 已验证，下层尚未验证时也必须等，否则合并上层改动会把下面缺乏验证的改动一并带进去。

下一篇：[睡觉时让工作继续](./07-overnight.md)。
