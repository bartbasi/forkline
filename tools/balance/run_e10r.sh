#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# The Advanced run jobs of task E10-13.2 (docs/balance/regions10-13-2026-12-04.md): tiers 6 to 9 (regions 10 to 13 join), as run_e92.sh R did for tier 5.
# Run it from the repo root, after `godot --headless --path . --import`:
#     bash tools/balance/run_e10r.sh PHASE [N]       # writes $OUT/jobs_r_PHASE.txt and plays it with run_list.sh, N jobs at once (default 2)
# DRY=1 only writes the list. TIERS (default "6 7 8 9"), COUNT (seeds a file, default 50) and FIRST (default 1) change what a phase plays.
#
# Phases (the A line of run_e92.sh: advanced=1 tier=T leaks=1):
#   RB   Normal, base cards, 16 strategies, seeds FIRST to FIRST + COUNT - 1, one file a tier
#   RN   the same on the second reading (the three newer tower cards out of the pool, RULES 14.8)
#   RR   Relaxed, base cards, COUNT seeds (default 25)
#   RT5  tier 5 again, with the numbers of TUNING_R9, to compare with that file's own results (base cards and second reading, seeds 151 to 200)
#   RD   determinism: 30 seeds played twice and with save and load, tier 9 and tier 6
#   RP   forced boss packs: PACKS (default the eight packs of Cragback, Kettlehump, Boomtum and Highstep) at each STRENGTHS value (the boss wave's strength
#        before the Advanced run's percent), seeds FIRST to FIRST + COUNT - 1, second reading, Normal. The tier is the boss's region's.
#   RPB  what the report used for the packs: the first pack of each of the four bosses, strengths 100 150 200 (and 250 in a second round), 15 seeds, the same tier.
#        The what-ifs of the strength percent (data copies made with jq, see the report's section on reproducing) are plain lines of the same form with data=DIR.
OUT="${OUT:-docs/balance/raw/2026-12-04-e10}"
PHASE="${1:-RB}"
JOBS="${2:-2}"
TIERS="${TIERS:-6 7 8 9}"
COUNT="${COUNT:-50}"
FIRST="${FIRST:-1}"
mkdir -p "$OUT/r" "$OUT/x"
LIST="$OUT/jobs_r_${PHASE}.txt"
: > "$LIST.new"
emit() { echo "$1" >> "$LIST.new"; }
NOCARDS="tower_scarecrow,big_hat,tower_snow_fort,packed_snow,tower_moth_lantern,bright_wick"
case "$PHASE" in
RB) for T in $TIERS; do emit "SCRIPT=runs.gd mode=rates first=$FIRST count=$COUNT pool=base relaxed=0 advanced=1 tier=$T leaks=1 out=$OUT/r/adv${T}_base_r0_$FIRST.json"; done ;;
RN) for T in $TIERS; do emit "SCRIPT=runs.gd mode=rates first=$FIRST count=$COUNT pool=minus:$NOCARDS relaxed=0 advanced=1 tier=$T leaks=1 out=$OUT/r/adv${T}_nocards_r0_$FIRST.json"; done ;;
RR) for T in $TIERS; do emit "SCRIPT=runs.gd mode=rates first=$FIRST count=${COUNT} pool=base relaxed=1 advanced=1 tier=$T leaks=1 out=$OUT/r/adv${T}_base_r1_$FIRST.json"; done ;;
RT5)
  emit "SCRIPT=runs.gd mode=rates first=151 count=30 pool=base relaxed=0 advanced=1 tier=5 leaks=1 out=$OUT/r/adv5_base_r0_151.json"
  emit "SCRIPT=runs.gd mode=rates first=151 count=30 pool=minus:$NOCARDS relaxed=0 advanced=1 tier=5 leaks=1 out=$OUT/r/adv5_nocards_r0_151.json" ;;
RD)
  emit "SCRIPT=runs.gd mode=det first=1 count=30 days=0 advanced=1 tier=9 out=$OUT/r/adv9_det.json"
  emit "SCRIPT=runs.gd mode=det first=1 count=30 days=0 advanced=1 tier=6 out=$OUT/r/adv6_det.json" ;;
RP)
  PACKS="${PACKS:-b6_crag_cliffs:6 b6_crag_harbor:6 b6_kettle_moor:7 b6_kettle_camp:7 b6_boom_green:8 b6_boom_fair:8 b6_highstep_ford:9 b6_highstep_hamlet:9}"
  for PT in $PACKS; do
    P="${PT%%:*}"; T="${PT##*:}"
    for ST in ${STRENGTHS:-150 250 350}; do
      emit "SCRIPT=runs.gd mode=rates first=$FIRST count=$COUNT pool=minus:$NOCARDS relaxed=0 advanced=1 tier=$T leaks=1 pack=$P tweak=pack_strength:$P;$ST out=$OUT/w/pack_${P}_s$ST.json"
    done
  done ;;
RPB)
  for PT in ${PACKS:-b6_crag_cliffs:6 b6_kettle_moor:7 b6_boom_green:8 b6_highstep_ford:9}; do
    P="${PT%%:*}"; T="${PT##*:}"
    for ST in ${STRENGTHS:-100 150 200}; do
      emit "SCRIPT=runs.gd mode=rates first=1 count=${COUNT_PB:-15} pool=minus:$NOCARDS relaxed=0 advanced=1 tier=$T leaks=1 pack=$P tweak=pack_strength:$P;$ST out=$OUT/w/pack_${P}_s$ST.json"
    done
  done ;;
esac
mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
