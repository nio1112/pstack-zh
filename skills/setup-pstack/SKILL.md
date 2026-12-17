---
name: setup-pstack
description: "配置 pstack 为每种角色使用的模型与推理预算。检测可用模型并写入一条始终生效的规则，覆盖技能默认值。用于 /setup-pstack、“configure pstack models”（配置 pstack 模型）、“pstack budget”（pstack 预算）或更改 pstack 使用的模型。"
---

# Setup pstack

写入 `~/.cursor/rules/pstack-models.mdc`。这条规则始终生效，按角色指定 pstack 使用的模型。

## 步骤

### 1. 检测可用模型

列出本次会话中可以传给 `Task` 子代理的模型标识符（slug）。这是可靠的信息来源。如果 Cursor 还提供了能列出用户有权使用的模型的 API 或命令行工具，为使列表更完整，优先使用它。如果一个模型都检测不到，请用户粘贴自己有权使用的模型标识符。未确认可用的实际模型标识符绝不能写入。别名 `inherit-parent` 和 `auto` 虽然不是检测到的模型标识符，但始终有效。

### 2. 读取当前状态

默认的角色与模型映射见下文第 5 步的规则样例。如果 `~/.cursor/rules/pstack-models.mdc` 已存在，就读取它，并以其中的 `# budget` 行与各角色的值为当前选择。否则从默认值开始。如果某行的角色没有出现在第 5 步中，例如 `hardest tasks`、`architect runners`、`reflect tooling` 或 `why investigators`，则该角色已经停用，删除这一行。

旧版曾先后将另一个 Gemini 模型和 `gemini-4-neon-high` 设为评审组的默认模型。因此，无论规则是哪个版本，只要 `gemini-4-neon-high` 或者匹配 `gemini-4-*` 但不匹配 `gemini-4-neon-*` 的条目出现在评审组角色（`arena runners`、`arena cross-judge pool`、`interrogate reviewers`）中，就算作旧默认值。将它们逐个替换为 `gemini-4-neon-xhigh`。其他档位的 Gemini 4 Neon 条目是用户自己的选择，予以保留。告诉用户替换了哪些条目。

缺少 `# defaults: 3` 行的规则由旧版配置流程生成。旧版会为所有角色写入一行，因此其中部分值是旧默认值，并非用户的选择。进入第 3 步前，替换以下各项：

- 如果 `arena cross-judge pool` 列表恰好只有一个 `claude-fable-*`、一个 `claude-opus-*` 和一个 `gemini-*`，无论顺序如何，都换成第 5 步为该角色列出的列表。Fable 和 Opus 来自同一供应商，因此只有在 Opus 也能担任评委的情况下，Fable 才有资格担任评委。
- 如果有 `# budget: unlimited` 这一行，就把预算改成 `large`，因为所有角色的推理档位都不会超过 `xhigh`。
- 如果规则连 `# defaults: 2` 行也没有，则把匹配 `grok-*` 的标识符视为旧标识符。角色 `feature, refactoring`、`bug-fix`、`perf-issue`、`hillclimb` 或 `swarm workers` 中的旧标识符，替换成第 5 步中对应角色的默认值。在评审组角色（`arena runners`、`arena cross-judge pool`、`interrogate reviewers`）中，如果列表恰好只有一个 `claude-opus-*` 和一个旧标识符，就换成第 5 步中该角色的列表，原顺序不限。在其他任何列表中，每个旧标识符都替换为 `claude-opus-5-5-high-fast`。

其他所有值都视为用户自己的选择并保留，包括其他角色中的旧标识符，以及所有 `inherit-parent` 和 `auto` 值。告诉用户替换了哪些值。

### 3. 选择预算、映射角色并确认

**(a) 询问预算。** 优先使用 AskQuestion，而不是让用户自由输入。提供以下三个选项，标签必须原样使用。如果规则中记录了预算，说明当前预算；如果还没有规则，说明 `large` 对应技能默认值。

- `large — xhigh reasoning`
- `medium — high reasoning`
- `small — medium reasoning`

**(b) 应用预算。** 以技能默认值建立工作表；如果不是第一次运行，保留之前修改过模型家族、列表或别名（`inherit-parent`、`auto`）的角色设置。模型家族采用 **arena** 技能 A 阶段的定义，因此 Fable 自成一个家族。每个角色都有目标推理档位，即在默认档位上根据预算调整后的档位。`large` 保持默认档位，`medium` 下调一档，`small` 下调两档。档位从高到低依次是 `xhigh` > `high` > `medium` > `low`。所有角色的档位都不能高于 `xhigh`；已经降到最低档的，就停在最低档。大多数默认值为 `xhigh`，预算标签中标出的档位指的就是这些默认值调整后的结果。将每个角色下所有实际模型标识符的档位字段设为该角色的目标档位，评审组中的条目也不例外。档位字段位于标识符的最后一段，如果以 `fast` 结尾，则位于倒数第二段。如果调整后的标识符不在检测结果中，就在检测到的同一家族内，选取不高于目标档位的最高档；如果没有合适的，就把该角色标为需要用户选择。`inherit-parent` 和 `auto` 不变。例如，`medium` 会将 `claude-opus-5-5-xhigh-fast` 调整为 `claude-opus-5-5-high-fast`，将 `claude-opus-5-5-high-fast` 调整为 `claude-opus-5-5-medium-fast`；`small` 则会分别将它们调整为 `claude-opus-5-5-medium-fast` 和 `claude-opus-5-5-low-fast`。Opus 5.5 始终使用 `-fast` 标识符，所以所有 Opus 5.5 的值都必须以 `-fast` 结尾。Fable 5.2 和 Gemini 没有快速版标识符，绝不能自行写一个。Gemini 4 Neon 的档位从 `low` 到 `xhigh`，没有 `max` 或 `fast` 标识符，因此它的席位默认使用最高档 `gemini-4-neon-xhigh`。评审组角色中的 Gemini 4 Neon 条目使用独立的目标档位，即从 `xhigh` 开始按预算调整：`large` 保留 `gemini-4-neon-xhigh`，`medium` 写入 `gemini-4-neon-high`，`small` 写入 `gemini-4-neon-medium`。

