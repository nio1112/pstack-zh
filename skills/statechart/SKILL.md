---
name: statechart
description: "用 TLC 检查 TLA+ 模型，或检查 Lean 4 证明，并用 Mermaid 绘图。对 TLA+，报告触发缺陷的最短路径；对 Lean 4，用通俗英语展示引理依赖图和证明树，指出证明缺口、失败步骤、原生代码和自定义公理。适用于 /statechart。"
disable-model-invocation: true
---

# Statechart

用用户熟悉的语言，画出 TLA+ 系统的状态转换过程或 Lean 4 证明的推导过程。

## 运行

`scripts/statechart` 可用以下任一运行时执行 `scripts/statechart.ts`：Node 22.18 至 22.x、Node 23.6 或更高版本、Bun 1.1.5 或更高版本，或 Deno 2.0 或更高版本。在原生 Windows 环境中，使用 Node 22.18 至 22.x 或 Node 23.6 及以上版本，运行 `node --disable-warning=ExperimentalWarning <skill dir>/scripts/statechart.ts`。第一个位置参数决定使用 TLA+ 还是 Lean 4 模式。两种模式下，`--out DIR` 都必须指向尚不存在的目录或空目录。

### TLA+ 模型

在仓库外的临时目录中编写 TLA+ 规约及其配置，然后运行：

```sh
<skill dir>/scripts/statechart SPEC.tla [--config FILE] [--view FILE] [--out DIR]
```

首次运行 TLA+ 时会通过 mise 安装 TLC 和 Java，需要联网。`--tactics` 仅适用于 `.lean` 文件；若输入为 `.tla` 文件，程序会以状态码 2 退出。

### Lean 4 证明

输入可以是 `.lean` 文件（固定使用 Lean `v4.34.1`），或独立的 `.lean` 文件（没有 `lean-toolchain`）：

```sh
<skill dir>/scripts/statechart FILE.lean THEOREM [--view FILE] [--tactics] [--out DIR]
```

- `THEOREM` 接受完整的声明名，或在 `FILE.lean` 中能唯一定位声明的点分后缀。若声明标为不安全，或定义并非定理，程序会以状态码 2 退出。
- 将 `--out` 指向仓库外的临时目录，以免图表写入工作树。若省略 `--out`，程序会把输出写入 `<short-theorem>-proof` 目录，该目录与 `FILE.lean` 同级。
- `--view FILE` 会把用通俗英语编写的视图模块应用于 `lemmas.mmd` 和 `proof.mmd`。
- `--tactics` 在 `proof.mmd` 的节点框内显示 Lean 证明策略的原始代码行。
- `--config` 仅适用于 TLA+ 规约；若输入为 `.lean` 文件，程序会以状态码 2 退出。
- 查找工具链时，先检查 `LEAN_SYSROOT`，再从包根目录查找 `lean` 和 `lake` 是否位于 `PATH` 上，最后检查 `mise` 通过 `http:lean` 安装的固定版本 `v4.34.1`。找到的每个可执行文件都必须报告版本 `v4.34.1`。若指定或实际发现的是其他版本，程序会以状态码 2 退出。
- 处理 Lake 包时，程序会在包内直接调用 `lake setup-file`。`lake setup-file` 会写入 Git 忽略的 `.lake/` 目录；若包内没有 `lake-manifest.json`，还可能创建该文件。请先将 Lake 包复制到临时目录，以免在工作树中生成 `.lake/`。

## TLA+ 工作流程

### 编写规约

- 把用户认可的每条规则都写成一项 `INVARIANT`。规则可以检查屏幕内容、返回结果、存储值或消息。补齐规则所需的变量，绝不能为了通过检查而放宽规则。
- 将 `Next` 写成多个动作的析取式，例如 `YouPressPlay \/ YouPressStop`。否则 TLC 会把每一步都命名为 `Next`。
- 如果一个状态没有任何后续步骤，即使是合法终态，也会违反 `NoDeadlock`。若已有 `INVARIANT` 或 `PROPERTY` 使用了 `NoDeadlock` 这一名称，死锁检查规则将改名为 `CHECK_DEADLOCK`。请在 `Next` 中加入一个不改变任何变量的终态动作，例如 `Done == phase \in {"paid", "failed"} /\ UNCHANGED vars`，并在 `step()` 中为它加上标签。

