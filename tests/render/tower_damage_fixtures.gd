# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Battles with tower damage for the render checks (docs/ARCHITECTURE.md 15.5, 15.13). They play on the
## sim's damage fixture (tests/sim/fixtures/damage_fixtures.gd): its test creatures bite, grab and
## stomp, because no real creature does yet. Nothing here is the game's own code.

const Dx: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")
const Tier: GDScript = preload("res://tests/sim/fixtures/tier_fixtures.gd")
const Sx: GDScript = preload("res://tests/sim/fixtures/sim_fixtures.gd")

## Four spots beside the road of Dx.PICK_GRID that a creature at its entrance reaches (1.41 and 2.24
## tiles), and the two far ones.
const NEAR: Array[Vector2i] = [Vector2i(2, 1), Vector2i(4, 1)]
const FAR: Array[Vector2i] = [Vector2i(1, 1), Vector2i(5, 1)]


## The towers of regions 9 to 11 that data/stats/ does not have yet (E9.1 to E11.1). Each is a copy of the Sling
## Post under the real id, so the sim can hold it and the view draws its own look.
const COPIED_TOWERS: Array[String] = ["firefly_jar", "tinkers_shed", "lighthouse", "gingerbread_house", "woodpecker_post", "nettle_hut"]


## Adds a Sling Post copy under each id of COPIED_TOWERS that `towers` does not have yet. A real tower
## of that id (region 9 on) is left as the data gives it, so a copy never doubles an id.
static func add_copied_towers(towers: Array) -> void:
	var have: Dictionary = {}
	for t: Dictionary in towers:
		have[t["id"]] = true
	for id: String in COPIED_TOWERS:
		if have.has(id):
			continue
		for t: Dictionary in towers:
			if t["id"] == "sling_post":
				var copy: Dictionary = t.duplicate(true)
				copy["id"] = id
				copy["name"] = id.capitalize()
				copy["plural"] = id.capitalize() + "s"
				for spec: Dictionary in copy["specs"]:
					spec["id"] = "%s_%s" % [id, spec["id"]]
					spec["name"] = "Path %s" % (spec["id"] as String).right(1)
				towers.append(copy)
				break


## The damage fixture's catalog with the towers of COPIED_TOWERS and two creatures that throw: the Lobber and
## Cragback (a boss), copies of the test biter with a reach of 4 and 5 tiles. They replace the real ones, so
## the checks keep their own numbers.
static func catalog() -> Catalog:
	var files: Array = Dx.stats_files()
	add_copied_towers(files[0]["towers"])
	var enemies: Array = files[1]["enemies"]
	for i: int in range(enemies.size() - 1, -1, -1):
		if (enemies[i] as Dictionary)["id"] in ["lobber", "cragback"]:
			enemies.remove_at(i)
	for item: Dictionary in enemies.duplicate():
		if item["id"] == "test_biter":
			for id: String in ["lobber", "cragback"]:
				var thrower: Dictionary = item.duplicate(true)
				thrower["id"] = id
				thrower["name"] = id.capitalize()
				thrower["health"] = 100000
				thrower["tower_attack"]["reach"] = 400 if id == "lobber" else 500
				if id == "cragback":
					thrower["boss"] = true
					thrower["lives"] = 20
				enemies.append(thrower)
			break
	return Catalog.from_data(files[0], files[1], files[2])


## The small map with a Lullaby Bell on each of the four spots near the entrance (a bell never shoots, so
## the biter lives to bite) and one wave of `count` creatures of `enemy`.
static func small(enemy: String, count: int = 1) -> Battle:
	var b: Battle = Dx.battle(Dx.PICK_GRID, Dx.wave_of(enemy, count), {}, catalog())
	assert(b != null)
	for cell: Vector2i in NEAR + FAR:
		assert(b.place_tower(cell, &"lullaby_bell") == Battle.DONE)
	return b


## The 20 row map with tower damage and a tower on every spot (tiers 4 to 6 in turn), then three
## quarters of them hurt: every fourth at full health, then 70, 30 and knocked out. Two waves, the first with
## `stompers` test stompers that stand at the entrance and strike every tower within 2.5 of them,
## then a crowd (at most 120 creatures a wave).
static func tall(stompers: int = 4) -> Battle:
	var first: Array = [Sx.group("shellback", 60, 0, 50), Sx.group("gatecrasher", 30, 0, 150), Sx.group("flitter", 20, 0, 200)]
	if stompers > 0:
		first.append(Sx.group("test_stomper", stompers, 0, 2000))
	var second: Array = [Sx.group("shellback", 100, 0, 50), Sx.group("gatecrasher", 20, 0, 200)]
	var waves: Array = [{"groups": first}, {"groups": second}]
	var lives: Array[Dictionary] = [{"type": "set_lives", "lives": 1000}]
	var b: Battle = Dx.battle(Tier.TALL_GRID, waves, {"strength": 1000, "gates": 1}, null, false, lives)
	if b == null:
		return null
	var order: Array = [["sling_post", 0], ["pumpkin_catapult", 1], ["lullaby_bell", 0], ["bakery", 1], ["bramble_cottage", 0], ["snow_fort", 0]]
	for i: int in b.level.spots.size():
		var o: Array = order[i % order.size()]
		Tier.build(b, b.level.spots[i], StringName(o[0]), 4 + i % 3, int(o[1]))
	hurt(b)
	return b


## Every fourth tower is hurt in turn: full, 70, 30 and knocked out.
static func hurt(b: Battle) -> void:
	for i: int in b.towers.size():
		var t: TowerState = b.towers[i]
		var most: int = t.stats.health
		match i % 4:
			1:
				t.health = most * 7 / 10
			2:
				t.health = most * 3 / 10
			3:
				t.health = 0
				t.knocked_out = true
