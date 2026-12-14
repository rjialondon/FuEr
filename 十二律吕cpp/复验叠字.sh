#!/bin/sh
set -eu
cd "$(dirname "$0")"
book='../文本底稿/乐律全书·律吕精义.md'
work=$(mktemp -d)
trap 'rm -f "$work/试读.md" "$work/回单" "$work/十二律吕"; rmdir "$work"' EXIT
./编译.sh "$work/十二律吕"
check() {
    expected=$1
    shift
    actual=0
    "$work/十二律吕" "$work/试读.md" > "$work/回单" 2>&1 || actual=$?
    [ "$actual" = "$expected" ] || { cat "$work/回单"; exit 1; }
    for phrase do
        grep -Fq -- "$phrase" "$work/回单" || { cat "$work/回单"; exit 1; }
    done
}
cp "$book" "$work/试读.md"
check 1 '卷三摘词「其」实数 9 字，书载 9 字' '卷三摘词「如」实数 2 字，书载 2 字' '卷三摘词「在」实数 2 字，书载 2 字' '卷五列 南呂 姑洗 太蔟 黃鍾' '末三句连读合，三条叠字原句 3/3' '首尾逐字有差' '两兮所举律名不同且俱见于卷二次曲用律：合'
sed 's/至「於其主在室」，共計/至「其主在室」，共計/' "$book" > "$work/试读.md"
check 1 '首尾逐字合'
sed 's/其氣昭明如見其形如聞其聲/其氣昭明如見形影如聞其聲/' "$book" > "$work/试读.md"
check 1 '卷三摘词「其」实数 8 字，书载 9 字'
sed 's/共計九個其字/共計八個其字/' "$book" > "$work/试读.md"
check 1 '卷五「其」书载 8 字，卷三实数 9 字'
sed 's/兩個「在」字，譜皆不同/三個「在」字，譜皆不同/' "$book" > "$work/试读.md"
check 1 '卷三摘词「在」实数 2 字，书载 3 字'
sed 's/安其所適其靈在天其主在室以上/安其所適其靈在室其主在室以上/' "$book" > "$work/试读.md"
check 1 '末三句连读有差，三条叠字原句 3/3'
sed 's/來格來從顯兮幽兮子子孫孫/來格來從顯兮幽兮子孫子孫/' "$book" > "$work/试读.md"
check 1 '三条叠字原句 2/3'
sed 's/一個是南呂，一個是黃鍾/一個是南呂，一個是夾鍾/' "$book" > "$work/试读.md"
check 1 '两兮所举律名不同且俱见于卷二次曲用律：有差'
sed 's/有協姑洗者，有協太蔟者/有協太蔟者，有協太蔟者/' "$book" > "$work/试读.md"
check 2 '太庙其字所协律名重出'
sed 's/其主在室以上九個/其主室以上九個/' "$book" > "$work/试读.md"
check 2 '太庙摘词末句不足四字'
awk '{sub(/有協姑洗者，有協太蔟者/, "有協姑洗者，\n有協太蔟者");print}' "$book" > "$work/试读.md"
check 1 '卷五列 南呂 姑洗 太蔟 黃鍾' '末三句连读合，三条叠字原句 3/3'
echo '太庙叠字十一案合。'