### 选择 TLA+ 图的形式

将用户使用的状态标签、箭头标签、阶段名称、配色和标题写进 `--view FILE` 指定的模块。该模块导出的 `state(vars)` 的返回值决定图的形式：

- 字符串绘制扁平状态图：`export const state = (v) => (v.paid ? "Paid" : "Paying");`
- 数组绘制带父状态的层次图：`export const state = (v) => v.main.split(".");`
- 对象为每个键绘制一个并行区域：`export const state = (v) => ({ Playback: v.playback, Volume: v.volume });`

标签应描述用户能看到或关心的状态，例如“正在付款”或“已持有租约，等待写入”，不要使用变量名。在 `vars` 中，TLA+ 序列表示为键从 1 开始的对象，因此 `v.pc[1]` 对应 `pc[1]`。集合用数组表示。

导出 `step(action, from, to)`，根据 TLC 动作名称和转换前后的 `vars` 为箭头加标签。用用户能观察到的事件描述变化，如“你按下播放键”或“连接失败”，不要写代码或 TLA+ 动作名。两个动作在图中产生同一转换时，给它们相同的标签，以便共用一条箭头。

如果某一步有前提条件，请用用户的说法写在标签末尾的方括号中，例如 `you press play [while the file loads]`（你按下播放键 [文件仍在加载时]）。在并行区域图中，不要手写其他区域的条件。命令会自动添加这类条件，例如 `[when Offline]`（处于离线状态时）；手写方括号会覆盖自动添加的内容。如果由一个未在标签中显示的值决定目标状态，就在标签里写清结果，例如“读取名单失败”。

视图还可以导出以下三个可选属性：

- `group(vars)` 返回阶段名称。若图中某个状态对应的模型状态分属不同组，则不为它着色。
- `colors` 将各组名称映射到 `blue`、`orange`、`purple`、`yellow`、`teal`、`tan` 或 `pink`。
- `title` 设置图的标题。

让 `state()`、`group()` 和 `step()` 的返回值只取决于各自的参数。对于每个模型状态，命令最多各调用一次 `state()` 和 `group()`；对于每个步骤，最多调用一次 `step()`。图和 `report.md` 会复用同一组结果。

图中会省略转换前后状态标签相同的步骤。如果用户必须看到这样的步骤，请细分对应的状态标签。

尽量将箭头控制在 20 条以内。先降低 `state()` 标签的细分程度：合并行为相似的值，省去用户不需要的细节，例如某次尚未完成、但返回后也不会带来任何变化的调用。保留每条缺陷路径上的所有状态，并保留全部标记。绝不能把 `breaks` 状态改成 `mayBreak`，也不能合并违反不同规则的状态。如果图仍过于拥挤，可为不必要的步骤返回 `null`，具体做法是在 `step()` 中筛掉这些步骤，例如适用于全部状态的重置操作或重复的箭头。隐藏步骤时遵循四条规则：

- 图中的每个状态都必须能从某个初始状态沿箭头到达。
- 若图中某状态在模型里还能继续转换，就为它保留至少一条出向箭头。
- 同一箭头对应的步骤要么全部隐藏，要么全部保留，以免缩小触发该转换的条件范围。
- 在交付说明中列出隐藏的步骤。

### 阅读 TLA+ 报告

