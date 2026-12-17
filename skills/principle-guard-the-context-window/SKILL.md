---
name: principle-guard-the-context-window
description: "当上下文快满时使用，例如面对大量输出、长文件、重复读取或并行分派计划。把大批内容交给子代理处理，主线程只保留摘要，不保留原始数据。"
disable-model-invocation: true
---

# Guard the Context Window（保护上下文窗口）

**原因：** 上下文溢出会降低推理质量，引入压缩失真，并使工作停滞。

**做法：**
- **估算各阶段的工作量并限制范围。** 限制每个阶段处理的文件数，设定交互轮次预算，并把采用这些机制本身的开销也算进去。
