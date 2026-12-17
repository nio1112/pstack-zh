# 分诊自动化提示词

> 本文是复制到目标仓库的设置流程所用的素材。待内置 `automate` 确认复制的工具包已提交至自动化任务将运行的仓库后，再用自己的话把这里的需求写入 `automate` 草稿。

本次运行请读取并遵循 `.cursor/automations/benny/skills/triage-issue-reports/SKILL.md`。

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

创建需求应说明这是配置的 Slack 来源频道中的新顶层报告。

来源频道和讨论串根消息时间戳均不可变更。若任一项缺失或与配置不符，立即停止，不得发消息或写入问题跟踪系统。

分类、附件审阅、原因追踪、分派、查重、工单写入及最终判定均以已提交的操作文件为准。不要发布进度消息。绝不在来源频道发布顶层消息。

只有协调者能向 Slack 发消息。任何受派的执行者都只能读取并返回发现，必须明确禁止其执行任何 Slack 写入操作。

只发布一个判定，以且仅以一个配置的标记结尾：

```text
[benny:bug]
[benny:performance]
[benny:other]
```

缺陷或性能标记可以附加 `tracker=<URL>`。
