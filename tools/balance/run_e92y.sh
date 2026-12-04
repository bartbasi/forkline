#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Task E9.2, the second reading of the recommended Advanced run numbers (RULES 14.8: from tier 2 on the Normal, Relaxed, boss, fair map and fair
# pack bars are read with the three newer tower cards out of the pool; PROGRESSION 6.3 takes those bars over). Run from the repo root, after
# run_e92x.sh RD has made the data copies in $OUT/x/:
#     bash tools/balance/run_e92y.sh PHASE [N]
# DRY=1 only writes the list. FIT (a or b) names the copy for RF and RG.
#
# Phases:
#   RC3  a third copy, data_fit175c: strength_pct 175 and the boss factors refitted from RC and RD (seeds 101 to 150, base cards and both readings):
#        burrowbelly 1.3, glimmertoad 1.45, grumblesack 1.3, ironshell 1.2, moon_moth 1.95, old_hayrick 1.6, old_tusk 1.3, snowsnore 1.4, rumblefoot 3.85
#        times each band 6 pack's current boss wave strength. (RD's copies a and b used 1.15, 1.6, 1.15, 1.15, 1.85, 1.45, 1.35, 1.3, 4.0 times 1.0
#        and 0.9: bosses 39% to 84%, so they were refitted. Boss win rates at one factor differ by up to 15 points between seed sets of 50.)
#   RC4  a fourth copy, data_fit175d: the same, refitted to the second reading, which is the one RULES 14.8 reads the bars on. fit175c on seeds 101 to 150:
#        base cards 39% (best strategy 62%), second reading 55% (best 70%), bosses 72% to 100% on the second reading but Moon Moth 23%, because the
#        second reading takes the Moth Lantern out of the pool. d: burrowbelly 1.55, glimmertoad 1.7, grumblesack 1.5, ironshell 1.3, moon_moth 1.95
#        (kept: the second reading is no fair floor for a flying boss), old_hayrick 1.75, old_tusk 1.55, snowsnore 1.6, rumblefoot 4.4.
#   RC5  the recommended copy, data_fit175e: d with Grumblesack 1.6 (d: 73% on the second reading), Rumblefoot 5.0 (80%) and Snowsnore 1.8 (100% of 15 runs).
#        Both readings on seeds 151 to 200, which no number was fitted on.
#   ST   recommendation 2 (Rumblefoot's stomp 30, $OUT/w/enemies_stomp30.json made by hand from enemies.json): 9-6 plain and hinted recipes at every placement
#   S1   9-1's third star under other rules (`tweak=star3:`), because a lone Sling Post earned three stars there (run_e92.sh L): towers_at_most;5 and ;4,
#        and tier_at_most;3. For each: the any-tower search and the lone Sling Post search, two seeds, 800 builds.
#   RDN  the second reading (pool=minus:...) of both copies of RD on seeds 101 to 150
#   RF   the copy named by FIT, both readings, seeds 151 to 200
#   RG   the copy named by FIT, both readings, seeds 1 to 50 (the seeds the boss what-ifs were fitted on)
#   RR   the copy named by FIT, Relaxed, seeds 101 to 150, both readings

PHASE="${1:-RDN}"
JOBS="${2:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
FIT="${FIT:-c}"
mkdir -p "$OUT/x"
LIST="$OUT/jobs_y_$PHASE.txt"
: > "$LIST.new"
emit() { echo "$1" >> "$LIST.new"; }
A="advanced=1 tier=5"
NOCARDS="tower_scarecrow,big_hat,tower_snow_fort,packed_snow,tower_moth_lantern,bright_wick"

case "$PHASE" in
RC3)
  D="$OUT/x/data_fit175c"
  rm -rf "$D"
  cp -r data "$D"
  jq '.advanced.strength_pct = 175' data/runs/run.json > "$D/runs/run.json"
  jq '
    {"burrowbelly":1.3,"glimmertoad":1.45,"grumblesack":1.3,"ironshell":1.2,"moon_moth":1.95,"old_hayrick":1.6,"old_tusk":1.3,"snowsnore":1.4,"rumblefoot":3.85} as $f
    | (.packs[] | select(.band == 6)) |= (. as $p | .waves[-1].strength = (($p.waves[-1].strength * $f[$p.boss]) | round))
    ' data/segments/packs.json > "$D/segments/packs.json.tmp"
  mv "$D/segments/packs.json.tmp" "$D/segments/packs.json"
  emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=base relaxed=0 $A leaks=1 data=$D out=$OUT/x/fit175c_r0_101.json"
  emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=minus:$NOCARDS relaxed=0 $A leaks=1 data=$D out=$OUT/x/fit175c_nc_r0_101.json"
  ;;
