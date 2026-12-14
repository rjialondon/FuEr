#!/bin/sh
# 只检查道码已交的原稿回单及退出码。1 是有差，2 必须有完整「缺读」回单。
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
cd "$here"
table=验例/逐术核对.tsv
usage() { echo '用法：./逐术复跑.sh 1至246的术号 | --全表 | --查表' >&2; exit 2; }
test "$#" -eq 1 || usage
item=$1
case "$item" in
    --全表|--查表) ;;
    ''|0*|*[!0-9]*|????*) usage ;;
    *) [ "$item" -le 246 ] || usage ;;
esac
# 每个术号恰属一行。逐行按 TSV 读入，不把文本当命令执行。
LC_ALL=C awk -F '\t' '
NF != 4 || $1 == "" || seen[$1]++ || $2 !~ /^[012]$/ || $3 !~ /^验例\/[^.]+[.]txt$/ {bad=1}
{
    n=split($4,a,",")
    for(i=1;i<=n;i++){
        if(a[i] !~ /^[1-9][0-9]*$/ || a[i]+0 > 246 || row[a[i]]++) bad=1
    }
}
END {
    for(i=1;i<=246;i++) if(row[i]!=1) bad=1
    if(NR!=99 || bad) exit 1
}' "$table" || { echo '逐术表有缺项、重项或格式有误' >&2; exit 2; }
tab=$(printf '\t')
while IFS="$tab" read -r name rc receipt ids; do
    test -s "$receipt" || { echo "缺少 $receipt" >&2; exit 2; }
    case "$rc" in 0) word=合 ;; 1) word=有差 ;; 2) word=缺读 ;; esac
    test "$(tail -n 1 "$receipt")" = "$word" || { echo "$name 存判与退出码不合" >&2; exit 2; }
done < "$table"
if [ "$item" = --查表 ]; then
    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 -c 验例/逐术校验.sha256 >/dev/null
    else
        sha256sum -c 验例/逐术校验.sha256 >/dev/null
    fi
    echo '246 术号各列一次，99 个入口的存判、回单与清单相合。未启动香炉。'
    exit 0
fi
work=$(mktemp -d "${TMPDIR:-/tmp}/fuer-index.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 2' HUP INT TERM
count=0
failed=0
while IFS="$tab" read -r name rc receipt ids; do
    if [ "$item" != --全表 ]; then
        case ",$ids," in *",$item,"*) ;; *) continue ;; esac
    fi
    if [ "$name" = 默认 ];then set --;else set -- "--$name";fi
    got=0
    ./复跑.sh --分读 "$@" </dev/null >"$work/实录" 2>"$work/提示" || got=$?
    count=$((count + 1))
    if [ "$item" != --全表 ];then cat "$work/实录";fi
    if [ ! -s "$work/提示" ] && [ "$got" = "$rc" ] && cmp -s "$work/实录" "$receipt"; then
        printf '%s 退 %s（%s） 回单一致\n' "$name" "$got" "$(tail -n 1 "$receipt")"
    else
        cat "$work/提示" >&2
        printf '%s 回单或退出码改变，实退 %s，原退 %s，参看 %s\n' "$name" "$got" "$rc" "$receipt" >&2
        failed=$((failed + 1))
    fi
done < "$table"
echo "复跑 $count 个入口，偏离留样 $failed 个"
test "$count" -gt 0 && test "$failed" = 0
