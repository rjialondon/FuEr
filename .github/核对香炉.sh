#!/usr/bin/env bash
# 两项复跑使用俯耳登记的同一份望天公开成品。
set -euo pipefail
if ! dpkg -s libedit2 libcurl4t64 libsqlite3-0 >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y --no-install-recommends libedit2 libcurl4t64 libsqlite3-0
fi
WANGTIAN_ROOT="$RUNNER_TEMP/望天"
echo "WANGTIAN_ROOT=$WANGTIAN_ROOT" >> "$GITHUB_ENV"
mkdir -p "$WANGTIAN_ROOT/香炉成品"
cd "$WANGTIAN_ROOT/香炉成品"
curl --proto '=https' -fsSL --retry 3 --max-time 120 \
  'https://raw.githubusercontent.com/rjialondon/WangTian/13f538de71ffca476afe7323000a19dd687cf5b9/%E9%A6%99%E7%82%89%E6%88%90%E5%93%81/%E9%A6%99%E7%82%89-linux-x86_64.tgz' \
  -o 香炉-linux-x86_64.tgz
echo 'fb542ea7ebc37164a9ff81fc7961e9d27533d08bd9c70080c88fc6723b266cb8  香炉-linux-x86_64.tgz' | sha256sum -c -
