# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Fixtures for the second expansion's bots (task B8). The real files hold no data for regions 9 to 16 yet (E9.1 to E16.1), so the bots prove tiers 4
## to 6, tall maps, tower damage, the score and the Advanced run on test data. Nothing here is in data/ and nothing is exported with the game.
##
## Levels (`fixture=b8` on run.gd, summary.gd and the other level tools). The ids read as region 9 for the bots:
##   r9_fx1  top tier 4, no tower damage: the map and waves of 5-3. Tiers 4 and no more.
##   r9_fx2  top tier 5, tower damage: the map of 6-4 with Gnawlers in some waves.
##   r9_fx3  top tier 6, tower damage, a 20 row map with 32 spots (the sim engineer's tall fixture map) and ten waves with Gnawlers, a
##           Goldnose and a Rumblefoot.
##   r9_fx4  top tier 6, tower damage, 13 rows: the map of 8-6 with its waves and some Gnawlers.
## Their towers are the real ten with the tier fixture's tiers 4 to 6 (every tower; the sim engineer's own fixture leaves the Longbow Loft at 3, here it
## has six) and health (every tower; here the Firework Tower has it too), so a plain recipe can use all of them. The numbers are the tier fixture's
## placeholders (PRICE 125, 150, 200 percent; main number 145, 190, 250 percent) and the creatures' numbers are EXPANSION2 5.2's (Gnawler: bite 5,
## reach 1.5, every 2.0 s, the nearest; Goldnose: bite 10, reach 2.0, every 2.0 s, the most costly; Rumblefoot: stomp 20, reach 1.5, every 5.0 s,
## every tower in reach), so what a bot spends on repairs is a first picture and not a measure. They are not tuned.
##
## The Advanced run (`fixture=adv` on runs.gd, `adv_game()`): the real run files with the four real content tiers and eight more (5 to 12) made of
## stand-ins (a tower, a creature, a boss and a band 6 pack each, a tower card and a perk), a Gnawler pack of band 3 at tier 5 (every Advanced
## run has tower damage, ARCHITECTURE 15.24), and run.json's `advanced` block (PROGRESSION 3.3: 150 percent strength, 450 gold, offered for 3600 s).

const Tf: GDScript = preload("res://tests/sim/fixtures/tier_fixtures.gd")
const Df: GDScript = preload("res://tests/sim/fixtures/damage_fixtures.gd")

const LEVEL_IDS: Array[StringName] = [&"r9_fx1", &"r9_fx2", &"r9_fx3", &"r9_fx4"]
## The campaign level each fixture level copies its map and waves from.
const SOURCE: Dictionary = {&"r9_fx1": &"r5_l3", &"r9_fx2": &"r6_l4", &"r9_fx4": &"r8_l6"}
const TOP_TIERS: Dictionary = {&"r9_fx1": 4, &"r9_fx2": 5, &"r9_fx3": 6, &"r9_fx4": 6}
## Starting gold: the tiers cost more than the real levels pay, so the plain recipe has the gold to reach the top tier.
const GOLD: Dictionary = {&"r9_fx1": 3000, &"r9_fx2": 7000, &"r9_fx3": 60000, &"r9_fx4": 12000}
const DAMAGE: Dictionary = {&"r9_fx1": false, &"r9_fx2": true, &"r9_fx3": true, &"r9_fx4": true}

## The stand-in creatures that hurt towers (EXPANSION2 5.2). Ids start with fx_, so they never meet a real id.
const GNAWLER: String = "fx_gnawler"
const GOLDNOSE: String = "fx_goldnose"
const RUMBLEFOOT: String = "fx_rumblefoot"

## Advanced fixture: one stand-in tower, creature and boss for each content tier from 5 to 12 (regions 9 to 16).
const FIRST_ADV_TIER: int = 5
const LAST_ADV_TIER: int = 12


# The level fixture's catalog.

