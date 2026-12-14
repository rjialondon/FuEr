#!/bin/sh
set -eu
cd "$(dirname "$0")"
book='../文本底稿/乐律全书·律吕精义.md'
work=$(mktemp -d)
trap 'rm -f "$work/试读.md" "$work/回单" "$work/十二律吕"; rmdir "$work"' EXIT
./编译.sh "$work/十二律吕"

run_case() {
    expected=$1
    shift
    actual=0
    "$work/十二律吕" "$work/试读.md" --至卷二 > "$work/回单" 2>&1 || actual=$?
    if [ "$actual" -ne "$expected" ]; then cat "$work/回单"; exit 1; fi
    for phrase do
        grep -Fq -- "$phrase" "$work/回单" || { cat "$work/回单"; exit 1; }
    done
}

cp "$book" "$work/试读.md"
run_case 1 '斜黍九十分律：12/12 合' '得数四表同位共解 36/36' '置数四表同位共解 34/36  有差 1  缺读 1' '乘句待核「以十億承之」'

# 暂从前一句所载的三厘读，仍应单列另两处疑字。
sed 's/置蕤賓正律內周九分二厘/置蕤賓正律內周九分三厘/' "$book" > "$work/试读.md"
run_case 1 '置数四表同位共解 35/36  有差 0  缺读 1' '內周 书值36  接数同字 34/34  刊率递推相容 34/35  有差 0  待核 1'

sed -e 's/置蕤賓正律內周九分二厘/置蕤賓正律內周九分三厘/' \
    -e '/置姑洗半律外徑/s/九線八忽/九絲八忽/' \
    -e '/置姑洗半律內周/s/以十億承之/以十億乘之/' "$book" > "$work/试读.md"
run_case 0 '得数四表同位共解 36/36' '置数四表同位共解 36/36' '外徑 书值36  接数同字 34/34  刊率递推相容 35/35' '內周 书值36  接数同字 34/34  刊率递推相容 35/35'

# 缺行不得记作已验。
sed '/^置大呂半律外周/d' "$book" > "$work/试读.md"
run_case 2 '原句应有 大呂'
echo '四表复验四案合。替换字句只在本次临时副本。'
