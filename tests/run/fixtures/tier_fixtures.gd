# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Fixtures for the content tiers (docs/ARCHITECTURE.md 14.8). These build their own tiers on
## the stats of regions 1 to 4 only (Fx.REGIONS_1_TO_4): clones of real towers and creatures
## under the ids the real tiers use, run.json tiers that list them, cards, segments with the
## map features T, X, the slide arrows and the stumps P and Q, and packs that use them. A real region added later
## never reaches these, so they stay as they are. Every fixture here is valid. A test copies
## one with duplicate(true) and breaks one thing.
##
## Tier 1: tower bramble_cottage, creatures mossbud and mistwisp, boss burrowbelly, feature T.
## Tier 2: tower scarecrow, creature gleamer, boss old_hayrick, feature X.
## Tier 3: tower snow_fort, creatures snowroller and yawner, boss snowsnore, features ^v<>.
## Tier 4: tower moth_lantern, creatures blinker and hootling, boss glimmertoad, features PQ.

const Fx: GDScript = preload("res://tests/run/fixtures/run_fixtures.gd")

const TIER_1_TOWER: String = "bramble_cottage"
const TIER_2_TOWER: String = "scarecrow"
const TIER_3_TOWER: String = "snow_fort"
const TIER_4_TOWER: String = "moth_lantern"


static func _clone(item: Dictionary, id: String, name: String) -> Dictionary:
	var out: Dictionary = item.duplicate(true)
	out["id"] = id
	out["name"] = name
	return out


## The real stats plus the stand-in towers and creatures. mutate (optional) takes
## {"towers": Dictionary, "enemies": Dictionary, "rules": Dictionary} as plain values and may change them.
static func catalog(mutate: Callable = Callable()) -> Catalog:
	var towers: Dictionary = Fx.read(Fx.STATS_DIR + "towers.json")
	var enemies: Dictionary = Fx.read(Fx.STATS_DIR + "enemies.json")
	var rules: Dictionary = Fx.read(Fx.STATS_DIR + "rules.json")
	# Only regions 1 to 4 are kept. The stand-ins below take the ids the real tiers use.
	var kept: Array[String] = Fx.REGIONS_1_TO_4
	towers["towers"] = (towers["towers"] as Array).filter(func(item: Dictionary) -> bool: return kept.has(item["id"]))
	enemies["enemies"] = (enemies["enemies"] as Array).filter(func(item: Dictionary) -> bool: return kept.has(item["id"]))
	var sling: Dictionary = {}
	for item: Dictionary in towers["towers"]:
		if item["id"] == "sling_post":
			sling = item
	for pair: Array in [[TIER_1_TOWER, "Bramble Cottage", "bc"], [TIER_2_TOWER, "Scarecrow", "sc"], [TIER_3_TOWER, "Snow Fort", "sf"], [TIER_4_TOWER, "Moth Lantern", "ml"]]:
		var copy: Dictionary = _clone(sling, pair[0], pair[1])
		copy["plural"] = pair[1] + "s"
		for i: int in 2:
			copy["specs"][i]["id"] = "%s_path_%d" % [pair[2], i]
		towers["towers"].append(copy)
	var by_id: Dictionary = {}
	for item: Dictionary in enemies["enemies"]:
		by_id[item["id"]] = item
	var extra: Array = [
		_clone(by_id["scamp"], "mossbud", "Mossbud"),
		_clone(by_id["flitter"], "mistwisp", "Mistwisp"),
		_clone(by_id["pip"], "gleamer", "Gleamer"),
		_clone(by_id["grumblesack"], "burrowbelly", "Burrowbelly"),
		_clone(by_id["ironshell"], "old_hayrick", "Old Hayrick"),
		_clone(by_id["scamp"], "snowroller", "Snowroller"),
		_clone(by_id["pip"], "yawner", "Yawner"),
		_clone(by_id["ironshell"], "snowsnore", "Snowsnore"),
		_clone(by_id["scamp"], "blinker", "Blinker"),
		_clone(by_id["pip"], "hootling", "Hootling"),
		_clone(by_id["ironshell"], "glimmertoad", "Glimmertoad"),
	]
	extra[3]["summon"]["enemy"] = "mistwisp"
	for item: Dictionary in extra:
		enemies["enemies"].append(item)
	var all: Dictionary = {"towers": towers, "enemies": enemies, "rules": rules}
	if mutate.is_valid():
		mutate.call(all)
	var parsed_towers: Variant = JSON.parse_string(JSON.stringify(all["towers"]))
	var parsed_enemies: Variant = JSON.parse_string(JSON.stringify(all["enemies"]))
	var parsed_rules: Variant = JSON.parse_string(JSON.stringify(all["rules"]))
	return Catalog.from_data(parsed_towers, parsed_enemies, parsed_rules)


