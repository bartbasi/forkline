#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Task E9.2, a what-if for the "no super tower" failure (docs/balance/region9-2026-12-03.md, section 3.2): the same level with its non-boss creature
# counts raised (`tweak=count_pct:N`). One any-tower search (800 builds, to show three stars stay reachable) and one search a lone attacker. Run from the
# repo root:
#     bash tools/balance/run_e92v.sh LEVEL PCT ATT,ATT [N]
# DRY=1 only writes the list.
LV="$1"; PCT="$2"; ATTS="$3"; JOBS="${4:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
mkdir -p "$OUT/v"
LIST="$OUT/jobs_v_${LV}_$PCT.txt"
: > "$LIST.new"
emit() { echo "$1" >> "$LIST.new"; }
emit "mode=search level=$LV tweak=count_pct:$PCT seed=794003 evals=800 budget_s=1200 only=any out=$OUT/v/${LV}_c${PCT}_any.json"
for ATT in $(echo "$ATTS" | tr ',' ' '); do
  emit "mode=search level=$LV tweak=count_pct:$PCT seed=794001 evals=1200 stop_dry=0500 budget_s=1500 only=solo:$ATT out=$OUT/v/${LV}_c${PCT}_solo_${ATT}.json"
done
mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
