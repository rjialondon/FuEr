#!/usr/bin/env bash
# 同一次运行的各组各有一个目录。按两位入口序号收回，不依赖跑完的先后。
set -euo pipefail
cd "$(dirname "$0")/../十二律吕dao"
mkdir -p "$OUT"
cp "$PARTS/part-base/"*.txt "$OUT/"
cat "$PARTS"/part-dao-*/plan.tsv > "$OUT/plan.tsv"
cat "$PARTS"/part-dao-*/times.tsv > "$OUT/times.tsv"
cat "$PARTS"/part-dao-*/results.txt > "$OUT/results.txt"
expected=4
if [[ $FULL == true ]]; then expected=99; fi

# 核定每个入口的序号和名称，分组边界写错时不允许丢项、重项或乱序。
awk -F '\t' -v n="$expected" '
  NR==FNR {name[NR]=$1; ids[NR]=$4; next}
  {i=$1+0; if (i<=prev || name[i]!=$2 || ids[i]!=$4 || (n==99 && i!=FNR)) bad=1; prev=i}
  END {if (bad || FNR!=n) {print "入口顺序、术号或数量与索引不合"; exit 1}}
' 验例/逐术核对.tsv "$OUT/plan.tsv"
# 原始回单也重新逐个比对。即便进度表完好，丢失或改过一份原件也须拒收。
cp "$PARTS"/part-dao-*/entry-*.txt "$OUT/"
cut -f1,2 "$OUT/plan.tsv" > "$OUT/order.tsv"
cut -f1,2 "$OUT/times.tsv" | diff -u "$OUT/order.tsv" -
failed=0
while IFS=$'\t' read -r row name; do
  receipt=$(awk -F '\t' -v n="$row" 'NR==n {print $3}' 验例/逐术核对.tsv)
  [[ -s $receipt ]] || { echo "::error::入口 $row · $name 缺少仓内留样 $receipt"; exit 1; }
  raw="$OUT/entry-$row.txt"
  if [[ ! -s $raw ]] || ! sed '$d' "$raw" | sed '$d' | cmp -s "$receipt" -; then
    echo "::error::入口 $row · $name 的原始回单缺失或改变"
    failed=$((failed+1))
  fi
done < "$OUT/order.tsv"
[[ $failed -eq 0 ]]
if [[ $FULL == true ]]; then
  cp "$OUT/results.txt" "$OUT/full.txt"
  echo "复跑 $(awk 'END{print NR}' "$OUT/results.txt") 个入口，偏离留样 $failed 个" >> "$OUT/full.txt"
  diff -u 验例/二十卷246全表回单.txt "$OUT/full.txt"
  tail -n 1 "$OUT/full.txt"
fi
cp "$PARTS"/part-dao-*/entry-*.txt "$OUT/"
cd "$OUT"
for id in 4 5 8 94; do
  row=$(awk -F '\t' -v id="$id" 'index("," $4 ",", "," id ","){print $1}' plan.tsv)
  cp "entry-$row.txt" "dao-$id.txt"
done
{
  echo "### 道码 · $expected/$expected 个入口与留样一致"
  awk '/（合）/{ok++} /（有差）/{d++} /（缺读）/{m++}
       END{printf "合 %d 个，有差 %d 个，缺读 %d 个。三类都核过原始输出与退出码。\n",ok,d,m}' results.txt
  echo
  echo '<details><summary>逐项查看判词与用时</summary>'
  echo
  echo '| 入口序号 | 实跑结果 | 秒 |'
  echo '|---:|---|---:|'
  awk -F '\t' 'NR==FNR{v[NR]=$0;next}{print "| " $1 " | " v[FNR] " | " $3 " |"}' results.txt times.tsv
  echo
  echo '</details>'
  echo
} >> "$GITHUB_STEP_SUMMARY"
