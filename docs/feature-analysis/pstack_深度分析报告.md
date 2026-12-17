# pstack 深度分析报告与使用方案

> 结论先行。建议在日常开发中选用它的调查、复现、反例验证和交接方法。对于 Windows、GitLab 和分开发布的客户端与服务端，保留现有开发工具和发布权限。第一笔投入应放在一个能反复运行的业务验证用例上。

**分析基线**　2026-12-15，本地 `cursor/plugins` 仓库 `65f7ce60`，`pstack` 最近一次目录提交 `aa9d1dfe`，插件版本 `0.15.51`。分析对象为本目录，向上追踪了市场注册、Claude Code 生成器和 CI。具体版本见 [Cursor 清单](../../.cursor-plugin/plugin.json) 和 [通用清单](../../plugin.json)。本文将源码行为、流程约定、隔离实测和采用建议分开陈述。没有读取你的业务库、工单或聊天历史。下文的业务情境均为示例。

**阅读指引**　[返回中文指南与使用建议](../README.md)。想快速试用，先读第 2、6、9 节。想判断能否自动合并，先读第 4 节。想维护插件，重点看第 7、8、10 节。

## 1. 它解决的核心问题

AI 编程中最昂贵的错误经常发生在代码之外。模型选错了要修的现象，用一个内部函数的返回值代替用户结果，或者引用上一个提交的测试记录来证明当前版本。pstack 最有价值的设计，是把这些容易跳过的判断拆成可检查的动作。

| 易出错的决策 | pstack 怎么处理 | 剩下的责任 |
|---|---|---|
| 选错目标 | 先复述最小目标，按调查、缺陷、重构、性能等任务分流 | 人要界定可以改什么，什么操作要另行授权 |
| 多人沿用同一个错误前提 | 先定成功条件，尝试推翻前提，保留能复现的反例 | 同一份错误规格会让所有候选一起出错 |
| 验证强度不够 | 同一入口重放、检查副作用、对照变更前后 | 要有可运行的测试环境、隔离数据和观察手段 |
| 工作跨越多轮对话 | 用 Git、证据文件、决策记录和接手说明重建状态 | 旧证据是否覆盖新版本，仍要重新判断 |

底层分工决定了可靠性。读 Markdown、识别意图、选择工具、分派工作、解释证据，主要由宿主中的模型完成。GitHub 状态判定、图算法、部分证明审计和日志格式化有确定性代码。权限、审批、真实数据和最终副作用分别由宿主、代码平台及业务系统控制。**只要没人真正执行检查，一条写得再严格的规则也不会产生验证结果。**

## 2. 从用户入口到实际执行

### 2.1 先看谁在执行

