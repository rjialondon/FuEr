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
  'https://raw.githubusercontent.com/rjialondon/WangTian/d32a4dda431b01bc276ca2d2416ef39b2ca838d2/%E9%A6%99%E7%82%89%E6%88%90%E5%93%81/%E9%A6%99%E7%82%89-linux-x86_64.tgz' \
  -o 香炉-linux-x86_64.tgz
echo 'cfd95cf026bc7d4017fca3704b80f7d5270b4c87237763427ea1eb5a0d1afdf7  香炉-linux-x86_64.tgz' | sha256sum -c -
