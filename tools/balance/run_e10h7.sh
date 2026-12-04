#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# E10-13.2, the hinted recipe of the third kind (hinted=7): the tower the level's hint names stands once, on the highlighted spot, and is not in the
# attackers' turn (hinted=5 and 6 put an attacking hint tower, a Woodpecker Post above all, in the turn, which is no fair model of a support tower).
# Only the levels whose hint names a tower (Bot.HINT_TOWERS). Run from the repo root: bash tools/balance/run_e10h7.sh [N]
JOBS="${1:-2}"
OUT="${OUT:-docs/balance/raw/2026-12-04-e10}"
mkdir -p "$OUT/h"
LIST="$OUT/jobs_H7.txt"
: > "$LIST"
for L in r10_l2 r10_l4 r10_l6 r11_l1 r11_l2 r11_l3 r11_l4 r11_l6 r12_l1 r12_l3 r12_l4 r13_l2 r13_l3 r13_l4 r13_l6; do
  echo "mode=plain level=$L hinted=7 out=$OUT/h/${L}_hinted7.json" >> "$LIST"
done
bash tools/balance/run_list.sh "$LIST" "$JOBS"
