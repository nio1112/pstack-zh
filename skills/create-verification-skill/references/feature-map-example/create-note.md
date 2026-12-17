# 创建笔记

用户可以在浏览器或 CLI 中保存带标题的笔记，取消未完成的草稿，并通过第二个面向用户的视图确认笔记已保存。

## Sub-features

- `create-open` 从浏览器的每个入口打开空白编辑器。
- `create-save` 持久化保存标题和正文。
- `create-cancel` 丢弃浏览器中未完成的草稿。
- `create-cli` 从终端创建相同结构的笔记。

## How to get to it (user POV)

- 在浏览器工具栏中选择 `New note` 按钮。
- 浏览器焦点不在可编辑字段时，按 `n` 键。
- 在终端运行 `notes create --title <title> --body <body>`。

## Driving it with control-notes

Preconditions:

- Notes 在 `http://127.0.0.1:4173` 运行正常。
- 不存在标题为 `Release checklist` 的笔记。
- `control-notes doctor` 报告的 URL 和一次性数据目录符合预期。

- **打开编辑器。** 选择 `New note`。运行 `control-notes browser click --role button --name "New note"`。出现名为 `Note editor` 的表单，焦点位于 `Title` 文本框。
- **输入内容。** 输入标题和正文。运行 `control-notes browser fill --role textbox --name "Title" --value "Release checklist"` 和 `control-notes browser fill --role textbox --name "Body" --value "Tag and publish"`。`Save note` 按钮变为可用。
- **保存笔记。** 选择 `Save note`。运行 `control-notes browser click --role button --name "Save note"`。出现名为 `Note saved` 的状态提示，标题显示为 `Release checklist`。
- **确认持久化。** 返回笔记列表并重新打开这条笔记。运行 `control-notes browser click --role link --name "All notes"` 和 `control-notes browser click --role link --name "Release checklist"`。编辑器显示已保存的标题和正文。
- **取消草稿。** 新建笔记，输入 `Discard me`，然后选择 `Cancel`。运行 `control-notes browser click --role button --name "New note"`、`control-notes browser fill --role textbox --name "Title" --value "Discard me"` 和 `control-notes browser click --role button --name "Cancel"`。返回笔记列表，看不到 `Discard me` 链接。
- **CLI 入口。** 创建第二条笔记。运行 `control-notes cli -- notes create --title "CLI note" --body "Created from terminal" --format json`。退出码为 `0`，标准输出包含新笔记的 ID 和标题。
- **取证。** 从 `All notes` 重新打开这两条已保存的笔记。运行 `control-notes browser snapshot --aria --path artifacts/create-note/list.aria.txt` 和 `control-notes browser screenshot --path artifacts/create-note/list.png`。取证产物中能看到 `Release checklist` 和 `CLI note`。

## Gotchas

- 文本框获得焦点时，按 `n` 只会输入该字符，不会打开新编辑器。
- 保存时会去除标题首尾的空白。断言应检查实际显示的标题，而不是草稿中的输入值。
- 仅凭保存状态提示不足以证明保存成功。要从列表重新打开笔记。
- 清理测试数据时移除 `Release checklist` 和 `CLI note`，但保留相应的取证产物。
