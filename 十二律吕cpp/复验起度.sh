#!/bin/sh
set -eu
cd "$(dirname "$0")"
book='../文本底稿/乐律全书·律吕精义.md'
work=$(mktemp -d)
trap 'rm -f "$work/卷" "$work/回单" "$work/十二律吕"; rmdir "$work"' EXIT
./编译.sh "$work/十二律吕"
check() {
    expected=$1
    shift
    rc=0
    "$work/十二律吕" "$work/卷" > "$work/回单" 2>&1 || rc=$?
    [ "$rc" = "$expected" ] || { tail -14 "$work/回单"; exit 1; }
    for phrase do grep -Fq "$phrase" "$work/回单" || { grep -E '起度|钱径与尺' "$work/回单"; exit 1; }; done
}
cp "$book" "$work/卷"
check 1 '断 39 分，留 81 分；纵黍 9 寸×9 分，横黍 10 寸×10 分' '商之咫，復之尺也」，尺名待考' '得 25/2 夏寸，对书 25/2；起度逐算 31/31'
sed 's/洛書數九，自乘得/洛書數八，自乘得/' "$book" > "$work/卷"
check 1 '「洛书数自乘」有差，算 64，载 81'
sed 's/百二十者，律呂之全數也，除去三十九/百二十一者，律呂之全數也，除去四十/' "$book" > "$work/卷"
check 1 '「全数十进」有差' '「所断寸分」有差'
sed 's/斷兩節間，三寸九分/斷兩節間，三寸八分/' "$book" > "$work/卷"
check 1 '「吕览引断寸分」有差，算 38，载 39'
sed 's/八十一分開方得九分，九分自乘/八十一分開方得八分，八分自乘/' "$book" > "$work/卷"
check 1 '「开方反验」有差' '「乘回原数」有差'
sed 's/寸皆九分，凡八十一分/寸皆十分，凡八十一分/' "$book" > "$work/卷"
check 1 '「纵黍分数」有差，算 90，载 81'
sed 's/寸皆十分，凡百分/寸皆九分，凡百分/' "$book" > "$work/卷"
check 1 '「横黍分数」有差，算 90，载 100'
sed 's/八寸為法除之，得十二寸有半寸/九寸為法除之，得十二寸有半寸/' "$book" > "$work/卷"
check 1 '「除法取咫」有差' '「实除以法」有差，算 100/9，载 25/2'
sed 's/得十二寸有半寸也。○不用/得十二寸也。○不用/' "$book" > "$work/卷"
check 1 '「实除以法」有差，算 25/2，载 12'
sed 's/商之咫，復之尺也/商之咫，周之尺也/' "$book" > "$work/卷"
check 1 '「商咫所指尺」有差，算 1，载 4/5'
sed 's/商之咫，復之尺也/商之咫，夏之尺也/' "$book" > "$work/卷"
check 1 '底稿「商之咫，夏之尺也」' '起度逐算 32/32'
awk '{sub(/八寸為法除之/, "八寸為法\n除之");print}' "$book" > "$work/卷"
check 1 '起度逐算 31/31'
sed 's/八寸為法除之/○寸為法除之/' "$book" > "$work/卷"
check 2 '率超出本段量程'
echo '卷一起度十三案合。'