## [towers, enemies, rules] parsed: the real files, six tiers and health on every tower, and the three attacking creatures.
static func stats_files(with_hurt: bool = true) -> Array:
	var files: Array = Tf.stats_files()
	for tower: Dictionary in files[0]["towers"]:
		for spec: Dictionary in tower["specs"]:
			if not spec.has("high_tiers"):
				spec["high_tiers"] = [Tf.high_block(spec, 0), Tf.high_block(spec, 1), Tf.high_block(spec, 2)]
		Df._add_health(tower)
	var by_id: Dictionary = {}
	for item: Dictionary in files[1]["enemies"]:
		by_id[item["id"]] = item
	var made: Array = [
		_creature(by_id["scamp"], GNAWLER, "Gnawler", {"damage": 5, "reach": 150, "every_ms": 2000, "pick": "nearest"}),
		_creature(by_id["shellback"], GOLDNOSE, "Goldnose", {"damage": 10, "reach": 200, "every_ms": 2000, "pick": "costly"}),
		_creature(by_id["ironshell"], RUMBLEFOOT, "Rumblefoot", {"damage": 20, "reach": 150, "every_ms": 5000, "pick": "all"}),
	]
	if with_hurt:
		(files[1]["enemies"] as Array).append_array(made)
	return files


static func _creature(source: Dictionary, id: String, name: String, attack: Dictionary) -> Dictionary:
	var out: Dictionary = source.duplicate(true)
	out["id"] = id
	out["name"] = name
	out["tower_attack"] = attack
	return out


static func catalog() -> Catalog:
	var files: Array = stats_files()
	var made: Catalog = Catalog.from_data(files[0], files[1], files[2])
	if made == null:
		printerr("the b8 fixture catalog is refused")
	return made


# The level fixtures.

## Wave rows of the tall map: ten waves for one entrance, from the Scamp to a Rumblefoot. Strength rises from 100 to 220 (the boss wave 70).
static func _tall_waves() -> Array:
	var spec: Array = [
		[["scamp", 10, 1000]],
		[["pip", 24, 150], ["flitter", 4, 600]],
		[["scamp", 8, 1000], [GNAWLER, 6, 1400]],
		[["skitter", 12, 600], [GNAWLER, 6, 1200]],
		[["shellback", 5, 1400], [GOLDNOSE, 2, 2500]],
		[["pip", 30, 150], [GNAWLER, 8, 1000], ["flitter", 6, 500]],
		[["bubbler", 8, 800], [GOLDNOSE, 3, 2000], [GNAWLER, 8, 900]],
		[["mender", 3, 1500], ["shellback", 6, 1300], [GNAWLER, 10, 900]],
		[["gatecrasher", 3, 3000], [GOLDNOSE, 4, 1800], ["scamp", 14, 700]],
		[[RUMBLEFOOT, 1, 1000], [GNAWLER, 10, 900], ["flitter", 6, 500]],
	]
	var waves: Array = []
	for k: int in spec.size():
		var groups: Array = []
		var at: int = 0
		for row: Array in spec[k]:
			groups.append({"enemy": String(row[0]), "count": int(row[1]), "entrance": 1, "at_ms": at, "every_ms": int(row[2])})
			at += 3000
		waves.append({"strength": 70 if k == spec.size() - 1 else 100 + 13 * k, "groups": groups})
	return waves


## One fixture level as plain data. The 13 row fixtures copy a campaign level (`base`) and swap a few of its Scamps for Gnawlers in the
## waves from the second on, so the damage rules have something to do. `cat` is the fixture catalog.
static func level_data(id: StringName, base: LevelData, cat: Catalog) -> Dictionary:
	var data: Dictionary
	if id == &"r9_fx3":
		data = {"format": 1, "id": "r9_fx3", "name": "Fixture r9_fx3", "grid": Tf.TALL_GRID.duplicate(), "start_gold": 60000, "gates": 1,
			"strength": 100, "star3": {"kind": "no_lives_lost"}, "waves": _tall_waves()}
	else:
		data = base.to_data()
		data["id"] = String(id)
		data["name"] = "Fixture %s" % String(id)
		data["star3"] = {"kind": "no_lives_lost"}
		for key: String in ["twist", "hint"]:
			data.erase(key)
		if DAMAGE[id]:
			var swaps: int = 0
			for k: int in range(1, (data["waves"] as Array).size()):
				for group: Dictionary in data["waves"][k]["groups"]:
					if group["enemy"] == "scamp" and swaps < 6:
						group["enemy"] = GNAWLER
						swaps += 1
	if id == &"r9_fx3":                                     # the tall map offers every tower; the others keep the towers of the level they copy
		var towers: Array = []
		for tower: StringName in cat.tower_ids():
			towers.append(String(tower))
		data["towers"] = towers
	if id != &"r9_fx3":
		data["start_gold"] = int(GOLD[id])
	data["top_tier"] = int(TOP_TIERS[id])
	if bool(DAMAGE[id]):
		data["tower_damage"] = true
	return data


