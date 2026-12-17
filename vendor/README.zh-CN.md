# pstack 中文版：运行指南

轻量版不预装 JS 依赖，也不附带 Java、Node、Bun、TLC 或 Lean 工具链。只想把常规技能用于 Cursor 时，不需要先安装 Lean 或 TLC。插件名仍为 `pstack`，不要在同一个宿主同时启用同名原版和中文版。

## 按技能安装

- **poteto-mode / watch-pr**：按技能文档在脚本目录使用 Bun，并用现有锁文件执行 `bun install --frozen-lockfile`。真实 PR 查询还要在本机配置官方 GitHub CLI。
- **statechart / TLA+**：需要兼容 Node（如 22.18）和 Java 11+。从 [TLA+ v1.7.4](https://github.com/tlaplus/tlaplus/releases/tag/v1.7.4) 下载 `tla2tools.jar`，把 `TLA2TOOLS` 指向其绝对路径，或给 `docs/feature-analysis/pstack-demo/Run-Demo.ps1` 传入 `-TlaJar`。上游 JAR SHA-256：`936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88`。脚本的两项故障演示出现预期错误，不等于整体失败。
- **Lean 后端**：只在对应形式化验证需要时，从 [Lean v4.34.1](https://github.com/leanprover/lean4/releases/tag/v4.34.1) 安装匹配系统和架构的工具链。在 Windows 可使用 WSL 运行 Linux 版本，确保 Lean 在 `PATH` 上，或将 `LEAN_SYSROOT` 指向正确根目录。
- **Benny**：Slack 及仓库权限必须自行显式配置。下载不会自动启用集成或提交 PR。

保留项目的相对目录布局；迁移时不需要原 pstack 路径。工具链与第三方包各自遵循上游许可。
