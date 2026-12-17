# 搜索笔记

用户可按标题或正文检索笔记、查看匹配的笔记，并区分「没有匹配项」和「搜索不可用」。

## Sub-features

- `search-open` 从每个受支持的浏览器入口打开搜索。
- `search-match` 返回标题和正文的匹配项，不更改笔记数据。
- `search-open-result` 在笔记编辑器中打开一条结果。
- `search-empty` 无匹配结果时显示完整的空状态。
- `search-clear` 清空查询并恢复最近笔记视图。
- `search-cli` 从终端返回相同的匹配笔记。

## How to get to it (user POV)

- 选择浏览器工具栏中的 `Search` 按钮。
- 浏览器焦点不在可编辑字段时，按 `/` 键。
- 在终端运行 `notes search <query>`。

## Driving it with control-notes

Preconditions:

- Notes 在 `http://127.0.0.1:4173` 运行正常。
- 一次性数据目录包含笔记 `Quarterly plan`，正文为 `Draft budget`。
- `control-notes doctor` 报告的 URL 和数据目录符合预期。

- **工具栏入口。** 选择 `Search` 按钮。运行 `control-notes browser click --role button --name "Search"`。出现名为 `Search notes` 的对话框，焦点位于搜索框。
- **键盘入口。** 关闭对话框，让页面获得焦点，按 `/` 键。运行 `control-notes browser press --key "/"`。出现同一个对话框，页面中没有插入斜杠。
- **标题匹配。** 输入 `quarterly`。运行 `control-notes browser fill --role searchbox --name "Search notes" --value "quarterly"`。`Search results` 列表包含 `Quarterly plan`，不包含 `Grocery list`。
- **正文匹配。** 将查询改为 `budget`。运行 `control-notes browser fill --role searchbox --name "Search notes" --value "budget"`。仍可看到结果 `Quarterly plan` 和正文匹配片段。
- **打开结果。** 选择 `Quarterly plan`。运行 `control-notes browser click --role link --name "Quarterly plan"`。对话框关闭，编辑器标题显示为 `Quarterly plan`。
- **空状态。** 重新打开搜索，输入 `volcano`。运行 `control-notes browser fill --role searchbox --name "Search notes" --value "volcano"`。搜索完成后出现名为 `No matching notes` 的状态提示。
- **清空查询。** 选择 `Clear search`。运行 `control-notes browser click --role button --name "Clear search"`。搜索框变空，`Recent notes` 区域取代结果列表。
- **CLI 命中。** 在终端搜索。运行 `control-notes cli -- notes search "quarterly" --format json`。退出码为 `0`，标准输出包含一个标题为 `Quarterly plan` 的对象。
- **CLI 未命中。** 搜索不存在的内容。运行 `control-notes cli -- notes search "volcano" --format json`。退出码为 `0`，标准输出为 `[]`。
- **取证。** 记录有匹配结果的状态。运行 `control-notes browser snapshot --aria --path artifacts/search/results.aria.txt` 和 `control-notes browser screenshot --path artifacts/search/results.png`。两份产物中都能辨认出 Notes、查询词和 `Quarterly plan`。

## Gotchas

- 编辑器或搜索框获得焦点时，按 `/` 会插入文字，而不会打开搜索。
- 结果会在短暂的防抖延迟后更新。等待结果列表或空状态出现，不要固定休眠一段时间。
- 除非用户启用 `Include archived`，否则已归档的笔记不参与搜索。
- CLI 默认输出便于人阅读的格式。为使断言稳定，使用 `--format json`。
- 打开结果会改变浏览器状态。验证另一个查询之前请重新打开搜索。