## A fixture level against `cat`, or null with the problems printed (a bug in the fixture).
static func level(id: StringName, base: LevelData, cat: Catalog) -> LevelData:
	var data: Dictionary = JSON.parse_string(JSON.stringify(level_data(id, base, cat)))
	var made: LevelData = LevelData.from_data(data, cat)
	if made == null:
		printerr("b8 fixture level %s is refused: %s" % [id, ", ".join(LevelData.check(data, cat))])
	return made


## The bundled game with the fixture catalog and the fixture levels added. Null with a message when a fixture is refused.
static func game() -> GameData:
	var base: GameData = GameData.load_from("res://data")
	if not base.problems.is_empty():
		printerr("data problems: %s" % ", ".join(base.problems))
		return null
	var cat: Catalog = catalog()
	if cat == null:
		return null
	base.catalog = cat
	for id: StringName in LEVEL_IDS:
		var copy_of: LevelData = base.levels.get(SOURCE.get(id, &""), null)
		var made: LevelData = level(id, copy_of, cat)
		if made == null:
			return null
		base.levels[id] = made
	return base


# The Advanced run fixture.

static func _tier_ids(tier: int) -> Array[String]:
	return ["fx_tower_%d" % tier, "fx_creature_%d" % tier, "fx_boss_%d" % tier]


## The catalog for the Advanced fixture: the level fixture's, and for each tier from 5 to 12 a tower (a Sling Post clone), a creature (a Scamp
## clone) and a boss (an Ironshell clone). Tier 5's creature is the Gnawler.
static func adv_catalog() -> Catalog:
	var files: Array = stats_files(false)                   # the run files' own stand-ins below are the only creatures that hurt towers
	var towers: Array = files[0]["towers"]
	var enemies: Array = files[1]["enemies"]
	var sling: Dictionary = {}
	var scamp: Dictionary = {}
	var iron: Dictionary = {}
	for item: Dictionary in towers:
		if item["id"] == "sling_post":
			sling = item
	for item: Dictionary in enemies:
		if item["id"] == "scamp":
			scamp = item
		elif item["id"] == "ironshell":
			iron = item
	for tier: int in range(FIRST_ADV_TIER, LAST_ADV_TIER + 1):
		var ids: Array[String] = _tier_ids(tier)
		var tower: Dictionary = sling.duplicate(true)
		tower["id"] = ids[0]
		tower["name"] = "Fixture Tower %d" % tier
		tower["plural"] = "Fixture Towers %d" % tier
		for i: int in 2:
			tower["specs"][i]["id"] = "fx%d_path_%d" % [tier, i]
		towers.append(tower)
		var creature: Dictionary = scamp.duplicate(true)
		creature["id"] = ids[1]
		creature["name"] = "Fixture Creature %d" % tier
		if tier == FIRST_ADV_TIER:
			creature["tower_attack"] = {"damage": 5, "reach": 150, "every_ms": 2000, "pick": "nearest"}
		enemies.append(creature)
		var boss: Dictionary = iron.duplicate(true)
		boss["id"] = ids[2]
		boss["name"] = "Fixture Boss %d" % tier
		if tier == FIRST_ADV_TIER:
			boss["tower_attack"] = {"damage": 20, "reach": 150, "every_ms": 5000, "pick": "all"}
		enemies.append(boss)
	var made: Catalog = Catalog.from_data(files[0], files[1], files[2])
	if made == null:
		printerr("the b8 Advanced fixture catalog is refused")
	return made


static func _read(relative: String, cap: int) -> Variant:
	var got: Dictionary = JsonFile.read("res://data".path_join(relative), cap)
	if got["status"] != JsonFile.OK_STATUS:
		return {}
	return got["data"]


