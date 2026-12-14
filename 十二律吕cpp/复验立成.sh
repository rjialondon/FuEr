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
check 1 '六栏立成实刊 168 格，独算舍尾相合 167/168' '半律黃鍾外周 立成与独算相差 10' '开方第1个书载长数 刊减舍尾 1 个末位单位；取最近位合' '旁通蕤賓 刊减舍尾 1201' '旁通十二书率独算 5/12，相邻递推含回黄钟 10/12'
sed 's/二一【與半律外周同】/一一【與半律外周同】/' "$book" > "$work/试读.md"
check 1 '独算舍尾相合 168/168' '內周立成：前句 36/36，后句 35/36，独算 36/36' '外周立成：前句 36/36，后句 36/36，独算 36/36'
sed 's/【與半律外周同】/【與半律內周同】/' "$book" > "$work/试读.md"
check 2 '立成应有 【與半律外周同】'
sed 's/半律通長：（寸分）/半律通長：（分）/' "$book" > "$work/试读.md"
check 2 '立成应有 （寸分）'
# 蕤宾一格用卷一前文印出的弦长作异读，复查两条相邻递推。
sed '/^右乃仲呂倍律積算/s/八○二八八九$/八○一六八九/' "$book" > "$work/试读.md"
check 1 '旁通蕤賓 刊减舍尾 1 个末位单位；取最近位合' '相邻递推含回黄钟 12/12'
echo '立成与旁通复验五案合。'
