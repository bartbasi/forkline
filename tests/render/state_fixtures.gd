# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends RefCounted
## Sim state that the sim may not hold yet, for the render checks. S17 and S18 add `build` to towers and
## `sting_ticks`, `pecks` and `lent` to creatures (docs/ARCHITECTURE.md 15.22). Until they do, a test makes a
## subclass file (fake_enemy.gd, fake_tower.gd, fake_stats.gd) that declares the fields and swaps it in for a real
## tower or creature. When the sim gains a field the subclass's copy of it is a parse error: delete that line.
## Nothing here is game code.


const FakeEnemy: GDScript = preload("res://tests/render/fake_enemy.gd")
const FakeTower: GDScript = preload("res://tests/render/fake_tower.gd")
const FakeStats: GDScript = preload("res://tests/render/fake_stats.gd")
const FakeAura: GDScript = preload("res://tests/render/fake_enemy_aura.gd")
const FakeGate: GDScript = preload("res://tests/render/fake_gate.gd")
const FakeWhole: GDScript = preload("res://tests/render/fake_stats_whole.gd")
const FakeHush: GDScript = preload("res://tests/render/fake_enemy_hush.gd")
const FakeGrowth: GDScript = preload("res://tests/render/fake_tower_growth.gd")
const FakeGrowthStats: GDScript = preload("res://tests/render/fake_stats_growth.gd")
const FakeVane: GDScript = preload("res://tests/render/fake_stats_vane.gd")


## A copy of `real` made with `script`, which must extend its class: every script variable carried over.
static func clone(real: Object, script: GDScript) -> Object:
	var copy: Object = script.new()
	for property: Dictionary in real.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE != 0:
			copy.set(property["name"], real.get(property["name"]))
	return copy


## The creature `id` of `b` swapped for a copy that has the three state fields. Returns the copy.
static func creature_with_state(b: Battle, id: int) -> EnemyState:
	for i: int in b.enemies.size():
		if b.enemies[i].id == id:
			var copy: EnemyState = clone(b.enemies[i], FakeEnemy) as EnemyState
			b.enemies[i] = copy
			return copy
	return null


## The tower on `cell` swapped for a copy with `build`, whose stats have `build_max`. Returns the copy.
static func tower_with_build(b: Battle, cell: Vector2i, build_max: int) -> TowerState:
	for i: int in b.towers.size():
		if b.towers[i].cell == cell:
			var copy: TowerState = clone(b.towers[i], FakeTower) as TowerState
			var stats: TowerStats = clone(b.towers[i].stats, FakeStats) as TowerStats
			stats.set("build_max", build_max)
			copy.stats = stats
			b.towers[i] = copy
			return copy
	return null


## The creature `id` of `b` swapped for a copy that has the hold, drum and hover fields (regions 12 and 14).
static func creature_with_aura(b: Battle, id: int) -> EnemyState:
	for i: int in b.enemies.size():
		if b.enemies[i].id == id:
			var copy: EnemyState = clone(b.enemies[i], FakeAura) as EnemyState
			b.enemies[i] = copy
			return copy
	return null


## The gate on `cell` swapped for a copy with `sturdy_pct` set to `pct`. Returns the copy, or null when there
## is no gate there.
static func gate_with_sturdy(b: Battle, cell: Vector2i, pct: int) -> GateState:
	for i: int in b.gates.size():
		if b.gates[i].cell == cell:
			var copy: GateState = clone(b.gates[i], FakeGate) as GateState
			copy.set("sturdy_pct", pct)
			b.gates[i] = copy
			return copy
	return null


## The tower on `cell` swapped for a copy whose stats have `whole_map` set. Returns the copy.
static func tower_whole_map(b: Battle, cell: Vector2i) -> TowerState:
	for i: int in b.towers.size():
		if b.towers[i].cell == cell:
			var stats: TowerStats = clone(b.towers[i].stats, FakeWhole) as TowerStats
			stats.set("whole_map", true)
			b.towers[i].stats = stats
			return b.towers[i]
	return null


## The creature `id` of `b` swapped for a copy that has `hush_ticks` (region 15). Returns the copy.
static func creature_with_hush(b: Battle, id: int) -> EnemyState:
	for i: int in b.enemies.size():
		if b.enemies[i].id == id:
			var copy: EnemyState = clone(b.enemies[i], FakeHush) as EnemyState
			b.enemies[i] = copy
			return copy
	return null


## The tower on `cell` swapped for a copy with `growth`, whose stats have a `growth_step` (region 16). Do it before
## the view first draws the tower. Returns the copy.
static func tower_with_growth(b: Battle, cell: Vector2i, growth: int, step: int) -> TowerState:
	for i: int in b.towers.size():
		if b.towers[i].cell == cell:
			var copy: TowerState = clone(b.towers[i], FakeGrowth) as TowerState
			var stats: TowerStats = clone(b.towers[i].stats, FakeGrowthStats) as TowerStats
			stats.set("growth_step", step)
			copy.stats = stats
			copy.set("growth", growth)
			b.towers[i] = copy
			return copy
	return null


## The tower on `cell` given stats with `hover_ms` (a Whirling Vane, region 14). Returns the tower.
static func tower_with_hover(b: Battle, cell: Vector2i, hover_ms: int) -> TowerState:
	for i: int in b.towers.size():
		if b.towers[i].cell == cell:
			var stats: TowerStats = clone(b.towers[i].stats, FakeVane) as TowerStats
			stats.set("hover_ms", hover_ms)
			b.towers[i].stats = stats
			return b.towers[i]
	return null