## The real run files with content tiers 5 to 12 added, the `advanced` block, the tower cards and perks, and the packs of the stand-ins.
static func adv_files() -> Dictionary:
	var files: Dictionary = {}
	files[GameData.RUN_FILE] = _read(GameData.RUN_FILE, GameData.RUN_CAP)
	files[GameData.CARDS_FILE] = _read(GameData.CARDS_FILE, GameData.CARDS_CAP)
	files[GameData.INDEX_FILE] = _read(GameData.INDEX_FILE, GameData.INDEX_CAP)
	files[GameData.PACKS_FILE] = _read(GameData.PACKS_FILE, GameData.PACKS_CAP)
	for id: Variant in files[GameData.INDEX_FILE]["segments"]:
		var path: String = "%s/%s.json" % [GameData.SEGMENT_DIR, id]
		files[path] = _read(path, GameData.SEGMENT_CAP)
	var run: Dictionary = files[GameData.RUN_FILE]
	var cards: Array = files[GameData.CARDS_FILE]["cards"]
	var packs: Array = files[GameData.PACKS_FILE]["packs"]
	var real: Array = packs.duplicate(true)
	for tier: int in range(FIRST_ADV_TIER, LAST_ADV_TIER + 1):
		var ids: Array[String] = _tier_ids(tier)
		(run["tiers"] as Array).append({"level": "r%d_l6" % (tier + 4), "towers": [ids[0]], "creatures": [ids[1]], "bosses": [ids[2]], "grid": ""})
		cards.append({"id": "tower_" + ids[0], "kind": "tower", "tower": ids[0], "name": "Fixture Tower %d" % tier,
			"text": "You can build Fixture Towers %d for the rest of the run." % tier, "once": true, "unlock": {},
			"effects": [{"type": "add_tower", "tower": ids[0]}]})
		cards.append({"id": "perk_" + ids[0], "kind": "perk", "tower": ids[0], "name": "Fixture Perk %d" % tier,
			"text": "Fixture Towers %d deal 3 more damage." % tier, "once": true, "unlock": {},
			"effects": [{"type": "tower_add", "tower": ids[0], "stat": "damage", "amount": 3}]})
		# A band 2 or 3 pack with one group's creature swapped for the tier's creature, and a band 6 pack for the boss.
		var band: int = 3 if tier == FIRST_ADV_TIER else 2
		packs.insert(0, _swapped(real, band, "fx_pack_%d" % tier, ids[1]))
		var boss_pack: Dictionary = _swapped(real, 6, "fx_boss_pack_%d" % tier, ids[2])
		boss_pack["boss"] = ids[2]
		packs.insert(0, boss_pack)
	run["advanced"] = {"level": "r9_l6", "window_s": 3600, "slack_s": 600, "min_waves": 3, "strength_pct": 150, "start_gold": 450}
	return files


## A copy of the first real pack of `band` with its id changed and one group's creature (a boss for band 6) swapped for `enemy`.
static func _swapped(real: Array, band: int, id: String, enemy: String) -> Dictionary:
	var source: Dictionary = {}
	for pack: Dictionary in real:
		if int(pack["band"]) == band:
			source = pack
			break
	var out: Dictionary = source.duplicate(true)
	out["id"] = id
	if band == 6:
		for group: Dictionary in out["waves"][2]["groups"]:
			if group["enemy"] == String(source["boss"]):
				group["enemy"] = enemy
	else:
		(out["waves"][1]["groups"][0] as Dictionary)["enemy"] = enemy
	return out


## Tier 5's Gnawler pack: band 3 only needs one group swapped for the Gnawler to hurt towers there (every Advanced run of tier 5 or more
## draws its band 3 pack among packs that hurt towers).
static func adv_run_data(cat: Catalog) -> RunData:
	var files: Dictionary = JSON.parse_string(JSON.stringify(adv_files()))
	var made: RunData = RunData.from_data(files, cat)
	if made == null:
		printerr("b8 Advanced run data is refused: %s" % ", ".join(RunData.check(files, cat)))
	return made


## The bundled game with the Advanced fixture's catalog and run data. Null with a message when a fixture is refused.
static func adv_game() -> GameData:
	var base: GameData = GameData.load_from("res://data")
	if not base.problems.is_empty():
		printerr("data problems: %s" % ", ".join(base.problems))
		return null
	var cat: Catalog = adv_catalog()
	if cat == null:
		return null
	var run: RunData = adv_run_data(cat)
	if run == null:
		return null
	base.catalog = cat
	base.run = run
	return base