static func tiers() -> Array:
	return [
		{"level": "r5_l6", "towers": [TIER_1_TOWER], "creatures": ["mossbud", "mistwisp"], "bosses": ["burrowbelly"], "grid": "T"},
		{"level": "r6_l6", "towers": [TIER_2_TOWER], "creatures": ["gleamer"], "bosses": ["old_hayrick"], "grid": "X"},
		{"level": "r7_l6", "towers": [TIER_3_TOWER], "creatures": ["snowroller", "yawner"], "bosses": ["snowsnore"], "grid": "^v<>"},
		{"level": "r8_l6", "towers": [TIER_4_TOWER], "creatures": ["blinker", "hootling"], "bosses": ["glimmertoad"], "grid": "PQ"},
	]


static func run_plan() -> Dictionary:
	var plan: Dictionary = Fx.run_plan()
	plan["tiers"] = tiers()
	return plan


static func _replace_cell(rows: Array, row: int, col: int, ch: String) -> Array:
	var out: Array = rows.duplicate()
	var line: String = out[row]
	out[row] = line.substr(0, col) + ch + line.substr(col + 1)
	return out


## Extra segments, in the file shape: a tier 1 middle with a tunnel, a tier 2 middle with a
## bridge, a tier 3 middle with an ice slide and a tier 4 middle with a pair of stumps. All are
## mid_split with road cells changed, so their ports are its ports, every top and bottom that
## fits it fits them, and the road still leads from entrance to base. The stumps are a pair in
## the middle rows, never neighbors (a stump segment holds one pair).
static func segments() -> Dictionary:
	var split: Array = Fx.SEGMENTS["mid_split"][1]
	return {
		"mid_tunnel": ["middle", _replace_cell(split, 4, 3, "T")],
		"mid_bridge": ["middle", _replace_cell(split, 0, 3, "X")],
		"mid_slide": ["middle", _replace_cell(split, 4, 3, "v")],
		"mid_stumps": ["middle", _replace_cell(_replace_cell(split, 1, 1, "P"), 1, 3, "P")],
	}


## The fixture index order with the four tier segments in the middle of it.
static func index_order() -> Array:
	var out: Array = Fx.INDEX_ORDER.duplicate()
	out.insert(out.find("mid_split") + 1, "mid_tunnel")
	out.insert(out.find("mid_bend") + 1, "mid_bridge")
	out.insert(out.find("mid_side") + 1, "mid_slide")
	out.insert(out.find("mid_merge") + 1, "mid_stumps")
	return out


static func _pack(files: Dictionary, id: String) -> Dictionary:
	for item: Variant in files["segments/packs.json"]["packs"]:
		if (item as Dictionary)["id"] == id:
			return item
	return {}


