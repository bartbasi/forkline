#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# E10-13.2: the recipes table of the report (placements won of tried, and the best placement's lives, for each recipe), from the files of run_e10.sh A and H.
#     bash tools/balance/recipes_e10.sh [OUT]
OUT="${1:-docs/balance/raw/2026-12-04-e10}"
LEVELS="${LEVELS:-r10_l1 r10_l2 r10_l3 r10_l4 r10_l5 r10_l6 r11_l1 r11_l2 r11_l3 r11_l4 r11_l5 r11_l6 r12_l1 r12_l2 r12_l3 r12_l4 r12_l5 r12_l6 r13_l1 r13_l2 r13_l3 r13_l4 r13_l5 r13_l6}"
cell() {   # file, mode: "won of tried, best lives" (best lives of a win, else "lost in wave N")
  [ -f "$1" ] || { echo "-"; return; }
  jq -r --arg m "$2" '.summary[$m] as $s | "\($s.wins) of \($s.placements), " + (if $s.wins > 0 then "\($s.best.lives)" else "lost w\($s.best.cleared + 1)" end)' "$1"
}
echo "| Level | Plain | Plain, tier 4 cap | Hinted (the hint's tower, 5) | Hinted and the region's attackers (6) | Plain on Relaxed | Plain, Twist | Plain, Twist on Relaxed |"
echo "|---|---|---|---|---|---|---|---|"
for L in $LEVELS; do
  R=$(echo $L | sed 's/r\([0-9]*\)_l\([0-9]*\)/\1-\2/')
  echo "| $R | $(cell $OUT/a/${L}_plain.json normal) | $(cell $OUT/a/${L}_plain_cap4.json normal) | $(cell $OUT/h/${L}_hinted5.json normal) | $(cell $OUT/h/${L}_hinted6.json normal) | $(cell $OUT/a/${L}_plain.json relaxed) | $(cell $OUT/a/${L}_plain_twist.json normal) | $(cell $OUT/a/${L}_plain_twist.json relaxed) |"
done
