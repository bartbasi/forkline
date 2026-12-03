# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## A 20 row battle for the render checks (docs/ARCHITECTURE.md 15.4, 15.15): the sim's tall map
## with a top tier of 6, a tower of tiers 4 to 6 on every spot, and two waves of 120 creatures.
## The stats are the sim's six tier test catalog. Nothing here is the game's own code.

const Tier: GDScript = preload("res://tests/sim/fixtures/tier_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")

## The tower looks the defense cycles through, as [tower, path].
const ORDER: Array = [
	["sling_post", 0], ["pumpkin_catapult", 1], ["lullaby_bell", 0], ["longbow_loft", 1], ["firework_tower", 0],
	["bakery", 1], ["bramble_cottage", 0], ["scarecrow", 1], ["snow_fort", 0], ["moth_lantern", 1],
]


## Two waves of 120: 70 shellbacks, 30 gatecrashers and 20 flitters, then 100 shellbacks and 20
## gatecrashers. The strength is at its top and the first is the sturdiest of the walkers, so they live
## long enough to crowd the road. Lives are plenty, so the wave plays to its end.
static func crowd_waves() -> Array:
	return [
		{"groups": [Sx.group("shellback", 70, 0, 50), Sx.group("gatecrasher", 30, 0, 150), Sx.group("flitter", 20, 0, 200)]},
		{"groups": [Sx.group("shellback", 100, 0, 50), Sx.group("gatecrasher", 20, 0, 200)]},
	]


static func lives() -> Array[Dictionary]:
	return [{"type": "set_lives", "lives": 1000}]


## The 20 row map, top tier 6, every tower offered. `fill` puts a tower on every spot, at tiers 4 to 6
## in turn. Null when the sim refuses the map.
static func battle(waves: Array = [], fill: bool = true, gold: int = 100000) -> Battle:
	var b: Battle = Tier.battle(Tier.TALL_GRID, waves if not waves.is_empty() else crowd_waves(), 6,
		{"start_gold": gold, "strength": 1000, "gates": 1}, null, lives())
	if b == null or not fill:
		return b
	for i: int in b.level.spots.size():
		var o: Array = ORDER[i % ORDER.size()]
		Tier.build(b, b.level.spots[i], StringName(o[0]), 4 + i % 3, int(o[1]))
	return b