## Packs that use the stand-ins, put first in the file: a tier 1 pack for band 2, a tier 2 pack
## and a Snowroller pack for band 3, a Yawner pack for band 4, a Blinker pack for bands 3 and 4, a
## Hootling pack for band 5, and a band 6 pack for each new boss.
static func packs() -> Dictionary:
	var base: Dictionary = Fx.packs()
	var files: Dictionary = {"segments/packs.json": base}
	var made: Array = []
	var one: Dictionary = (_pack(files, "band2_pack0")).duplicate(true)
	one["id"] = "band2_mossbud"
	one["waves"][1]["groups"][0]["enemy"] = "mossbud"
	made.append(one)
	var two: Dictionary = (_pack(files, "band3_pack0")).duplicate(true)
	two["id"] = "band3_gleamer"
	two["waves"][1]["groups"][0]["enemy"] = "gleamer"
	made.append(two)
	var burrow: Dictionary = (_pack(files, "band6_pack0")).duplicate(true)
	burrow["id"] = "band6_burrowbelly"
	burrow["boss"] = "burrowbelly"
	burrow["waves"][2]["groups"][0]["enemy"] = "burrowbelly"
	made.append(burrow)
	var hayrick: Dictionary = (_pack(files, "band6_pack1")).duplicate(true)
	hayrick["id"] = "band6_hayrick"
	hayrick["boss"] = "old_hayrick"
	hayrick["waves"][2]["groups"][0]["enemy"] = "old_hayrick"
	made.append(hayrick)
	var roller: Dictionary = (_pack(files, "band3_pack1")).duplicate(true)
	roller["id"] = "band3_snowroller"
	roller["waves"][1]["groups"][0]["enemy"] = "snowroller"
	made.append(roller)
	var yawner: Dictionary = (_pack(files, "band4_pack0")).duplicate(true)
	yawner["id"] = "band4_yawner"
	yawner["waves"][1]["groups"][0]["enemy"] = "yawner"
	made.append(yawner)
	var snore: Dictionary = (_pack(files, "band6_pack2")).duplicate(true)
	snore["id"] = "band6_snowsnore"
	snore["boss"] = "snowsnore"
	snore["waves"][2]["groups"][0]["enemy"] = "snowsnore"
	made.append(snore)
	var blink3: Dictionary = (_pack(files, "band3_pack2")).duplicate(true)
	blink3["id"] = "band3_blinker"
	blink3["waves"][1]["groups"][0]["enemy"] = "blinker"
	made.append(blink3)
	var blink4: Dictionary = (_pack(files, "band4_pack1")).duplicate(true)
	blink4["id"] = "band4_blinker"
	blink4["waves"][1]["groups"][0]["enemy"] = "blinker"
	made.append(blink4)
	var hoot: Dictionary = (_pack(files, "band5_pack0")).duplicate(true)
	hoot["id"] = "band5_hootling"
	hoot["waves"][1]["groups"][0]["enemy"] = "hootling"
	made.append(hoot)
	var glimmer: Dictionary = (_pack(files, "band6_pack3")).duplicate(true)
	glimmer["id"] = "band6_glimmertoad"
	glimmer["boss"] = "glimmertoad"
	glimmer["waves"][2]["groups"][0]["enemy"] = "glimmertoad"
	made.append(glimmer)
	var all: Array = made.duplicate()
	all.append_array(base["packs"])
	return {"format": 1, "packs": all}