- 如果图中某状态对应的所有模型状态都违反了规则，则标记为 `breaks`；如果只有部分违反，则标记为 `mayBreak`。图例（Legend）按标记列出被违反的规则，同一个标记可能合并多条规则，因此交付时要说明哪个状态违反了哪条规则。在并行区域图中，如果包含某状态的每一种区域状态组合都可能违反规则，该状态就会得到标记。如果某种组合可能违反规则，但其中没有任何状态已被标记，则给该组合中的所有状态加上标记。
- TLC 在遇到违规状态后仍会继续探索，因此图中也包含缺陷发生后的状态。无界模型可能永远运行下去。请缩小常量的取值或添加 `CONSTRAINT`。
- 使用 `VIEW` 或 `SYMMETRY` 时，TLC 会将等价状态合并为一个代表状态。箭头可能指向该代表状态，而不是这一步实际到达的状态。发生这种情况时，`report.md` 会注明。
- TLC 会对超出 `CONSTRAINT` 或 `ACTION_CONSTRAINT` 限定范围的状态检查规则，但不会继续探索这些状态，也不会检查它们是否死锁。只有当触发某个缺陷的最短路径止于越界状态时，图中才会画出该状态，`report.md` 也会列出这条路径。对于被 `ACTION_CONSTRAINT` 排除的步骤，TLC 仍会检查执行该步后的状态是否满足规则，即使另有路径也能到达同一状态。只有当某条触发缺陷的最短路径以被排除的步骤结束时，图中才会画出这一步。
- 命令先按原配置用单个工作线程运行 TLC。一旦发现规则被违反，就移除该规则并重新运行，直到不再发现违规。首次发现违规后，每次重跑最多探索 100,000 个不同状态。若重跑达到上限或因错误停止，`report.md` 会把跳过的规则列在“Rules not checked”（未检查的规则）下，图中不为这些规则加标记。这些规则可能成立，也可能被违反。要检查它们，请从配置中移除已发现违规的规则，或缩小模型。由于限制状态数量的模块会改变 TLC 的变量顺序，重新检查 `PROPERTY` 时可能得到不同的反例。
- `tlc.out` 保存 TLC 按原配置运行时的输出。如果图中省略了某条违规规则的缺陷路径，`tlc-RULE.out` 会保存发现该路径的那次运行的输出。如果 Java 使用 `-XX:+UseParallelGC` 运行且 TLC 重复发出第一条警告，`tlc.out` 只记录一次，因为 TLC 在 `-tool` 输出中会略去重复警告。

## Lean 4 工作流程

每次运行仅对 `FILE.lean` 做一次精化（elaboration），并向 `--out` 指定的目录写入最多四个文件：

- `lemmas.mmd` 用 `flowchart TD` 绘制定理依赖图，最多 60 个节点。每个引理先显示文档注释的摘要，必要时在词或分句的边界截断，下方再显示引理的短名称。图例中的 `Arrows mean uses` 表示箭头指向所使用的引理。实线只跨过编译器生成的辅助声明；标有 `via def` 的虚线跨过用户定义、不透明声明或归纳类型；粗线标出通往未证明项的最短路径。
- `proof.mmd` 在定理包含策略步骤时，用 `flowchart TD` 绘制证明树，最多 40 个区块。节点框会省略开头的类型和绑定变量声明，并从嵌套分支中去掉 `mp.` 之类重复的父级前缀。标准 Lean 分支标签 `mp`、`mpr`、`inl`、`inr`、`zero`、`succ`、`nil`、`cons`、`true` 和 `false` 会转换为通俗英语。未指定 `--tactics` 时，节点框不显示原始策略脚本，只展示命题、新增的局部假设、用到的引理和结果：`Proven`（已证明）、`Unproven gap (sorry)`（以 sorry 占位的证明缺口）、`Failing step`（步骤失败）、`Open goal`（目标尚未解决）或 `Depends on unproven gap`（依赖尚未补齐的证明）。
- `report.md` 列出审计结论、通往未证明项的最短路径、完整的公理清单、各区块中未经截断的假设、目标和策略脚本、引理陈述，以及仅针对目标定理的 Lean 诊断信息。
- `facts.json` 保存 `format: 1` 的 JSON 数据，由 `scripts/lean/Extract.lean` 生成。

### 编写 Lean 4 视图

在 `--view FILE` 指定的模块中，用通俗英语编写标题、命题摘要、分组名称和分支说明：