**(c) 展示各角色并确认。** 展示每个角色及其模型，把未在检测结果中出现的实际模型标识符标为需要用户选择。同时列出第 2 步删除的每一行。询问用户是原样接受还是修改指定角色。提供的选项包括检测到的 `xhigh` 及以下档位的模型，以及 `inherit-parent` 和 `auto`（两者都表示该角色沿用父对话的模型，使用 Auto 的用户因此能继续使用 Auto）。优先使用 AskQuestion，不要求用户自由输入。对于评审组角色（arena runners、interrogate reviewers），配置值是列表，每个条目启动一个子代理，包括别名条目；因此列表长度决定了子代理数量。`arena cross-judge pool` 也是列表，但 Arena 只会启动一名评委。它按列表顺序，仅尝试与父对话模型来自不同供应商的值，因此应按偏好排序。Fable 和其他 Claude 模型属于同一供应商。`inherit-parent` 或 `auto` 不能担任评委。`swarm workers` 为每个执行者指定默认模型，除非竞速或对比任务为各个分支另行指定了模型。

### 4. 验证

写入的每一个实际模型标识符都必须出现在检测结果中，且档位不高于 `xhigh`。`inherit-parent` 和 `auto` 始终通过。如果用户选定的实际模型不可用，停下来重新询问。

### 5. 写入规则

写入 `~/.cursor/rules/pstack-models.mdc`，内容包括 `alwaysApply: true`、`# defaults: 3` 行、写明所选预算标签及其对应推理档位的 `# budget` 行，以及每个角色各一行。角色标签与 poteto-mode 保持一致。整份文件覆盖写入，以保证重复运行具有幂等性。格式如下：

```
---
description: pstack per-role model choices (overrides skill defaults)
alwaysApply: true
---
# pstack 模型配置。每个角色一行。删除某一行即可让该角色回退到技能默认值。
# 值为 `inherit-parent` 或 `auto` 时：该角色沿用父对话模型（省略 Task 的 `model`，启动 `generalPurpose`）。评审组列表中的别名条目仍计入并行分派数量。
# defaults: 3
# budget: large (xhigh)
feature, refactoring: claude-opus-5-5-xhigh-fast
bug-fix: claude-opus-5-5-xhigh-fast
perf-issue: claude-opus-5-5-xhigh-fast
hillclimb: claude-opus-5-5-xhigh-fast
judgment and prose: claude-opus-5-5-xhigh-fast
arena runners: claude-fable-5-2-high, claude-opus-5-5-high-fast, gemini-4-neon-xhigh
arena cross-judge pool: claude-opus-5-5-high-fast, gemini-4-neon-xhigh
swarm workers: claude-opus-5-5-high-fast
interrogate reviewers: claude-fable-5-2-high, claude-opus-5-5-high-fast, gemini-4-neon-xhigh
```

### 6. 确认

告诉用户规则已经写入，将对新会话生效。重新运行本技能即可更新规则。

### 7. 提议创建验证技能（可选）

检查项目是否已经能实际操作应用来验证结果（例如 `verify-*` 技能或现有的测试工具）。如果没有，只提议一次：“要不要在项目里加一个验证技能，让代理像用户一样操作应用，证明改动确实有效？我可以用 /create-verification-skill 生成。”如果用户同意，调用 `/create-verification-skill`（无论 pstack 安装在工作区、用户目录还是插件中，都能解析到相应技能）。如果用户拒绝，就继续下一步，不要反复劝说。

### 8. 提议创建形式化验证技能（可选）

检查项目是否已有形式化验证技能（即针对代码运行模型检查器、证明或其他验证器的项目技能）。如果没有，只提议一次：“要不要加一个形式化验证技能，让代理证明代码的某项关键性质在范围内的所有情况下都成立，而不只是在测试覆盖的用例中成立？我可以用 /create-formal-verification-skill 生成。”如果用户同意，调用 `/create-formal-verification-skill`（无论 pstack 安装在工作区、用户目录还是插件中，都能解析到相应技能）。如果用户拒绝，就继续后续工作，不要反复劝说。
