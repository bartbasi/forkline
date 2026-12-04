#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# What-if jobs of task E9.2 that the first jobs of run_e92.sh call for (docs/balance/region9-2026-12-03.md). Run from the repo root:
#     bash tools/balance/run_e92w.sh PHASE [N]       # writes $OUT/jobs_PHASE.txt and plays it with run_list.sh, N jobs at once (default 2)
# DRY=1 only writes the list. Do not overwrite this script while a copy runs.
#   NB   an any-tower search with the Bramble Cottage left out, for every level (the watch item of RULES 12.6: is a three-star win possible without it?)
#   RA   the Advanced run's boss packs forced (b6_rumble_gorge and b6_rumble_stones) onto seeds 1 to 50, 16 strategies, Normal, with the boss wave
#        strength at 120, 180 and 240 (built at 60 and 50; the as-built numbers come from the main run of run_e92.sh R)
#   BS   every band 6 pack's boss wave strength times 1.5, 2 and 3 (copies of the data folder in $OUT/w/data_boss150, 200, 300), seeds 1 to 50
#   AD   Advanced run what-ifs on copies of the data folder in $OUT/w/data_adv175 and data_adv200 (run.json's advanced.strength_pct changed with jq): seeds 1 to 50
#   DET  the determinism jobs of run_e92.sh A again, each in a new process: the chain hashes must match
#   (no FF phase: the Swarm what-if is a rough model run, rough_model.gd towers=$OUT/w/towers_ff.json, not a level search)

PHASE="${1:-NB}"
JOBS="${2:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
SHIFT="${SEED_SHIFT:-100000}"
mkdir -p "$OUT/w"
LIST="$OUT/jobs_w_$PHASE.txt"
: > "$LIST.new"
emit() { echo "$1" >> "$LIST.new"; }
A="advanced=1 tier=5"
case "$PHASE" in
NB)
  for L in r9_l1 r9_l2 r9_l3 r9_l4 r9_l5 r9_l6; do
    NUM=$(echo "$L" | sed 's/.*_l//')
    S=$((SHIFT + (90 + NUM) * 100))
    BAN=$(jq -r 'if .star3.kind == "tower_ban" then .star3.tower else "" end' "data/levels/$L.json")
    ALL=$(jq -r --arg ban "$BAN" '[.towers[] | select(. != "bramble_cottage" and . != $ban)] | join(",")' "data/levels/$L.json")
    emit "mode=search level=$L seed=$((740000 + S)) evals=1000 budget_s=1200 only=$ALL out=$OUT/w/${L}_search_nobramble.json"
  done
  ;;
RA)
  for P in b6_rumble_gorge b6_rumble_stones; do
    for ST in 120 180 240; do
      # the packs are built at 60 (gorge) and 50 (stones); the Advanced run multiplies by 1.5
      emit "SCRIPT=runs.gd mode=rates first=1 count=50 pool=base relaxed=0 $A leaks=1 pack=$P tweak=pack_strength:$P;$ST out=$OUT/w/pack_${P}_s$ST.json"
    done
  done
  ;;
BS)
  # Every band 6 pack's boss wave strength times K/100 (a stand-in for a boss factor of the Advanced run), on copies of the data folder made with jq
  for K in 150 200 300; do
    D="$OUT/w/data_boss$K"
    if [ ! -d "$D" ]; then
      cp -r data "$D"
      jq --argjson k $K '(.packs[] | select(.band == 6) | .waves[-1].strength) |= ((. * $k + 50) / 100 | floor)' data/segments/packs.json > "$D/segments/packs.json"
    fi
    emit "SCRIPT=runs.gd mode=rates first=1 count=50 pool=base relaxed=0 $A leaks=1 data=$D out=$OUT/w/adv_boss$K.json"
  done
  ;;
AD)
  for K in 175 200; do
    emit "SCRIPT=runs.gd mode=rates first=1 count=50 pool=base relaxed=0 $A leaks=1 data=$OUT/w/data_adv$K out=$OUT/w/adv_str$K.json"
  done
  ;;
DET)
  for L in r9_l1 r9_l2 r9_l3 r9_l4 r9_l5 r9_l6; do
    NUM=$(echo "$L" | sed 's/.*_l//')
    S=$((SHIFT + (90 + NUM) * 100))
    emit "mode=det level=$L seed=$((750000 + S)) out=$OUT/w/${L}_det_again.json"
    emit "mode=det level=$L twist=1 seed=$((780000 + S)) out=$OUT/w/${L}_det_twist_again.json"
  done
  ;;
esac
mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
