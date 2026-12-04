#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Builds docs/balance/region9-2026-12-03.md (task E9.2): the hand written parts in $OUT/parts/ with the tables the tools print put in. Run from the
# repo root once the raw folder is complete:
#     bash tools/balance/report_e92.sh
# A line of a part that holds only {{name}} is replaced by the file $OUT/gen/name.md, which this script makes first with the tools below.
# No number of the report is typed by hand except in the parts' prose, which cites these tables.

OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
RES="res://$OUT"
GEN="$OUT/gen"
REPORT="${REPORT:-docs/balance/region9-2026-12-03.md}"
LEVELS="r9_l1,r9_l2,r9_l3,r9_l4,r9_l5,r9_l6"
mkdir -p "$GEN" "$OUT/final"
bash tools/balance/assemble_e92.sh > /dev/null 2>&1

g() { godot --headless --path . --script "$@" 2> /dev/null | grep -v '^Godot Engine'; }

# summary.gd pass=1 tables, cut by section header
g res://tools/balance/summary.gd -- dir="$RES/final" pass=1 levels=$LEVELS > "$GEN/summary_pass.md"
section() {  # $1 header start, writes the section (header included) up to the next header
  awk -v h="$1" 'index($0, h) == 1 { on = 1; print; next } on && /^#/ { exit } on { print }' "$GEN/summary_pass.md"
}
section "## Scoreboard" > "$GEN/scoreboard.md"
section "### Wave sizes" > "$GEN/wave_sizes.md"
section "### Plain mixed recipe on Normal" > "$GEN/plain_normal.md"
section "### Plain mixed recipe on Relaxed" > "$GEN/plain_relaxed.md"
section "### All three stars" > "$GEN/three_stars.md"
section "### No super tower" > "$GEN/super_tower.md"
section "### Random play" > "$GEN/random.md"
section "### Length at 1x" > "$GEN/length.md"
section "### Size and speed" > "$GEN/size.md"
section "### Twists" > "$GEN/twists.md"
section "### Determinism" > "$GEN/determinism.md"

for part in waves repairs use tiers gates tallwide solo; do
  g res://tools/balance/e92_summary.gd -- dir="$RES" part=$part > "$GEN/e92_$part.md"
done
g res://tools/balance/rough_model.gd -- > "$GEN/rough_model.md"
g res://tools/balance/adv_summary.gd -- dir="$RES/r" > "$GEN/adv_summary.md"
g res://tools/balance/adv_packs.gd -- dir="$RES/r" > "$GEN/adv_packs.md"
g res://tools/balance/e92_summary.gd -- dir="$RES" part=adv > "$GEN/adv_strategies.md"

