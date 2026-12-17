#!/bin/sh
# 无参数可在俯耳独立核指纹。给藏经阁目录，再按出处逐段回读。只读，不改书。
set -eu
export LC_ALL=C
[ "$#" -le 1 ] || { echo '用法：sh 配属旁证/核原句.sh [藏经阁路径]' >&2; exit 2; }
if [ "$#" -eq 1 ]; then
    [ -d "$1" ] || { echo '请给出藏经阁目录。' >&2; exit 2; }
    root=$(cd "$1" && pwd)
fi
cd "$(dirname "$0")"
check() {
    if command -v shasum >/dev/null 2>&1; then shasum -a 256 -c "$1"
    else sha256sum -c "$1"; fi
}
check 摘录.sha256 >/dev/null || { echo '配属旁证的摘录、索引或底本指纹有变。' >&2; exit 1; }
[ "$#" -eq 1 ] || { echo '俯耳本地摘录与索引指纹相合。'; exit 0; }
base=$PWD
(cd "$root" && check "$base/底本.sha256" >/dev/null) || { echo '底本有变，请先核对版本。' >&2; exit 1; }
# 行、列从 1 起。C locale 中 substr 以字节计，保留原字、空格和夹注括号。
awk -F '\t' -v root="$root" '
function fail(s) { bad=1; print s > "/dev/stderr"; exit 1 }
NR == 1 {next}
{
    if (NF != 5 || $3<1 || $4<1 || $5<1) fail("索引格式有误 " NR)
    path=root "/" $2
    if (path != last || n > $3) {
        if (last != "") close(last)
        last=path
        n=0
    }
    while (n < $3) {
        if ((getline row < path) != 1) fail("找不到原行 " $2 " " $3)
        n++
    }
    if ((getline part < $1) != 1 || length(part)!=$5 || substr(row,$4,$5)!=part)
        fail("原句不合 " $1 " " $2 " " $3)
    seen[$1]=1
    total++
}
END {
    if (bad) exit 1
    for (f in seen) {
        if ((getline part < f) != 0) fail("摘录有多行 " f)
        close(f)
        count++
    }
    print "底本指纹相合，逐字回查 " count " 件 " total " 段。"
}' 出处.tsv
