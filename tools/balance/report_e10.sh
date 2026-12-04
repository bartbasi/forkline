#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Builds docs/balance/regions10-13-2026-12-04.md (task E10-13.2): the hand written parts in $OUT/parts/ with the tables the tools print put in. Run from
# the repo root once the raw folder is complete:
#     bash tools/balance/report_e10.sh
# A line of a part that holds only {{name}} is replaced by the file $OUT/gen/name.md, which this script makes first with the tools below.
# No number of the report is typed by hand except in the parts' prose, which cites these tables.

OUT="${OUT:-docs/balance/raw/2026-12-04-e10}"
RES="res://$OUT"
GEN="$OUT/gen"
REPORT="${REPORT:-docs/balance/regions10-13-2026-12-04.md}"
ALL="r10_l1,r10_l2,r10_l3,r10_l4,r10_l5,r10_l6,r11_l1,r11_l2,r11_l3,r11_l4,r11_l5,r11_l6,r12_l1,r12_l2,r12_l3,r12_l4,r12_l5,r12_l6,r13_l1,r13_l2,r13_l3,r13_l4,r13_l5,r13_l6"
mkdir -p "$GEN" "$OUT/final"
bash tools/balance/assemble_e10.sh > /dev/null 2>&1

g() { godot --headless --path . --script "$@" 2> /dev/null | grep -v '^Godot Engine'; }

g res://tools/balance/summary.gd -- dir="$RES/final" pass=1 levels=$ALL > "$GEN/summary_pass.md"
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
section "### Twists" > "$GEN/twists.md"
section "### Determinism" > "$GEN/determinism.md"

for part in waves repairs use tiers gates tallwide solo; do
  LV=$ALL g res://tools/balance/e92_summary.gd -- dir="$RES" part=$part levels=$ALL > "$GEN/e10_$part.md"
done
bash tools/balance/recipes_e10.sh "$OUT" > "$GEN/recipes.md"
g res://tools/balance/rough_model.gd -- > "$GEN/rough_model.md"
g res://tools/balance/adv_summary.gd -- dir="$RES/r" > "$GEN/adv_summary.md"
g res://tools/balance/adv_packs.gd -- dir="$RES/r" tier=9 > "$GEN/adv_packs.md"

for f in "$OUT"/extra/*.md; do
  [ -f "$f" ] && cp "$f" "$GEN/$(basename "$f")"
done

sed -i 's/$//' "$OUT"/parts/*.md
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
