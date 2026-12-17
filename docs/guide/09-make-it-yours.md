# 按你的习惯定制

poteto-mode 体现的是作者个人的习惯。它底下的工作流程、任务路由和模型分工，也可以用来落实你的习惯。本页涵盖生成个人模式、记录一场会话的经验、用仓库结构防止代理重犯错误、精简给代理看的说明、编写专用技能，以及如何验证技能改动确实有用。

可以从很小的范围开始。第一天既不需要很多技能，也不一定要启用整个插件。先用直白的提示做任务，看看代理在哪些地方失手。同一种问题出现两次，再补技能或检查。

## 用 `/automate-me` 生成自己的模式

```text
/automate-me
```

不用从头描述自己的风格，[`/automate-me`](../../skills/automate-me/SKILL.md) 会从历史记录里归纳。它读取当前工作区近期的会话，找出你对回复方式、委派、验证、代码、文风和工作流程的反复偏好，再请你确认哪些确实符合你的习惯。接着，它通过 Cursor 内置的 `create-skill` 流程起草 `.cursor/skills/<your-name>-mode/SKILL.md`，用 [`/unslop`](../../skills/unslop/SKILL.md) 整理草稿，再从独立工作树开 PR，让你像审查其他改动一样审查它。

习惯变了，可以再跑：

```text
/automate-me update my mode skill with everything since its last edit
```

更新模式只查技能上次变动之后的记录。你没有否定的规则会保留，有新证据的会修订，只有发现新的规律时才增补章节。

## 用 `/reflect` 记录一次会话的经验

刚做完一项让你学到一些东西的任务时，运行：

```text
/reflect that took way too long. capture what we learned so the next run doesn't repeat it.
```

[`/reflect`](../../skills/reflect/SKILL.md) 会阅读会话，只保留能改变未来代理做法的经验，并将建议归入 `Accepted`（采纳）、`Rejected`（不采纳）和 `Backlog`（待处理）。改动技能前一定等你批准。只有建议确实能改变后续决策，才值得采纳。一次反常经历不足以定成规则。

<a id="fix-the-environment-with-correct"></a>
## 用 `/correct` 从工作环境上解决问题

如果你一再纠正代理的同一种错误，应该把修复落到仓库里，而不是留到下一次提示。按约束的可靠程度排序：

1. 通过架构或更好的数据结构，让这类错误根本无法发生。
2. 用类型、lint 或 CI 检查阻止错误，让报错明确说出怎么改。
3. 用测试抓住错误。
4. 把规则写进文档或代理指令。代理忽略规则时，没有任何检查会随之失败，所以这个办法排最后。

人工审查不在这张表上。这套做法就是要解决审查者每次都得在 PR 里抓同一个错误的问题。用 [`/correct`](../../skills/correct/SKILL.md) 来做：

```text
/correct agents keep calling the database client directly instead of going through the repository layer
```

它会阅读最近的提交、回退、审查评论，以及说明临时变通方案的注释，将错误按类型归类。同一类至少出现两次才纳入处理。它优先处理最常见的类型，每一类用能奏效的最高层约束来解决，单独提交，并用真实的历史错误证明新增检查确实会失败。它也会在代理指令文件里留一张表，把每条规则和强制执行它的机制对应起来；如果一条规则没有对应机制，再发生时就能识别为重犯。回复会列出每类错误、相关证据、选用的约束层级，以及更高层级为何用不上。

