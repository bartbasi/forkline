#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# The job lists of task E10-13.2 (docs/balance/regions10-13-2026-12-04.md): the balance pass of regions 10 to 13 (Saltwind Heights, Heatherfold,
# Fairmeadow, Tenfords) and the Advanced run at tiers 6 to 9. Run it from the repo root, after `godot --headless --path . --import`:
#     bash tools/balance/run_e10.sh PHASE [N]        # writes $OUT/jobs_PHASE.txt and plays it with run_list.sh, N jobs at once (default 2)
# DRY=1 only writes the list. A job whose output file exists is skipped, so a phase can be started again after a stop (remove the
# `.lock_*` folders of the jobs that were running first). OUT defaults to docs/balance/raw/2026-12-04-e10. LEVELS defaults to all 24 levels.
#
# Search sizes are smaller than RULES 12.6 asks for (any 600 builds, tall, wide and Twist 200, all four starting from the plain recipe where it is allowed (`plain_seed=1`: from random starts alone 150 builds found no win on 10-5 and 10-6), spread 20 a style, lone attackers 300 with a stop after 150 dry builds; 10-1 was played with 1200, 700, 700, 400 and 40, 10-2 with 800, 400, 400, 300, and 10-3 any with 800) to fit the time.
# Seeds: SEED_SHIFT=200000, and S = SHIFT + (region * 10 + level number) * 100, so 10-1 has S = 210100 and 13-6 has S = 223600. The bases added to S are
# those of run_e92.sh (spread 710000, lone Sling Post 730000 + 1, lone Firefly Jar 730000 + 8, search 720000, tall 725000, wide 727000, Twist 770000,
# determinism 750000 and 780000). A lone Lighthouse adds 5 and a lone Dovecote adds 6.
#
# Phases:
#   NEED   the need file of each level (no plays)
#   A      plain recipe (Normal and Relaxed, every gate placement), plain with a tier 4 cap, plain with the Twist, plain replay, determinism
#   H      the hinted recipe that follows each level's hint (hinted=5), and with the region's new attackers in the turn (hinted=6)
#   S      searches: any tower (all three stars, tower use), tall (at most half the spots), wide (no tower above tier 4), the Twist, random play
#   L      the lone attacker searches (every tower that hits walkers and flyers: Sling Post, Firefly Jar, Lighthouse, Dovecote), two seeds each
#   G      the three-star builds of the any-tower search played at every gate placement (needs S)
#   W      the first sight check again on 9-4 and 9-6 (E9.2 read lives_at one wave late, see the report)
#   RT     tier N runs, see the end of the file

PHASE="${1:-A}"
JOBS="${2:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-04-e10}"
SHIFT="${SEED_SHIFT:-200000}"
LEVELS="${LEVELS:-r10_l1 r10_l2 r10_l3 r10_l4 r10_l5 r10_l6 r11_l1 r11_l2 r11_l3 r11_l4 r11_l5 r11_l6 r12_l1 r12_l2 r12_l3 r12_l4 r12_l5 r12_l6 r13_l1 r13_l2 r13_l3 r13_l4 r13_l5 r13_l6}"
mkdir -p "$OUT/a" "$OUT/h" "$OUT/s" "$OUT/l" "$OUT/g" "$OUT/r" "$OUT/w" "$OUT/x"
LIST="$OUT/jobs_$PHASE.txt"
: > "$LIST.new"
emit() { echo "$1" >> "$LIST.new"; }

if [ "$PHASE" = "NEED" ]; then
  for L in $LEVELS; do
    [ -f "$OUT/a/${L}_need.json" ] || timeout 300 godot --headless --path . --script res://tools/balance/run.gd -- mode=need level=$L out="$OUT/a/${L}_need.json" > /dev/null 2>> "$OUT/errors.txt"
  done
  echo "need files: $(ls "$OUT/a" | grep -c need)"
  exit 0
fi

for L in $LEVELS; do
  REG=$(echo "$L" | sed 's/^r\([0-9]*\)_l.*/\1/')
  NUM=$(echo "$L" | sed 's/.*_l//')
  S=$((SHIFT + (REG * 10 + NUM) * 100))
  TOP=$(jq -r '.top_tier' "data/levels/$L.json")
  NEEDED=$(jq -r '.search_needed | join(" ")' "$OUT/a/${L}_need.json" 2> /dev/null)
  ALL3=$(jq -r '.all_three_only' "$OUT/a/${L}_need.json" 2> /dev/null)
  [ -z "$ALL3" ] && ALL3=any
  case "$PHASE" in
  A)
    emit "mode=plain level=$L out=$OUT/a/${L}_plain.json"
    emit "mode=plain level=$L max_tier=4 out=$OUT/a/${L}_plain_cap4.json"
    emit "mode=plain level=$L twist=1 out=$OUT/a/${L}_plain_twist.json"
    emit "mode=det level=$L seed=$((750000 + S)) out=$OUT/a/${L}_det.json"
    emit "mode=det level=$L twist=1 seed=$((780000 + S)) out=$OUT/a/${L}_det_twist.json"
    ;;
  H)
    emit "mode=plain level=$L hinted=5 out=$OUT/h/${L}_hinted5.json"
    emit "mode=plain level=$L hinted=6 out=$OUT/h/${L}_hinted6.json"
    ;;
  S)
    emit "mode=search level=$L seed=$((720000 + S)) evals=600 budget_s=2400 plain_seed=1 only=$ALL3 out=$OUT/s/${L}_search_any.json"
    emit "mode=search level=$L seed=$((725000 + S)) evals=200 budget_s=1800 max_spots=half plain_seed=1 only=$ALL3 out=$OUT/s/${L}_search_tall.json"
    emit "mode=search level=$L seed=$((727000 + S)) evals=200 budget_s=1800 max_tier=4 plain_seed=1 only=$ALL3 out=$OUT/s/${L}_search_wide.json"
    emit "mode=search level=$L twist=1 seed=$((770000 + S)) evals=200 budget_s=1200 plain_seed=1 only=any out=$OUT/s/${L}_search_twist.json"
    emit "mode=spread level=$L seed=$((710000 + S)) n=20 out=$OUT/s/${L}_spread.json"
    ;;
  L)
    for T in $NEEDED; do
      IDX=1
      [ "$T" = "firefly_jar" ] && IDX=8
      [ "$T" = "lighthouse" ] && IDX=5
      [ "$T" = "dovecote" ] && IDX=6
      emit "mode=search level=$L seed=$((730000 + S + IDX)) evals=300 stop_dry=0150 budget_s=2400 only=solo:$T out=$OUT/l/${L}_solo_${T}_a.json"
      emit "mode=search level=$L seed=$((760000 + S + IDX)) evals=300 stop_dry=0150 budget_s=2400 only=solo:$T out=$OUT/l/${L}_solo_${T}_b.json"
    done
    ;;
  W)
    [ "$L" = "r10_l1" ] && { emit "mode=plain level=r9_l4 out=$OUT/w/r9_l4_plain.json"; emit "mode=plain level=r9_l6 out=$OUT/w/r9_l6_plain.json"; }
    ;;
  G)
    for F in "$OUT/s/${L}_search_any.json"; do
      [ -f "$F" ] || continue
      B=$(basename "$F" .json)
      emit "mode=replay level=$L from=$F pick=three_star_best all_gates=1 out=$OUT/g/${B}_gates.json"
    done
    ;;
  esac
done

mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
