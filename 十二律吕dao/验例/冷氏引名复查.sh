#!/bin/sh
# 只跑两份道码，打印原退码。两边都交 48 才算通过。
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
root=${WANGTIAN_ROOT:-"$here/../../望天"}
case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) platform=macos-arm64; digest=f77b684e2fa6140f1bcd0bb189c970de727c11365967c8b5b5dac4f851fee5fe ;;
    Linux-x86_64) platform=linux-x86_64; digest=fb542ea7ebc37164a9ff81fc7961e9d27533d08bd9c70080c88fc6723b266cb8 ;;
    Linux-aarch64|Linux-arm64) platform=linux-arm64; digest=421d534ce059aa5f17f04d92d875a9e09a398294dccc05f9aa882e9a6db3fcee ;;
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