不带参数运行时，它会自动从历史里找出这些问题。`/reflect` 和 `/correct` 各有侧重：`/reflect` 针对一次会话改进技能，`/correct` 改造仓库，防止某类错误重现。如果修复涉及建立新的边界，就搭配 `/architect`。[并行推进多个项目](./07-overnight.md#run-many-projects-in-parallel)有一个将两者应用到整个仓库的提示示例。

## 用 `/no-prose` 精简给代理看的文字

```text
/no-prose
```

[`/no-prose`](../../skills/no-prose/SKILL.md) 会审查范围内写给代理、未结构化的 Markdown，包括 `AGENTS.md`、`CLAUDE.md`、`.cursor/rules/**`、`.cursor/skills/**` 和架构文档。它把可以自动约束的要求写成代码、类型、lint 规则或测试，再删掉已经被代码或现有检查落实的文字。如果还有文字留存，就按 [Eval 工作流程](../../skills/poteto-mode/playbooks/eval.md)做三组盲法消融对比，预先设好裁剪标准，没达到标准的文字就删。

`/correct` 与 `/no-prose` 的出发点不同。`/correct` 从反复出现的代理错误出发，把修复变成可执行的约束；`/no-prose` 自上而下审查现有文档、规则与技能，删去未通过盲测的说明。

## 编写一项专用技能

如果你已经知道要固化的工作流程：

```text
/poteto-mode write a skill for verifying database migrations in this repo
```

编写技能会匹配 [Authoring or modifying a skill 工作流程](../../skills/poteto-mode/playbooks/authoring-a-skill.md)。它通过 Cursor 自带的 `create-skill` 创建技能，校验文件头部元数据与链接，再通过 Opening a PR 工作流程提交。给代理看的说明比写给人的文章更需要精确，因为一句不合适的文字以后可能会被代理当成指令。不必手写一份 `SKILL.md` 碰运气，把校验交给流程。

有两种情况各有专门的生成器。如果技能需要操作应用、证明行为正确，就做应用验证技能，使用 [`/create-verification-skill`](../../skills/create-verification-skill/SKILL.md) 和 [`/maintain-verification-skill`](../../skills/maintain-verification-skill/SKILL.md)。如果要以模型检查器、证明工具或其他验证器来检查代码的一条性质，就做形式化验证技能，使用 [`/create-formal-verification-skill`](../../skills/create-formal-verification-skill/SKILL.md) 和 [`/maintain-formal-verification-skill`](../../skills/maintain-formal-verification-skill/SKILL.md)。两种做法都可以参阅[验证结果并提交 PR](./06-verify-and-ship.md#prove-a-property-with-a-formal-verification-skill)。

## 用 `/technical-writing` 按标准写文档

技能之外，还有文档、RFC、README、PR 描述和提交说明需要写：

```text
/technical-writing review the readme changes
```

[`/technical-writing`](../../skills/technical-writing/SKILL.md) 会按层次检查文稿，目标是让疲惫的工程师第一遍就能看懂。它先选定文档体裁：教程、操作指南、参考资料或原理说明；之后逐句看谁做什么、每句是否只说一件事、有没有歧义。你可以用它检查自己或代理刚写的文档，也可以在请代理写之前就指定。

## 对技能改动做盲测

一项技能改动会影响之后的每次会话，所以值得像实验一样验证。采用别人写的技能也同理。先确认它确实让代理更擅长你的任务，再保留它。

```text
/poteto-mode run the eval playbook on this skill change. same task for both variants, candidates stay blind.
```

技能反复漏掉你明知应该做到的事时，可以让改动和验证在同一任务完成：

```text
/poteto-mode update the review skill so it flags missing migrations, and eval the change.
```

一开始就要求评测，比较容易避免误判。一项修复如果只针对一次失败会话，往往会过度贴合那次经历。改得多了，技能就可能偏离原本目的。评测能在发布前发现这种漂移。

[Eval 工作流程](../../skills/poteto-mode/playbooks/eval.md) 主要防的是观察者效应：代理一旦知道自己在受评测，行为就可能变样。因此，各候选代理会在清理过的独立目录中收到看起来与实际工作无异的任务，不会看见 “eval” 或 “candidate” 两个词，也不知道其他候选是否存在。由同一位评审按中性标签为所有结果打分。有没有按流程串联执行，要看候选实际读过哪些文件，不靠它自称读过哪些文件。

采信评测结论前，亲自看完每份输出。如果你和评审意见不一致，先检查评分标准是否合理，不必先怀疑自己的判断。

## 用 `/make-bot-ui` 创建机器人操作页面

Grok Bot 用户在特定场景下可以用 [`/make-bot-ui`](../../skills/make-bot-ui/SKILL.md)。它会生成一个小页面，通过按钮调用 webhook 流程来唤醒机器人。例如，你可以滑动浏览审查队列，每划一项，就请机器人处理那项。webhook 的发送密钥由本机服务器保管，不会出现在浏览器或聊天中。这项技能也涵盖如何让页面通过 Tailscale 访问。

**常见误区：**技能在任务里表现不好，不要顺手在同一个任务里改它。给技能修复单独开 PR，原任务继续做。把技能改动混在功能里一起提交，审查时容易漏掉，也无法单独评估效果。

下一篇：[提示示例与常见误区](./10-recipes-and-pitfalls.md)。
