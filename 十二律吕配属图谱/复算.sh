#!/bin/sh
# 只在临时目录写回单。表内所有配属与旋宫关系由道码生成。
set -eu
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/.."
tmp=$(mktemp -d "${TMPDIR:-/tmp}/fuer-peishu.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
trap 'exit 2' HUP INT TERM
export LC_ALL=C
unset DINGQUAN
case "${1:-}" in
    ''|--出数|--摘读|--排图) ;;
    *) echo '用法：sh 复算.sh [--摘读 | --出数 | --排图]' >&2; exit 2 ;;
esac
sh 配属旁证/核原句.sh >/dev/null
if [ -z "${XL:-}" ]; then
    ref=13f538de71ffca476afe7323000a19dd687cf5b9
    root=${WANGTIAN_ROOT:-"$PWD/../望天"}
    case "$(uname -s)-$(uname -m)" in
        Darwin-arm64) name=macos-arm64; hash=f77b684e2fa6140f1bcd0bb189c970de727c11365967c8b5b5dac4f851fee5fe ;;
        Linux-x86_64) name=linux-x86_64; hash=fb542ea7ebc37164a9ff81fc7961e9d27533d08bd9c70080c88fc6723b266cb8 ;;
        Linux-aarch64|Linux-arm64) name=linux-arm64; hash=421d534ce059aa5f17f04d92d875a9e09a398294dccc05f9aa882e9a6db3fcee ;;
        *) echo '请用 XL 指明香炉完整路径。' >&2; exit 2 ;;
    esac
    pack="香炉成品/香炉-$name.tgz"
    if git -C "$root" cat-file -e "$ref:$pack" 2>/dev/null; then
        git -C "$root" show "$ref:$pack" > "$tmp/炉.tgz"
    elif [ -r "$root/$pack" ]; then
        cp "$root/$pack" "$tmp/炉.tgz"
    else
        echo "缺望天固定包 $pack。详见图谱说明。" >&2; exit 2
    fi
    if command -v shasum >/dev/null 2>&1; then sum=$(shasum -a 256 "$tmp/炉.tgz")
    else sum=$(sha256sum "$tmp/炉.tgz"); fi
    [ "${sum%% *}" = "$hash" ] || { echo '望天包与俯耳登记的指纹不同。' >&2; exit 2; }
    tar -C "$tmp" -xzf "$tmp/炉.tgz"
    XL="$tmp/香炉-$name/香炉"
fi

"$XL" 图解/纳音排位.dao > "$tmp/纳音"
# 取证卷直接读原句。旧表只在默认复算时作留样，不能补齐缺字。
strings=影本旁证/哈佛本第五册/十二均琴图弦签.txt
if ! "$XL" 配属旁证/取证.dao "$tmp/纳音" 影本旁证/河图五方.txt "$strings" > "$tmp/摘读" ||
    [ "$(wc -l < "$tmp/摘读")" -ne 39 ] || grep -q '缺读' "$tmp/摘读"; then
    tail -n 4 "$tmp/摘读" >&2
    echo '旁证未合，未交图。' >&2; exit 1
fi
case "${1:-}" in
    --摘读) cat "$tmp/摘读"; exit 0 ;;
    '') diff -u "$here/配属摘读.txt" "$tmp/摘读" ;;
esac
if ! "$XL" "$here/配属.dao" 文本底稿/乐律全书·律吕精义.md 影本旁证/河图五方.txt \
    "$tmp/摘读" "$strings" "$tmp/纳音" > "$tmp/推演" ||
    [ "$(tail -n 1 "$tmp/推演")" != '合|12|60|84' ]; then
    tail -n 4 "$tmp/推演" >&2
    echo '配属未合，未交图。' >&2; exit 1
fi
case "${1:-}" in
    --出数) cat "$tmp/推演" ;;
    --排图)
        # 排图只换道码交出的数据，输出到标准输出，保留本仓图稿原样。
        headtag='^<script id="atlas" type="text/plain">$'
        [ "$(grep -c "$headtag" "$here/图谱.html")" = 1 ] || exit 1
        if grep -q '[<>&]' "$tmp/推演"; then echo '不能嵌入标记字符。' >&2; exit 1; fi
        awk -v data="$tmp/推演" '
          /^<script id="atlas" type="text\/plain">$/ {
             print
             while ((getline line < data) > 0) print line
             close(data)
             inside=1; next
          }
          inside && /^<\/script>$/ { inside=0; done=1 }
          !inside { print }
          END { if (!done) exit 1 }
        ' "$here/图谱.html"
        ;;
    '') sed -n '/^<script id="atlas" type="text\/plain">$/,/^<\/script>$/p' "$here/图谱.html" | sed '1d;$d' > "$tmp/图内"
        diff -u "$tmp/图内" "$tmp/推演"
        echo '旁证九件由道码取读，实出 39 行，与旧表逐行一致。'
        echo '五音、五行、十干、十二月及中央土，十二均六十格，琴图八十四签，重排与图内数据逐行一致。' ;;
esac
