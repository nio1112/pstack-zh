---
name: principle-redesign-from-first-principles
description: "将新需求融入现有设计时使用。"
disable-model-invocation: true
---

# Redesign From First Principles（从第一性原理重新设计）

整合变更时，别把新需求硬接到现有设计上。假设这条需求从一开始就是基本前提，在此基础上重新设计。

- 阅读所有受影响的文件，理解现有设计。
- 问自己：“如果带着这个新需求从零开始写，我们会构建什么？”
- 让改动覆盖每一处引用：类型、文档、示例和设计理由说明。
- 先想清楚整体如何重新设计，再逐步交付。

在现有设计中融入变更时，这种做法可以为未来保留选择余地。
