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
check 1 '四始部属与调头 4/4，篇名同字 3/4，歌词逐章同字 7/16' '四调旋十二均得 48 组均、起毕律，书载 48 曲；内篇卷七 12 均各 7 音，对卷五 84 声合'
sed 's/《清朝》為《頌》之始/《清廟》為《頌》之始/' "$book" > "$work/试读.md"
check 1 '篇名同字 4/4，歌词逐章同字 7/16'
sed 's/△三章呦鹿鳴食野之芩/△三章呦呦鹿鳴食野之芩/' "$book" > "$work/试读.md"
check 1 '歌词逐章同字 8/16'
sed 's/△一章文王在上於昭於天/△一章文王在上於昭于天/' "$book" > "$work/试读.md"
check 1 '歌词逐章同字 8/16'
sed 's/令聞不已陳/令聞無已陳/' "$book" > "$work/试读.md"
check 1 '歌词逐章同字 6/16'
sed 's/《風》之始，角調曲也，各以其均角音/《風》之始，角調曲也，各以其均宮音/' "$book" > "$work/试读.md"
check 1 '四调旋十二均得 36 组均、起毕律'
sed 's/《小雅》始，徵調曲也，各以其均徵音/《大雅》始，徵調曲也，各以其均徵音/' "$book" > "$work/试读.md"
check 1 '四始部属与调头 3/4'
sed 's/《四始詩》四十八曲/《四始詩》四十九曲/' "$book" > "$work/试读.md"
check 1 '48 组均、起毕律，书载 49 曲'
sed 's/八十四聲在其中矣/八十三聲在其中矣/' "$book" > "$work/试读.md"
check 1 '对卷五 83 声有差'
sed 's/琴有八十四聲，置八十四以十二/琴有八十四聲，置八十三以十二/' "$book" > "$work/试读.md"
check 1 '对卷五 84 声有差'
sed 's/△三章求之不得寤寐思服/△二章求之不得寤寐思服/' "$book" > "$work/试读.md"
check 2 '四始章次待核'
awk '{sub(/△三章呦鹿鳴食野之芩/, "△三章呦鹿鳴\n食野之芩");print}' "$book" > "$work/试读.md"
check 1 '篇名同字 3/4，歌词逐章同字 7/16'
echo '卷五四始旋宫十二案合。'
