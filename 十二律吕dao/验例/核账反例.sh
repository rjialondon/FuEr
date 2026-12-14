#!/bin/sh
# 只在临时副本换字。底稿、影本均只读。留样的哈希不随试本重算。
set -eu
cd "$(dirname "$0")/.."
src=$PWD
./逐卷核账.sh >/dev/null
work=$(mktemp -d "${TMPDIR:-/tmp}/fuer-zhang.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 2' HUP INT TERM
cp -R "$src" "$work/道码"
cp "$src/../附耳·十二律吕总账.md" "$work/"
ln -s "$src/../文本底稿" "$work/文本底稿"
ln -s "$src/../影本旁证" "$work/影本旁证"
cd "$work/道码"
./逐卷核账.sh >/dev/null
echo "原样副本通过"
check() {
    title=$1; doc=$2; edit=$3; reason=$4
    test -f "$doc" && test ! -L "$doc"
    sed "$edit" "$src/$doc" >"$doc"
    if cmp -s "$src/$doc" "$doc"; then echo "$title 没有改动" >&2; exit 1; fi
    if ./逐卷核账.sh >"$work/结果" 2>&1; then echo "$title 漏过" >&2; exit 1; fi
    grep -F "$reason" "$work/结果" >/dev/null || { cat "$work/结果" >&2; exit 1; }
    cp "$src/$doc" "$doc"
    echo "$title 已拦下"
}
check 篇首前多一空格 实积择读.dao '1s/^/ /' 始句
check 卷首篇终混配 验例/实积双表.dao 's/艮 卷终/艮 篇终/' 终句
check 家人引入缺件 实积择读.dao 's/实积商读.dao/未立的术.dao/' 引入缺件
check 总账指错底稿行 ../附耳·十二律吕总账.md '/^| \[L818–890\]/s/#L818)/#L819)/' 底稿锚点
check 术号重复 验例/逐术核对.tsv '1s/1,142,158/1,1,158/' 逐术表有缺项
check 修改索引命令 逐术复跑.md '/^| 38 | /s/--实积`/--实积双表`/' 逐术索引或登记指纹有差
./逐卷核账.sh >/dev/null
echo "恢复后副本通过"