RC4)
  D="$OUT/x/data_fit175d"
  rm -rf "$D"
  cp -r data "$D"
  jq '.advanced.strength_pct = 175' data/runs/run.json > "$D/runs/run.json"
  jq '
    {"burrowbelly":1.55,"glimmertoad":1.7,"grumblesack":1.5,"ironshell":1.3,"moon_moth":1.95,"old_hayrick":1.75,"old_tusk":1.55,"snowsnore":1.6,"rumblefoot":4.4} as $f
    | (.packs[] | select(.band == 6)) |= (. as $p | .waves[-1].strength = (($p.waves[-1].strength * $f[$p.boss]) | round))
    ' data/segments/packs.json > "$D/segments/packs.json.tmp"
  mv "$D/segments/packs.json.tmp" "$D/segments/packs.json"
  emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=base relaxed=0 $A leaks=1 data=$D out=$OUT/x/fit175d_r0_101.json"
  emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=minus:$NOCARDS relaxed=0 $A leaks=1 data=$D out=$OUT/x/fit175d_nc_r0_101.json"
  ;;
RC5)
  D="$OUT/x/data_fit175e"
  rm -rf "$D"
  cp -r data "$D"
  jq '.advanced.strength_pct = 175' data/runs/run.json > "$D/runs/run.json"
  jq '
    {"burrowbelly":1.55,"glimmertoad":1.7,"grumblesack":1.6,"ironshell":1.3,"moon_moth":1.95,"old_hayrick":1.75,"old_tusk":1.55,"snowsnore":1.8,"rumblefoot":5.0} as $f
    | (.packs[] | select(.band == 6)) |= (. as $p | .waves[-1].strength = (($p.waves[-1].strength * $f[$p.boss]) | round))
    ' data/segments/packs.json > "$D/segments/packs.json.tmp"
  mv "$D/segments/packs.json.tmp" "$D/segments/packs.json"
  emit "SCRIPT=runs.gd mode=rates first=151 count=50 pool=base relaxed=0 $A leaks=1 data=$D out=$OUT/x/fit175e_r0_151.json"
  emit "SCRIPT=runs.gd mode=rates first=151 count=50 pool=minus:$NOCARDS relaxed=0 $A leaks=1 data=$D out=$OUT/x/fit175e_nc_r0_151.json"
  ;;
ST)
  emit "mode=plain level=r9_l6 enemies=$OUT/w/enemies_stomp30.json out=$OUT/w/r9_l6_plain_stomp30.json"
  emit "mode=plain level=r9_l6 hinted=2 enemies=$OUT/w/enemies_stomp30.json out=$OUT/w/r9_l6_hinted2_stomp30.json"
  ;;
S1)
  for R in "towers_at_most;5" "towers_at_most;4" "tier_at_most;3"; do
    T=$(echo "$R" | sed 's/;//')
    emit "mode=search level=r9_l1 tweak=star3:$R seed=791001 evals=800 only=any out=$OUT/w/r9_l1_${T}_any.json"
    emit "mode=search level=r9_l1 tweak=star3:$R seed=791002 evals=800 stop_dry=0400 only=solo:sling_post out=$OUT/w/r9_l1_${T}_solo_a.json"
    emit "mode=search level=r9_l1 tweak=star3:$R seed=791003 evals=800 stop_dry=0400 only=solo:sling_post out=$OUT/w/r9_l1_${T}_solo_b.json"
  done
  ;;
RDN)
  for V in a b; do
    emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=minus:$NOCARDS relaxed=0 $A leaks=1 data=$OUT/x/data_fit175$V out=$OUT/x/fit175${V}_nc_r0_101.json"
  done
  ;;
RF|RG)
  FIRST=151
  [ "$PHASE" = "RG" ] && FIRST=1
  emit "SCRIPT=runs.gd mode=rates first=$FIRST count=50 pool=base relaxed=0 $A leaks=1 data=$OUT/x/data_fit175$FIT out=$OUT/x/fit175${FIT}_r0_$FIRST.json"
  emit "SCRIPT=runs.gd mode=rates first=$FIRST count=50 pool=minus:$NOCARDS relaxed=0 $A leaks=1 data=$OUT/x/data_fit175$FIT out=$OUT/x/fit175${FIT}_nc_r0_$FIRST.json"
  ;;
RR)
  emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=base relaxed=1 $A leaks=1 data=$OUT/x/data_fit175$FIT out=$OUT/x/fit175${FIT}_r1_101.json"
  emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=minus:$NOCARDS relaxed=1 $A leaks=1 data=$OUT/x/data_fit175$FIT out=$OUT/x/fit175${FIT}_nc_r1_101.json"
  ;;
esac

mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
