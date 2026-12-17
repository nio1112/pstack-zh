---
name: principle-migrate-callers-then-delete-legacy-apis
description: "引入新的内部 API，而旧调用方仍然存在时使用。在同一批改动里完成调用方迁移并删除旧 API，不保留兼容层。"
disable-model-invocation: true
---

# Migrate Callers Then Delete Legacy APIs（迁移调用方，再删除旧 API）

- 更新测试以验证新的契约，删除仅用于保护重构前实现细节的测试。

**适用条件：**
- 没有外部用户依赖向后兼容性。
- 项目能承受协调一致的破坏性变更。
- 新 API 是简化或重构工作的一部分。
