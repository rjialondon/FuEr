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
check 1 '操缦序旧谱 3 句 13 字；论称 16 声省 3 声对 13 字，合' '全篇总节 2，每章细节 8，合' '序引别传 金声逐字有差，所引段首多「風」' '内七 玉振逐字有差，所引段首多「滄」' '足题字数 0/12，内六同词 4/4，内七同词 0/2'
sed 's/金聲。當達理定，達理定/金聲。定當達理定，達理定/' "$book" > "$work/试读.md"
check 1 '足题字数 1/12，内六同词 3/4'
sed 's/玉振。浪之水濁兮，之水濁兮/玉振。滄浪之水濁兮，之水濁兮/' "$book" > "$work/试读.md"
check 1 '足题字数 1/12，内六同词 4/4，内七同词 1/2'
sed 's/玉振當達理定達理定定當達理定新譜/玉振當理達定達理定定當達理定新譜/' "$book" > "$work/试读.md"
check 1 '足题字数 0/12，内六同词 3/4'
sed 's/一章之間，細節有八/一章之間，細節有七/' "$book" > "$work/试读.md"
check 1 '全篇总节 2，每章细节 7，有差'
sed 's/前段第一聲擊金鍾/前段第二聲擊金鍾/' "$book" > "$work/试读.md"
check 1 '前段第 2 声击钟'
sed 's/歌彼一字，弦此二段/歌彼二字，弦此二段/' "$book" > "$work/试读.md"
check 1 '歌 2 字配弦 2 段'
sed 's/今或省去三聲/今或省去四聲/' "$book" > "$work/试读.md"
check 1 '16 声省 4 声对 13 字，有差'
sed 's/別傅譜雲『風清月朗聲，月朗聲/別傅譜雲『清月朗聲，月朗聲/' "$book" > "$work/试读.md"
check 1 '序引别传 金声逐字合'
sed 's/金聲。禮勿視，非禮勿聽/金聲。禮勿視，，非禮勿聽/' "$book" > "$work/试读.md"
check 2 '操缦有空句'
sed 's/玉振。山流水聲，流水聲/玉振。高山流水聲，流水聲/' "$book" > "$work/试读.md"
check 1 '第2谱题 13 字，金声 12，玉振 13'
awk '{sub(/玉振。山流水聲/, "玉振。山流\n水聲");print}' "$book" > "$work/试读.md"
check 1 '足题字数 0/12，内六同词 4/4，内七同词 0/2'
echo '外八操缦十二案合。'
