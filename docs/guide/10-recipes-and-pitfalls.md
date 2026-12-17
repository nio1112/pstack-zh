# 提示示例与常见误区

这里先给出可以直接复制的提示，再梳理容易踩的坑。把示例里的路径和验收条件换成你的。这些提示故意写得像平时说话，技能能读懂这样的表达。

![她试吃做好的菜，机器人按照食谱盒备餐，操作台上方钉着写有 /how、/tdd 和 /loop 的提示卡。](./images/recipes.jpg)

## 了解陌生的子系统

```text
use /how first to understand how this initialization works. then use /why to figure out why it broke recently.
```

先弄清代码怎么运行，再追历史原因。每项技能的报告都会说明查过哪些来源，你可以判断答案有什么依据。

## 先复述杂乱的报告，再碰代码

```text
/poteto-mode read this thread. restate the underlying issue in your own words, in plain english. don't change any code yet.
```

如果代理理解错了，复述时就能发现，一句话就能拨正。先别告诉它你认为问题出在哪里，等它说出自己的理解再交流。`/in-your-own-words` 只做复述，不启动工作流程。

## 发送前把提示写得更清楚

```text
/sharpen write the onboarding doc for the new billing service.
```

代理会指出专家还会做哪些你没有提到的工作、会用哪些原始材料和工具方法，以及如何用独立检查验证结果。它只把这些写进一份更好的提示，不执行任务。你读过这版，确认意思对了，再发送。

## 先做原型，再选方案

```text
/poteto-mode prototype a few options for the settings layout. put them behind a switcher and send me screenshots of each.
```

用能跑起来的东西做选择，不靠方案描述。代理做原型时会亲自验证布局和操作节奏，不必事事来问你。

## 把定下来的设计变成计划

```text
/poteto-mode turn this design into a plan. small verifiable PRs, each with its own proof.
```

等设计定下来才做这一步。交付物就是计划，计划会说明由哪套工作流程执行。

## 为设计找第二意见

```text
ask /arena for a second opinion on this thread and our approach
```

把当前设计作为多个候选之一。汇总会告诉你并行评议是否找到更好的办法，还是独立证据支持原方案。和日后推翻高成本设计相比，这点开销很小。

## 并行检查相互独立的部分

```text
/swarm check every package under packages/ against its check.sh. one worker per package. one report.
```

每个工作代理各管一个包。主代理等所有结果回来后，给出一份 `PASS`、`ISSUES` 或 `BLOCKED` 报告，不把各个子代理的原始输出直接倒给你。

## 带着质疑审查分支

```text
/interrogate the whole branch, but skeptically. don't change anything yet. no nitpicks unless it's an actual bug or regression in behavior.
```

修饰条件决定行为。“先别改东西”把任务限制为只读；只提实际缺陷或行为回归，可以先滤掉无关挑剔，让有证据的问题更值得看。

## 从一个会失败的测试入手修 bug

```text
/poteto-mode repro the duplicate write first. if there's a cheap test path, /tdd it. then fix and rerun.
```

“如果有低成本的测试办法”很重要。为了写测试而强行用一堆脆弱的 mock，还不如直接运行真实命令，流程也允许代理如实说明。

## 复现并修复报告中的问题，拿出证据

```text
/poteto-mode repro this with /verify-<app>. if it repros on main, fix it and show me a video as proof.
```

“在 main 上能复现才修”允许在问题已经消失时提前停止。视频能让你还没看 diff 就知道它是否修对。

## 证明普通测试很少覆盖的性质

```text
/create-formal-verification-skill the retry queue. a message must never be delivered twice.
```

你会得到一条在明确范围内对所有情况都经过检查的性质。若现有代码已违反它，报告会用项目里的说法给出反例；以后代理每次改到这段代码，都可以运行留下的项目技能。

## 发出性能数字前先核查

```text
/benchmark-checklist vet this 40% speedup before it goes in the pr description
```

结论分为更快、更慢、无可测差异或结论不明，并附上运行次数、结果范围和限制因素。

## 不再反复纠正同一个错误

```text
/correct agents keep adding new config flags without registering them in the schema
```

把修复落到仓库的架构、类型、lint 或测试上，下一个代理就不会再犯同样的错误。

## 只问怎么做，不启动任务

```text
/poteto-help how do i get poteto-mode to stay on every turn?
```

