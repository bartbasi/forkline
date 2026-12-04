#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# Builds the folder summary.gd pass=1 reads for the E9.2 pass: every file of a, s and l copied side by side into `final`
# (their names already follow run_pass.sh), and the determinism files of run_e92z.sh DET1 from w. Run it from the repo root: bash tools/balance/assemble_e92.sh [OUT]
OUT="${1:-docs/balance/raw/2026-12-03-e92}"
mkdir -p "$OUT/final"
for D in a s l; do
  for F in "$OUT/$D"/*.json; do
    [ -f "$F" ] && cp "$F" "$OUT/final/"
  done
done
for F in "$OUT"/w/*_det_again.json; do
  [ -f "$F" ] && cp "$F" "$OUT/final/"
done
echo "final: $(ls "$OUT/final" | wc -l) files"