static func cards() -> Dictionary:
	var out: Dictionary = Fx.cards()
	var list: Array = out["cards"]
	# Between the fixture's own cards, so file order is tested too.
	list.insert(1, Fx.tower_card(TIER_1_TOWER, "Bramble Cottage"))
	list.insert(3, Fx.tower_card(TIER_2_TOWER, "Scarecrow"))
	list.insert(7, {"id": "thorn_tips", "kind": "perk", "tower": TIER_1_TOWER, "name": "Thorn Tips",
		"text": "Bramble Cottages deal 2 more damage.", "once": true, "unlock": {},
		"effects": [{"type": "tower_add", "tower": TIER_1_TOWER, "stat": "damage", "amount": 2}]})
	list.insert(8, {"id": "straw_hats", "kind": "perk", "tower": TIER_2_TOWER, "name": "Straw Hats",
		"text": "Scarecrows reach further.", "once": true, "unlock": {"counter": "stars", "at": 10},
		"effects": [{"type": "tower_add", "tower": TIER_2_TOWER, "stat": "reach", "amount": 50},
			{"type": "tower_add", "tower": TIER_2_TOWER, "stat": "damage", "amount": -1}]})
	list.insert(5, Fx.tower_card(TIER_3_TOWER, "Snow Fort"))
	list.insert(12, {"id": "packed_snow", "kind": "perk", "tower": TIER_3_TOWER, "name": "Packed Snow",
		"text": "Snow Forts deal 4 more damage.", "once": true, "unlock": {},
		"effects": [{"type": "tower_add", "tower": TIER_3_TOWER, "stat": "damage", "amount": 4}]})
	list.insert(7, Fx.tower_card(TIER_4_TOWER, "Moth Lantern"))
	list.insert(15, {"id": "bright_wick", "kind": "perk", "tower": TIER_4_TOWER, "name": "Bright Wick",
		"text": "Moth Lanterns reach 1 tile further.", "once": true, "unlock": {},
		"effects": [{"type": "tower_add", "tower": TIER_4_TOWER, "stat": "reach", "amount": 100}]})
	return out


## All parsed files after a trip through the JSON parser, with the tiers.
static func files() -> Dictionary:
	var out: Dictionary = {
		"runs/run.json": run_plan(), "cards/cards.json": cards(),
		"segments/index.json": {"format": 1, "segments": index_order()},
		"segments/packs.json": packs(),
	}
	var extra: Dictionary = segments()
	for id: String in index_order():
		if extra.has(id):
			var item: Array = extra[id]
			out["segments/%s.json" % id] = {"format": 1, "id": id, "kind": item[0], "grid": (item[1] as Array).duplicate()}
		else:
			out["segments/%s.json" % id] = Fx.segment(id)
	var parsed: Dictionary = {}
	for key: String in out.keys():
		parsed[key] = JSON.parse_string(JSON.stringify(out[key]))
	return parsed


static func run_data() -> RunData:
	return RunData.from_data(files(), catalog())


## Puts the packs the real tier 5 needs into parsed fixture files (E9.1): a band 3 pack with the
## Gnawler and a band 6 pack for Rumblefoot. For tests that pair the real run.json, which lists
## tier 5, with fixture segments and packs. The real catalog knows both creatures.
static func add_tier_5_packs(parsed: Dictionary) -> void:
	var packs: Array = parsed["segments/packs.json"]["packs"]
	var chew: Dictionary = (_find_pack(packs, "band3_pack0")).duplicate(true)
	chew["id"] = "band3_gnawler"
	chew["waves"][1]["groups"][0]["enemy"] = "gnawler"
	packs.insert(0, chew)
	var rumble: Dictionary = (_find_pack(packs, "band6_pack0")).duplicate(true)
	rumble["id"] = "band6_rumblefoot"
	rumble["boss"] = "rumblefoot"
	rumble["waves"][2]["groups"][0]["enemy"] = "rumblefoot"
	packs.insert(1, rumble)


## Puts the packs the real tier 6 needs into parsed fixture files (E10.1c): a band 3 pack with the
## Lobber and the Leafcloak and a band 6 pack for Cragback. Call it after add_tier_5_packs. For tests
## that pair the real run.json, which lists tier 6, with fixture segments and packs.
static func add_tier_6_packs(parsed: Dictionary) -> void:
	var packs: Array = parsed["segments/packs.json"]["packs"]
	var throw: Dictionary = (_find_pack(packs, "band3_pack0")).duplicate(true)
	throw["id"] = "band3_lobber"
	throw["waves"][1]["groups"][0]["enemy"] = "lobber"
	throw["waves"][2]["groups"][0]["enemy"] = "leafcloak"
	packs.insert(2, throw)
	var crag: Dictionary = (_find_pack(packs, "band6_pack0")).duplicate(true)
	crag["id"] = "band6_cragback"
	crag["boss"] = "cragback"
	crag["waves"][2]["groups"][0]["enemy"] = "cragback"
	packs.insert(3, crag)