- `title` 可以是字符串，也可以是 `{ lemmas?: string, proof?: string }`。
- `lemma(info)` 可返回通俗的英文字符串、`{ label, group?, hide? }`、`null`（隐藏审计无异常的辅助引理）或 `undefined`。
- `group(info)` 可返回通俗的英文子图标题以替代原始模块名，也可返回 `null` 或 `undefined`。
- `branch(info)` 为证明树节点返回通俗的英文字符串或 `{ label, detail? }`。`info` 包含稳定的 `id`，例如 `"root"` 和 `"root.0"`，还包含 `goal`、`newHyps`、`tactics`、`lemmas`、`status`、`caseTag`、`rawCaseTag`、`depth`、`isRoot`、`isLeaf` 和 `times`。如果 `times > 1` 且折叠的各个分支目标不同，`info.goal` 的值为 `""`，`info.newHyps` 也为空。
- `caseLabel(tag, info)` 为拆分出的分支返回通俗的英文连线标签，或返回 `undefined`。

为保证结果可靠，编译器强制执行三条规则：

- 视图不得隐藏目标定理、包含 `sorry` 或失败步骤的节点、自定义公理、原生计算节点，以及任何依赖证明缺口或公理的引理。若视图试图隐藏其中任何一项，程序将以状态码 2 退出。
- 视图不得改变信任类别，也不能把尚未证明的分支标成绿色。状态类别、红色或琥珀色图形、粗线和信任徽标一律以 Lean 提取的事实为准。
- 当视图隐藏审计无异常的辅助引理时，编译器会把经过该引理的传递依赖边连接起来，并保留全部公理，确保 `checkAxioms` 与 `Lean.collectAxioms` 仍得出一致结果。图例和 `report.md` 会记录隐藏的引理数量。

### 退出码和信任边界

- 退出码 `0` 表示证明已闭合，所用公理不超出 `propext`、`Classical.choice` 和 `Quot.sound` 的范围。
- 退出码 `1` 表示审计发现问题：存在 `sorry`、目标定理中有失败步骤、仍有未解决的目标、使用了未经检查的原生代码（如 `native_decide` 或 `Lean.ofReduceBool`），或使用了自定义公理。
- 退出码 `2` 表示参数无效、`--view` 导出不正确或违反可靠性规则、固定的 Lean 版本不受支持、文件以 `module` 声明开头、找不到或无法唯一确定定理，或 `checkAxioms`、`checkTree` 中任一不变式检查失败。
- 退出码 `130` 或 `143` 表示运行被 `SIGINT` 或 `SIGTERM` 信号中止，工作进程组已终止，未写入任何文件。

提取证明策略时会对包内代码进行精化，因此 Lean 图只用于解释证明，不能替代独立构建或必须通过的公理验证。

## 展示图表

对于 TLA+，展示 `chart.mmd`；对于 Lean 4，先展示 `lemmas.mmd`，需要查看细节时再展示 `proof.mmd`。均使用 `mermaid` 代码块。

TLA+ 图最多展示 500 个状态，以 TLC 按原配置统计的数量为准。超过 500 个状态时，命令只绘制触发缺陷的路径；如果没有违反任何规则，则不会写入 `chart.mmd`。命令仍会逐条检查规则，并在 `report.md` 中列出状态数量和每条触发缺陷的路径。若要绘制整张图，请缩小模型。

用户要求图片，或图表过大、以文本形式难以阅读时，请按 `references/render.md` 的说明用 Pele 渲染。除非用户明确提出，否则不要改用其他渲染器。

## 交付结果

向用户提供每张图、对应的 Mermaid 源文本，以及将这些文件重新生成到新 `--out` 目录的命令。

- 对于 TLA+，每个缺陷单列一行，写明规则、用户对该规则的原话，以及 `report.md` 中分步编号的触发路径。说明哪些内容未纳入模型，并列明 `--view` 隐藏的步骤。
- 对于 Lean 4，先给出用通俗英语标注的引理图 `lemmas.mmd`，再附上可供进一步查看的 `proof.mmd`。列出每条通往未证明项的路径及 `report.md` 中的退出结论，并说明 `--view` 隐藏了哪些辅助引理。

如果 TLA+ 模型描述的是代码，请在真实代码上逐条重放触发缺陷的路径，编写测试或直接复现，每个动作对应一步。若未复现缺陷，在有证据证明并非模型出错之前，先按模型有误处理。
