# 配置 pstack

本页带你安装插件、选择 pstack 所用的模型，并运行第一个任务。整个配置只需要一条命令和一段简短对话。

## 安装插件

在 Cursor 对话中运行：

```text
/add-plugin pstack
```

Cursor 会确认插件已安装。

在 Claude Code 中，先运行 `/plugin marketplace add cursor/plugins`，再运行 `/plugin install pstack@cursor-plugins`。Claude Code 的插件命令带有前缀，所以本指南中的命令都要加上 `pstack:` 前缀，例如 `/pstack:setup-pstack`。该命令会将模型规则写入 `~/.claude/rules/pstack-models.md`。其他差异请参阅 [Claude Code 适配说明](../harness/claude-code.md)。

## 选择模型

运行：

```text
/setup-pstack
```

[`/setup-pstack`](../../skills/setup-pstack/SKILL.md) 会检测你可用的模型，询问你想用的推理预算，然后逐一列出角色（代码子代理、判断、评审组），让你选择各自的配置。回答这些问题后，它会写入 `~/.cursor/rules/pstack-models.mdc`。规则文件很小，每个 pstack 技能都会读取它。

默认配置等同于 `large` 预算。代码、文案和判断使用 Opus 5.5，推理档为 `xhigh`；评审组和 Swarm 工作代理使用 `high`。没有角色超过 `xhigh`。在评审组之外，只有你为某个任务明确指定 Fable 5.2，或同一任务说明用 Opus 5.5 跑了两次都未通过检查，才会启用 Fable 5.2。`medium` 将各角色降低一档，`small` 降低两档；两者都能节省 token。

只需要覆盖你关心的部分。规则里没有列出的角色，继续使用该技能的默认值。要恢复某个角色的默认值，删除对应的规则行即可。再次运行 `/setup-pstack` 时，模型与默认值不同的角色会保留原配置。如果默认值变了，旧规则仍会固定在原先的默认值，直到再次运行 `/setup-pstack`。重新配置时，系统会替换能识别的旧默认值，告诉你替换了哪些，并保留其他选择。要取消固定一个它无法识别的配置，请先删除对应的角色规则行，或删除规则文件。

如果想用 Auto，把角色设为 `inherit-parent` 或 `auto` 即可。pstack 将省略子代理的 `model` 字段，使子代理继承主对话的模型。这两个值含义相同，都不是模型标识。评审组角色使用列表作为配置：每个条目对应一个子代理，列表长度就是评审组人数。配置流程也会设置 `swarm workers`，即每个 `/swarm` 工作代理的默认模型；若竞速任务为各路单独指定了模型，则以单独指定的为准。

## 决定是否启用验证技能

配置快结束时，`/setup-pstack` 会检查项目里有没有能验证实际应用行为的工具，例如 `verify-*` 技能或已有的验证框架。如果两者都没有，它会询问一次，是否用 [`/create-verification-skill`](../../skills/create-verification-skill/SKILL.md) 生成一个。

选择是，它会写入 `.cursor/skills/verify-<app>/`，创建一个项目专用技能，教代理像真实用户一样操作应用。交付前，它会实际运行一次，确认技能能用。选择否，则跳过这一步。你随时可以自己运行 `/create-verification-skill`。[验证与交付](./06-verify-and-ship.md#create-a-project-verification-skill) 有详细说明。

首次使用 pstack 时，建议接受。能够自查的代理会一直做到检查通过；无法自查的代理每次都得把结果交还给你手动验证。本指南的所有配置中，验证技能最能省下后续时间。

接下来，如果项目还没有形式化验证技能，配置流程会再询问一次，是否用 [`/create-formal-verification-skill`](../../skills/create-formal-verification-skill/SKILL.md) 生成一个。测试只验证有人想到并写出来的场景；形式化验证技能会检查代码的一项关键性质，例如“同一个作业绝不会同时运行两次”，是否在声明范围内的所有场景都成立。如果代码涉及并发、重试、状态机或解析器，缺陷代价较高，测试又难以命中出错场景，建议启用。否则先跳过，情况变化后再运行。具体见[验证与交付](./06-verify-and-ship.md#prove-a-property-with-a-formal-verification-skill)。

配置完后打开一个新对话；模型规则对新会话生效。

## 控制成本

子代理和评审组需要额外的 token，这正是严谨流程的成本。想减少消耗，可以：

- 重新运行 `/setup-pstack`，选更低的推理预算或价格更低的模型。主对话用强模型，代码角色用更便宜、更快的模型，是个不错的分工。
- 将角色设为 `auto` 或 `inherit-parent`，让它继承当前对话的模型。
- 缩短评审组列表。每个条目都会启动一个子代理。
- 只把 `/poteto-mode` 用于确实需要严谨流程的工作。小而明确的编辑不必启用它。

<a id="run-your-first-task"></a>

## 运行第一个任务

挑一件真实但规模不大的事，像跟同事交代工作一样描述：

```text
/poteto-mode 给这条命令加一个 --json 选项。原有文本输出逐字节保持不变。两种输出都要验证。
```

留意待办清单：最先出现的是所匹配流程手册的步骤。这个示例会匹配功能开发（Feature）流程。

接下来像平时聊天一样追问即可。如果希望整段对话都保留 `/poteto-mode`，在 `/` 菜单里选中它后，按 Option+Enter（Mac）或 Alt+Enter（Windows），而不是直接按 Enter。这样会将它设为[自定义模式（Custom Mode）](https://cursor.com/docs/skills#using-a-skill-as-a-custom-mode)，退出模式之前，每一轮都会带上它。代理窗口（Agents Window）和 CLI 均支持自定义模式。只按 Enter 则仅把技能附加到当前消息，后续对话中它会逐渐退出上下文。

下一页：[用 `/poteto-mode` 分派工作](./02-poteto-mode.md)。
