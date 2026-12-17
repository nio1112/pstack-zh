# benny

benny 提供两个配合使用的 Cursor 自动化任务来处理 Slack 问题报告。一个负责逐条分诊，另一个复现已确认的缺陷，必要时拟定一份小范围修复草案。

此目录中的文件只是供设置和自动化运行时读取的源文件，默认不运行，也不会显示为斜杠技能。

## 设置步骤

1. 让 Cursor 读取 [`FOR_AGENTS.md`](./FOR_AGENTS.md)，并告知目标仓库。
2. 由设置流程将整个目录合入目标仓库的 `.cursor/automations/benny/`。必须保留仅在目标端存在的文件，检查冲突，不得覆盖本地修改。
3. 由设置流程在目标仓库的 `.cursor/settings.json` 中启用 pstack，以提供共享依赖：

```json
{
	"plugins": {
		"pstack": { "enabled": true }
	}
}
```

4. 把用户自己的配置放在复制过来的工具包以外，例如 `.cursor/benny/` 下。按需调整 [`configuration.example.yaml`](./templates/configuration.example.yaml) 和 [`feature-map.example.md`](./skills/reproduce-and-fix-issues/references/feature-map.example.md)。
5. 启用任一自动化任务之前，先提交 `.cursor/settings.json`、`.cursor/automations/benny/` 及所有不含密钥的配置。
6. 逐一审阅新自动化任务的草稿，已有任务则在各自的编辑器中更新。随后发送一条无害的测试报告，验证来源频道内的所有发言都留在原讨论串中。