[Cursor 市场](https://github.com/cursor/plugins/blob/65f7ce609b20660d4aee5dd5bd748df433459a0c/.cursor-plugin/marketplace.json) 指向 `pstack/`，插件清单注册 `skills/` 与 `agents/`。本版有 **60 个一级技能，其中 36 个命令型技能和 24 个原则技能**，以及 22 份 playbook、2 个代理定义。22 份流程是 `poteto-mode` 的内部文档，未另算成 22 个斜杠命令。60 个技能中 59 个声明 `disable-model-invocation: true`，例外是 `setup-pstack`。仅把项目放到磁盘上，无法保证宿主会自动采用它。

```mermaid
flowchart TD
    U["用户请求和权限范围"] --> H["宿主加载选中的技能"]
    H --> M["poteto-mode 匹配流程"]
    M --> Q["只读调查或计划"]
    M --> B["缺陷、功能、重构或性能"]
    M --> F["没有合适流程时用 figure-it-out"]
    Q --> A["引用、结论和未知项"]
    B --> V["明确可观察结果与基线"]
    F --> V
    V --> D["设计数据结构并隔离写入"]
    D --> E["实现或实验"]
    E --> T["在真实入口运行并检查副作用"]
    T -->|"未达标且有新假设"| E
    T -->|"证据不足"| G["记录缺口"]
    T -->|"结果符合预期"| R["报告和证据"]
    R -->|"任务及权限覆盖时"| P["开 PR、跟进、独立验收、合并"]
    P --> W["平台回读目标分支与最终状态"]
```

图中把建议的权限检查放在交付之前。原版若干流程默认继续到开 PR，接入团队时应显式改写终点。

- **模型选择**由 [setup-pstack](../../skills/setup-pstack/SKILL.md#L30-L72) 写入用户级 `~/.cursor/rules/pstack-models.mdc`。`medium` 对大多数默认角色降一级推理强度。候选数量另由列表长度决定，三个 `auto` 仍然是三个席位。预算档位没有限制总费用、代理总数或重试时长。重跑会覆盖整份规则文件。
- **流程选择**由 [poteto-mode](../../skills/poteto-mode/SKILL.md#L13-L29) 的触发条件、[原则索引](../../skills/poteto-mode/SKILL.md#L31-L72) 和 [流程列表](../../skills/poteto-mode/SKILL.md#L106-L110) 指导。模型读相关叶子文件，再将步骤放入待办。这里没有统一的程序入口为全部任务做状态转换校验。
- **上下文传递**靠任务说明首行引用 [worker.md](../../skills/poteto-mode/worker.md) 和绝对路径。[poteto-agent](../../agents/poteto-agent.md) 再读取总规则。切成通用代理、换宿主或恢复旧会话时，必须检查允许的写入、目标版本和验收条件是否被完整传递。
- **真实操作**由宿主的命令行、文件工具、外部服务或专用控制工具承担。[README](../../README.md#L261-L269) 明确把 `deslop`、`control-ui` 和 `control-cli` 留给 `cursor-team-kit`。尤其对于 WinForms，仍要找到能操纵实际客户端的方式。

### 2.2 同一句话，选择的流程会改变交付范围

| 要求 | 走哪条路 | 它要求补齐的证据及默认终点 |
|---|---|---|
| 解释一笔单据为什么重复 | [Investigation](../../skills/poteto-mode/playbooks/investigation.md)、[how](../../skills/how/SKILL.md)、[why](../../skills/why/SKILL.md) | 运行路径与历史动机分开，引用证据，止于解释 |
| 修复重复 | [Bug fix](../../skills/poteto-mode/playbooks/bug-fix.md) | 同入口先复现，按能区分假设的观测逐个排除原因，最小修复，原入口复测，默认进入开 PR |
| 新增防重规则 | [Feature](../../skills/poteto-mode/playbooks/feature.md)、[Architect](../../skills/architect/SKILL.md) | 先找状态所有者，比较两种形状，明确依赖与共享写入，验证后默认进入开 PR |
| 重构既有逻辑 | [Refactoring](../../skills/poteto-mode/playbooks/refactoring.md) | 先固定当前可观察行为，再比较新旧输出。发现原有缺陷要另立任务 |
| 分析操作慢 | [Perf issue](../../skills/poteto-mode/playbooks/perf-issue.md)、[Benchmark checklist](../../skills/benchmark-checklist/SKILL.md) | 先排除少做工作、失败快返、缓存和负载差异，交替比较，最终看用户等待时间 |
| 只交付实施方案 | [Multi-phase plan](../../skills/poteto-mode/playbooks/multi-phase-plan.md) | 依赖图、允许改动的文件、每项验收与先后顺序，交付计划即停 |
| 大型或难以归类的任务 | [Figure it out](../../skills/figure-it-out/SKILL.md#L15-L50) | 先定义能判失败的条件、基线和验证工具，再按假设循环，结果允许“证据不足” |

最值得照搬的一条是 [Attack the Premise](../../skills/principle-attack-the-premise/SKILL.md)。如果两次修复都依赖“重复来自按钮连续点击”，且都没解决问题，下一步先观察一次按钮事件是否对应两次外部业务结果。只出现一次 UI 事件时，应把注意力转向请求重试、后台重放和回执丢失。再加一层按钮锁无法检验原前提。

## 3. 多代理为什么有时有效，有时只增加成本

| 机制 | 工作如何切分 | 如何收敛 | 合适场景 |
|---|---|---|---|
| [swarm](../../skills/swarm/SKILL.md#L18-L41) | 拆成不同覆盖面，也可让多人做同题竞速 | 覆盖型要求每个必要分片有结果。缺指定 SHA 或方法的报告丢弃，补跑一次仍缺就记为缺口 | UI 调用点、API 写入口、后台回补路径分别找证据 |
| [arena](../../skills/arena/SKILL.md#L11-L48) | 同一题目、隔离目录，先定 3 至 6 个可评分标准 | 主代理逐项评分，尽量另请不同厂商裁判，选一个基础方案再吸收其他优点，合成后重验 | 领域状态归属、跨进程边界存在实质分歧 |
| [interrogate](../../skills/interrogate/SKILL.md#L9-L31) | 针对同一变更主动找反例 | 主代理重跑复现命令，合并同根因问题，保留全部已证实问题，不直接修复 | 用反例检验已成形方案 |

**拆分单位应是可独立得出结论的问题。** 若 UI、API、Job 都在决定“已完成”的含义，先由一个负责人确定状态定义、业务唯一键和重试语义。之后可并行读三处代码。不同 worktree 能隔离文件，不能隔离同一个 DEV 数据库、队列、测试账号和外部收件箱。

默认 Arena 在所有角色可用时会有三个候选和一位额外评委，主代理还要阅读、整合和复测。即使候选同时完成，评审与验收仍形成串行工作。若只有一处明确的空值处理，建立一个会失败的用例通常更划算。若所有候选共享“返回 200 就算成功”的错误前提，多数意见只会放大偏差。

尤其要留意 [interrogate](../../skills/interrogate/SKILL.md#L19-L25) 的证据门槛。它能有效剔除凭空猜测，也会过滤暂时无法运行的高影响问题。做跨仓库 MR 时，建议外层报告保留“已复现、静态证据充分、环境不足待验证”三栏。最后一栏写清所缺输入和能推翻判断的实验。

## 4. 深入 watch-pr 的判断逻辑

### 4.1 从外部 API 到本地结论

```mermaid
sequenceDiagram
    participant C as 命令行入口
    participant G as GitHub 读取层
    participant P as 策略函数
    participant O as 宿主或操作者
    C->>G: 解析仓库和 PR，必要时发现依赖栈
    C->>P: 固定本轮监控对象和参数
    loop 等待期间
        P->>G: 读取 PR 元数据及未解决讨论
        P->>G: 查询检查项，必要时回退到 GraphQL
        G-->>P: 返回结构化快照或查询错误
        P-->>O: 报告阻塞、等待、就绪或队列完成
    end
    O->>O: 单独核实目标分支、审批、实际测试版本与权限
```

1. [bootstrap.ts](../../skills/poteto-mode/scripts/bootstrap.ts#L17-L62) 计算 `package.json` 和 `bun.lock` 的组合哈希。缓存不匹配时在脚本目录执行冻结安装并重启。因此监听器只读远端状态，首次启动仍可能联网并写本地依赖。
2. [cli.ts](../../skills/poteto-mode/scripts/watch-pr/cli.ts#L91-L131) 区分单 PR、依赖栈和已入队的栈。默认每 60 秒轮询、300 秒整栈扫描，`timeout=0` 禁用截止时间，连续查询错误预算为 5。无人值守时应提供明确的时间上限。
3. [github.ts](../../skills/poteto-mode/scripts/watch-pr/github.ts#L458-L543) 通过 `gh pr view/list/checks` 读数据。自动发现只取最多 300 个开放 PR。[检查项](../../skills/poteto-mode/scripts/watch-pr/github.ts#L613-L646) 优先使用 CLI，空结果或不可用时走 GraphQL 分页，两路均空则报查询失败。讨论按是否解决过滤。元数据、讨论、检查和提交状态是多次读取，过程中可能产生新提交。
4. [readSnapshot](../../skills/poteto-mode/scripts/watch-pr/policy.ts#L59-L139) 遇到已合并或已关闭直接返回。开放 PR 把失败、等待和汇总结果转为联合类型。[classifyPr](../../skills/poteto-mode/scripts/watch-pr/policy.ts#L218-L265) 优先查冲突，再查未解决讨论、失败检查和其他阻塞，最后判断等待或就绪。整栈按照问题类别遍历，因此上层的冲突可能先于底层的 CI 失败被报告。
5. [队列模式](../../skills/poteto-mode/scripts/watch-pr/policy.ts#L532-L710) 用内存 Map 保存快照，周期性扫全栈，间隔内重点轮询首个未合并 PR。重启时需重新提供原队列。普通模式的 `READY` 和队列模式的 `COMPLETE` 含义不同。

### 4.2 最重要的实测结果

在临时副本里把 [fakeReader](../../skills/poteto-mode/scripts/watch-pr/fakes.test-helper.ts#L66-L128) 注入真实 [CLI main](../../skills/poteto-mode/scripts/watch-pr/cli.ts#L173-L223)。未请求线上 PR。除表内输入外，默认 PR 开放、非草稿、无冲突、无未解决讨论、可见检查成功。查询错误预算设为 1，避免重试等待。

| 输入 | 实测事件与退出码 | 能得出的结论 |
|---|---|---|
| `BLOCKED`，`REVIEW_REQUIRED`，head 汇总成功 | `READY / 0` | 监听策略未发现它所定义的阻塞，审批依然待办 |
| 同上，但提交汇总查不到 head | `READY / 0` | 可见检查与提交汇总的缺失有不同处理 |
| `CHANGES_REQUESTED` | `BLOCKER / 6` | 明确要求改动会阻止就绪 |
| 两种检查来源都为空 | `BLOCKER / 7` | 查询失败，不会把空列表算通过 |
| 可见检查失败 | `BLOCKER / 4` | 普通模式识别到失败 |
| 同一失败，加 `--status-only` | `STATUS / 0`，行内仍是 `ci-failing` | 退出码表示快照读取成功 |
| 队列只有一个已合并到 `feature-parent` 的 PR | `COMPLETE / 0` | 没有验证目标是主干 |

产生第一个结果的原因在 [assessGitHubMerge](../../skills/poteto-mode/scripts/watch-pr/policy.ts#L8-L31) 和 [gateReason](../../skills/poteto-mode/scripts/watch-pr/policy.ts#L160-L215)。前者只在 `BLOCKED` 同时遇到 head 汇总 `ERROR/FAILURE` 时拒绝，后者不拦截 `REVIEW_REQUIRED`。`--status-only` 则在分类之前就返回。[现有策略测试](../../skills/poteto-mode/scripts/watch-pr/policy.test.ts#L46-L71) 也体现了宽松的汇总处理。

这说明应把三个问题分开。**脚本能确定当前观察到了什么。平台决定是否满足合并规则。用户授权和业务验收决定是否应该合并。** [Babysit](../../skills/poteto-mode/playbooks/babysit.md) 明确不授予合并权，[Shipping](../../skills/poteto-mode/playbooks/shipping.md) 还要求独立验证、自底向上只合并连续通过的部分、核验补丁变化，并回读实际目标分支。只消费退出码会丢失这些约束。

另有一处可复现的算法边界。[orderStack](../../skills/poteto-mode/scripts/watch-pr/github.ts#L672-L719) 向下寻找祖先时没有访问集合，向上找子节点时才有。用同仓 `A → B` 与 `B → A` 的合成输入，在第 17 次读取 `baseRefName` 时由测试探针主动中断，此前反复读到 A 和 B。该结果限定在函数输入层，未验证平台是否会实际返回这种结构。建议在祖先遍历时按 PR 标识判环，遇到不完整的列表或歧义关系要显式报告。

## 5. 深入 statechart 的证明范围

这是独立技术价值很高的一部分。本版跟踪的 643 个文件中，443 个位于 `skills/statechart/scripts/test/`，包含大量样例和预期快照。这个数量不能说明全部工作流都经过自动化验证。

### 5.1 TLA+ 分支

- [statechart.ts](../../skills/statechart/scripts/statechart.ts#L139-L229) 建临时输出目录，启动 worker 和清理进程。完成的报告以目录重命名方式发布。返回 0 或 1 都可能有有效报告，2 代表工具或输入错误。[worker.ts](../../skills/statechart/scripts/worker.ts#L17-L46) 动态导入可选的 `--view`，这是会执行的代码，只应使用可信文件。
- [run.ts](../../skills/statechart/scripts/run.ts#L274-L425) 用 SANY 读取规格，组织不变量、时序性质和死锁检查，调用 TLC。首次发现错误后会重查其他规则，部分后续检查有 100,000 状态的限制。被截断的项目看报告里的 `Rules not checked`。首轮模型仍应主动限制状态空间。
- [reach.ts](../../skills/statechart/scripts/passes/reach.ts#L16-L100) 给状态和动作编号，用数组记录邻接关系，从所有初始点广度优先遍历，以深度和前驱边还原短路径。最短指模型里动作数最少，和真实执行耗时无关。
- [pipeline.ts](../../skills/statechart/scripts/pipeline.ts#L40-L75) 把内部状态投影为面向读者的名称。并列区域可能误导时退回分层视图，再检查环路。[ir.ts](../../skills/statechart/scripts/ir.ts#L137-L139) 将完整绘图预算设为 500 个状态。超出时可能仅画错误路径或省略图，仍要读报告。

**用源码里的两阶段提交样例验证。** [缺陷版](../../skills/statechart/scripts/test/corpus/TwoPhase/TwoPhase.tla#L29-L34) 允许任意一个参与者准备好就提交。实跑到 76 个状态、192 个转换，5 步就能让一方已中止、另一方已提交。[修正版](../../skills/statechart/scripts/test/corpus/TwoPhaseFixed/TwoPhaseFixed.tla#L29-L34) 将条件改为全部参与者都已准备，实跑到 56 个状态、142 个转换，所列三个规则通过。这里起作用的是更准确的提交条件，状态数变少本身不能证明正确。

### 5.2 Lean 分支

[Lean 编译流程](../../skills/statechart/scripts/lean/pipeline.ts#L33-L143) 消费提取出的事实，收缩依赖图、核对公理，再生成引理图、证明树和审计报告。[trust.ts](../../skills/statechart/scripts/lean/passes/trust.ts#L21-L106) 把 `sorry`、自定义公理、原生计算等疑点沿依赖传播，并寻找从目标到疑点的短路径。最终还检查未闭合目标和目标范围内的错误。图形简化后依然复查依赖，这是个值得借鉴的设计。

对业务系统，优先用实际集成测试验证真实效果。时序组合难以覆盖时才建立小型 TLA+ 模型。只有已经具备精确定义、且值得维护证明的算法，才考虑 Lean。两条路径都依赖规格或抽象与生产代码一致。[创建形式验证技能](../../skills/create-formal-verification-skill/SKILL.md#L21-L39) 要求明确模型与源码的对应关系，并用有意破坏的样本证明检查有能力失败。

## 6. 一个可以自己跑的业务实验

**问题**　后台任务对外发出请求，接收方已执行，但发送方收不到回执。把“完成”记录写在请求前或请求后能解决问题吗？

本报告附 [Retry.tla](pstack-demo/Retry.tla)。它是为说明方法新写的教学模型。设一个任务、同一个业务键、最多两次尝试、一次只运行一个发送者。接收方结果和本地标记可以分别持久化。`Restart` 可以发生在发送前或外部效果生效后。检查两条独立的性质。

- `AtMostOnce` 要求同一个业务键产生的实际效果最多一次。
- `NoFalseSuccess` 要求流程报告完成时，至少发生过一次真实效果。

| 配置 | 实跑状态 / 转换 | 最短反例或结论 |
|---|---|---|
| [Before](pstack-demo/Before.cfg) 先记成功再发 | 7 / 9 | 3 步。先写标记 → 发送前重启 → 根据标记跳过。显示完成，实际 0 次 |
| [After](pstack-demo/After.cfg) 拿到回执才记成功 | 15 / 21 | 5 步。发起 → 接收方已执行 → 回执前重启 → 再发起 → 接收方再执行。实际 2 次 |
| [Receiver](pstack-demo/Receiver.cfg) 接收端按稳定键原子去重 | 12 / 17 | 两条性质均通过。两次都未得到确定结果时仍能进入 `Unknown` |

```mermaid
flowchart LR
    R["任务待处理"] --> S["尝试发送"]
    S --> E["接收方业务效果已生效"]
    E --> A["发送方拿到回执并记成功"]
    S -->|"发送前重启"| C["恢复任务"]
    E -->|"回执丢失后重启"| C
    C -->|"误信预写的成功标记"| X["漏执行"]
    C -->|"重试且接收方无去重"| Y["可能重复"]
    C -->|"同一键原子去重且收到回执"| A
    C -->|"重试耗尽"| Z["未知，需核对"]
```

**这个实验改变的设计决策**　发送方没有回执时，分不清“对方尚未执行”和“已经执行但回包丢失”。本地成功标志无法补上这条信息。若接收端可控，先确定稳定业务键的作用范围，并让去重记录与业务效果共同提交。同一有效重复请求应能得到原结果。若接收端不可控，先查能否按业务号核对受理记录，查不清转待核对。仅增加重试次数或本地 outbox，仍需处理接收端重复消费。

模型直接假定接收端能原子去重，未验证实际事务、并发写入、过期键、跨系统回滚或最终送达。`Unknown` 可以没有任何业务效果。即使两条性质都通过，也不能推导出业务一定成功一次。

**复跑方式**　在 pstack 根目录用 PowerShell 运行下列命令。实测环境为 Windows、Node 25.8.1、Java 11。首次使用 `-DownloadTlc` 会从项目指定的发行地址下载版本 1.7.4 的 jar，校验 SHA-256，结果和 jar 保存在本次独立临时目录。脚本会打印该目录。

```powershell
.\docs\feature-analysis\pstack-demo\Run-Demo.ps1 -DownloadTlc
```

若本机已有同一版本的 jar，可用 `-TlaJar 'D:\tools\tla2tools.jar'` 替代下载参数并换成实际路径。[脚本](pstack-demo/Run-Demo.ps1) 直接执行本仓库 `statechart.ts`，不依赖加载插件。它检查前两种模式各自确实失败且步数符合预期，再检查第三种模式通过。每个子目录均可查 `report.md`、`chart.mmd` 和 `tlc.out`。

## 7. 状态存在哪里，失败后如何恢复

pstack 没有自己的业务数据库、HTTP 控制器或统一任务表。它依赖以下几种权威记录。混淆它们是无人值守场景的主要风险。

| 对象与标识 | 保存位置或读取方 | 可以回答什么 | 无法单独证明什么 |
|---|---|---|---|
| 角色 → 模型和推理强度 | 用户级规则，`# defaults: 3` 参与迁移 | 下一轮计划使用什么角色配置 | 实际调用是否降级、费用是否超限 |
| 工作区、分支、提交 SHA、补丁 | Git、宿主待办、当前项目的会话记录 | 哪段代码发生了什么变化 | 对应环境是否部署了这段代码 |
| 阶段、决定、原因、证据、结果 | [decisions.tsv](../../skills/show-me-your-work/SKILL.md#L34-L53)、[log.sh](../../skills/show-me-your-work/scripts/log.sh#L19-L42) | 为什么更改或放弃某个决定 | 证据文件是否仍存在、结论是否仍有效 |
| PR 快照 | owner、repo、PR 编号，运行中队列用编号作键 | 本轮看到了哪些阻塞 | 跨请求的一致快照或重启后自动恢复 |
| 产品验证路径 | [项目内 verify 技能和功能地图](../../skills/create-verification-skill/SKILL.md#L23-L40) | 实际入口、前提、驱动方法、可观察结果 | 所有入口都已实跑。生成时仅要求跑通一个映射功能 |
| 模型及证明结果 | 模型、配置、工具版本、报告和图 | 给定边界内的违例路径、证明缺口 | 生产程序与模型完全等价 |

[暂停](../../skills/poteto-mode/playbooks/pause-safely.md) 默认可能把未提交改动写成 WIP 提交，[接手](../../skills/poteto-mode/playbooks/session-pickup.md) 则用历史记录恢复进度。建议单独记录本次归属的文件、已验版本、所用测试数据和下一步。基础分支、依赖、外部数据变化时，要重新判定旧证据是否仍然适用。

### Benny 自动化说明了外部副作用的复杂性

[Benny](../../automations/benny/README.md) 默认休眠，需要单独部署到目标项目和配置 Cursor Automations。它提供的主要是自动化指令和模板。

1. [分诊](../../automations/benny/skills/triage-issue-reports/SKILL.md#L127-L228) 固定频道和原线程，按证据查重，确认可以补偿再建工单。发送后回读原线程。如新建工单但回复未落地，要求撤销或关闭本轮工单并复核。
2. [复现](../../automations/benny/skills/reproduce-and-fix-issues/SKILL.md#L56-L78) 只认指定身份在同一线程下的唯一标记。已有负责人或修复时先分流。真实入口复现后才允许有限修复，最终只开 [草稿 PR](../../automations/benny/skills/reproduce-and-fix-issues/SKILL.md#L284-L291)。
3. 这里仍有“写成功但回读超时”的不确定性。移植到 PMX 时建议先只输出候选归属、重复依据和建议动作。若未来明确授权写入，再以来源标识查重、保存外部 ID，区分写失败与结果未知。无法确认时保留待核对记录，避免盲目重建或删除。

## 8. 宿主、权限和实测边界

### 8.1 哪些可以直接用

| 环境 | 本版本提供的能力 | 我的采用建议 |
|---|---|---|
| Cursor | [本版安装说明](../../README.md#L15-L49) 给出的入口为 `/add-plugin pstack`、`/setup-pstack`、`/poteto-mode` | 先单次调用 `/how` 或 `/why`。需要全套模式时从 medium 试起，先明确不要写外部系统 |
| Claude Code | [市场](https://github.com/cursor/plugins/blob/65f7ce609b20660d4aee5dd5bd748df433459a0c/.claude-plugin/marketplace.json) 指向生成目录 `harness/pstack/claude-code`，使用 `/pstack:poteto-mode`。[适配表](../harness/claude-code.md#L5-L68) 映射工具、路径和模型 | 非 Claude 席位可能退回会话模型，独立厂商复核可能缺失。跳过的专属功能不能算已验收 |
| Codex + Windows + GitLab | 本仓库的 pstack 未找到对应的 Codex 宿主适配树或 GitLab 监听实现。部分本地脚本可独立执行 | 保留现有 Codex 技能，只抽取阶段、证据和停止条件。GitLab 使用原有 MR 读取工具，独立核对项目、MR 编号、SHA、目标分支、流水线、审批及未解讨论 |

以上命令来自本地版本的说明文件，未在线安装或验证账户权益。若维护上游，修改源文件后按 [生成脚本](https://github.com/cursor/plugins/blob/65f7ce609b20660d4aee5dd5bd748df433459a0c/scripts/generate-pstack-harness-trees.mjs) 同步 Claude Code 副本。团队自定义流程宜单独保存，减少跟随上游升级的冲突。

### 8.2 Windows 复核结果

| 检查 | 本次结果 | 解读 |
|---|---|---|
| 从完整仓库执行 `node scripts/check-pstack-docs.mjs` | 12 份文档，36 个命令均覆盖，0 个报告问题 | 覆盖文档一致性，不衡量模型遵循率 |
| Claude Code 生成树 `--check` | 当前 CRLF 工作副本报 60 个空名称。Git 原始 LF 副本在第 133 行读不到对象。仅在临时 LF 副本中归一化两处路径键后检查通过 | [第 94 行](https://github.com/cursor/plugins/blob/65f7ce609b20660d4aee5dd5bd748df433459a0c/scripts/generate-pstack-harness-trees.mjs#L94) 只匹配 LF，[第 127、132、168 行](https://github.com/cursor/plugins/blob/65f7ce609b20660d4aee5dd5bd748df433459a0c/scripts/generate-pstack-harness-trees.mjs#L127-L168) 混用了系统分隔符和正斜杠。不能据此认定已提交的副本过期 |
| `watch-pr` 冻结安装、类型检查、Bun 测试 | Bun 1.3.14，类型检查通过，原测试 53 过、1 失败。临时将测试的模拟 `gh` 改成 Windows 可执行文件，PATH 用分号，54 项通过 | [原夹具](../../skills/poteto-mode/scripts/watch-pr/github.test.ts#L472-L489) 使用 `/bin/sh` 和冒号分隔。未修改生产逻辑，未连接真实 GitHub |
| Statechart 全量 Node 测试 | Windows 原始和 LF 两次运行均有失败，信号相关用例超时，手动停止滞留的 CLI 测试进程 | [模拟 Java](../../skills/statechart/scripts/test/cli.test.ts#L18-L55) 直接启动 `java.ts`，单测复现 `spawn EFTYPE`。另见 `spawnSync npm ENOENT` 与路径断言。未把所有失败归因于同一原因 |
| 直接运行真实 TLC | 在 Git 原始 LF 临时副本逐个调用 33 个样例，退出码和 `report.md`、`chart.mmd` 字节均符合仓库基准。9 个预期返回 0，24 个预期检出违反规则并返回 1 | 这是对真实模型检查与报告生成的专项验证，不包括全部异常清理和图形渲染测试 |
| Lean 及新增示例 | LF 副本的 10 个 Lean 事实回放全部通过。新增重试模型的三种预期均命中 | Lean 只回放已有数据，未运行真实 Lean 编译器。新模型使用真实 TLC |

本次检查的 [validate-plugins.yml](https://github.com/cursor/plugins/blob/65f7ce609b20660d4aee5dd5bd748df433459a0c/.github/workflows/validate-plugins.yml#L15-L38) 在 Ubuntu 使用 Node，匹配 `pstack/skills/*/scripts/test/*.test.ts`。该通配符不会覆盖 `poteto-mode/scripts/watch-pr/*.test.ts`。建议加入独立 Bun 测试与类型检查任务，并为 Windows 增加原生路径、换行符和命令行启动测试。

## 9. 给你的采用方案

### 9.1 先定边界，再选工具

建议把 pstack 当成现有技能的工程方法库，先用一次项目级试验判断收益。以下为结合 Windows、WinForms、API、Hangfire 和 GitLab 的使用建议，并非对某个业务模块现状的认定。

| 任务 | 保留现有能力 | 借用 pstack 的部分 | 交付标准 |
|---|---|---|---|
| HIFOOD 需求及报价 | `feature-deep-analysis`、`hifood-requirement-quotation` | `how`、`why`、`architect`、先证实可复用范围 | 需求逐条对应已有行为、差异、依赖、证据、验收与条件工时。已有组件能满足的部分不能按全新开发计 |
| GitLab MR 深审 | `gitlab-mr-review` 和现有平台读取能力 | [blast-radius](../../skills/blast-radius/SKILL.md#L31-L40) 提炼关键假设，`interrogate` 补强能复现的部分 | 固定源/目标版本，描述触发条件、传播链、业务后果和反例，另列无法实跑的高风险项。默认只交本地结论 |
| WinForms 客户端故障 | 现有构建、桌面驱动及日志工具 | `bug-fix`、[建立验证技能](../../skills/create-verification-skill/SKILL.md)、[维护功能地图](../../skills/maintain-verification-skill/SKILL.md#L27-L39) | 同一界面、同一数据和操作，留前后证据。覆盖重入、取消、窗口关闭后的回调和再次打开 |
| Hangfire 重试或重复业务结果 | 任务执行记录、API 请求记录、数据库和接收端凭据 | `attack-the-premise`、`make-operations-idempotent`、必要时 `statechart` | 将业务键、每次尝试 ID、外部受理号分开。检查实际结果次数和异常恢复，单看 Job 成功不够 |
| 长期维护技能 | 自有技能目录和版本管理 | [eval](../../skills/poteto-mode/playbooks/eval.md#L15-L25)、决策日志、将重复纠正变成检查 | 同任务同模型比较，保留失败样本，按真实结果判断改动是否值得保留 |

**跨仓库最值得改的一条默认做法**是内部 API 的迁移。原版 [重构流程第 5 步](../../skills/poteto-mode/playbooks/refactoring.md#L9-L15) 倾向一次迁移所有调用点并移除旧接口。若客户端和 API 分批部署，应先做兼容扩展，验证旧客户端配新 API，必要时验证新客户端配旧 API 或明确阻断升级，随后迁移任务与客户端，观察旧调用消失并确认回滚窗口后再移除。代码库搜不到旧引用，不能证明已部署的终端不再使用它。

### 9.2 可以直接复制的中文指令

以下指令在 Codex 可作为普通任务描述。使用本版 Cursor 插件时，先从菜单选择相应技能。`Investigation`、`Bug fix` 等为内部流程名。

**A　只读需求分析与报价前调查**

```text
只读分析【需求或模块】，止于中文报告，不改代码、工单或外部系统。
先给出用户能观察到的成功条件，沿 UI 事件、请求、API、数据库、后台任务和外部结果追踪。
每一步说明谁拥有状态、用哪个键关联、失败或重试后如何恢复。不存在的环节写明依据。
把每条需求分为现有可复用、确认要改、条件触发、证据不足，附源码位置和验收方法。
优先找一项能显著改变报价的假设并验证它。最后列出最小方案、备选方案和各自代价。
```

**B　只读审查 GitLab MR**

```text
审查【项目及 MR】，只读，不发评论、不批准、不推送、不合并。
固定源分支 SHA 和目标分支版本。先说明变更意图，再从写入点反查所有入口和后台消费者。
找出这个改动成立所必需的一个假设，尝试用旧客户端、重复请求、超时或并发证伪。
对照基线，区分新引入、既有问题和新暴露的旧问题。
输出按业务影响排序。逐项附触发条件、证据、传播路径、用户后果和最小修复。
已复现、静态证据充分、环境不足分开列，注明未覆盖范围。
```

**C　排查重复执行，先不改业务代码**

```text
只调查【重复现象】。按一个脱敏业务键排列 UI 操作、请求、数据库提交、任务尝试、外部受理和回执。
至少区分三种解释，包括重复触发、后台重试、受理成功后回包丢失。
给出能区分这些解释的最小观测，每条说明什么结果会推翻它。
仅在隔离环境或本地模型中重放，不向真实收件人发送，不触发生产任务。
交付最短失败路径、修复应放在哪个边界、如何核对 Unknown，以及尚不能证明的部分。
```

### 9.3 我会怎样做第一个试点

1. **选一个已有结论的旧问题**。优先选择有脱敏样本、旧版本可复现、能观察最终业务效果的任务。把已知根因留给验收方，先不告诉分析者。没有安全测试环境时，先用第 6 节的独立模型。
2. **只新增一个验证入口**。按 `Launch → Doctor → Drive → Evidence → Cleanup` 组织。先确认实例版本、测试账号和数据隔离，再运行原操作，记录业务键、各仓库 SHA、输入、预期与实际效果次数。清理测试数据后再次确认报告还在。
3. **比较原流程和增加证据要求后的结果**。用一组相同历史任务、相同版本和模型，记录找对根因的数量、误报、漏报、可重复验证项、人工复核时间和总调用成本。加一个简单改字任务，观察流程是否过重。少量试点只能辅助选择，不足以宣称普遍提效。
4. **达到收益后才扩大**。若结果更可复现且复核总成本可接受，继续扩展功能地图。若瓶颈是环境或权限，先补验证能力。只有任务确有独立分片或存在高成本设计分歧，才增加并行角色。

### 9.4 暂缓默认开启的能力

- [Autonomy](../../skills/poteto-mode/SKILL.md#L74-L82) 允许部分团队消息、工单更新直接推进，[worker.md](../../skills/poteto-mode/worker.md#L4-L10) 对外部消息又有更严格措辞。建议在宿主工具权限和每次任务说明中统一限定外写，PMX 和 GitLab 默认只读。
- [Opening a PR](../../skills/poteto-mode/playbooks/opening-a-pr.md) 默认开可评审 PR。[Autopilot-stack](../../skills/poteto-mode/playbooks/autopilot-stack.md) 仍包含提交、推送和开 PR。[Autopilot-full](../../skills/poteto-mode/playbooks/autopilot-full.md) 还包括合并。只想看方案时选 Investigation 或 Multi-phase plan。
- [no-comments](../../skills/no-comments/SKILL.md#L17-L24) 有删除注释与落实修复的步骤。涉及历史业务约束、对账口径或供应商限制，先验证原因并保留可追溯记录。
- [worktree-audit.sh](../../skills/poteto-mode/scripts/worktree-audit.sh#L81-L132) 使用空白列切路径，带空格的路径可能截断。只有未跟踪文件也可能被归为可清理。按 [清理流程](../../skills/poteto-mode/playbooks/worktree-cleanup.md) 的提示，分类仅供参考，仍需逐项核对未跟踪成果和使用中的目录。
- [automate-me](../../skills/automate-me/SKILL.md#L27-L40)、[recall](../../skills/recall/SKILL.md#L11-L22) 涉及会话记录。只在明确需要并限定工作区、时间范围和下游工具后使用。

## 10. 最终判断

**值得采用，优先顺序是验证业务结果、沉淀复现步骤、按需要增加独立审查，最后才考虑自动交付。** pstack 的长处在于引导模型把决定变成能复核的证据，尤其是同入口复现、反例和可持续维护的验证地图。它的弱点在于大量关键规则仍要靠模型执行，发布步骤又预设了特定宿主与代码平台。

如果只能留下一个改进，我会要求每份分析和修复报告都写清楚，**哪项观察可以推翻当前判断，以及实际检查的结果**。这条要求在缺少多代理、不能连接外部平台、甚至没有安装插件的情况下依然有效。
