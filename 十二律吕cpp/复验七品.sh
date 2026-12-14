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
check 1 '泰始 10 年，所列 7 器，称 7 品。杜夔今尺长 9/2 分' '铭内只计汉字：80 字，对底稿自注 82，实减载 -2' \
    '晉書 尺铭实计 79 字，载 82；与底稿器名同序 7/7；结句无餘' '隋書 尺铭实计 80 字，载 82；与底稿器名同序 7/7；结句有餘' \
    '律吕新书 尺铭实计 79 字，载 82；与底稿器名同序 7/7' '其余五器与勖尺同' '长勖尺 4 分合' '晋志数减本铭 1/5 分'
sed 's/』銘八十二字/』銘八十字/' "$book" > "$work/试读.md"
check 1 '铭内只计汉字：80 字，对底稿自注 80，实减载 0' '隋書 尺铭实计 80 字，载 82'
sed 's/七品：一日/七品，一曰/' "$book" > "$work/试读.md"
check 1 '铭内只计汉字：80 字，对底稿自注 82' '与底稿器名同序 7/7'
sed 's/五曰銅斛，六曰古錢/五曰古錢，六曰銅斛/' "$book" > "$work/试读.md"
check 1 '铭内只计汉字：80 字' '与底稿器名同序 5/7'
sed 's/果長勖尺四分/果長勖尺五分/' "$book" > "$work/试读.md"
check 1 '始平所得尺长勖尺 5 分' '始平尺对《晉書》长勖尺 4 分有差' '晋志数减本铭 1/5 分'
sed 's/揆校今尺，長四分半/揆校今尺，長四分/' "$book" > "$work/试读.md"
check 1 '杜夔今尺长 4 分' '铭内只计汉字：79 字' '晋志数减本铭 7/10 分'
sed 's/三曰西京銅望臬/二曰西京銅望臬/' "$book" > "$work/试读.md"
check 2 'L2426 原句应有 三'
echo '七品校尺七案合。'
