# pstack 中文版：本地运行
本副本保留原插件名 `pstack` 和 63 个技能原名。目录内保留原插件清单、技能、脚本、测试、许可证和资源。不需要访问原目录。若宿主按插件名去重，请只启用使用的那份副本，不要同时加载同名原版和中文版。

## Windows：运行自带 TLA+ 演示
在本目录打开 PowerShell 7。需要 Node 22.18–22.x 或 23.6+，以及 Java 11+。校验过的上游 TLC 1.7.4 已随副本附带，无需在线下载：
```powershell
pwsh -NoProfile -File .\docs\feature-analysis\pstack-demo\Run-Demo.ps1 -TlaJar (Resolve-Path .\vendor\tlc\tla2tools-1.7.4.jar).Path
```
通常前两例用于证明模型能识别问题，单次返回非零是设计预期；脚本核对三例后整体成功。也可在当前 PowerShell 进程设置 `$env:TLA2TOOLS` 为该 JAR 的绝对路径，然后直接调用 `skills/statechart/scripts/statechart.ts`；不要依赖某个原项目目录。

## 可选环境
- Node、Java、Bun 和 POSIX shell 是宿主运行时，不是插件源码。原生 Windows 可直接运行文档中的 Node 入口；POSIX `statechart`、`watch-pr` 与 shell 辅助脚本建议在 WSL 或原生 Unix 使用，具体命令见各技能。
- Lean 路径按原实现需要 Lean **v4.34.1**，从 `LEAN_SYSROOT` 或 `PATH` 解析；源码的自动下载平台仅 Linux / macOS。可在 WSL 使用匹配版工具链；不会因装了 TLC 就有 Lean。
- 真实 PR 查询需要已配置的 GitHub CLI；Benny 需要另行配置 Slack、应用控制与仓库权限。复制中文版不等于启用、部署或连接这些服务；本任务不会代为发送消息或提交 PR。
- 安装到另一台机器时，保持相对路径。可根据原 Bun 锁文件恢复 `poteto-mode` 依赖，根据 `statechart` 的 `package.json` 恢复测试依赖。原清单和锁文件没有修改。

## TLC 来源和校验
上游 [TLA+ v1.7.4](https://github.com/tlaplus/tlaplus/releases/tag/v1.7.4)。附带组件遵循其自己的许可，保留 JAR 内的许可和声明。SHA-256：`936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88`。


## Lean 4（WSL / Linux x86_64）
随包提供上游固定版本 [Lean 4.34.1](https://github.com/leanprover/lean4/releases/tag/v4.34.1) 的 Linux x64 压缩包。不要在原生 Windows 直接运行其中的可执行文件。压缩包约 904 MB，解压需要约 3.3 GB。以下示例先在 WSL 的 Bash 中进入实际副本根目录再运行，先确认宿主已有 `unzip` 与受支持的 Node 或 Bun（也可使用已有同版 Lean）。部分精简版 Ubuntu 的 Node 还需要系统的 libatomic1（提供 libatomic.so.1）；若报共享库缺失，请在自己的 WSL 发行版中补齐再运行：

```bash
PKG="$(pwd -P)"
LEAN_DIR="$HOME/.local/share/pstack-lean"
mkdir -p "$LEAN_DIR"
unzip -q "$PKG/vendor/lean/lean-4.34.1-linux.zip" -d "$LEAN_DIR"
export LEAN_SYSROOT="$LEAN_DIR/lean-4.34.1-linux"
"$LEAN_SYSROOT/bin/lean" --version
node --disable-warning=ExperimentalWarning "$PKG/skills/statechart/scripts/statechart.ts" \
  "$PKG/skills/statechart/scripts/test/lean-corpus/Clean/Clean.lean" main --out "$(mktemp -d)"
```

SHA-256：`3013aba02bb8bf31b1cf8c9d956d60fb95bb1c10920dfe91abcaa59cb461ddac`。其他系统/架构使用各自上游的同版工具链。本仓不将所有架构的工具链重复打包。
