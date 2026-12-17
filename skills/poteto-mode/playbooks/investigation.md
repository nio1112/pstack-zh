### 调查（Investigation）

**答案由你负责。制定计划、选择合适的技能、撰写答复。**

调查请求只读。产出应为有出处的解释或建议，不改代码。

1. 追踪问题涉及的代码。如果问的是当初的动机，另用 **why** 技能。
2. 并行效率检查只保留一行：`throughput checkpoint: n/a, read-only investigation`。
3. 按概览（Overview）、关键概念（Key Concepts）、运行原理（How It Works）、所在位置（Where Things Live）、易踩的坑（Gotchas）组织答复。若要求在多个方案之间决策，则给出建议并附权衡对比表。
4. 用 **unslop** 技能打磨回复。

不开 PR，不跟进 PR，也不用 `architect`，除非调查是改动代码的前置步骤。若是前置步骤，先向用户交代调查结果，再转入 Bug fix 或 Feature。

**回复：** 给出调查结果。回答「我们确定吗？」时，说出真实判断和理由。前提错误就提出异议（见「自主执行」）。
