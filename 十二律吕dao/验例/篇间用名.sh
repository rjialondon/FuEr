#!/bin/sh
# 独立复核篇间别名。退出码只表明能否跑完六次。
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
work=$(mktemp -d "${TMPDIR:-/tmp}/fuer-dao.XXXXXXXX")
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
echo "$platform $digest"
for names in '算 算' '相序 算' '算 相序' '相序 相序' '外名 内名' '外名 外名'; do
    set -- $names
    dir="上$1中$2"
    mkdir "$dir"
    cp "$here/验例/用名下篇.dao" "$dir/"
    sed "s/内名/$2/g" "$here/验例/用名中篇.dao" >"$dir/用名中篇.dao"
    sed "s/外名/$1/g" "$here/验例/用名上卷.dao" >"$dir/用名上卷.dao"
    r=0
    "./香炉-$platform/香炉" "$dir/用名上卷.dao" > "$dir/回单" 2>&1 || r=$?
    case "$r" in
        0) printf '42\n' |cmp - "$dir/回单" || exit 2
           seen='42' ;;
        1) grep -F '未定义的子程序 "给数"' "$dir/回单" >/dev/null || { cat "$dir/回单" >&2;exit 2; }
           seen='未定义的子程序 "给数"' ;;
        *) cat "$dir/回单" >&2;exit 2 ;;
    esac
    echo "上卷 $1 中篇 $2 炉退 $r  $seen"
done
