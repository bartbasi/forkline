#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# The job lists of task E9.2 (docs/balance/region9-2026-12-03.md): the balance pass of region 9, its run tier 5 and the Advanced run at tier 5.
# Run it from the repo root, after `godot --headless --path . --import`:
#     bash tools/balance/run_e92.sh PHASE [N]        # writes $OUT/jobs_PHASE.txt and plays it with run_list.sh, N jobs at once (default 2)
# DRY=1 only writes the list. A job whose output file exists is skipped, so a phase can be started again after a stop (remove the
# `.lock_*` folders of the jobs that were running first). OUT defaults to docs/balance/raw/2026-12-03-e92.
#
# Seeds are those of run_pass.sh with SEED_SHIFT=100000 (key 91 to 96 for 9-1 to 9-6), and a new base for the searches added in this pass.
# Search budgets (`evals`, with `budget_s` as a wall time ceiling) are smaller than RULES 12.6's 6000, because tall maps cost more per play
# (the report says how many builds each search tried).
#
# Phases:
#   NEED   the need file of each level (no plays)
#   A      cheap jobs: plain recipe (Normal and Relaxed, every gate placement), plain with a tier 4 cap, plain with the Twist, determinism, plain replay
#   S      searches: any tower (all three stars, tower use), tall (at most half the spots), wide (no tower above tier 4), the Twist, random play
#   L      the lone attacker searches (Sling Post, Firefly Jar), two seeds each
#   G      the saved three-star builds played at every gate placement (needs S and L)
#   R      runs: the Advanced run at tier 5 (Normal and Relaxed, base cards and every card, two readings), forced Rumblefoot packs, determinism
#   W      what-ifs listed in the report (a stat or a data folder changed in memory)

PHASE="${1:-A}"
JOBS="${2:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
SHIFT="${SEED_SHIFT:-100000}"
LEVELS="${LEVELS:-r9_l1 r9_l2 r9_l3 r9_l4 r9_l5 r9_l6}"
mkdir -p "$OUT/a" "$OUT/s" "$OUT/l" "$OUT/g" "$OUT/r" "$OUT/w"
LIST="$OUT/jobs_$PHASE.txt"
: > "$LIST.new"
emit() { echo "$1" >> "$LIST.new"; }
NOCARDS="tower_scarecrow,big_hat,tower_snow_fort,packed_snow,tower_moth_lantern,bright_wick"

if [ "$PHASE" = "NEED" ]; then
  for L in $LEVELS; do
    [ -f "$OUT/a/${L}_need.json" ] || timeout 300 godot --headless --path . --script res://tools/balance/run.gd -- mode=need level=$L out="$OUT/a/${L}_need.json" > /dev/null 2>> "$OUT/errors.txt"
  done
  echo "need files: $(ls "$OUT/a" | grep -c need)"
  exit 0
fi

for L in $LEVELS; do
  NUM=$(echo "$L" | sed 's/.*_l//')
  S=$((SHIFT + (90 + NUM) * 100))
  TOP=$(jq -r '.top_tier' "data/levels/$L.json")
  NEEDED=$(jq -r '.search_needed | join(" ")' "$OUT/a/${L}_need.json" 2> /dev/null)
  ALL3=$(jq -r '.all_three_only' "$OUT/a/${L}_need.json" 2> /dev/null)
  [ -z "$ALL3" ] && ALL3=any
  case "$PHASE" in
  A)
    emit "mode=plain level=$L out=$OUT/a/${L}_plain.json"
    [ "$TOP" -gt 4 ] && emit "mode=plain level=$L max_tier=4 out=$OUT/a/${L}_plain_cap4.json"
    emit "mode=plain level=$L twist=1 out=$OUT/a/${L}_plain_twist.json"
    emit "mode=replay level=$L from=plain out=$OUT/a/${L}_replay_plain.json"
    emit "mode=replay level=$L from=plain relaxed=1 out=$OUT/a/${L}_replay_plain_relaxed.json"
    emit "mode=det level=$L seed=$((750000 + S)) out=$OUT/a/${L}_det.json"
    emit "mode=det level=$L twist=1 seed=$((780000 + S)) out=$OUT/a/${L}_det_twist.json"
    ;;
  S)
    emit "mode=search level=$L seed=$((720000 + S)) evals=2000 budget_s=2400 only=$ALL3 out=$OUT/s/${L}_search_any.json"
    if [ "$TOP" -gt 4 ]; then
      emit "mode=search level=$L seed=$((725000 + S)) evals=1200 budget_s=1500 max_spots=half only=$ALL3 out=$OUT/s/${L}_search_tall.json"
      emit "mode=search level=$L seed=$((727000 + S)) evals=1200 budget_s=1500 max_tier=4 only=$ALL3 out=$OUT/s/${L}_search_wide.json"
    fi
    emit "mode=search level=$L twist=1 seed=$((770000 + S)) evals=1000 budget_s=1200 only=any out=$OUT/s/${L}_search_twist.json"
    emit "mode=spread level=$L seed=$((710000 + S)) n=100 out=$OUT/s/${L}_spread.json"
    ;;
  L)
    for T in $NEEDED; do
      IDX=1
      [ "$T" = "firefly_jar" ] && IDX=8
      emit "mode=search level=$L seed=$((730000 + S + IDX)) evals=1500 stop_dry=0750 budget_s=2400 only=solo:$T out=$OUT/l/${L}_solo_${T}_a.json"
      emit "mode=search level=$L seed=$((760000 + S + IDX)) evals=1500 stop_dry=0750 budget_s=2400 only=solo:$T out=$OUT/l/${L}_solo_${T}_b.json"
    done
    ;;
  G)
    for F in "$OUT/s/${L}_search_any.json" "$OUT/s/${L}_search_tall.json" "$OUT/s/${L}_search_wide.json"; do
      [ -f "$F" ] || continue
      B=$(basename "$F" .json)
      emit "mode=replay level=$L from=$F pick=three_star_best all_gates=1 out=$OUT/g/${B}_gates.json"
    done
    ;;
  esac
done

if [ "$PHASE" = "R" ]; then
  A="advanced=1 tier=5"
  for FIRST in 1 51 101 151; do
    emit "SCRIPT=runs.gd mode=rates first=$FIRST count=50 pool=base relaxed=0 $A leaks=1 out=$OUT/r/adv5_base_r0_$FIRST.json"
  done
  for FIRST in 1 51; do
    emit "SCRIPT=runs.gd mode=rates first=$FIRST count=50 pool=base relaxed=1 $A leaks=1 out=$OUT/r/adv5_base_r1_$FIRST.json"
    emit "SCRIPT=runs.gd mode=rates first=$FIRST count=50 pool=all relaxed=0 $A leaks=1 out=$OUT/r/adv5_all_r0_$FIRST.json"
    emit "SCRIPT=runs.gd mode=rates first=$FIRST count=50 pool=minus:$NOCARDS relaxed=0 $A leaks=1 out=$OUT/r/adv5_nocards_r0_$FIRST.json"
  done
  emit "SCRIPT=runs.gd mode=det first=1 count=30 days=0 $A out=$OUT/r/adv5_det.json"
fi

mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
