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
check 1 '通考逐弦对内七 24/24，第25弦由朱按续说' '笙定瑟明列 17 弦，逐位 17/17；四组邻音 4/4，两音区补合 8/8；内外篇合 25/25'
sed 's/第二十五弦，為黃鍾之子聲/第二十五弦，為大呂之子聲/' "$book" > "$work/试读.md"
check 1 '内外篇合 24/25'
sed 's/定第五弦及第十七弦，為姑洗/定第五弦及第十六弦，為姑洗/' "$book" > "$work/试读.md"
check 2 '重占第16弦'
sed 's/定第五弦及第十七弦，為姑洗/定第五弦及第二十六弦，為姑洗/' "$book" > "$work/试读.md"
check 2 '弦号不在一至二十五'
sed 's/第十一弦無射中，第二十三弦無射清/第十一弦無射中，第二十四弦無射清/' "$book" > "$work/试读.md"
check 1 '通考逐弦对内七 23/24'
sed 's/隔第二弦不先定者，以俗笙無背四/隔第四弦不先定者，以俗笙無背四/' "$book" > "$work/试读.md"
check 1 '四组邻音 3/4，两音区补合 6/8'
sed 's/大呂在於「合四」/大呂在於「合一」/' "$book" > "$work/试读.md"
check 1 '大呂 在「合一」之间，邻位有差'
sed 's/比尺微清，比工微濁/比工微清，比工微濁/' "$book" > "$work/试读.md"
check 1 '夷則 在「尺工」之间，邻位有差'
sed 's/隔夷則無射而不先定者/隔無射夷則而不先定者/' "$book" > "$work/试读.md"
check 1 '四组邻音 2/4，两音区补合 4/8'
sed 's/小黃清第二十五弦小黃鍾清聲/小黃清第二十五弦小大呂清聲/' "$book" > "$work/试读.md"
check 1 '笙定瑟明列 17 弦，逐位 16/17'
sed 's/定第七弦及第十九弦，為蕤賓/定第七弦及第十九弦，為仲呂/' "$book" > "$work/试读.md"
check 1 '低吹 勾 为 蕤賓正律，黄钟起算 6，七始与定瑟字律有差'
awk '{sub(/大呂在於「合四」/, "大呂在於\n「合四」");print}' "$book" > "$work/试读.md"
check 1 '内外篇合 25/25'
echo '外八笙定瑟十二案合。'