## Puts the packs the real tier 7 needs into parsed fixture files (E11.1c): band 4 packs with the
## Potlid and the Wobbler and a band 6 pack for Kettlehump. Call it after add_tier_6_packs. For
## tests that pair the real run.json, which lists tier 7, with fixture segments and packs.
static func add_tier_7_packs(parsed: Dictionary) -> void:
	var packs: Array = parsed["segments/packs.json"]["packs"]
	var lid: Dictionary = (_find_pack(packs, "band4_pack0")).duplicate(true)
	lid["id"] = "band4_potlid"
	lid["waves"][1]["groups"][0]["enemy"] = "potlid"
	packs.insert(4, lid)
	var wob: Dictionary = (_find_pack(packs, "band4_pack1")).duplicate(true)
	wob["id"] = "band4_wobbler"
	wob["waves"][1]["groups"][0]["enemy"] = "wobbler"
	packs.insert(5, wob)
	var kettle: Dictionary = (_find_pack(packs, "band6_pack0")).duplicate(true)
	kettle["id"] = "band6_kettlehump"
	kettle["boss"] = "kettlehump"
	kettle["waves"][2]["groups"][0]["enemy"] = "kettlehump"
	packs.insert(6, kettle)


## Puts the packs the real tier 8 needs into parsed fixture files (E12.1c): band 3 packs with the
## Pickpocket and the Popthorn (EXPANSION2 11.3: a band 2 creature first shows in a band 3 pack), a
## band 4 pack with the Drumkin and a band 6 pack for Boomtum. Call it after add_tier_7_packs. For
## tests that pair the real run.json, which lists tier 8, with fixture segments and packs.
static func add_tier_8_packs(parsed: Dictionary) -> void:
	var packs: Array = parsed["segments/packs.json"]["packs"]
	var pick: Dictionary = (_find_pack(packs, "band3_pack0")).duplicate(true)
	pick["id"] = "band3_pickpocket"
	pick["waves"][1]["groups"][0]["enemy"] = "pickpocket"
	packs.insert(7, pick)
	var thorn: Dictionary = (_find_pack(packs, "band3_pack1")).duplicate(true)
	thorn["id"] = "band3_popthorn"
	thorn["waves"][1]["groups"][0]["enemy"] = "popthorn"
	packs.insert(8, thorn)
	var drum: Dictionary = (_find_pack(packs, "band4_pack0")).duplicate(true)
	drum["id"] = "band4_drumkin"
	drum["waves"][1]["groups"][0]["enemy"] = "drumkin"
	packs.insert(9, drum)
	var boom: Dictionary = (_find_pack(packs, "band6_pack0")).duplicate(true)
	boom["id"] = "band6_boomtum"
	boom["boss"] = "boomtum"
	boom["waves"][2]["groups"][0]["enemy"] = "boomtum"
	packs.insert(10, boom)


## Puts the packs the real tier 9 needs into parsed fixture files (E13.1c): a band 3 pack with the
## Stiltwalker and a band 6 pack for Highstep. Call it after add_tier_8_packs. For tests that pair
## the real run.json, which lists tier 9, with fixture segments and packs.
static func add_tier_9_packs(parsed: Dictionary) -> void:
	var packs: Array = parsed["segments/packs.json"]["packs"]
	var stilt: Dictionary = (_find_pack(packs, "band3_pack0")).duplicate(true)
	stilt["id"] = "band3_stiltwalker"
	stilt["waves"][1]["groups"][0]["enemy"] = "stiltwalker"
	packs.insert(11, stilt)
	var high: Dictionary = (_find_pack(packs, "band6_pack0")).duplicate(true)
	high["id"] = "band6_highstep"
	high["boss"] = "highstep"
	high["waves"][2]["groups"][0]["enemy"] = "highstep"
	packs.insert(12, high)


