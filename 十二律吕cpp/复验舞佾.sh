#!/bin/sh
set -eu
cd "$(dirname "$0")"
book='../文本底稿/乐律全书·律吕精义.md'
work=$(mktemp -d)
trap 'rm -f "$work/卷" "$work/回单" "$work/十二律吕"; rmdir "$work"' EXIT
./编译.sh "$work/十二律吕"
check() {
    rc=0
    "$work/十二律吕" "$work/卷" > "$work/回单" 2>&1 || rc=$?
    [ "$rc" = "$1" ] && grep -Fq "$2" "$work/回单" || { tail -12 "$work/回单"; exit 1; }
}
cp "$book" "$work/卷"
check 1 '舞佾 大夫 4×4，按语载 16 人，引注与按语合'
grep -Fq '舞佾 士 2×2，按语载 4 人，引注与按语合' "$work/回单"
sed 's/八八六十四人。」/八八六十三人。」/' "$book" > "$work/卷"
check 1 '舞佾 天子 8×8，按语载 64 人，引注与按语待核'
sed 's/士用二二如四/士用二三如四/' "$book" > "$work/卷"
check 1 '舞佾 士 2×3，按语载 4 人，引注与按语待核'
sed 's/佾六人，共三十六人/佾六人，共三十五人/' "$book" > "$work/卷"
check 1 '乡乐分列 諸侯 6×6，共 35 人待核'
awk '{sub(/大夫用四四一十六/, "大夫用四四\n一十六"); print}' "$book" > "$work/卷"
check 1 '舞佾 大夫 4×4，按语载 16 人，引注与按语合'
sed 's/士用二二如四/士用二二如/' "$book" > "$work/卷"
check 2 '舞佾乘句缺人数'
echo '外九舞佾六案合。'
