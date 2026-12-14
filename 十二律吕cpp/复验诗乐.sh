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
check 1 '黄钟五调起毕 5/5，五音次序 5/5，异调 5 种' '夏商专调 2/2；五首歌词逐字同篇 0/5' '篇与调共 17 组，明题 7 组，依「下二首同」推得 10 组' '彗々'
sed 's/【黃鍾之羽，南呂起調畢曲】【黃鍾之徵/【黃鍾之羽，林鍾起調畢曲】【黃鍾之徵/' "$book" > "$work/试读.md"
check 1 '黄钟五调起毕 4/5'
sed 's/【黃鍾之角，姑洗起調畢曲】【黃鍾之商/【黃鍾之羽，南呂起調畢曲】【黃鍾之商/' "$book" > "$work/试读.md"
check 1 '五音次序 4/5，异调 4 种'
sed 's/【黃鍾之角，姑洗起調畢曲】【黃鍾之商，太蔟起調畢曲】/【黃鍾之商，太蔟起調畢曲】【黃鍾之角，姑洗起調畢曲】/' "$book" > "$work/试读.md"
check 1 '五音次序 3/5，异调 5 种'
sed 's/譜乃黃鍾五調，下二首同/譜乃黃鍾五調，下一首同/' "$book" > "$work/试读.md"
check 1 '题称 5 调、下 1 首同'
sed 's/黃鍾徵以林鍾起調林鍾畢曲/黃鍾徵以林鍾起調太蔟畢曲/' "$book" > "$work/试读.md"
check 1 '夏商专调 1/2'
sed 's/黃鍾商以太蔟起調太蔟畢曲/黃鍾角以姑洗起調姑洗畢曲/' "$book" > "$work/试读.md"
check 1 '夏商专调 1/2'
sed 's/立我丞民莫匪爾極/立我烝民莫匪爾極/' "$book" > "$work/试读.md"
check 1 '康衢 与乐府诗集 L25617逐字合'
sed 's/可以解吾民之慍兮/可以解吾民之愠兮/' "$book" > "$work/试读.md"
check 1 '南風 与乐府诗集 L18254逐字合'
sed 's/耕田而食何有帝力哉舜歌/耕田而食帝何力於我哉舜歌/' "$book" > "$work/试读.md"
check 1 '擊壤 与乐府诗集 L24376逐字合'
awk '{sub(/立我丞民莫匪爾極/, "立我丞民\n莫匪爾極");print}' "$book" > "$work/试读.md"
check 1 '五首歌词逐字同篇 0/5' '篇与调共 17 组'
echo '外八初学诗乐十一案合。'
