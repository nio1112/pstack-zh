### 清理工作树和模拟器（Worktree cleanup）

1. 保存快照并审计。先记录 `df -h /` 的结果，再运行 `scripts/worktree-audit.sh [-b <pr-base-ref>] [repo-path]`（principle-build-the-lever）。不带 `-b` 时，脚本检查 `MERGED` 时默认以 `origin/HEAD` 为基准，若 PR 的目标另有分支，须传入 `-b origin/<branch>`。脚本从 `git worktree list` 读取路径，绝不手输，因为手写 `myrepo-worktrees/x` 会漏掉实际存放在 `.cursor/worktrees/myrepo/x` 的工作树（principle-encode-lessons-in-structure）。它按占用空间、存续时间、合并状态、未提交改动、PR 状态，以及最近一次使用该工作树的对话来分类，然后给出建议分组。扫描会话记录较慢，放到后台运行。
2. 分组仅供参考，并非删除许可。应以已置顶和仍活跃的对话为准（principle-prove-it-works）。向用户获取这份清单，或从侧边栏查看，逐一核对候选对象。工具曾把用户已置顶对话的工作树标记为 `safe`，因此置顶清单具有优先权。
3. 删除前确认是否在用。对于标为 `verify-recent-chat` 的每一行和任何存疑事项，并行派子代理读取会话记录，报告对话是否置顶、是否仍在进行，以及使用哪些工作树（principle-guard-the-context-window，会话记录数据量很大）。置顶对话可能通过后台子代理在同级工作树中创建用于 arena 比选和缺陷复现的工作环境。即使这些名字从未出现在侧边栏，也仍然在使用。按「子代理」一节，根据任务选择各子代理的推理档位。
4. 有不可逆损失时暂停。`wip:N` 表示已跟踪文件有 N 项尚未提交的改动。先展示差异，等人做决定。移除干净的工作树后还能从分支恢复，未提交的工作却会丢失。`scratch:N` 表示未跟踪的临时文件，可以丢弃，但须列出文件名。按「自主执行」的规定，工作树干净、已合并且不在使用时可继续；标为 `wip` 或仍在使用时暂停。
5. 清理已经确认的工作树。逐个路径执行 `git worktree remove --force <path>`。如果被忽略的构建产物导致目录残留，用 `rm -rf` 清除该目录，然后运行 `git worktree prune`。分支引用仍然保留，不会丢失提交。用 `df -h /` 核实，再重新列出工作树。
6. 清理模拟器和其他可回收内容。模拟器通常是下一项最能腾出空间的对象。使用 `xcrun simctl --set testing delete all`（XCTestDevices 克隆）、`xcrun simctl delete unavailable`，再用 `xcrun simctl runtime list` 列出运行时，针对旧版本执行 `runtime delete <id>`。若还需要更多空间，可考虑 Xcode 的 `DerivedData` 和 `iOS DeviceSupport`、`~/Library/Application Support/Cursor`（`state.vscdb.backup` 和 `snapshots/roots/<root>`，其中以曾经作为工作区打开的文件夹命名的 `<root>` 可能膨胀得很大），以及软件包缓存（pnpm、uv、brew、yarn）。只清理用户没有要求保留的缓存。

这是唯一一份会删除用户状态、又没有代码评审来拦截误操作的手册。因此，上述各道关卡就承担了评审职责。

**回复：** 给出清理前后的 `df -h /` 结果及回收空间、已移除的工作树，并为每个保留项写一行理由（哪个对话仍在使用，或有哪些未提交的工作）。
