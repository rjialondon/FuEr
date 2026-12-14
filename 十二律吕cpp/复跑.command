#!/bin/sh
set -eu
cd "$(dirname "$0")"
build_dir=$(mktemp -d)
trap 'rm -f "$build_dir/十二律吕"; rmdir "$build_dir"' EXIT
./编译.sh "$build_dir/十二律吕"
if [ "$#" -eq 0 ]; then set -- "../文本底稿/乐律全书·律吕精义.md"; fi
"$build_dir/十二律吕" "$@"
