#!/usr/bin/env bash
# 向 show-me-your-work 的决策日志（TSV）追加一行格式规范的记录。
# 用法：log.sh <logfile> <phase> <decision> <why> <evidence> <result>
set -euo pipefail

if [ "$#" -ne 6 ]; then
	printf 'usage: log.sh <logfile> <phase> <decision> <why> <evidence> <result>\n' >&2
	exit 1
fi

logfile="$1"
shift

logdir="$(dirname "$logfile")"
if [ -n "$logdir" ] && [ "$logdir" != "." ] && [ ! -d "$logdir" ]; then
	mkdir -p "$logdir"
fi

# 此处必须用 `>>`，不能用 `>`。在网络挂载的目录中，检查可能误判已有日志。
# 采用追加写入，最坏只会多出一行表头，不会丢掉已有记录。
if [ ! -s "$logfile" ]; then
	printf 'ts\tphase\tdecision\twhy\tevidence\tresult\n' >> "$logfile"
fi

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
# 去掉制表符、换行符和回车符，让每个单元格的内容保持在一行。
# 如果首字符会被电子表格软件当成公式开头（=、+、-、@），
# 就在该单元格的内容前加一个单引号。
# 本技能的日志会用电子表格软件阅读，证据中可能含有攻击者可控的内容
# （如 PR 标题、文件名、生成的文本）。
# 审阅者打开文件时，绝不能让这些内容作为公式执行。
clean() {
	local v
	v=$(printf '%s' "$1" | tr '\t\n\r' '   ')
	case "$v" in
		=*|+*|-*|@*) printf "'%s" "$v" ;;
		*) printf '%s' "$v" ;;
	esac
}
printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
	"$ts" "$(clean "$1")" "$(clean "$2")" "$(clean "$3")" "$(clean "$4")" "$(clean "$5")" \
	>> "$logfile"
