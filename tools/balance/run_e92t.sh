#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Task E9.2, a third what-if for the "no super tower" failure (report section 3.2): the Sling Post's two paths (Quickshot, Stone Sling) at every tier with
# damage times 0.8 (`$OUT/w/towers_sp80.json`, made with jq from data/stats/towers.json). The lone Sling Post search (one seed, 1200 builds) on 9-1, 9-5 and
# 9-6. Run from the repo root:  bash tools/balance/run_e92t.sh [N]     DRY=1 only writes the list.
JOBS="${1:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
mkdir -p "$OUT/v"
LIST="$OUT/jobs_t.txt"
: > "$LIST.new"
for L in r9_l6 r9_l5 r9_l1; do
  echo "mode=search level=$L towers=$OUT/w/towers_sp80.json seed=796001 evals=1200 stop_dry=0500 budget_s=1500 only=solo:sling_post out=$OUT/v/${L}_sp80_solo_sling_post.json" >> "$LIST.new"
done
mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
