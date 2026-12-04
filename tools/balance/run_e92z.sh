#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Task E9.2, the jobs that were cut down to fit the time on a shared machine (docs/balance/region9-2026-12-03.md, section 8). Run from the repo root:
#     bash tools/balance/run_e92z.sh PHASE [N]
# DRY=1 only writes the list.
#   G1   the three-star builds of the any-tower searches played at every gate placement (run_e92.sh G also plays the tall and wide searches)
#   NB1  an any-tower search without the Bramble Cottage, 600 builds a level (written, not run in E9.2: the lone attacker searches already leave the Cottage out)
#   DET1 the determinism jobs again, in new processes, for 9-1 and 9-6 on Normal and with the Twist
#   STAR N LEVEL RULE TAG ATT,ATT   the any-tower search and each lone attacker (two seeds) under a changed third star (RULE as `tweak=star3:`, e.g. tower_ban;sling_post)
#   WAVES N LEVEL TWEAK TAG ATT,ATT  the same under another tweak of run.gd (count_pct:115, gold:900, strength:..., several joined with a comma)
PHASE="${1:-G1}"
JOBS="${2:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
SHIFT="${SEED_SHIFT:-100000}"
mkdir -p "$OUT/g" "$OUT/w"
LIST="$OUT/jobs_z_$PHASE.txt"
: > "$LIST.new"
emit() { echo "$1" >> "$LIST.new"; }
for L in r9_l1 r9_l2 r9_l3 r9_l4 r9_l5 r9_l6; do
  NUM=$(echo "$L" | sed 's/.*_l//')
  S=$((SHIFT + (90 + NUM) * 100))
  case "$PHASE" in
  G1) emit "mode=replay level=$L from=$OUT/s/${L}_search_any.json pick=three_star_best all_gates=1 out=$OUT/g/${L}_search_any_gates.json" ;;
  NB1)
    BAN=$(jq -r 'if .star3.kind == "tower_ban" then .star3.tower else "" end' "data/levels/$L.json")
    ALL=$(jq -r --arg ban "$BAN" '[.towers[] | select(. != "bramble_cottage" and . != $ban)] | join(",")' "data/levels/$L.json")
    emit "mode=search level=$L seed=$((740000 + S)) evals=600 budget_s=600 only=$ALL out=$OUT/w/${L}_search_nobramble.json" ;;
  DET1)
    if [ "$L" = "r9_l1" ] || [ "$L" = "r9_l6" ]; then
      emit "mode=det level=$L seed=$((750000 + S)) out=$OUT/w/${L}_det_again.json"
      emit "mode=det level=$L twist=1 seed=$((780000 + S)) out=$OUT/w/${L}_det_twist_again.json"
    fi ;;
  esac
done
if [ "$PHASE" = "STAR" ]; then
  # run_e92z.sh STAR N LEVEL RULE TAG ATTACKER,ATTACKER: the any-tower search under a changed third star, and each lone attacker twice
  LV="$3"; RULE="$4"; TAG="$5"
  emit "mode=search level=$LV tweak=star3:$RULE seed=793003 evals=800 only=any out=$OUT/w/${LV}_${TAG}_any.json"
  for ATT in $(echo "$6" | tr ',' ' '); do
    emit "mode=search level=$LV tweak=star3:$RULE seed=793001 evals=1000 stop_dry=0500 only=solo:$ATT out=$OUT/w/${LV}_${TAG}_solo_${ATT}_a.json"
    emit "mode=search level=$LV tweak=star3:$RULE seed=793002 evals=1000 stop_dry=0500 only=solo:$ATT out=$OUT/w/${LV}_${TAG}_solo_${ATT}_b.json"
  done
fi
if [ "$PHASE" = "WAVES" ]; then
  # run_e92z.sh WAVES N LEVEL TWEAK TAG ATTACKER,ATTACKER: the same under another tweak (count_pct:115, gold:900 ...)
  LV="$3"; TW="$4"; TAG="$5"
  emit "mode=search level=$LV tweak=$TW seed=793003 evals=800 only=any out=$OUT/w/${LV}_${TAG}_any.json"
  for ATT in $(echo "$6" | tr ',' ' '); do
    emit "mode=search level=$LV tweak=$TW seed=793001 evals=1000 stop_dry=0500 only=solo:$ATT out=$OUT/w/${LV}_${TAG}_solo_${ATT}_a.json"
    emit "mode=search level=$LV tweak=$TW seed=793002 evals=1000 stop_dry=0500 only=solo:$ATT out=$OUT/w/${LV}_${TAG}_solo_${ATT}_b.json"
  done
fi
mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
