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
    [ "$rc" = "$1" ] && grep -Fq "$2" "$work/回单" || { tail -8 "$work/回单"; exit 1; }
}
cp "$book" "$work/卷"
check 1 '目录序名合，卷九正文 9 议合，卷十承末议合'
grep -Fq '四端与五常共辞 4/4，三纲回指 3/3' "$work/回单"
grep -Fq '孟子四端合，白虎通五常合，三纲两端 3/3' "$work/回单"
sed 's/五、舞佾/七、舞佾/' "$book" > "$work/卷"
check 1 '目录序名待核'
sed 's/^△舞衣$/△舞名/' "$book" > "$work/卷"
check 1 '卷九正文 9 议待核'
sed 's/九、舞衣十、舞譜/九、舞衣十、舞衣/' "$book" > "$work/卷"
check 1 '卷十承末议待核'
sed 's/八勢為目/七勢為目/' "$book" > "$work/卷"
check 1 '目数待核'
sed 's/七曰仰瞻勢/六曰仰瞻勢/' "$book" > "$work/卷"
check 1 '列号待核'
sed 's/送搖招邀/送搖招邀邀/' "$book" > "$work/卷"
check 1 '人舞四纲与释名待核'
sed 's/象惻隱之仁/象惻隱之信/g' "$book" > "$work/卷"
check 1 '孟子四端待核，白虎通五常待核'
sed 's/夫為妻綱之象/夫為子綱之象/' "$book" > "$work/卷"
check 1 '三纲两端 2/3'
sed 's/仰瞻勢表親愛/仰瞻勢表和順/' "$book" > "$work/卷"
check 1 '三纲回指 2/3'
awk '{sub(/轉周勢，象篤實/, "轉周勢，\n象篤實");print}' "$book" > "$work/卷"
check 1 '八目分 5+3，目数合，列号合'
sed 's/轉之一言，眾妙之門也。//' "$book" > "$work/卷"
check 2 '缺字句 轉之一言，眾妙之門也。'
echo '外九、外十人舞十二案合。'