# The what-if comparison tables (adv_compare.gd), from the files of run_e92w.sh and run_e92x.sh and run_e92y.sh
c() { local out="$1"; shift; g res://tools/balance/adv_compare.gd -- dir="$RES" "$@" > "$GEN/$out.md"; }
c cmp_whatif cmp="As built (seeds 1 to 50)|r/adv5_base_r0_1.json" cmp="Every boss pack times 1.5|w/adv_boss150.json" cmp="Every boss pack times 2|w/adv_boss200.json"   cmp="strength_pct 175|w/adv_str175.json" cmp="strength_pct 200|w/adv_str200.json"
c cmp_fit cmp="As built, base cards (seeds 101 to 150)|r/adv5_base_r0_101.json" cmp="Fit a: pct 175, factors of RC times 1.0|x/fit175a_r0_101.json"   cmp="Fit b: pct 175, factors times 0.9|x/fit175b_r0_101.json" cmp="Fit c: pct 175, refitted|x/fit175c_r0_101.json" cmp="Fit c, second reading|x/fit175c_nc_r0_101.json"   cmp="Fit d: pct 175, refitted to the second reading|x/fit175d_r0_101.json" cmp="Fit d, second reading|x/fit175d_nc_r0_101.json"   cmp="Pct 150 with factors (fit150)|x/fit150_r0_101.json" cmp="Pct 130 with factors (fit130)|x/fit130_r0_101.json"
c cmp_check cmp="As built, base cards (seeds 151 to 200)|r/adv5_base_r0_151.json" cmp="Fit e (the recommendation), base cards|x/fit175e_r0_151.json" cmp="Fit e, second reading|x/fit175e_nc_r0_151.json"
c cmp_relaxed cmp="As built, Relaxed, base cards (seeds 1 to 100)|r/adv5_base_r1_1.json,r/adv5_base_r1_51.json" cmp="Fit e, Relaxed, base cards (seeds 101 to 150)|x/fit175e_r1_101.json" cmp="Fit e, Relaxed, second reading|x/fit175e_nc_r1_101.json"
c cmp_readings cmp="As built, base cards (seeds 1 to 100)|r/adv5_base_r0_1.json,r/adv5_base_r0_51.json" cmp="As built, every card (seeds 1 to 100)|r/adv5_all_r0_1.json,r/adv5_all_r0_51.json"   cmp="As built, second reading (seeds 1 to 100)|r/adv5_nocards_r0_1.json,r/adv5_nocards_r0_51.json"

# Forced Rumblefoot packs
{
  echo "| Pack | Boss wave strength (before the Advanced run's pct) | Runs that started wave 18 | Won | Win rate | Bar 45% to 70% |"
  echo "|---|---|---|---|---|---|"
  for P in b6_rumble_gorge b6_rumble_stones; do
    for ST in 120 180 240; do
      f="$OUT/w/pack_${P}_s$ST.json"
      [ -f "$f" ] && jq -r --arg p "$P" --arg st "$ST" '[.rows[]] | {n:(map(select(.reached>=18))|length), w:(map(select(.won))|length)} | "| \($p) | \($st) | \(.n) | \(.w) | \(.w*1000/.n|floor/10)% | \(if .w*100/.n >= 45 and .w*100/.n <= 70 then "yes" else "no" end) |"' "$f"
    done
  done
} > "$GEN/forced_rumble.md"

# No Bramble Cottage searches
{
  echo "| Level | Seed | Builds tried | Wins | Three-star wins | Tried before the first three-star win | Most lives in a three-star win |"
  echo "|---|---|---|---|---|---|---|"
  for L in r9_l1 r9_l2 r9_l3 r9_l4 r9_l5 r9_l6; do
    f="$OUT/w/${L}_search_nobramble.json"
    [ -f "$f" ] && jq -r --arg l "$L" '"| \($l) | \(.seed) | \(.evals) | \(.wins) | \(.three_star_found) | \(.first_three_star_eval) | \((.three_star_lives // {}) | if length > 0 then (keys | map(tonumber) | max) else "-" end) |"' "$f"
  done
} > "$GEN/nobramble.md"


# Rumblefoot's stomp 30 on 9-6 (run_e92y.sh ST) against the numbers as built
{
  echo "| 9-6 recipe | Stomp | Placements won (of tried) | Best lives | Repairs in the best, gold | Repairs, share of gold in |"
  echo "|---|---|---|---|---|---|"
  for pair in "plain|a/r9_l6_plain.json|w/r9_l6_plain_stomp30.json" "hinted (spot, Jar)|a2/r9_l6_hinted2.json|w/r9_l6_hinted2_stomp30.json"; do
    IFS='|' read -r label f0 f1 <<< "$pair"
    for k in "20 (as built)|$f0" "30|$f1"; do
      st="${k%%|*}"; f="$OUT/${k#*|}"
      [ -f "$f" ] && jq -r --arg l "$label" --arg st "$st" '[.placements[] | select(.mode=="normal")] as $p | ($p | map(select(.won)) | length) as $w | (.summary.normal.best) as $b | "| \($l) | \($st) | \($w) of \($p | length) | \($b.lives) | \($b.repair_gold) | \(($b.repair_gold*1000/$b.gold_in)|floor/10)% |"' "$f"
    done
  done
} > "$GEN/stomp30.md"

# The what-ifs for the "no super tower" failure (run_e92v.sh, run_e92u.sh, run_e92t.sh): searches, then the recipes played on the same changes
{
  echo "| File | Level | Change | Search | Builds tried | Wins | Three-star wins | First three-star build | Most lives in a three-star win |"
  echo "|---|---|---|---|---|---|---|---|---|"
  for f in "$OUT"/v/*.json; do
    [ -f "$f" ] && jq -r --arg n "$(basename "$f" .json)" 'select(has("evals")) | ($n | capture("^(?<l>r9_l[0-9])_(?<c>c125|ffj80|ffj90|sp80)_(?<s>.*)$")) as $m | "| \($n) | \($m.l) | \({"c125":"non-boss counts times 1.25","ffj80":"Firefly Jar damage times 0.8","ffj90":"Firefly Jar damage times 0.9","sp80":"Sling Post paths damage times 0.8"}[$m.c]) | \($m.s) | \(.evals) | \(.wins) | \(.three_star_found) | \(.first_three_star_eval) | \((.three_star_lives // {}) | if length > 0 then (keys | map(tonumber) | max) else "-" end) |"' "$f" 2> /dev/null
  done
} > "$GEN/lever.md"
{
  echo "| Level | Recipe | Change | Placements won (of tried) | Best lives |"
  echo "|---|---|---|---|---|"
  for L in r9_l1 r9_l2 r9_l3 r9_l4 r9_l5 r9_l6; do
    for pair in "plain|a/${L}_plain.json|as built" "hinted|a2/${L}_hinted2.json|as built" "plain|v/${L}_plain_c125.json|counts 1.25" "hinted|v/${L}_hinted2_c125.json|counts 1.25" "plain|v/${L}_plain_ffj80.json|Jar x 0.8" "hinted|v/${L}_hinted2_ffj80.json|Jar x 0.8" "hinted|v/${L}_hinted2_ffj90.json|Jar x 0.9" "plain|v/${L}_plain_sp80.json|Sling Post x 0.8"; do
      IFS='|' read -r kind f ch <<< "$pair"
      [ -f "$OUT/$f" ] && jq -r --arg l "$L" --arg k "$kind" --arg c "$ch" '[.placements[] | select(.mode=="normal")] as $p | ($p | map(select(.won)) | length) as $w | "| \($l) | \($k) | \($c) | \($w) of \($p | length) | \(.summary.normal.best.lives) |"' "$OUT/$f"
    done
  done
} > "$GEN/lever_recipes.md"

# Cut and paste free copies of the small tables kept beside the raw files by hand-run commands
for name in score_table hinted_table; do
  [ -f "$OUT/$name.md" ] && cp "$OUT/$name.md" "$GEN/$name.md"
done

: > "$REPORT"
for part in "$OUT"/parts/[0-9]*.md; do
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      "{{"*"}}")
        name="${line#\{\{}"; name="${name%\}\}}"
        if [ -f "$GEN/$name.md" ]; then cat "$GEN/$name.md" >> "$REPORT"; else echo "(missing table: $name)" >> "$REPORT"; fi
        ;;
      *) printf '%s\n' "$line" >> "$REPORT" ;;
    esac
  done < "$part"
  echo >> "$REPORT"
done
echo "wrote $REPORT ($(wc -l < "$REPORT") lines)"
