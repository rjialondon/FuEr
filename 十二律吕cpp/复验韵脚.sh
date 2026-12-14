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
check 1 '羽调第20行第6栏，书「凡工凡工」，推「凡工尺工」' '四调韵脚逐例 479/480，商字 0 处，题记 4/4'
sed 's/凡工凡工△起調畢曲新說/凡工尺工△起調畢曲新說/' "$book" > "$work/试读.md"
check 1 '四调韵脚逐例 480/480，商字 0 处，题记 4/4'
sed 's/凡工凡工△起調畢曲新說/凡工一工△起調畢曲新說/' "$book" > "$work/试读.md"
check 1 '羽调第20行第6栏，书「凡工一工」，推「凡工尺工」'
sed 's/合一勾合一合勾合勾合一合/一合勾合合一勾合勾合一合/' "$book" > "$work/试读.md"
check 1 '四调韵脚逐例 477/480，商字 0 处'
sed 's/合一勾合一合勾合勾合一合/合一四合一合勾合勾合一合/' "$book" > "$work/试读.md"
check 1 '四调韵脚逐例 478/480，商字 1 处'
sed 's/合一合尺一合一尺勾合一尺/合一合工一合一尺勾合一尺/' "$book" > "$work/试读.md"
check 1 '徵调第1行第1栏，书「合一合工」，推「合一合尺」'
sed 's/正《大雅》十八篇起調/正《大雅》十九篇起調/' "$book" > "$work/试读.md"
check 1 '四调韵脚逐例 479/480，商字 0 处，题记 3/4'
sed 's/《二南》二十五篇起調畢曲用角，韻腳或角或羽/《二南》二十五篇起調畢曲用角，韻腳或角或宮/' "$book" > "$work/试读.md"
check 1 '韵脚角或宮，题记有差'
sed 's/凡工凡工△起調畢曲新說/凡工凡工工△起調畢曲新說/' "$book" > "$work/试读.md"
check 2 '四调韵脚末有余文'
sed 's/凡工凡工△起調畢曲新說/凡工凡△起調畢曲新說/' "$book" > "$work/试读.md"
check 2 '缺字名'
awk '{sub(/合一勾合一合勾合勾合一合/, "合一勾\n合一合勾合勾合一合");print}' "$book" > "$work/试读.md"
check 1 '四调韵脚逐例 479/480，商字 0 处，题记 4/4'
echo '卷五四调韵脚十一案合。'
