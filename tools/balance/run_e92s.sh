#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Task E9.2, run_e92u.sh again with the Firefly Jar's damage times 0.9 (`$OUT/w/towers_ffj90.json`): lone Firefly Jar searches on 9-6 and 9-5, the any-tower
# search on 9-6, the hinted recipe (spot plus Jar) on 9-6 and 9-4. Run from the repo root:  bash tools/balance/run_e92s.sh [N]     DRY=1 only writes the list.
JOBS="${1:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-03-e92}"
mkdir -p "$OUT/v"
LIST="$OUT/jobs_s.txt"
: > "$LIST.new"
emit() { echo "$1" >> "$LIST.new"; }
emit "mode=plain level=r9_l6 hinted=2 towers=$OUT/w/towers_ffj90.json out=$OUT/v/r9_l6_hinted2_ffj90.json"
emit "mode=plain level=r9_l4 hinted=2 towers=$OUT/w/towers_ffj90.json out=$OUT/v/r9_l4_hinted2_ffj90.json"
emit "mode=search level=r9_l6 towers=$OUT/w/towers_ffj90.json seed=795001 evals=1200 stop_dry=0500 budget_s=1500 only=solo:firefly_jar out=$OUT/v/r9_l6_ffj90_solo_firefly_jar.json"
emit "mode=search level=r9_l5 towers=$OUT/w/towers_ffj90.json seed=795002 evals=1200 stop_dry=0500 budget_s=1500 only=solo:firefly_jar out=$OUT/v/r9_l5_ffj90_solo_firefly_jar.json"
mv "$LIST.new" "$LIST"
echo "wrote $(wc -l < "$LIST") jobs to $LIST"
if [ -n "$DRY" ]; then exit 0; fi
bash tools/balance/run_list.sh "$LIST" "$JOBS"
