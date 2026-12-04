#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Task E9.2, the levels the what-ifs of run_e92t.sh and run_e92u.sh did not reach (report section 3.2): the Sling Post paths times 0.8 (`$OUT/w/towers_sp80.json`)
# on 9-2 and 9-4, and the Firefly Jar times 0.8 (`$OUT/w/towers_ffj80.json`) on 9-5, 9-2 and 9-4. A lone attacker search each, one seed, 1200 builds.
# Run from the repo root:  bash tools/balance/run_e92r.sh [N]     DRY=1 only writes the list.
JOBS="${1:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
mkdir -p "$OUT/v"
LIST="$OUT/jobs_r.txt"
: > "$LIST.new"
for L in r9_l2 r9_l4; do
  echo "mode=search level=$L towers=$OUT/w/towers_sp80.json seed=796001 evals=1200 stop_dry=0500 budget_s=1500 only=solo:sling_post out=$OUT/v/${L}_sp80_solo_sling_post.json" >> "$LIST.new"
done
for L in r9_l5 r9_l2 r9_l4; do
  echo "mode=search level=$L towers=$OUT/w/towers_ffj80.json seed=795001 evals=1200 stop_dry=0500 budget_s=1500 only=solo:firefly_jar out=$OUT/v/${L}_ffj80_solo_firefly_jar.json" >> "$LIST.new"
done
mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
