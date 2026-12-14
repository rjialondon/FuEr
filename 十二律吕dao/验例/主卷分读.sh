#!/bin/sh
# 只摘本版主卷中的入口原行。空行占住原行号。主卷有变，须重新核定段界。
set -eu
src=$1
name=$2
if command -v shasum >/dev/null 2>&1; then
    h=$(shasum -a 256 "$src")
else
    h=$(sha256sum "$src")
fi
if [ "${h%% *}" != '78fed91920fd6530cb8b6311a14fa02e05be05da3bc0a484beea5d496a369b63' ]; then
    echo "主卷已变，分读段界待复核。可去掉 --分读 直接运行主卷。" >&2
    exit 2
fi
# 前段各专题自带家人、离与艮止。后段共享读书句，只取相应分支用到的引入。
case "$name" in
    实积|幂长积)  take='900-903 942-953' ;;
    仿六术)       take='904-905 954-961' ;;
    面幂)         take='906-907 962-967' ;;
    通长)         take='908-909 968-973' ;;
    四表|连推)    take='910-911 974-982' ;;
    周径)         take='912-913 983-989' ;;
    管长|同管|六尺径|六尺) take='914-915 990-1002' ;;
    分度)         take='916-917 1003-1009' ;;
    起度)         take='928-930 937 1010-1020' ;;
    九因)         take='918-919 1021-1026' ;;
    三黍)         take='920-921 1027-1032' ;;
    横黍)         take='922-923 1033-1038' ;;
    三开)         take='1039-1045' ;;
    旁通)         take='924 933 1046-1051' ;;
    '')           take='926-927 930-932 935-939 1052-1068' ;;
    *)            take='' ;;
esac
LC_ALL=C awk -v name="$name" -v take="$take" '
BEGIN {
    if (take != "") {
        count = split(take " 925 934 940-941", part, " ")
        for (i = 1; i <= count; ++i) {
            n = split(part[i], b, "-")
            for (j = b[1]; j <= b[n]; ++j) keep[j] = 1
        }
    }
}
{
    if (take == "" && NR < 900 && $0 == "艮 专题 == \"" name "\" {") {
        on = 1
        found++
    }
    if (NR <= 3 || NR == 1069 || NR in keep || on) line[NR] = $0
    if (on && $0 == "}") on = 0
}
END {
    if (NR != 1069 || on || (take == "" && found != 1)) exit 2
    for (i = 1; i <= NR; i++) print line[i]
}
' "$src" || { echo "分读未定位专题 $name" >&2; exit 2; }
