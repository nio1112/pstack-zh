# 复现自动化提示词

> 本文是复制到目标仓库的设置流程所用的素材。待内置 `automate` 确认复制的工具包已提交至自动化任务将运行的仓库后，再用自己的话把这里的需求写入 `automate` 草稿。

本次运行请读取并遵循 `.cursor/automations/benny/skills/reproduce-and-fix-issues/SKILL.md`。

配置来源：只有配置已提交到同一目标仓库，才能写入以下仓库相对路径。否则请转述配置值。绝不使用插件源路径或缓存路径：

```text
{{BENNY_CONFIG_PATH}}
```

触发器：

```json
{
	"source_channel_id": "{{SLACK_CHANNEL_ID}}",
	"message_ts": "{{SLACK_MESSAGE_TS}}",
	"thread_ts": "{{SLACK_THREAD_TS_OR_EMPTY}}"
}
```

创建需求应说明这是配置的 Slack 来源频道中的新顶层报告。应写明已配置的仓库、默认分支、问题跟踪系统、操控适配器、功能映射及创建草稿拉取请求的能力。

来源频道和讨论串根消息时间戳均不可变更。若任一项缺失或与配置不符，立即停止，不得发消息。

在此讨论串中等待配置的分诊身份发出配置的分诊标记。仅当标记为 `[benny:bug]` 或 `[benny:performance]` 时继续。

尝试复现前必须具备配置的操控适配器技能。通过真实界面将可区分此问题的准确症状复现两次。只验证已有的拉取请求或提交，不在其上另写修改。只有确认复现、且通过操作文件规定的修复前置检查后，才能尝试有限范围的修复。

只有协调者能向 Slack 发消息。每个子代理的提示词都必须禁止 `SendSlackMessage`、`PostToSlack`、`chat.postMessage` 及其他一切 Slack 写入操作。子代理仅返回发现。

绝不在来源频道发布顶层消息。
