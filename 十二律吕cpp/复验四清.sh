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
check 1 '书载相生 22/22 步' '编数合，四清律名合，四均及余均合' '逐项符合 6/6；卷九四宫与四子合' '权用 12 枚，减架合' '引笙 12+7=19 管，所请子声 4，数论合' '16 钟按音区顺排，至角可排 12/12 均，若五音全顺排 7/12 均'
sed 's/姑生應，應生蕤，此所謂七始也/姑生應，應生仲，此所謂七始也/' "$book" > "$work/试读.md"
check 1 '黃鍾均第 6 步书 應生仲，推 應生蕤' '书载相生 21/22 步'
sed 's/唐制以十六枚為小架/唐制以十五枚為小架/' "$book" > "$work/试读.md"
check 1 '唐小架 15、大架 24；编数有差' '15 钟按音区顺排，至角可排 11/12 均'
sed 's/太常鍾縣十六者/太常鍾縣十八者/' "$book" > "$work/试读.md"
check 1 '太常 18，唐小架 16、大架 24；编数有差'
sed 's/南呂為宮，則大呂為角；無射/南呂為宮，則太蔟為角；無射/' "$book" > "$work/试读.md"
check 1 '书列 南呂均角取太蔟清声有差' '书列缺 南呂均角取大呂清声' '逐项符合 5/6'
sed 's/黃鍾為商、太蔟為角；應鍾/黃鍾為商；應鍾/' "$book" > "$work/试读.md"
check 1 '书列缺 無射均角取太蔟清声' '书列 5 项，逐项符合 5/6'
sed 's/大呂為商、夾鍾為角。蓋/大呂為商、大呂為商。蓋/' "$book" > "$work/试读.md"
check 2 '四清用例重出'
sed 's/太蔟、夾鍾正律俱長/太蔟、姑洗正律俱長/' "$book" > "$work/试读.md"
check 1 '四清律名有差，四均及余均合'
sed 's/自餘八均盡如常法/自餘七均盡如常法/' "$book" > "$work/试读.md"
check 1 '四均及余均有差' '逐项符合 6/6'
sed 's/大呂、太蔟、夾鍾四管之半/大呂、太蔟、姑洗四管之半/' "$book" > "$work/试读.md"
check 1 '逐项符合 6/6；卷九四宫与四子有差'
sed 's/帝令權用十二枚為一格/帝令權用十三枚為一格/' "$book" > "$work/试读.md"
check 1 '权用 13 枚，减架有差'
sed 's/以七管為應聲，用之已久/以六管為應聲，用之已久/' "$book" > "$work/试读.md"
check 1 '引笙 12+6=19 管，所请子声 4，数论有差'
sed 's/則編鍾磬簫宜用四子聲/則編鍾磬簫宜用五子聲/' "$book" > "$work/试读.md"
check 1 '所请子声 5，数论有差'
awk '{sub(/四清聲，雖於圖典/, "四清聲，\n雖於圖典");print}' "$book" > "$work/试读.md"
check 1 '逐项符合 6/6；卷九四宫与四子合'
echo '卷四编钟四清十四案合。'
