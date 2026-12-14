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
check 1 '引说逆求宫 3/3，旧谱一首加推衍 3，书称 4 乐；同词 4/4，调律 4/4' '按序逐例 300/300，韵脚条例 5/5'
sed 's/依冷氏舊譜推衍三譜如左/依冷氏舊譜推衍四譜如左/' "$book" > "$work/试读.md"
check 1 '旧谱一首加推衍 4，书称 4 乐' '拟冷氏四曲有差，五音谱类合'
sed 's/大呂為角，則南呂為宮/大呂為角，則夷則為宮/' "$book" > "$work/试读.md"
check 1 '引说逆求宫 2/3' '同词 4/4，调律 4/4'
sed 's/，故以大呂起調畢曲/，故以太蔟起調畢曲/' "$book" > "$work/试读.md"
check 1 '南呂为宫，起毕 太蔟，同词合，调律有差' '调律 3/4'
sed 's/大呂起調畢曲。慶源發祥/大呂起調畢曲。慶源發光/' "$book" > "$work/试读.md"
check 1 '徵调 48 字，林鍾为宫，起毕 太蔟，同词有差' '同词 3/4'
sed 's/角調韻腳合四一合/角調韻腳合四尺合/' "$book" > "$work/试读.md"
check 1 '第1行宮栏「合四尺合」，推「合四一合」' '按序逐例 299/300，韵脚条例 5/5'
sed 's/角調韻腳合四一合合四合尺/角調韻腳合四合尺合四一合/' "$book" > "$work/试读.md"
check 1 '宮 59/60 徵 59/60' '按序逐例 298/300'
sed 's/工尺工一係宮調者/工尺工合係宮調者/' "$book" > "$work/试读.md"
check 1 '第60行角栏「工尺工合」，推「工尺工一」' '按序逐例 299/300'
sed 's/韻腳或徵或宮或商/韻腳或徵或宮或角/' "$book" > "$work/试读.md"
check 1 '按序逐例 300/300，韵脚条例 4/5'
sed 's/角羽相生）。】/角商相生）。】/' "$book" > "$work/试读.md"
check 1 '按序逐例 300/300，韵脚条例 4/5'
sed 's/而所用者止黃鍾之合，太蔟之四，姑洗之一/而所用者止黃鍾之合，太蔟之一，姑洗之四/' "$book" > "$work/试读.md"
check 1 '第1行宮栏「合四一合」，推「合一四合」'
sed 's/羽調韻腳角調韻腳/羽調韻腳羽調韻腳/' "$book" > "$work/试读.md"
check 2 '五音谱类栏名重出'
sed 's/工尺工一係宮調者/工尺工係宮調者/' "$book" > "$work/试读.md"
check 2 '缺字名'
awk '{sub(/角調韻腳合四一合/, "角調韻腳合四\n一合");print}' "$book" > "$work/试读.md"
check 1 '按序逐例 300/300，韵脚条例 5/5'
echo '卷三冷谱与五音谱类十四案合。'
