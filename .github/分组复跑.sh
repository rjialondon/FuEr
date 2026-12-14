#!/usr/bin/env bash
# 每个入口只交给原来的逐术复跑器。组号是索引行号，术号由索引给出。
set -euo pipefail
cd "$(dirname "$0")/../十二律吕dao"
mkdir -p "$OUT"
case "$BATCH" in
  单术)
    [[ $ITEM =~ ^[1-9][0-9]{0,2}$ ]] && ((ITEM <= 246)) ||
      { echo '::error::单术请填 1 至 246 的整数'; exit 2; }
    first=0 last=0 want=",$ITEM," expected=1 ;;
  四例) first=0 last=0 want=',4,5,8,94,' expected=4 ;;
  [0-9][0-9]-[0-9][0-9])
    first=$((10#${BATCH%-*}))
    last=$((10#${BATCH#*-}))
    want='' expected=$((last-first+1)) ;;
  *) echo '分组格式有误' >&2; exit 2 ;;
esac
# 从一行的共用术号里挑一个。四例、单术用读者选定的号。
awk -F '\t' -v first="$first" -v last="$last" -v want="$want" '
  {
    n=split($4, ids, ",")
    if (want=="") {
      if (NR<first || NR>last) next
      id=ids[1]
    } else {
      for(i=1;i<=n;i++) if(index(want, "," ids[i] ",")) break
      if(i>n) next
      id=ids[i]
    }
    printf "%02d\t%s\t%s\t%s\n", NR, $1, id, $4
  }
' 验例/逐术核对.tsv > "$OUT/plan.tsv"
total=$(awk 'END{print NR}' "$OUT/plan.tsv")
[[ $total -gt 0 && $total -eq $expected ]] || { echo '入口数与选项不合' >&2; exit 2; }

# 个别入口超过三分钟。把进度写给看日志的人，不往道码回单里掺字。
heartbeat() {
  local tick
  trap 'kill "$tick" 2>/dev/null || :; exit 0' TERM
  while true; do
    sleep 20 & tick=$!
    wait "$tick"
    echo "  $name 仍在复算，已用 $((SECONDS-start)) 秒，本组已完成 $done_count/$total"
  done
}

done_count=0 failed=0
: > "$OUT/results.txt"
: > "$OUT/times.tsv"
while IFS=$'\t' read -r row name id ids; do
  echo "▶ 本组 $((done_count+1))/$total · 入口 $row/99 · $name · 术号 $ids"
  start=$SECONDS
  heartbeat </dev/null & timer=$!
  rc=0
  ./逐术复跑.sh "$id" </dev/null > "$OUT/entry-$row.txt" || rc=$?
  kill "$timer" 2>/dev/null || :
  wait "$timer" || :
  elapsed=$((SECONDS-start))
  done_count=$((done_count+1))
  verdict=$(tail -n 2 "$OUT/entry-$row.txt" | head -n 1)
  printf '%s\t%s\t%s\t%s\n' "$row" "$name" "$elapsed" "$rc" >> "$OUT/times.tsv"
  if [[ $rc -eq 0 && $verdict == "$name 退 "* && $(tail -1 "$OUT/entry-$row.txt") == '复跑 1 个入口，偏离留样 0 个' ]]; then
    echo "$verdict" >> "$OUT/results.txt"
    echo "✓ 完成 $done_count/$total · $verdict · $elapsed 秒"
  else
    echo "::error::入口 $row · $name 与留样不符或未跑完，见 entry-$row.txt"
    tail -n 2 "$OUT/entry-$row.txt"
    failed=$((failed+1))
  fi
done < "$OUT/plan.tsv"
if [[ $BATCH == 单术 ]]; then
  echo "### 第 $ITEM 术所在入口" >> "$GITHUB_STEP_SUMMARY"
  sed 's/^/    /' "$OUT"/entry-*.txt >> "$GITHUB_STEP_SUMMARY"
fi
echo "本组运行 $done_count/${total}，异常 $failed"
[[ $done_count -eq $total && $failed -eq 0 ]]
