# pstack 使用指南

用好 pstack 的关键，是不用事事盯着代理怎么做。你只需说明想要什么，以及怎样判断任务完成。`/poteto-mode` 会选用合适的工作流程，在各步骤调用相应的技能，最后给出证据。本指南用贴近实际工作的提示来演示这种做法。

你会学到：

1. [配置 pstack](./01-setup.md)。安装插件，选择模型。
2. [用 `/poteto-mode` 分派工作](./02-poteto-mode.md)。给它一个目标，看它怎样选择工作流程。
3. [先理解代码，再动手修改](./03-understand.md)。先做只读调查，再用 `/how`、`/why`、`/teach` 和 `/recall` 理清代码，之后才修改。
4. [先设计，再写代码](./04-design.md)。在实现定型前，借助 `/architect`、`/arena`、`/swarm`、`/interrogate` 以及原型和计划厘清设计。
5. [实现改动，清理差异](./05-build-and-clean.md)。学习构建工作流程，以及 `/tdd`、`/unslop` 和 `/no-comments`。
6. [验证结果并提交 PR](./06-verify-and-ship.md)。在真实应用上验证行为，用形式化方法检查测试不易覆盖的性质，通过 `/benchmark-checklist` 核查数据，再开一个范围清晰的 PR，推进到合并。
7. [睡觉时让工作继续](./07-overnight.md)。先验证循环可靠，再放手让它运行；写好过夜交接约定，保存可审查的决策日志，并使用 Project 和自动化扩展到多代理。
8. [用原则名称引导代理](./08-principles.md)。用 24 个名称，在任务进行中准确纠偏。
9. [按你的习惯定制](./09-make-it-yours.md)。创建自己的模式，用 `/correct` 解决重复错误，学习怎样测试技能变更。
10. [提示示例与常见误区](./10-recipes-and-pitfalls.md)。哪些提示可以直接用，哪些做法应避开。

第一次按顺序读。之后，每一页都可以单独查阅。

卡住或想不到该用哪项技能时，输入 [`/poteto-help`](../../skills/poteto-help/SKILL.md) 并附上问题：

```text
/poteto-help which skill should i use to review this branch?
```

它会回答问题、给出一条可以发送的提示，并附上答案所依据的技能或指南链接。实际工作会消耗 token，所以它不会替你开始；等你准备好，自己发送那条提示。也只有你主动输入帮助命令，它才会运行。

## 如果只记一条

用自己的话告诉代理目标和验收办法：

```text
/poteto-mode the export writes duplicate rows when a retry lands mid-run. repro first, then fix and verify.
```

不用写出工作流程名称，也不用罗列技能。“先复现”加上可验收的结果，已经足够让 `/poteto-mode` 选对流程。它会匹配 Bug fix 工作流程，把步骤列进待办，并在执行各步时调用相应技能。

下一篇：[配置 pstack](./01-setup.md)。
