# pstack 中文指南与使用建议

**建议先选一个能在测试环境重现的业务问题，把修复前的失败、修复后的结果和复跑步骤固定下来。** 再根据任务需要加入多代理评审和形式化验证。对于 Windows、GitLab、WinForms、API 和 Hangfire 组成的开发环境，优先保留现有工具和发布权限。

本文基于本地 pstack `0.15.51`。以下业务场景用于说明采用方法，未对 HIFOOD 生产系统进行验证。

| 想解决的问题 | 阅读入口 |
|---|---|
| 插件怎样选择流程、调用工具、保存证据 | [深度分析报告](feature-analysis/pstack_深度分析报告.md) |
| 怎样调查需求、审查 GitLab MR、排查重复执行 | [三套可复制的中文任务指令](feature-analysis/pstack_深度分析报告.md#92-可以直接复制的中文指令) |
| 后台任务重试会不会漏执行或重复执行 | [实验说明与结果](feature-analysis/pstack_深度分析报告.md#6-一个可以自己跑的业务实验) · [模型](feature-analysis/pstack-demo/Retry.tla) · [运行脚本](feature-analysis/pstack-demo/Run-Demo.ps1) |
| 在 Cursor 或 Claude Code 中如何调用 | [原版使用指南](guide/README.md) · [Claude Code 适配说明](harness/claude-code.md) |

## 一、项目评价

pstack 最有价值的设计是把工程判断拆成可复核的动作。调查先找证据，设计先确定状态由谁维护，修复先复现，交付前从用户入口重新验证。任务持续多轮时，后续人员可以根据版本、实验和结果继续工作。

本版有 60 个一级技能，其中 36 个命令型技能、24 个原则技能。另有 22 份内部流程和 2 个代理定义。理解下面三层的职责，比记住所有命令更有用。

| 层次 | 由谁执行 | 对使用者的意义 |
|---|---|---|
| 任务判断 | [poteto-mode](../skills/poteto-mode/SKILL.md)、工程原则和流程文档，由模型阅读执行 | 指令可能遗漏。任务开头要写清成功条件、授权范围和停止位置 |
| 实际操作 | 宿主提供的命令行、文件、代理及外部工具 | 工具是否可用、是否隔离、能否写入外部系统，取决于具体环境 |
| 结果验证 | [PR 监听器](../skills/poteto-mode/scripts/watch-pr/policy.ts)、[Statechart](../skills/statechart/SKILL.md)、项目测试和业务记录 | 脚本只回答实现中明确检查的问题。最终结果仍要回到业务系统核实 |

```mermaid
flowchart TD
    A["明确用户目标和允许的操作"] --> B{"本次要交付什么"}
    B -->|"解释或方案"| C["只读调查，追踪调用链和历史依据"]
    C --> D["交付结论、证据和未知项"]
    B -->|"修改或修复"| E["记录旧版本行为和可判定的验收条件"]
    E --> F["确认状态归属，选择最小改动"]
    F --> G["重放同一操作，核对实际业务效果"]
    G -->|"仍失败"| H["检查错误前提并补充证据"]
    H --> F
    G -->|"无法验证"| I["记录阻塞原因和缺失证据"]
    G -->|"通过"| J["交付版本、结果和复跑方法"]
```

## 二、从一个实际问题开始

假设用户反映“一次点击生成了两张单据”。先用一个脱敏业务号把 UI 事件、API 请求、数据库事务、后台执行尝试和外部受理记录串起来。各层的次数回答不同问题。

| 观察到的结果 | 下一步调查 | 能排除或缩小的范围 |
|---|---|---|
| 一次点击产生两个 API 请求 | 查重复事件绑定、异步重入和客户端重试 | 先确认是否在进入服务端之前就已重复 |
| 一次请求对应两次任务执行 | 查入队记录、任务 ID、重试次数和失败时点 | 区分重复入队与同一任务重试 |
| 第一次已受理，本地却没有成功记录 | 按业务键查询外部结果和回执时间 | 判断发送方是否把未知结果当成失败 |
| UI 显示两行，数据库和外部均只有一笔 | 查查询关联、缓存合并和列表刷新 | 先排查展示重复，避免修改正确的写入逻辑 |

同一假设连续两次修复失败时，先找到能推翻它的观察。例如只出现一次客户端请求，就应重新评估“再加一个按钮锁”的价值。

### 用状态模型划清责任

如果提交、审批、取消、处理中和失败由五个布尔字段表示，理论上会出现 32 种组合。应先确认哪些状态互斥，哪些变化可以独立发生。如果审批和处理相互独立，就分别建模。如果业务只允许单线流转，可按下图集中定义转换规则。

```mermaid
stateDiagram-v2
    [*] --> 草稿
    草稿 --> 已提交
    已提交 --> 处理中
    已提交 --> 已取消
    处理中 --> 已完成
    处理中 --> 失败
    失败 --> 处理中
    失败 --> 已取消
    已完成 --> [*]
    已取消 --> [*]
```

### 让验证覆盖真实结果

以发邮件为例，API 返回成功只能说明请求得到响应。后台任务成功还需核对邮件服务是否受理。要验证收到邮件，应检查测试邮箱。要验证防重，还要用相同业务键重试，并核对实际收到的邮件数量。

在 pstack 根目录用 PowerShell 运行独立实验即可观察这两种错误。需要 Node 和 Java，`-DownloadTlc` 会下载并校验项目指定版本的 TLC。

```powershell
.\docs\feature-analysis\pstack-demo\Run-Demo.ps1 -DownloadTlc
```

| 方案 | 实跑状态数 / 转换数 | 结果 |
|---|---:|---|
| [先记成功](feature-analysis/pstack-demo/Before.cfg) | 7 / 9 | 发送前重启，3 步即可出现显示成功却未执行 |
| [收到回执再记成功](feature-analysis/pstack-demo/After.cfg) | 15 / 21 | 首次执行后回执丢失，5 步即可出现重复执行 |
| [接收端原子去重](feature-analysis/pstack-demo/Receiver.cfg) | 12 / 17 | 在指定模型中通过“至多一次”和“不虚报成功”两项检查 |

模型假定一个业务键、单个发送者、最多两次尝试。接收端去重与业务效果共同提交是模型前提。重试耗尽时仍可进入 `Unknown`，需要按业务号核对。模型没有证明每个任务最终都会成功。

## 三、三种采用方案

### 方案 A　按需使用原版技能

按[本版安装说明](../README.md#install)，Cursor 可通过 `/add-plugin pstack` 安装，再运行 `/setup-pstack`。建议先试 `medium`，按任务单次选择技能。推理强度、候选数量和重试次数分别影响成本。

| 任务 | 建议入口 | 交付物 |
|---|---|---|
| 理解项目与历史原因 | [how](../skills/how/SKILL.md)、[why](../skills/why/SKILL.md) | 当前调用链和历史动机分开说明 |
| 判断改动会影响谁 | [blast-radius](../skills/blast-radius/SKILL.md) | 调用方、失败条件及关键假设 |
| 设计业务模型 | [architect](../skills/architect/SKILL.md) | 状态所有者、接口边界和备选结构 |
| 建立长期验证能力 | [create-verification-skill](../skills/create-verification-skill/SKILL.md)、[maintain-verification-skill](../skills/maintain-verification-skill/SKILL.md) | 可复跑的用户路径和功能地图 |
| 验证并发、重试与状态流转 | [statechart](../skills/statechart/SKILL.md) | 模型边界、规则和反例 |
| 需要完整工程流程 | [poteto-mode](../skills/poteto-mode/SKILL.md) | 明确任务类型和停止条件后再使用 |

多代理协作按问题选择。**[Swarm](../skills/swarm/SKILL.md)** 适合分头调查 UI、API、数据库和后台任务，再交叉核实。**[Arena](../skills/arena/SKILL.md)** 适合比较同一个问题的不同设计，例如唯一约束、Outbox 和增量同步，统一评估一致性、恢复能力和成本。**[Interrogate](../skills/interrogate/SKILL.md)** 适合主动寻找反例。对无法在当前环境复现的高影响静态风险，另列证据与待验条件。

### 方案 B　融入现有 Codex Skills，优先推荐

保留现有工程技能中的业务知识、平台访问方式和授权规则，按任务补充最有用的工程原则。

| 现有工作 | 优先借用的原则 | 每次要求留下的证据 |
|---|---|---|
| 功能分析、需求报价 | [推翻前提](../skills/principle-attack-the-premise/SKILL.md)、[领域建模](../skills/principle-model-the-domain/SKILL.md) | 已有能力、必须新增、条件触发和未确认范围 |
| SEQ、ARMS 和跨系统排障 | [修复根因](../skills/principle-fix-root-causes/SKILL.md)、[解释测量值](../skills/principle-explain-the-number/SKILL.md) | 时间线、业务键、基线和可区分不同解释的观察 |
| API、Hangfire、SAP 集成 | [边界校验](../skills/principle-boundary-discipline/SKILL.md)、[操作幂等](../skills/principle-make-operations-idempotent/SKILL.md) | 事务边界、外部受理号、重试和结果未知时的处理 |
| GitLab MR 审查 | [验证真实结果](../skills/principle-prove-it-works/SKILL.md)、[测试可观察行为](../skills/principle-test-behavior-not-implementation/SKILL.md) | 源与目标版本、反例、业务后果、未覆盖条件 |
| 大型需求与技能维护 | [分步验证](../skills/principle-sequence-verifiable-units/SKILL.md)、[把经验固化为检查](../skills/principle-encode-lessons-in-structure/SKILL.md) | 每个阶段的验收记录和防止同类问题复发的检查 |

**报价前最有价值的动作**是先验证一项足以显著改变工时的假设。例如需求提到新增权限时，先核实现有权限组、审核流程、接口和数据范围能否复用。逐项写清真实差异后，再拆确定工时和条件工时。

**审查时最重要的边界**是固定代码版本。若客户端和 API 分批发布，除当前组合外还要验证旧客户端配新 API。准备删除旧接口前，应核实线上调用和回滚要求。

### 方案 C　逐步建立 HIFOOD 专用验证能力

若多个任务反复需要同一套验证步骤，可引入一个统一入口。以下是建议结构，尚未安装或实现这些技能。

```text
nio-engineering-mode/
├── SKILL.md
├── principles/        工程原则和权限约束
├── playbooks/         需求、报价、开发、评审、排障
├── verification/      UI、API、数据库、后台任务、SAP
└── references/        项目架构、业务规则和证据标准
```

| 建议新增的技能 | 最小可交付能力 |
|---|---|
| `verify-hifood-ui` | 确认客户端版本，驱动真实窗口，重放重复点击、取消和窗口关闭，保存操作与结果 |
| `verify-hifood-api` | 使用隔离数据验证响应、数据库变化、事务回滚、重复请求和外部调用 |
| `verify-hifood-workflow` | 用同一业务键贯通客户端、API、数据库、Hangfire 和外部系统，核对最终结果及次数 |

每个验证入口都应能独立完成启动、实例检查、真实操作、证据保存和清理。一次先跑通一条业务路径，确认清理后证据仍在，再扩充功能地图。

## 四、上线边界与推进顺序

**不要单独拿 `watch-pr` 的退出码决定合并。** 在模拟输入下，仍需审批的 PR 可得到 `READY`，失败的 CI 在 `--status-only` 模式下也能得到退出码 0。队列 `COMPLETE` 还需要核实实际目标分支。详见[监听器实测结果](feature-analysis/pstack_深度分析报告.md#42-最重要的实测结果)。

本地 Windows 验证中，33 个真实 TLC 样例的退出码、报告和图都符合基准，10 个 Lean 事实回放通过。原版监听器测试 53 项通过、1 项失败，临时适配 Windows 模拟程序后 54 项通过。Statechart 全量测试仍有失败和超时，Claude Code 生成器也有换行符与路径兼容问题。未实测真实 Lean 编译、线上插件安装或 GitLab 集成。详见 [Windows 复核记录](feature-analysis/pstack_深度分析报告.md#82-windows-复核结果)。

| 优先级 | 行动 | 何时继续 |
|---|---|---|
| P0 | 选择一个已知根因的旧问题，记录基线、失败证据和复跑方式 | 另一位工程师能复现相同结果 |
| P1 | 补齐跨仓库调查、独立审查和首条业务验证路径 | 能区分真实缺陷、既有问题和环境缺口 |
| P2 | 为复杂时序引入模型检查，为长任务补充决策记录 | 新增检查能识别已知错误，维护成本可接受 |
| P3 | 再评估无人值守开发及自动交付 | 有明确授权、平台侧约束、审计记录和恢复手段 |

试点时建议 PMX、GitLab 默认只读。外部消息、工单写入、推送、创建 MR、批准、合并和生产变更各自确认授权。原版修复流程默认可走到开 PR，`autopilot-stack` 也包含推送。只需要结论时，选 [Investigation](../skills/poteto-mode/playbooks/investigation.md) 并写清止于报告。

用相同任务和版本比较采用前后的根因命中、误报漏报、人工复核时间和总调用成本。若只能保留一项改进，就要求每次交付都写清 **哪项观察可以推翻当前判断，以及实际检查的结果**。
