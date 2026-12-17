### 创建 PR（Opening a PR）

其他操作手册结束时均调用本手册。

从主干创建 Git 工作树，在其中工作，不夹带无关改动。通过变基整理为小而可合入的提交。提交前对代码差异运行 `/deslop`（来自 `cursor-team-kit`）。

标题：`type(scope): subject`。若改动集中在一个具体的代码符号上，就写出其真实名称。正文：写成一分钟内能读完、少于 40 行的简报，按顺序使用以下 `##` 标题，空节省略：`## Why`、`## What changed`、`## Scope`、`## Tradeoffs`（只写那些若不说明评审者就会追问的落选方案）、`## Blast Radius`、`## Verification`。

按基准分支堆叠后续 PR。通过本次运行的 PR 工具创建可供评审的 PR，指定 `draft: false`。没有这类工具时，使用 `gh pr create`，不带 `--draft`；若 Origin 的 CLI 能解析该仓库，则使用 `origin pr create --status open`。创建 PR 并不意味着自动启动跟进流程。
