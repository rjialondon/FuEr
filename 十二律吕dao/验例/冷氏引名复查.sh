#!/bin/sh
# 只跑两份道码，打印原退码。两边都交 48 才算通过。
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ -n "${WANGTIAN_ROOT:-}" ]; then
    root=$WANGTIAN_ROOT
elif [ -d "$here/../香炉成品" ]; then
    root="$here/.."
else
    root="$here/../../望天"
fi
case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) platform=macos-arm64; digest=0fee888fd91724356ed1abe401119da040dad09a89469069cfacead6f4207d97 ;;
    Linux-x86_64) platform=linux-x86_64; digest=cfd95cf026bc7d4017fca3704b80f7d5270b4c87237763427ea1eb5a0d1afdf7 ;;
    Linux-aarch64|Linux-arm64) platform=linux-arm64; digest=5343b6c9a3050c6f93040b94f940920636388e1c123e694aa6c4bf1ce84a2ec5 ;;
    *) echo '望天这一版没有此平台的香炉包' >&2; exit 2 ;;
esac
archive="$root/香炉成品/香炉-$platform.tgz"
[ -r "$archive" ] || { echo "缺望天原包：$archive" >&2; exit 2; }
work=$(mktemp -d "${TMPDIR:-/tmp}/fuer-yinming.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 2' HUP INT TERM
cp -- "$archive" "$work/炉.tgz"
cd -- "$work"
if command -v shasum >/dev/null 2>&1; then
    actual=$(shasum -a 256 炉.tgz)
else
    actual=$(sha256sum 炉.tgz)
fi
[ "${actual%% *}" = "$digest" ] || { echo '望天包的 SHA-256 与本版登记不符' >&2; exit 2; }
tar -xzf 炉.tgz
unset DINGQUAN
status=0
for n in 分 外; do
    rc=0
    "./香炉-$platform/香炉" "$here/验例/引名$n.dao" >"出$n" 2>"讯$n" || rc=$?
    printf '引名%s.dao 香炉退%s\n' "$n" "$rc"
    cat "出$n"
    if [ -s "讯$n" ]; then
        sed -n '/^\[召·/p' "讯$n"
        if ! grep -q '^\[召·' "讯$n"; then cat "讯$n" >&2; fi
    fi
    if [ "$rc" -ne 0 ] || [ "$(cat "出$n")" != 48 ] || [ -s "讯$n" ]; then status=1; fi
done
exit "$status"