你会拿到答案、一条可以发送的提示和来源链接。只有在你发送那条提示后，才会执行工作。

## 离开后也让任务按原约定执行

```text
im going to bed, keep going autonomously until every fixture passes. do not stop. keep a decision log i can audit in the morning.
```

完整约定见[过夜任务指南](./07-overnight.md)。如果任务与验收条件已经在聊天里定好，就可以用这条简短提示。

## 让跑偏的任务回到正轨

纠偏通常一句话就够：

```text
i said the goal is to repro. i did not ask for a fix yet.
```

```text
apply prove it works. show me the real output, not the build log.
```

```text
/unslop that, no emdashes
```

一般不用多说，关键是点对名字。[原则一览](./08-principles.md)可以帮你找到准确的说法。

## 把回复改成好懂的话

```text
/bro
```

整条提示就这一行。[`/bro`](../../skills/bro/SKILL.md) 会把上一条消息用日常对话的方式再讲一遍，减少术语，缩短篇幅。遇到技术解释很全、看完却没弄懂的回复，就用它。

## 接上你离开时仍在运行的聊天

```text
/ketchup
```

[`/ketchup`](../../skills/ketchup/SKILL.md) 会用明白话说明从你上次发消息后发生了什么，再列出等你决定的事项，以及它的建议、证据与风险。它在汇报时不会修改工作。

也可以运行 [`/ketchup-video`](../../skills/ketchup-video/SKILL.md) 观看进度回顾。它用一段带字幕的幻灯片视频说明变化，并在视频下方用文字列出等你决定的事项。

## 常见误区

- **在提示里逐一列技能。** “先用 /architect，再用 /arena，然后用 /interrogate”会打乱工作流程本已安排好的顺序。先说目标和限制，只有需要覆盖默认安排时才点名技能。
- **验收条件含糊。** “把它做好一点”没有为 `/loop` 提供可检查的条件。给一个能判定通过或失败的命令或交付物。
- **先说你猜的原因。** 代理会顺着你指出的方向查。先请它自己复述问题，再讲你的推测。
- **只看第一个设计就定案。** 只尝试一次，就容易锁死在模型想到的第一个方案上。请它多做几个原型，或用 `/architect` 提供证据后再选。
- **反复打磨抽象计划。** 对一份没有代码支撑的计划做对抗式审查，容易凭空制造不会发生的风险。先用原型解决未决问题，再审查做出来的结果。
- **让多个代理共用一个工作树。** 它们容易覆盖彼此的改动，也难以追踪是谁改了什么。用云端代理，或者明确“每种尝试各用一个工作树”。
- **循环还不可信就让它跑。** 不会自验的循环只会更快累积未经检查的改动。先让验证技能可用。
- **信任没核查过的数据。** 预热的缓存或者没跑到的代码路径都可以制造假提速。数字发给任何人或用来决策之前，先用 `/benchmark-checklist`。
- **靠手动反复纠错。** 聊天里纠正一次只对当前任务有帮助，`/correct` 可以改仓库，免得往后再犯。
- **用 `/arena` 追求覆盖率。** `/arena` 让多个代理尝试同一个设计或代码题，再选一个底稿，吸收其余方案的优点。`/swarm` 则负责分派不同范围，或分配明确的并行竞跑方案，等结果回来后汇成一份报告。
- **接受所有审查评论。** 机器人和人都可能把真问题与噪声放在同一份列表里。`/interrogate` 只保留重跑后有证据的发现，列出舍弃了什么以及原因，你可以在两个方向上改判。
- **把 `auto` 当作模型标识符。** `auto` 和 `inherit-parent` 都表示“省略模型字段，让子代理继承主聊天的模型”。分工细节见[设置](./01-setup.md)。
- **构建绿了就报告成功。** 构建只证明能编译。请代理给出实际运行的命令、走通的流程、读回的存储值或性能剖析，并在回复里附证据。
- **手写 `SKILL.md` 不走流程。** 交给 [Authoring or modifying a skill 工作流程](../../skills/poteto-mode/playbooks/authoring-a-skill.md)，才能过一遍校验和审查。

指南到这里。如果你是直接跳过来的，可以回到[设置](./01-setup.md)，实际跑一项任务。亲手用一次，比光读更容易记住这些做法。

返回[指南目录](./README.md)。
