#!/bin/bash
# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
#
# E10-13.2: small tables of the report from the search files (no plays), written to $OUT/extra/. Run from the repo root: bash tools/balance/extra_e10.sh [OUT]
#   well.md       Region 12: the gold a three-star build took in with a Wishing Well against without one, the Well's share of builds and the tier it reached
#   openings.md   Every level: the first towers bought (first 4 purchases) in the best three-star builds the any-tower search kept, and how many start with the Well
#   stars.md      Every level: three-star builds found, the first at, and what share of the builds the search played were three-star, for each search kind
OUT="${1:-docs/balance/raw/2026-12-04-e10}"
mkdir -p "$OUT/extra"
{
  echo "| Level | Builds with a Well | Builds without | Mean gold taken in, with a Well | without | Difference | Difference as share of one Well's cost to tier 2 (200) | Builds with a Well at tier 3 or more |"
  echo "|---|---|---|---|---|---|---|---|"
  for L in r12_l1 r12_l2 r12_l3 r12_l4 r12_l5 r12_l6; do
    f="$OUT/s/${L}_search_any.json"
    [ -f "$f" ] && jq -r --arg l "$L" '
      [.three_star_all[] | select(.gold_in != null)] as $all
      | ($all | map(select((.inventory.wishing_well // 0) > 0))) as $w
      | ($all | map(select((.inventory.wishing_well // 0) == 0))) as $n
      | ($w | map(select((.inventory.golden_well // 0) + (.inventory.deep_well // 0) > 0)) | length) as $w3
      | (if ($w|length) > 0 then ($w | map(.gold_in) | add / length) else null end) as $mw
      | (if ($n|length) > 0 then ($n | map(.gold_in) | add / length) else null end) as $mn
      | "| \($l | capture("r(?<r>[0-9]+)_l(?<n>[0-9]+)") | "\(.r)-\(.n)") | \($w|length) | \($n|length) | \(if $mw then ($mw|floor) else "-" end) | \(if $mn then ($mn|floor) else "-" end) | \(if $mw and $mn then (($mw-$mn)|floor) else "-" end) | \(if $mw and $mn then ((($mw-$mn)/200*100)|floor|tostring + "%") else "-" end) | \($w3) |"' "$f"
  done
} > "$OUT/extra/well.md"
{
  echo "| Level | Search | Three-star builds found | First at build | Builds played | Share of builds that were three-star |"
  echo "|---|---|---|---|---|---|"
  for L in r10_l1 r10_l2 r10_l3 r10_l4 r10_l5 r10_l6 r11_l1 r11_l2 r11_l3 r11_l4 r11_l5 r11_l6 r12_l1 r12_l2 r12_l3 r12_l4 r12_l5 r12_l6 r13_l1 r13_l2 r13_l3 r13_l4 r13_l5 r13_l6; do
    for k in any tall wide; do
      f="$OUT/s/${L}_search_$k.json"
      [ -f "$f" ] && jq -r --arg l "$L" --arg k "$k" '"| \($l | capture("r(?<r>[0-9]+)_l(?<n>[0-9]+)") | "\(.r)-\(.n)") | \($k) | \(.three_star_found) | \(.first_three_star_eval) | \(.evals) | \((.three_star_found*1000/.evals|floor)/10)% |"' "$f"
    done
  done
} > "$OUT/extra/stars.md"
# The forced boss packs (run_e10r.sh RP): the win rate of the runs that started wave 18, by pack and boss wave strength (before the Advanced run's percent)
{
  echo "| Pack | Boss | Tier | Boss wave strength | Runs that started wave 18 | Won | Win rate | Bar 45% to 70% |"
  echo "|---|---|---|---|---|---|---|---|"
  for PT in b6_crag_cliffs:cragback:6 b6_crag_harbor:cragback:6 b6_kettle_moor:kettlehump:7 b6_kettle_camp:kettlehump:7 b6_boom_green:boomtum:8 b6_boom_fair:boomtum:8 b6_highstep_ford:highstep:9 b6_highstep_hamlet:highstep:9; do
    P="${PT%%:*}"; R="${PT#*:}"; B="${R%%:*}"; T="${R##*:}"
    for ST in 100 150 200 250 300 350 400 450 500 600; do
      f="$OUT/w/pack_${P}_s$ST.json"
      [ -f "$f" ] && jq -r --arg p "$P" --arg b "$B" --arg t "$T" --arg st "$ST" '[.rows[]] | {n:(map(select(.reached>=18))|length), w:(map(select(.won))|length)} | "| \($p) | \($b) | \($t) | \($st) | \(.n) | \(.w) | \(if .n > 0 then ((.w*1000/.n|floor)/10|tostring + "%") else "-" end) | \(if .n > 0 and .w*100/.n >= 45 and .w*100/.n <= 70 then "yes" else "no" end) |"' "$f"
    done
  done
} > "$OUT/extra/forced_packs.md"
# The Dovecote what-ifs (damage of every tier and path times 75% and 60%, files x/towers_dove75.json and x/towers_dove60.json made with jq, see the report):
# the lone Dovecote search and the hinted recipe with the Dovecote (hinted=6), on 13-4 to 13-6
{
  echo "| Level | Damage | Lone Dovecote: builds tried | wins | three-star wins | Hinted recipe with the Dovecote: placements won of tried, best lives |"
  echo "|---|---|---|---|---|---|"
  for L in r13_l4 r13_l5 r13_l6; do
    R=$(echo $L | sed 's/r\([0-9]*\)_l\([0-9]*\)/\1-\2/')
    for K in 100 75 67 60; do
      if [ "$K" = "100" ]; then S="$OUT/l/${L}_solo_dovecote_a.json"; P="$OUT/h/${L}_hinted6.json"; else S="$OUT/x/dove${K}_${L}_solo.json"; P="$OUT/x/plain_h6_dove${K}_${L}.json"; fi
      A="-"; B="-"; C="-"; D="-"
      [ -f "$S" ] && { A=$(jq -r .evals "$S"); B=$(jq -r .wins "$S"); C=$(jq -r '.outcomes["3"]' "$S"); }
      [ -f "$P" ] && D=$(jq -r '.summary.normal as $s | "\($s.wins) of \($s.placements), " + (if $s.wins > 0 then "\($s.best.lives)" else "lost w\($s.best.cleared + 1)" end)' "$P")
      echo "| ${R} | ${K}% | $A | $B | $C | $D |"
      S2="$OUT/x/dove${K}b_${L}_solo.json"
      [ -f "$S2" ] && echo "| ${R} | ${K}% (second seed, no dry stop) | $(jq -r .evals "$S2") | $(jq -r .wins "$S2") | $(jq -r '.outcomes["3"]' "$S2") | same |"
    done
  done
} > "$OUT/extra/dovecote_whatif.md"
# The Firefly Jar on 10-2: the lone search at damage 100% (two seeds) and 80%
{
  echo "| Level | Jar damage | Seed | Builds tried | Wins | Three-star wins |"
  echo "|---|---|---|---|---|---|"
  for F in "l/r10_l2_solo_firefly_jar_a.json" "x/jar_r10_l2_solo_b.json" "x/jar80_r10_l2_solo.json"; do
    case "$F" in x/jar80*) K=80;; *) K=100;; esac
    [ -f "$OUT/$F" ] && jq -r --arg k "$K" '"| 10-2 | \($k)% | \(.seed // "-") | \(.evals) | \(.wins) | \(.outcomes["3"]) |"' "$OUT/$F"
  done
} > "$OUT/extra/jar_whatif.md"
# Tower use where offered: for each tower type, the levels of regions 10 to 13 that offer it, the three-star builds on those levels, and the share of them that hold the tower
{
  echo "| Tower | Levels offering it | Three-star builds on those levels | Builds holding it | Share | Levels where it is in no three-star build |"
  echo "|---|---|---|---|---|---|"
  for T in sling_post pumpkin_catapult lullaby_bell longbow_loft firework_tower bakery bramble_cottage scarecrow snow_fort moth_lantern firefly_jar tinkers_shed lighthouse gingerbread_house woodpecker_post nettle_hut wishing_well cuckoo_clock gatehouse dovecote; do
    N=0; B=0; H=0; NONE=""
    for F in data/levels/r1[0-3]_l?.json; do
      L=$(basename "$F" .json)
      jq -e --arg t "$T" '.towers | index($t)' "$F" > /dev/null 2>&1 || continue
      S="$OUT/s/${L}_search_any.json"; [ -f "$S" ] || continue
      N=$((N+1))
      C=$(jq -r '.three_star_found' "$S"); U=$(jq -r --arg t "$T" '.three_star_builds_using[$t] // 0' "$S")
      B=$((B+C)); H=$((H+U))
      if [ "$C" -gt 0 ] && [ "$U" -eq 0 ]; then NONE="$NONE $(echo $L | sed 's/r\([0-9]*\)_l\([0-9]*\)/\1-\2/')"; fi
    done
    P="-"; [ "$B" -gt 0 ] && P="$((H*100/B))%"
    echo "| $T | $N | $B | $H | $P | ${NONE:-none} |"
  done
} > "$OUT/extra/use_offered.md"
# Three stars found: the any-tower search (600 builds) and, where it found none, the deeper search (up to 1500 builds, 900 s ceiling)
{
  echo "| Level | Star 3 rule | Any search: builds | three-star wins | first at build | Deeper search: builds | three-star wins | first at build | Most lives in a three-star win |"
  echo "|---|---|---|---|---|---|---|---|---|"
  for F in data/levels/r1[0-3]_l?.json; do
    L=$(basename "$F" .json); R=$(echo $L | sed 's/r\([0-9]*\)_l\([0-9]*\)/\1-\2/')
    RULE=$(jq -r '.star3 | if .tower then "\(.kind) \(.tower)" elif .value then "\(.kind) \(.value)" else .kind end' "$F")
    S="$OUT/s/${L}_search_any.json"; D="$OUT/s/${L}_search_any_deep.json"
    A=$(jq -r '"\(.evals) | \(.three_star_found) | \(.first_three_star_eval // "none")"' "$S")
    B="- | - | -"; M=$(jq -r '(.three_star_lives // {}) | keys | map(tonumber) | max // "-"' "$S")
    if [ -f "$D" ]; then
      B=$(jq -r '"\(.evals) | \(.outcomes["3"]) | \(.first_three_star_eval // "none")"' "$D")
      M=$(jq -r '(.three_star_lives // {}) | keys | map(tonumber) | max // "-"' "$D")
    fi
    echo "| $R | $RULE | $A | $B | $M |"
  done
} > "$OUT/extra/stars_found.md"
# The strength what-ifs and the card pool probes of the Advanced run (second reading, Normal, seeds 1 to 30 times 16 strategies, 480 runs a file)
runrow() {  # label, file
  [ -f "$2" ] || { echo "| $1 | - | - | - | - |"; return; }
  jq -r --arg l "$1" '.rows as $r | ($r | length) as $n | ($r | map(select(.won)) | length) as $w
    | ($r | group_by(.strategy) | map({s: .[0].strategy, n: length, w: (map(select(.won)) | length)}) | max_by(.w / .n)) as $b
    | "| \($l) | \($n) | \($w) | \(($w * 1000 / $n | floor) / 10)% | \($b.s) \($b.w) of \($b.n) (\(($b.w * 1000 / $b.n | floor) / 10)%) |"' "$2"
}
{
  echo "| Tier | Change | Runs | Won | All 16 together (bar 25% to 45%) | Best strategy (bar 45% to 65%) |"
  echo "|---|---|---|---|---|---|"
  for T in 5 6 7 8 9; do
    F0="$OUT/r/adv${T}_nocards_r0_1.json"; [ "$T" = 5 ] && F0="$OUT/r/adv5_nocards_r0_151.json"
    runrow "$T | strength 175% (as built)" "$F0"
    for K in 150 135 120 100; do
      F="$OUT/x/pct${K}_adv${T}_nocards_r0_1.json"; [ "$T" = 5 ] && F="$OUT/x/pct${K}_adv5_nocards_r0_151.json"
      [ -f "$F" ] && runrow "$T | strength ${K}%" "$F"
    done
    [ "$T" = 8 ] && [ -f "$OUT/x/pct150g800_adv8_nocards_r0_1.json" ] && runrow "8 | strength 150%, start gold 800" "$OUT/x/pct150g800_adv8_nocards_r0_1.json"
  done
  runrow "8 | pool without the Wishing Well and Cuckoo Clock cards" "$OUT/x/dil_a_adv8_r0_1.json"
  runrow "8 | pool without the Woodpecker Post, Nettle Hut, Wishing Well and Cuckoo Clock cards" "$OUT/x/dil_b_adv8_r0_1.json"
  runrow "8 | pool without the Woodpecker Post card" "$OUT/x/dil_c_adv8_r0_1.json"
  runrow "8 | pool without the Nettle Hut card" "$OUT/x/dil_d_adv8_r0_1.json"
  runrow "7 | pool without the Woodpecker Post and Nettle Hut cards" "$OUT/x/dil_b_adv7_r0_1.json"
} > "$OUT/extra/adv_whatif.md"
# Fair packs that lose more than 10% of the runs that reach them, tier 9 against tier 6 (base cards, Normal), with the creatures of regions 10 to 13 each pack holds
godot --headless --path . --script res://tools/balance/adv_packs.gd -- dir="res://$OUT/r" tier=9 2> /dev/null | grep '^| [1-5] ' | awk -F'|' '{gsub(/ /,"",$3); print $3 "|" $4 "|" $5 "|" $6}' > "$OUT/extra/.fp9.txt"
godot --headless --path . --script res://tools/balance/adv_packs.gd -- dir="res://$OUT/r" tier=6 2> /dev/null | grep '^| [1-5] ' | awk -F'|' '{gsub(/ /,"",$3); print $3 "|" $4 "|" $5 "|" $6}' > "$OUT/extra/.fp6.txt"
{
  echo "| Pack | New creatures it holds (regions 10 to 13) | Tier 9: lost of runs that reached it | share | Tier 6: lost of runs that reached it | share |"
  echo "|---|---|---|---|---|---|"
  while IFS='|' read -r P N L S; do
    S9=${S//[ %]/}; [ "${S9%.*}" -gt 10 ] 2> /dev/null || continue
    C=$(jq -r --arg p "$P" '.packs[]|select(.id==$p)|[.waves[].groups[].enemy]|unique|map(select(.=="lobber" or .=="leafcloak" or .=="potlid" or .=="wobbler" or .=="popthorn" or .=="drumkin" or .=="pickpocket" or .=="stiltwalker" or .=="cragback" or .=="kettlehump" or .=="boomtum" or .=="highstep"))|join(", ")' data/segments/packs.json)
    R6=$(grep "^$P|" "$OUT/extra/.fp6.txt" | head -1)
    N6=$(echo "$R6" | cut -d'|' -f2); L6=$(echo "$R6" | cut -d'|' -f3); S6=$(echo "$R6" | cut -d'|' -f4)
    echo "| $P | ${C:-none} | $(echo $L)/$(echo $N) | $(echo $S) | ${L6// /}/${N6// /} | ${S6// /} |"
  done < "$OUT/extra/.fp9.txt" | sort -t'|' -k5 -r -n
} > "$OUT/extra/fair_packs.md"
# The longer lone searches (600 builds, no dry stop before 600) and the Jar at 80% on the same levels
{
  echo "| Level | Attacker | Jar damage | Builds | Wins | Three-star wins | First three-star build |"
  echo "|---|---|---|---|---|---|---|"
  for F in "$OUT"/l/*_long.json "$OUT"/x/jar80long_*_solo.json; do
    [ -f "$F" ] || continue
    B=$(basename "$F" .json); L=$(echo "$B" | sed 's/^jar80long_//; s/^\(r[0-9]*_l[0-9]\).*/\1/'); R=$(echo $L | sed 's/r\([0-9]*\)_l\([0-9]*\)/\1-\2/')
    case "$B" in *sling_post*) A="sling_post"; K="-";; *) A="firefly_jar"; K="100%";; esac
    case "$B" in jar80long_*) K="80%";; esac
    echo "| $R | $A | $K | $(jq -r '"\(.evals) | \(.wins) | \(.outcomes["3"]) | \(if .first_three_star_eval < 0 then "none" else .first_three_star_eval end)"' "$F") |"
  done
} > "$OUT/extra/lone_long.md"
# Star 3 what-ifs (a search of 600 builds from the plain recipe with the level's star 3 rule changed in memory)
{
  echo "| Level | Star 3 rule played | Builds | Wins | Three-star wins | First three-star build | Most lives in a three-star win |"
  echo "|---|---|---|---|---|---|---|"
  for F in "$OUT"/x/star3_*.json; do
    [ -f "$F" ] || continue
    B=$(basename "$F" .json); L=$(echo "$B" | sed 's/^star3_\(r[0-9]*_l[0-9]\).*/\1/'); R=$(echo $L | sed 's/r\([0-9]*\)_l\([0-9]*\)/\1-\2/')
    RULE=$(echo "$B" | sed 's/^star3_r[0-9]*_l[0-9]_//; s/towers\([0-9]*\)/towers_at_most \1/; s/tier\([0-9]*\)/tier_at_most \1/; s/calls\([0-9]*\)/early_calls_at_least \1/')
    echo "| $R | $RULE | $(jq -r '"\(.evals) | \(.wins) | \(.outcomes["3"]) | \(if .first_three_star_eval < 0 then "none" else .first_three_star_eval end) | \((.three_star_lives // {}) | keys | map(tonumber) | max // "-")"' "$F") |"
  done
} > "$OUT/extra/star3_whatif.md"
