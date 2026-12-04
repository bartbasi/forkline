#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Task E9.2, the check of the recommended Advanced run numbers (docs/balance/region9-2026-12-03.md, section 7). Run from the repo root:
#     bash tools/balance/run_e92x.sh PHASE [N]       # writes $OUT/jobs_x_PHASE.txt and plays it with run_list.sh, N jobs at once (default 2)
# DRY=1 only builds the data copies and the list.
#
# Phases:
#   RC   the Advanced run on seeds 101 to 150 (fresh seeds, base cards, Normal, 16 strategies) on copies of the data folder in $OUT/x/:
#        data_fit150   strength_pct 150 and every band 6 pack's boss wave multiplied by the per-boss factor F (the fit of the report)
#        data_fit130   strength_pct 130 and the boss waves multiplied by 1.5 * F / 1.3, so the boss wave a player meets is the same as in fit150
#        F, from the boss-strength what-ifs (w/adv_boss150 and adv_boss200, seeds 1 to 50): burrowbelly 1.15, glimmertoad 1.6, grumblesack 1.15,
#        ironshell 1.15, moon_moth 1.85, old_hayrick 1.45, old_tusk 1.35, snowsnore 1.3, rumblefoot 4.0 (60 becomes 240, 50 becomes 200 here; the
#        report recommends 240 and 230 from the forced pack runs).
#        A finding of RC: strength_pct scales a creature's bounty and the wave's clear bonus with its health (src/sim/battle.gd), so a lower
#        strength_pct makes the run poorer. fit130 was harder than fit150 although its boss waves are the same strength. Do not read it as a ladder.
#   RD   strength_pct 175 with the same F times 1.0 (data_fit175a) and times 0.9 (data_fit175b), seeds 101 to 150, Normal.
#   RE   the copy of RD that the report recommends (named by FIT=a or b), on seeds 151 to 200 and 1 to 50.
#   RV   the recommended copy, played Relaxed (seeds 101 to 150), to check the Relaxed bars still hold (FIT=a or b, default a).

PHASE="${1:-RC}"
JOBS="${2:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
mkdir -p "$OUT/x"
LIST="$OUT/jobs_x_$PHASE.txt"
: > "$LIST.new"
emit() { echo "$1" >> "$LIST.new"; }
A="advanced=1 tier=5"

make_copy() {
  # $1 folder, $2 strength_pct, $3 multiplier for the boss waves in percent of F (100 = F as it is: 150 / 100 * F ...)
  local D="$1" PCT="$2" DIV="$3"
  rm -rf "$D"
  cp -r data "$D"
  jq --argjson p "$PCT" '.advanced.strength_pct = $p' data/runs/run.json > "$D/runs/run.json"
  jq --argjson div "$DIV" '
    {"burrowbelly":1.15,"glimmertoad":1.6,"grumblesack":1.15,"ironshell":1.15,"moon_moth":1.85,"old_hayrick":1.45,"old_tusk":1.35,"snowsnore":1.3,"rumblefoot":4.0} as $f
    | (.packs[] | select(.band == 6)) |= (. as $p | .waves[-1].strength = (($p.waves[-1].strength * $f[$p.boss] * 150 / $div) | round))
    ' data/segments/packs.json > "$D/segments/packs.json.tmp"
  # the boss wave is scaled by F * 150 / div: div 150 keeps F alone, div 130 gives 1.5 F / 1.3
  mv "$D/segments/packs.json.tmp" "$D/segments/packs.json"
}

if [ "$PHASE" = "RC" ]; then
  make_copy "$OUT/x/data_fit150" 150 150
  make_copy "$OUT/x/data_fit130" 130 130
  for K in 150 130; do
    emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=base relaxed=0 $A leaks=1 data=$OUT/x/data_fit$K out=$OUT/x/fit${K}_r0_101.json"
  done
fi

make_fit() {
  # $1 folder, $2 strength_pct, $3 the boss wave strength as a percent of (pack strength * F)
  local D="$1" PCT="$2" SCALE="$3"
  rm -rf "$D"
  cp -r data "$D"
  jq --argjson p "$PCT" '.advanced.strength_pct = $p' data/runs/run.json > "$D/runs/run.json"
  jq --argjson sc "$SCALE" '
    {"burrowbelly":1.15,"glimmertoad":1.6,"grumblesack":1.15,"ironshell":1.15,"moon_moth":1.85,"old_hayrick":1.45,"old_tusk":1.35,"snowsnore":1.3,"rumblefoot":4.0} as $f
    | (.packs[] | select(.band == 6)) |= (. as $p | .waves[-1].strength = (($p.waves[-1].strength * $f[$p.boss] * $sc / 100) | round))
    ' data/segments/packs.json > "$D/segments/packs.json.tmp"
  mv "$D/segments/packs.json.tmp" "$D/segments/packs.json"
}
if [ "$PHASE" = "RD" ]; then
  make_fit "$OUT/x/data_fit175a" 175 100
  make_fit "$OUT/x/data_fit175b" 175 90
  for V in a b; do
    emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=base relaxed=0 $A leaks=1 data=$OUT/x/data_fit175$V out=$OUT/x/fit175${V}_r0_101.json"
  done
fi
if [ "$PHASE" = "RE" ]; then
  V="${FIT:-a}"
  for FIRST in 151 1; do
    emit "SCRIPT=runs.gd mode=rates first=$FIRST count=50 pool=base relaxed=0 $A leaks=1 data=$OUT/x/data_fit175$V out=$OUT/x/fit175${V}_r0_$FIRST.json"
  done
fi
if [ "$PHASE" = "RV" ]; then
  V="${FIT:-a}"
  emit "SCRIPT=runs.gd mode=rates first=101 count=50 pool=base relaxed=1 $A leaks=1 data=$OUT/x/data_fit175$V out=$OUT/x/fit175${V}_r1_101.json"
fi

mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
