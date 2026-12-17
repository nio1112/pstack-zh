---
name: principle-laziness-protocol
description: "重构、评估改动规模，或想增加抽象、层次、逐层传递信号时使用。优先考虑删除，只做能解决问题的最小改动。"
disable-model-invocation: true
---

# Laziness Protocol（省力原则）

- **集中决策。** 不要在多处重复做同一个选择。只在一个权威位置做决定，用一个简单标志传递结果。
- **缩小改动范围。** 只做能解决问题的最小改动。更少的代码胜过“优雅”的样板代码。