## Puts the packs the real tier 10 needs into parsed fixture files (E14.1c): band 3 packs with the
## Dropper and the Dartling (EXPANSION2 11.3: a band 2 creature first shows in a band 3 pack) and a
## band 6 pack for Squallwing. Call it after add_tier_9_packs. For tests that pair the real
## run.json, which lists tier 10, with fixture segments and packs.
static func add_tier_10_packs(parsed: Dictionary) -> void:
	var packs: Array = parsed["segments/packs.json"]["packs"]
	var drop: Dictionary = (_find_pack(packs, "band3_pack0")).duplicate(true)
	drop["id"] = "band3_dropper"
	drop["waves"][1]["groups"][0]["enemy"] = "dropper"
	packs.insert(13, drop)
	var dart: Dictionary = (_find_pack(packs, "band3_pack1")).duplicate(true)
	dart["id"] = "band3_dartling"
	dart["waves"][1]["groups"][0]["enemy"] = "dartling"
	packs.insert(14, dart)
	var squall: Dictionary = (_find_pack(packs, "band6_pack0")).duplicate(true)
	squall["id"] = "band6_squallwing"
	squall["boss"] = "squallwing"
	squall["waves"][2]["groups"][0]["enemy"] = "squallwing"
	packs.insert(15, squall)


## Puts the packs the real tier 11 needs into parsed fixture files (E15.1c): a band 3 pack with the
## Slippet, a band 4 pack with Goldnose and a band 6 pack for Grabblepaws. Call it after
## add_tier_10_packs. For tests that pair the real run.json, which lists tier 11, with fixture
## segments and packs.
static func add_tier_11_packs(parsed: Dictionary) -> void:
	var packs: Array = parsed["segments/packs.json"]["packs"]
	var slip: Dictionary = (_find_pack(packs, "band3_pack0")).duplicate(true)
	slip["id"] = "band3_slippet"
	slip["waves"][1]["groups"][0]["enemy"] = "slippet"
	packs.insert(16, slip)
	var gold: Dictionary = (_find_pack(packs, "band4_pack0")).duplicate(true)
	gold["id"] = "band4_goldnose"
	gold["waves"][1]["groups"][0]["enemy"] = "goldnose"
	packs.insert(17, gold)
	var grab: Dictionary = (_find_pack(packs, "band6_pack0")).duplicate(true)
	grab["id"] = "band6_grabblepaws"
	grab["boss"] = "grabblepaws"
	grab["waves"][2]["groups"][0]["enemy"] = "grabblepaws"
	packs.insert(18, grab)


## Puts the packs the real tier 12 needs into parsed fixture files (E16.1c): a band 4 pack with the
## Fluffle and a band 6 pack for Old Midnight. Call it after add_tier_11_packs. For tests that pair
## the real run.json, which lists tier 12, with fixture segments and packs.
static func add_tier_12_packs(parsed: Dictionary) -> void:
	var packs: Array = parsed["segments/packs.json"]["packs"]
	var fluff: Dictionary = (_find_pack(packs, "band4_pack0")).duplicate(true)
	fluff["id"] = "band4_fluffle"
	fluff["waves"][1]["groups"][0]["enemy"] = "fluffle"
	packs.insert(19, fluff)
	var midnight: Dictionary = (_find_pack(packs, "band6_pack0")).duplicate(true)
	midnight["id"] = "band6_old_midnight"
	midnight["boss"] = "old_midnight"
	midnight["waves"][2]["groups"][0]["enemy"] = "old_midnight"
	packs.insert(20, midnight)


static func _find_pack(packs: Array, id: String) -> Dictionary:
	for item: Variant in packs:
		if (item as Dictionary)["id"] == id:
			return item
	return {}
