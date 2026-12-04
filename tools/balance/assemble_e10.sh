#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Builds the folder summary.gd pass=1 reads for the E10-13.2 pass: every file of a, s and l copied side by side into `final` (their names follow
# run_pass.sh). Run it from the repo root: bash tools/balance/assemble_e10.sh [OUT]
OUT="${1:-docs/balance/raw/2026-12-04-e10}"
mkdir -p "$OUT/final"
for D in a s l; do
  for F in "$OUT/$D"/*.json; do
    [ -f "$F" ] && cp "$F" "$OUT/final/"
  done
done
echo "final: $(ls "$OUT/final" | wc -l) files"
