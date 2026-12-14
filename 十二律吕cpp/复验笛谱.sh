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
check 1 '低吹 尺 为 林鍾倍律，黄钟起算 -5，七始与定瑟字律合' '低吹 勾 为 蕤賓正律，黄钟起算 6，七始与定瑟字律合' '高吹书列 6 声，其中同孔高十二律位 6 声' '生角 64，书数合' '全闭 合 拟 黃鍾，全开 凡 拟 應鍾，端音合'
sed 's/放開二孔低吹為凡/放開三孔低吹為凡/' "$book" > "$work/试读.md"
check 2 '民间笛开孔次序待核'
sed 's/放開五孔低吹為一/放開五孔低吹為四/' "$book" > "$work/试读.md"
check 1 '低吹 四 为 姑洗正律，黄钟起算 4，七始与定瑟字律有差'
sed 's/即南呂倍律聲也。放開二孔/即南呂正律聲也。放開二孔/' "$book" > "$work/试读.md"
check 1 '高吹书列 6 声，其中同孔高十二律位 5 声'
sed 's/及黃鍾、太蔟、姑洗半律之聲，開閉同前/及黃鍾、太蔟半律之聲，開閉同前/' "$book" > "$work/试读.md"
check 1 '高吹书列 5 声，其中同孔高十二律位 5 声'
sed 's/及黃鍾、太蔟、姑洗半律之聲，開閉同前/及黃鍾、太蔟、姑洗、蕤賓半律之聲，開閉同前/' "$book" > "$work/试读.md"
check 1 '高吹书列 7 声，其中同孔高十二律位 7 声'
sed 's/其林鍾、南呂、應鍾正律之聲，及/其林鍾、應鍾、南呂正律之聲，及/' "$book" > "$work/试读.md"
check 1 '高吹书列 6 声，其中同孔高十二律位 4 声'
sed 's/定第七弦及第十九弦，為蕤賓/定第七弦及第十九弦，為仲呂/' "$book" > "$work/试读.md"
check 1 '低吹 勾 为 蕤賓正律，黄钟起算 6，七始与定瑟字律有差'
sed 's/管仲所謂徵數一百八/管仲所謂徵數一百七/' "$book" > "$work/试读.md"
check 1 '生角 64，书数有差'
sed 's/今太常笛六孔全閉為合/今太常笛六孔全閉為尺/' "$book" > "$work/试读.md"
check 1 '全闭 尺 拟 黃鍾，全开 凡 拟 應鍾，端音有差'
sed 's/六孔全開為凡，擬應鍾之正律/六孔全開為凡，擬南呂之正律/' "$book" > "$work/试读.md"
check 1 '全闭 合 拟 黃鍾，全开 凡 拟 南呂，端音有差'
awk '{sub(/放開三孔低吹為合/, "放開三孔\n低吹為合");print}' "$book" > "$work/试读.md"
check 1 '低吹 合 为 黃鍾正律，黄钟起算 0，七始与定瑟字律合'
echo '卷四民间笛谱十二案合。'
