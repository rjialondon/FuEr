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
check 1 '間歌第2终 嘉魚 → 崇丘，合' '合樂第1终 關雎 → 鵲巢，合' '乡饮四节共 12 终 18 篇，逐位与礼书对读 18/18；笙奏与间歌所用笙诗 6 种，书称 6 篇' '宋拟作 6 题，篇次合，卷六记 34 章、后不果行'
sed 's/弦歌三終者，《鹿鳴》/弦歌四終者，《鹿鳴》/' "$book" > "$work/试读.md"
check 1 '弦歌书称 4 终，实列 3 终 3 篇'
sed 's/《四牡》為一終，《皇皇者華》為一終/《皇皇者華》為一終，《四牡》為一終/' "$book" > "$work/试读.md"
check 1 '逐位与礼书对读 16/18'
sed 's/《嘉魚》《崇丘》共為一終/《崇丘》《嘉魚》共為一終/' "$book" > "$work/试读.md"
check 1 '間歌第2终 崇丘 → 嘉魚，篇次有差'
sed 's/《嘉魚》《崇丘》共為一終/《嘉魚》《崇丘》為一終/' "$book" > "$work/试读.md"
check 1 '間歌第2终 嘉魚 → 崇丘，篇次有差'
sed 's/《葛覃》《采蘩》共為一終/《葛覃》《采蘋》共為一終/' "$book" > "$work/试读.md"
check 1 '逐位与礼书对读 17/18'
sed 's/《有台》《由儀》共為一終/《南山有臺》《由儀》共為一終/' "$book" > "$work/试读.md"
check 1 '間歌第3终 南山有臺 → 由儀，合'
sed 's/《有台》《由儀》共為一終/《有台》《由庚》共為一終/' "$book" > "$work/试读.md"
check 1 '笙奏与间歌所用笙诗 5 种，书称 6 篇'
sed 's/惟笙詩六篇者/惟笙詩五篇者/' "$book" > "$work/试读.md"
check 1 '笙奏与间歌所用笙诗 6 种，书称 5 篇'
sed 's/《南陔》《嘉魚》《崇丘》《關雎》《鵲巢》之詩/《南陔》《崇丘》《嘉魚》《關雎》《鵲巢》之詩/' "$book" > "$work/试读.md"
check 1 '宋拟作 6 题，篇次有差'
sed 's/共為一終者，蓋接續奏之，非並奏也/共為一終者，蓋並奏之，非接續也/' "$book" > "$work/试读.md"
check 2 '共為一終者'
sed 's/笙奏三終者，《南陔》為一終/笙奏三終者，為一終/' "$book" > "$work/试读.md"
check 2 '乡饮缺篇名'
awk '{sub(/《關雎》《鵲巢》共為一終/, "《關雎》\n《鵲巢》共為一終");print}' "$book" > "$work/试读.md"
check 1 '合樂第1终 關雎 → 鵲巢，合' '逐位与礼书对读 18/18'
echo '卷六卷七乡饮乐次十三案合。'
