# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapView
extends Node2D
## Draws one Battle: the static map, towers, creatures, projectiles, sparkles, health bars,
## route lines, gates, range, selection and hint (docs/ARCHITECTURE.md 3.7, 9.3).
##
## It reads the Battle and never changes it. The map is drawn once into a texture. Every
## tower look and creature frame is drawn once into one sheet (MapAtlas), so a tower or a
## creature is one Sprite2D that only moves, and the Compatibility renderer batches them.
## Nodes are pooled. The local space is CELL pixels a cell, and fit() scales the node.
##
## Effects run on game time while a wave plays (so pause and 3x just work) and on real time
## in the build phase, so a shot in flight never hangs after the last creature is gone.
##
## Gate looks (3.7): a placed gate takes the first look that applies: BROKEN, then OPEN while
## the battle holds the gates open, then FIXED, else CLOSED (see gate_look()).
##
## Map features (14.10). The layers, bottom to top: the ground (the region's, from
## MapArt.ground_of); route lines; walkers under a bridge deck or inside a tunnel; the feature
## layer (MapArt.draw_features, drawn once and kept); the route lines over decks; gates and marks;
## towers and the other creatures in row order; then shots and the rest. They are children of this
## node in that order, so the order needs no z values. A walker inside a tunnel fades out at one
## mouth and back in at the other. A walker on a twin step is not drawn, with sparkles where it
## went in. Maps with no tunnel, bridge or stump make none of this.
##
## Statuses (14.10, RULES 8.8). A napping creature lies on its side. A creature that dug under is
## its dirt mound. A flyer a Moth Lantern pulled low is drawn lower, above the ring at its shadow. A
## grower is drawn larger as it grows, up to 1.5 times. Hidden, frightened, awake and napping
## creatures wear a small mark, and a dozing tower wears the doze mark (MapStatus). A blink or a hop
## shows as a snap, never a streak: the sim puts `prev_pos` at the landing.
##
## Tower damage (15.5, 15.13), only in a battle with `tower_damage`. A tower below full health wears
## a short bar under its feet, its length the health left, and from half health the `damaged` crack.
## A knocked out tower is drawn dim, with the crack and the turning ring of stars (`knocked_out`).
## One of the two marks, never both. The marks go over the tower like the doze mark (MapStatus).
## `tower_hit` knocks the tower: a creature that bites shows teeth, one that stomps shows one ring and
## dust at its feet however many towers it hits, the Lobber and Cragback throw a rock that arcs from their
## hands to the tower, and a Gingerbread House that is hit gives a shower of crumbs. `knocked_out`,
## `repaired`, `mended` and `thorns` have small effects of their own. Maps without tower damage run none
## of it.
##
## Regions 10 and 11 (15.25). The Lighthouse's beam is as wide as the tower's build up (`build` over its
## `build_max`). The Woodpecker Post flicks a chip that leaves wood chips and the Nettle Hut a leaf that
## leaves pins. A creature wears the marks `stung`, `pecked` and `lent` while its `sting_ticks`, `pecks` or
## `lent` are above 0. These fields are read by name, so a sim that does not have one yet shows nothing.
##
## Regions 12 and 13 (15.25). A creature wears `held` while its `hold_ticks` are above 0 or it hovers, and
## `drummed` while its `drum_pct` is above 0. A defeat with `extra` gold (a Wishing Well) throws round brass
## coins. A `burst` of a Popthorn or Boomtum is a ring of pale spines, and a spine flies to each tower it hits
## (`tower_hit` after it), never red. A steal (`leaked` with `gold` and no lives) throws coins from the home and
## no heart. `held` makes the clock jolt and ring. A sturdy gate (`sturdy_pct` above 100, closed or fixed) has
## its stone pillars. The gates in a route's `steps` wear the climb icon, which the crack wins over, and a
## `climbed` puffs dust at the gate. The Dovecote's shot is a dove streak. A tower that covers the whole map
## shows no range ring.
##
## Regions 14 to 16 (15.25). A flight line bends at the Weather Vane the route names (`fly_via`), and a Whirling Vane
## (stats with `hover_ms`) has its dotted ring (MapRoutes). A creature wears `hushed` while its `hush_ticks` are above 0.
## The Kite Post sweeps a ribbon of honey and clay along its line, the Fox Den's fox streaks to its target, the Treehouse
## lobs an acorn, and a Treehouse wears one growth acorn a step (growth over its stats' `growth_step`, at most three)
## over its picture and under its damage marks. A Dropper's or Squallwing's stone falls on the tower it hits, a Goldnose
## nips from its snout and Grabblepaws reaches from its near hand. A `hushed` event rings the creature, `sent_home`
## sends it hopping off in a puff, and `fluffed`, or a Fluffle released by Old Midnight, puffs pale seeds. Old Midnight
## while cloaked (it digs) is drawn as the `night` cloud, as a digger is drawn as its mound. These fields are read by name,
## so a sim that does not have one yet shows nothing.

const CELL: float = 128.0
## Sub-units of the sim to local pixels.
const PX_PER_SUB: float = CELL / float(Sim.UNIT)
const WALK_FPS: float = 8.0
const FLAP_FPS: float = 11.0
const FINGER_CELLS: float = 0.45
const REFUSED_MS: int = 1500
## The most "+" marks one heal shows, so a big crowd stays calm.
const HEAL_MARKS: int = 6
## The recoil of a tower that fires: seconds, squash and lean in radians, by shot look (the order
## of MapShots.Look). The catapult kicks hardest and slowest, the sling quickest.
const KICK_SECONDS: float = 0.15
const KICK_TIME: Array[float] = [0.14, 0.2, 0.32, 0.32, 0.2, 0.26, 0.24, 0.28, 0.3, 0.38, 0.3, 0.28, 0.34, 0.2, 0.2, 0.22, 0.16, 0.18, 0.2, 0.2, 0.22, 0.2, 0.2, 0.18, 0.18, 0.24, 0.2, 0.2, 0.2, 0.2]
const KICK_SQUASH: Array[float] = [0.07, 0.1, 0.14, 0.14, 0.07, 0.1, 0.11, 0.13, 0.15, 0.18, 0.1, 0.12, 0.16, 0.03, 0.05, 0.03, 0.06, 0.06, 0.0, 0.0, 0.05, 0.0, 0.03, 0.08, 0.08, 0.07, 0.0, 0.0, 0.0, 0.0]
const KICK_LEAN: Array[float] = [0.03, 0.05, 0.1, 0.1, 0.04, 0.06, 0.0, 0.0, 0.0, 0.14, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.04, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.05, 0.05, 0.03, 0.0, 0.0, 0.0, 0.0]
## A tower that is hit, knocked out or repaired: how long it jolts, how far it squashes and leans.
const HIT_KICK: Vector3 = Vector3(0.26, 0.08, 0.07)
const OUT_KICK: Vector3 = Vector3(0.4, 0.15, 0.0)
const REPAIR_KICK: Vector3 = Vector3(0.34, 0.1, 0.0)
## The marks that show a state the sim keeps on a creature, and the field each reads (15.22, 15.25). A
## creature wears the mark while the field is above 0.
## `held` has two: a clock's hold and a hover (15.25), and a creature that has both shows one mark.
const STATE_MARKS: Array[StringName] = [&"stung", &"pecked", &"lent", &"held", &"held", &"drummed", &"hushed"]
const STATE_FIELDS: Array[StringName] = [&"sting_ticks", &"pecks", &"lent", &"hold_ticks", &"hovering", &"drum_pct", &"hush_ticks"]
## A knocked out tower is drawn this dark, and its ring of stars turns this many frames a second.
const KNOCKED_DIM: Color = Color(0.5, 0.5, 0.56, 1.0)
const STAR_FPS: float = 5.0
## A creature bites a tower when it attacks one nearest, on foot, from no farther than this (cells,
## hundredths). Farther throwers and flyers only knock.
const BITE_REACH_MAX: int = 200
## How many coins a Wishing Well's extra gold throws (two more for a boss).
const WELL_COINS: int = 3
## A burst's ring of spines: its radius in cells, for a creature and for a boss.
const BURST_RADIUS: float = 0.8
const BURST_RADIUS_BOSS: float = 1.5
## The most spines that fly to towers from one burst, so a boss that hits many shows a few.
const BURST_FLIERS: int = 8
## The most towers one `mended` shows a hammer on.
const MEND_MARKS: int = 8
## The creature that is drawn as the `night` cloud while it is cloaked (its cloak is a dig, 15.19).
const NIGHT_BOSS: StringName = &"old_midnight"
## A creature the Rooster Coop sends home hops off this long, this many hops, as far as this many boxes, and is gone.
const HOP_SECONDS: float = 0.7
const HOP_COUNT: int = 2
const HOP_BOXES: float = 1.4
const HOP_HEIGHT: float = 0.3
## A breaker stands at the center of the cell before its gate, one tile away.
const BREAK_REACH: int = Sim.UNIT * 13 / 10
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
## Draw order: ground, routes, gates, marks, then towers and creatures sorted by row, then shots,
## status and sparkles on top.
const Z_FLYER: int = 1
const Z_SHOTS: int = 2
const Z_STATUS: int = 3
const Z_SPARKLES: int = 4
const Z_LEAKS: int = 5
## A walker inside a tunnel is fully shown at a mouth and gone this far (in cells) inside.
const TUNNEL_FADE: float = 0.3
## How long a walker takes to fade out at the stump it enters and in at its twin, in game seconds.
const TWIN_FADE: float = 0.15
## Farther than this (in cells) in one frame is a jump (a twin step), not a walk.
const JUMP_CELLS: float = 0.9
## What a creature looks like: as it is, lowered to its shadow (a lured flyer), or its dirt mound.
const LOOK_HIGH: int = 0
const LOOK_LOW: int = 1
const LOOK_DUG: int = 2
## A grower is drawn up to this much larger than its box (RULES 6.2, Grow).
const GROW_MAX: float = 1.5
## A creature laid on its side (RULES 6.2, Nap) stands this far (a fraction of its box) to the side of
## where it stood, so it lies about where its body was, and lower, so it lies on the ground.
const LIE_SHIFT: float = 0.4
const LIE_DROP: float = 0.06


class TowerView:
	extends RefCounted
	var cell: Vector2i = Vector2i.ZERO
	var type: StringName = &""
	var tier: int = 0
	var spec: int = -2
	var sprite: Sprite2D
	var born_t: float = -10.0
	var kick_t: float = -10.0
	## The recoil of the last shot: how long it lasts, how far the tower squashes and how far it
	## leans away from its target (radians, positive leans to the right).
	var kick_dur: float = KICK_SECONDS
	var kick_squash: float = 0.07
	var kick_lean: float = 0.0
	var gen: int = 0
	var at_rest: bool = true
	## A Treehouse: how much growth makes one acorn (its stats' `growth_step`), 0 for any other tower.
	var grow_step: int = 0
	## Drawn dim (knocked out), and what its damage overlay shows this frame.
	var dim: bool = false
	var item: MapStatus.TowerItem = MapStatus.TowerItem.new()


class CreatureView:
	extends RefCounted
	var id: int = -1
	var type: StringName = &""
	var sprite: Sprite2D
	var size_px: float = 0.0
	var feet: float = 0.0
	var flyer: bool = false
	var boss: bool = false
	var center: Vector2 = Vector2.ZERO
	var left: bool = false
	var frame: int = -1
	var gen: int = 0
	var pop_t: float = 0.0
	var bubble_hold: float = -1.0
	var item: MapStatus.Item = MapStatus.Item.new()
	## The state marks this creature can wear: the fields of STATE_FIELDS that its EnemyState has, and the
	## bit of the mark each one shows (Silhouettes.MARKS). Both are empty for a sim that has none yet.
	var state_fields: Array[StringName] = []
	var state_bits: PackedInt32Array = PackedInt32Array()
	## Drawn below the feature layer (under a deck or inside a tunnel).
	var under: bool = false
	## How much of it shows: 1 whole, 0 gone (in a tunnel or on a twin step).
	var alpha: float = 1.0
	var twin: bool = false
	## Game time it went into a stump, and the time it came out at the twin.
	var twin_t: float = -10.0
	var landed_t: float = -10.0
	## False until _place_walker has seen it once.
	var placed: bool = false
	## The picture it wears (LOOK_), its growth (1 to 1.5), whether it lies down, and the anchor of its
	## own sprite in local pixels (the feet), for the offset.
	var look: int = LOOK_HIGH
	var grow: float = 1.0
	var lying: bool = false
	var anchor: Vector2 = Vector2.ZERO
	## Its type grows (RULES 6.2): the cap, as a percent of its starting max health. 0 for no growth.
	var grow_cap_pct: int = 0
	## A creature sent home hops away from where it stood: the time it began (-1 when it is not hopping) and which
	## way, 1 for right and -1 for left.
	var hop_t: float = -1.0
	var hop_side: float = 1.0


## A straight run of tunnel tiles: the box of the run in local pixels, and its direction.
class TunnelRun:
	extends RefCounted
	var rect: Rect2 = Rect2()
	var vertical: bool = true


var battle: Battle
var level: LevelData
## Microseconds the last sync() and play_events() took, for PerfProbe.
var last_sync_usec: int = 0
var last_events_usec: int = 0
## For tests: how many events of each kind play_events() drew something for.
var handled: Dictionary[StringName, int] = {}

var _atlas: MapAtlas
var _ground: MapGround
var _features: MapGround
var _routes: MapRoutes
var _overpass: MapRoutes
var _under: Node2D
var _gates: MapGates
var _marks: MapMarks
var _entities: Node2D
var _shots: MapShots
var _status: MapStatus
var _sparkles: MapSparkles
var _leaks: MapLeaks
var _premult: CanvasItemMaterial

var _towers: Dictionary[Vector2i, TowerView] = {}
var _creatures: Dictionary[int, CreatureView] = {}
var _tunnels: Dictionary[Vector2i, TunnelRun] = {}
var _ground_id: StringName = &"lantern_hill"
## The map has a tunnel or a bridge, so walkers can go under something.
var _layered: bool = false
var _has_twins: bool = false
var _gone: Dictionary[int, CreatureView] = {}
var _dying: Array[CreatureView] = []
var _hops: Array[CreatureView] = []
var _pool: Array[Sprite2D] = []
var _status_items: Array[MapStatus.Item] = []

var _turn: PackedInt32Array = PackedInt32Array()
var _bake_scale: float = 1.0
var _gen: int = 0
var _first_sync: bool = true
var _fx_time: float = 0.0
var _last_game: float = -1.0
var _last_real_us: int = 0
var _real_dt: float = 0.0
## True while a wave is on but the game clock did not move since the last sync (a pause).
var _frozen: bool = false
var _boosted: Array[Vector2] = []
var _dozing: Array[Vector2] = []
## The level has tower damage (15.5), and the towers that wear a bar or a mark this frame.
var _damage: bool = false
## True once a tower with growth (a Treehouse) has stood in this battle, so the acorns are looked for.
var _grows: bool = false
var _tower_items: Array[MapStatus.TowerItem] = []
## The creatures whose stomp ring this call of play_events already drew.
var _stomped: Dictionary[int, bool] = {}
## Where each creature that burst in this call of play_events burst, for the spines that fly to its towers.
var _burst_at: Dictionary[int, Vector2] = {}
var _burst_fliers: int = 0
## Bit masks of the status marks (Silhouettes.MARKS) in MapStatus.Item.marks.
var _bit_hidden: int = 0
var _bit_napping: int = 0
var _bit_fright: int = 0
var _bit_awake: int = 0
var _bit_low: int = 0
## The level has a tower that lures flyers, so flyers get their lowered pictures.
var _lures: bool = false
## Gates a breaker is working on this frame, and how far along each is. MapGates draws them.
var _crack_cells: Array[Vector2i] = []
var _crack_progress: PackedFloat32Array = PackedFloat32Array()
var _break_total: Dictionary[int, int] = {}
var _dust_time: float = 0.0
var _dust_turn: int = 0
var _prepared: Vector2i = Vector2i(-1, -1)
var _refused_cell: Vector2i = Vector2i(-1, -1)
var _refused_until: int = 0
var _arrival_ids: Dictionary[int, float] = {}
var _arrival_pos: Array[Vector2] = []
var _arrival_time: Array[float] = []


func _enter_tree() -> void:
	if _atlas != null:
		_refresh_bake()


# Setup and layout.

## Builds the static map layers and the sprite sheet for this battle. `region` is the campaign
## region, or &"" for a run map, whose ground comes from its first feature (MapArt.ground_of).
## Calling it again starts over.
func setup(new_battle: Battle, region: StringName = &"lantern_hill") -> void:
	_clear()
	battle = new_battle
	level = battle.level
	_premult = CanvasItemMaterial.new()
	_premult.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	_bit_hidden = _mark_bit(&"hidden")
	_bit_napping = _mark_bit(&"napping")
	_bit_fright = _mark_bit(&"fright")
	_bit_awake = _mark_bit(&"awake")
	_bit_low = _mark_bit(&"low")
	_lures = false
	_damage = level.tower_damage
	_grows = false
	_ground_id = MapArt.ground_of(region, level.grid)
	_ground = MapGround.new()
	add_child(_ground)
	_ground.setup(level.grid, _premult, _ground_id)
	_routes = MapRoutes.new()
	add_child(_routes)
	_scan_features()
	if _layered:
		_under = Node2D.new()
		_under.y_sort_enabled = true
		add_child(_under)
	if MapGround.feature_area(level.grid).has_area():
		_features = MapGround.new()
		add_child(_features)
		_features.setup(level.grid, _premult, _ground_id, true)
		_overpass = MapRoutes.new()
		_overpass.deck_layer = true
		_routes.fly_above = true
		add_child(_overpass)
	_gates = MapGates.new()
	_gates.grid = level.grid
	_gates.material = _premult
	add_child(_gates)
	_marks = MapMarks.new()
	add_child(_marks)
	_entities = Node2D.new()
	_entities.y_sort_enabled = true
	add_child(_entities)
	_atlas = MapAtlas.new()
	add_child(_atlas)
	_shots = MapShots.new()
	_shots.z_index = Z_SHOTS
	_shots.atlas = _atlas
	_shots.material = _premult
	add_child(_shots)
	_status = MapStatus.new()
	_status.z_index = Z_STATUS
	_status.atlas = _atlas
	_status.material = _premult
	add_child(_status)
	_sparkles = MapSparkles.new()
	_sparkles.z_index = Z_SPARKLES
	add_child(_sparkles)
	_leaks = MapLeaks.new()
	_leaks.z_index = Z_LEAKS
	_leaks.atlas = _atlas
	_leaks.material = _premult
	add_child(_leaks)
	for id: StringName in level.towers:
		_atlas.add_tower_looks(id, _look_top(id))
		_lures = _lures or _lures_flyers(id)
	for id: StringName in _level_enemy_types():
		_add_enemy_pictures(id)
	_prepared = Vector2i(-1, -1)
	_prepare_atlas()
	_atlas.add_marks()
	_atlas.add_status_marks(_damage)
	_atlas.add_growth_marks()
	_atlas.add_shot_pieces()
	_atlas.add_gates()
	_atlas.add_route_pieces()
	_routes.use_atlas(_atlas, _premult)
	if _overpass != null:
		_overpass.use_atlas(_atlas, _premult)
	_gates.atlas = _atlas
	_build_turns()
	_bake_scale = 1.0
	_atlas.bake(_bake_scale)
	_refresh_bake()
	_first_sync = true
	_fx_time = 0.0
	_last_game = -1.0
	_frozen = false
	_last_real_us = 0
	_break_total.clear()
	_crack_cells.clear()
	_crack_progress.clear()
	_dust_time = 0.0
	handled.clear()


## Puts the map inside `rect` (the parent's coordinates), as large as fits, centered.
func fit(rect: Rect2) -> void:
	if level == null:
		return
	var map_size: Vector2 = Vector2(float(Sim.MAP_COLUMNS), float(level.rows)) * CELL
	var k: float = minf(rect.size.x / map_size.x, rect.size.y / map_size.y)
	if k <= 0.0:
		return
	scale = Vector2(k, k)
	position = rect.position + (rect.size - map_size * k) * 0.5
	_refresh_bake()


## A global canvas position to a cell; (-1, -1) outside the map.
func cell_at(global_point: Vector2) -> Vector2i:
	if level == null:
		return Vector2i(-1, -1)
	var p: Vector2 = get_global_transform().affine_inverse() * global_point
	var c: Vector2i = Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	if c.x < 0 or c.y < 0 or c.x >= Sim.MAP_COLUMNS or c.y >= level.rows:
		return Vector2i(-1, -1)
	return c


## The nearest creature within reach of a finger; -1 for none.
func enemy_at(global_point: Vector2) -> int:
	var p: Vector2 = get_global_transform().affine_inverse() * global_point
	var best: int = -1
	var best_d: float = INF
	for id: int in _creatures:
		var v: CreatureView = _creatures[id]
		if v.alpha < 0.5:
			continue                                       # in a tunnel or on a twin step: not drawn
		var reach: float = FINGER_CELLS * CELL + v.size_px * 0.25
		var d: float = v.center.distance_to(p)
		if d <= reach and d < best_d:
			best_d = d
			best = id
	return best


# Each frame.

## Adds, moves and frees entity nodes from the battle state. `alpha` is how far the game
## is between the last tick and the next, 0 to 1.
func sync(alpha: float) -> void:
	if battle == null:
		return
	var t0: int = Time.get_ticks_usec()
	_advance_clock(alpha)
	_gen += 1
	_release_unclaimed()
	if _prepare_atlas():
		_rebake()
	_sync_towers()
	_sync_creatures(clampf(alpha, 0.0, 1.0))
	_finish_dying()
	if not _hops.is_empty():
		_sync_hops()
	if _frozen:
		_hide_dying()
	_sync_gates()
	_sync_layers()
	_first_sync = false
	last_sync_usec = Time.get_ticks_usec() - t0


## Projectiles, hit flashes, pops into sparkles, gate and building effects.
func play_events(events: Array[Dictionary]) -> void:
	if battle == null:
		return
	var t0: int = Time.get_ticks_usec()
	_arrival_ids.clear()
	_arrival_pos.clear()
	_arrival_time.clear()
	_stomped.clear()
	_burst_at.clear()
	_burst_fliers = 0
	for e: Dictionary in events:
		if e.get("kind") == &"fired":
			_on_fired(e)
			handled[&"fired"] = int(handled.get(&"fired", 0)) + 1
	for e: Dictionary in events:
		var kind: StringName = e.get("kind", &"")
		match kind:
			&"popped":
				_on_popped(int(e["id"]))
			&"defeated":
				_on_defeated(int(e["id"]), Vector2(e["pos"] as Vector2i), int(e.get("gold", 0)), int(e.get("extra", 0)))
			&"leaked":
				_on_leaked(e)
			&"built", &"upgraded":
				_sparkles.burst(_ground_px(e["cell"] as Vector2i), MapSparkles.Kind.BUILD, 0.8)
			&"sold":
				_sparkles.burst(_ground_px(e["cell"] as Vector2i), MapSparkles.Kind.DUST, 0.8)
			&"gate_placed":
				_sparkles.burst(_center_px(e["cell"] as Vector2i), MapSparkles.Kind.DUST, 0.7)
			&"healed":
				_on_healed(e)
			&"released":
				_on_released(e)
			&"sped_up":
				_on_sped_up(int(e["id"]))
			&"blinked":
				_on_blinked(e)
			&"yawned":
				_on_yawned(e)
			&"burrowed", &"surfaced":
				_on_dug(e, kind == &"burrowed")
			&"break_started":
				_on_break_started(e["cell"] as Vector2i)
			&"gate_broken":
				_on_gate_broken(e["cell"] as Vector2i)
			&"wave_cleared":
				_on_wave_cleared(int(e.get("gold", 0)))
			&"tower_hit":
				_on_tower_hit(e)
			&"knocked_out":
				_on_knocked_out(e["cell"] as Vector2i)
			&"repaired":
				_on_repaired(e["cell"] as Vector2i)
			&"mended":
				_on_mended(e)
			&"thorns":
				_on_thorns(e)
			&"burst":
				_on_burst(e)
			&"held":
				_on_held(e)
			&"climbed":
				_on_climbed(e["cell"] as Vector2i)
			&"hushed":
				_on_hushed(e)
			&"sent_home":
				_on_sent_home(e)
			&"fluffed":
				_on_fluffed(e)
			_:
				continue
		handled[kind] = int(handled.get(kind, 0)) + 1
	last_events_usec = Time.get_ticks_usec() - t0


## Battle.routes() entries; [] hides the lines.
func show_routes(routes: Array[Dictionary]) -> void:
	var hovers: Array[Vector2i] = _hover_cells(routes)
	if _routes != null:
		_routes.set_routes(routes, level, hovers)
		if _gates != null:
			_gates.set_climbs(_routes.climb_cells, _routes.climb_dirs)
	if _overpass != null:
		_overpass.set_routes(routes, level, hovers)


## The cells of the vanes that hold flyers (their stats have `hover_ms`, 15.21) among the vanes the routes bend at: they
## get the hover ring. Read by name, so a sim without `hover_ms` gives none.
func _hover_cells(routes: Array[Dictionary]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if battle == null:
		return out
	for r: Dictionary in routes:
		var via: Variant = r.get("fly_via", Vector2i(-1, -1))
		if not via is Vector2i or out.has(via):
			continue
		var t: TowerState = battle.tower_at(via)
		if t != null and t.stats != null and "hover_ms" in t.stats and int(t.stats.get("hover_ms")) > 0:
			out.append(via)
	return out


## The crossed out gate on that socket for 1.5 s (RULES 7.4).
func show_refused(cell: Vector2i) -> void:
	_refused_cell = cell
	_refused_until = Time.get_ticks_msec() + REFUSED_MS


## `reach` in hundredths of a tile. With `boost`, also marks the towers a Bakery there would
## boost. (-1, -1) hides it.
func show_range(cell: Vector2i, reach: int, boost: bool) -> void:
	if _marks == null:
		return
	_marks.range_cell = cell
	_marks.range_radius = float(reach) / 100.0 * CELL if cell.x >= 0 else 0.0
	if cell.x >= 0 and battle != null and covers_whole_map(battle.tower_at(cell)):
		_marks.range_radius = 0.0
	_marks.boost_cells.clear()
	if boost and cell.x >= 0 and battle != null:
		for t: TowerState in battle.towers:
			var type: TowerType = battle.catalog.tower(t.type)
			if t.cell != cell and type != null and type.kind == &"attack" and Vector2(t.cell - cell).length() * 100.0 <= float(reach):
				_marks.boost_cells.append(t.cell)
	_marks.queue_redraw()


## True for a tower whose range is the whole map (its stats say `whole_map`, 15.21). It has no range ring. Read
## by name, so a sim without the field gives false.
static func covers_whole_map(state: Object) -> bool:
	if state == null:
		return false
	var stats: Object = state.get("stats") as Object
	return stats != null and "whole_map" in stats and bool(stats.get("whole_map"))


func show_selection(cell: Vector2i) -> void:
	if _marks != null:
		_marks.selection = cell
		_marks.queue_redraw()


func show_hint(cell: Vector2i) -> void:
	if _marks != null:
		_marks.hint = cell
		_marks.queue_redraw()


# For tests and tools.

func creature_count() -> int:
	return _creatures.size()


## Creatures kept on screen for a moment after the sim removed them (a shot still flying).
func ghost_count() -> int:
	return _gone.size() + _dying.size()


func tower_count() -> int:
	return _towers.size()


func projectile_count() -> int:
	return _shots.shots.size() if _shots != null else 0


func ground_bakes() -> int:
	return _ground.bakes if _ground != null else 0


func ground_draws() -> int:
	return _ground.draw_count() if _ground != null else 0


func atlas_bakes() -> int:
	return _atlas.bakes if _atlas != null else 0


func sparkles() -> MapSparkles:
	return _sparkles


## The ground this map is drawn on (MapArt.ground_of).
func ground_id() -> StringName:
	return _ground_id


## How many times the feature layer was queued for drawing; 0 on a map with no feature.
func feature_bakes() -> int:
	return _features.bakes if _features != null else 0


func feature_draws() -> int:
	return _features.draw_count() if _features != null else 0


## Which layer a creature is drawn in: &"under" (below the feature layer), &"top", or &"hidden"
## (not drawn at all, in a tunnel or on a twin step). &"" for an id the view does not hold.
func layer_of(id: int) -> StringName:
	var v: CreatureView = _creatures.get(id)
	if v == null:
		return &""
	if v.alpha <= 0.0:
		return &"hidden"
	return &"under" if v.under else &"top"


## How much of a creature shows, 0 to 1; -1 for an id the view does not hold.
func creature_alpha(id: int) -> float:
	var v: CreatureView = _creatures.get(id)
	return v.alpha if v != null else -1.0


## What the tower on `cell` shows of its health: `dim`, `bar` (the health left from 0 to 1, or -1 for
## no bar) and `mark` (&"", &"damaged" or &"knocked_out"). Empty for a cell with no tower.
func tower_damage_look(cell: Vector2i) -> Dictionary:
	var v: TowerView = _towers.get(cell)
	if v == null:
		return {}
	var shown: bool = _tower_items.has(v.item)
	var mark: StringName = &""
	if shown and v.item.mark == MapStatus.MARK_DAMAGED:
		mark = &"damaged"
	elif shown and v.item.mark == MapStatus.MARK_KNOCKED_OUT:
		mark = &"knocked_out"
	return {"dim": v.dim, "bar": v.item.hp if shown else -1.0, "mark": mark, "frame": v.item.frame if shown else 0}


## Where a creature is drawn, in local pixels (its center, not its feet).
func creature_center(id: int) -> Vector2:
	var v: CreatureView = _creatures.get(id)
	return v.center if v != null else Vector2(-1.0, -1.0)


func creature_faces_left(id: int) -> bool:
	var v: CreatureView = _creatures.get(id)
	return v.left if v != null else false


## The child nodes that fix the draw order, bottom to top, for tests.
func layer_nodes() -> Array[Node]:
	var out: Array[Node] = []
	for n: Node in [_ground, _routes, _under, _features, _overpass, _gates, _marks, _entities]:
		out.append(n)
	return out


## The hearts that float up from the home when creatures get through.
func leaks() -> MapLeaks:
	return _leaks


## Entity sprites ever made, in use or pooled. It stops growing at the peak.
func sprite_count() -> int:
	if _entities == null:
		return 0
	return _entities.get_child_count() + (_under.get_child_count() if _under != null else 0)


func bake_scale() -> float:
	return _bake_scale


## Creatures the sim removed that are still drawn whole, waiting for their shot to land.
## It is 0 while the game is paused, so the map shows what the battle holds.
func visible_ghost_count() -> int:
	var n: int = 0
	for v: CreatureView in _dying:
		if v.sprite.visible:
			n += 1
	return n


func is_effect_busy() -> bool:
	return ghost_count() > 0 or (_shots != null and _shots.is_busy()) or (_leaks != null and _leaks.is_busy())


## Moves the effect clock on without a frame.
func advance_effects(seconds: float) -> void:
	_fx_time += seconds
	_finish_dying()
	if not _hops.is_empty():
		_sync_hops()
	_release_unclaimed()
	if _shots != null:
		_shots.advance(_fx_time)
	if _leaks != null:
		_leaks.advance(_fx_time)


# Clock.

func _advance_clock(alpha: float) -> void:
	var real_us: int = Time.get_ticks_usec()
	_real_dt = minf(float(real_us - _last_real_us) / 1000000.0, 0.1) if _last_real_us > 0 else 0.0
	_last_real_us = real_us
	var dt: float = _real_dt
	if battle.phase == Battle.Phase.WAVE:
		var game: float = (float(battle.tick) + clampf(alpha, 0.0, 1.0)) * float(Sim.MS_PER_TICK) / 1000.0
		dt = 0.0
		_frozen = _last_game >= 0.0 and absf(game - _last_game) < 0.000001
		if _last_game >= 0.0 and game >= _last_game and game - _last_game <= 1.0:
			dt = game - _last_game
		_last_game = game
	else:
		_frozen = false
		_last_game = -1.0
	_fx_time += dt


# Towers.

func _sync_towers() -> void:
	_dozing.clear()
	_tower_items.clear()
	for t: TowerState in battle.towers:
		if t.doze_ticks > 0 and not t.knocked_out:
			_dozing.append(_tower_center(t.cell))
		var v: TowerView = _towers.get(t.cell)
		if v == null:
			v = _add_tower(t)
		elif v.tier != t.tier or v.spec != t.spec or v.type != t.type:
			_set_tower_look(v, t)
			v.born_t = _fx_time
		v.gen = _gen
		_animate_tower(v)
		var shown: bool = _note_damage(v, t) if _damage else false
		if v.grow_step > 0:
			shown = _note_growth(v, t, shown) or shown
		if shown:
			_tower_items.append(v.item)
	if _towers.size() > battle.towers.size():
		var stale: Array[Vector2i] = []
		for cell: Vector2i in _towers:
			if _towers[cell].gen != _gen:
				stale.append(cell)
		for cell: Vector2i in stale:
			_release_sprite(_towers[cell].sprite)
			_towers.erase(cell)


## What a tower shows of its health (15.5): dim when knocked out; a bar when it is below full health;
## the `damaged` crack from half health, or the stars when it is out, never both. Fills the tower's item and returns
## true when there is something to show. The item is the one list MapStatus draws from, so growth (_note_growth) goes
## in the same one, and the caller adds it to the list once.
func _note_damage(v: TowerView, t: TowerState) -> bool:
	var out: bool = t.knocked_out
	if out != v.dim:
		v.dim = out
		v.sprite.modulate = KNOCKED_DIM if out else Color.WHITE
	var it: MapStatus.TowerItem = v.item
	it.growth = 0
	it.bar = true
	var most: int = t.stats.health if t.stats != null else 0
	if most <= 0 or (t.health >= most and not out):
		it.mark = MapStatus.MARK_NONE
		it.bar = false
		return false
	it.center = _tower_center(t.cell)
	it.hp = float(t.health) / float(most)
	if out:
		it.mark = MapStatus.MARK_KNOCKED_OUT
		it.frame = int(_fx_time * STAR_FPS) & 3
	else:
		it.mark = MapStatus.MARK_DAMAGED if t.health * 2 <= most else MapStatus.MARK_NONE
		it.frame = 0
	return true


## A Treehouse's growth acorns (15.25): one for each `growth_step` of growth, at most three. `has_item` says the damage
## marks already filled the tower's item, so only the acorns are added to it. True when it has acorns to show. Read by
## name, so a tower with no `growth` shows none.
func _note_growth(v: TowerView, t: TowerState, has_item: bool) -> bool:
	var steps: int = mini(int(t.get("growth")) / v.grow_step, Silhouettes.GROWTH_ACORNS.size()) if "growth" in t else 0
	var it: MapStatus.TowerItem = v.item
	if not has_item:
		it.mark = MapStatus.MARK_NONE
		it.bar = false
		it.hp = 1.0
		it.frame = 0
		it.center = _tower_center(t.cell)
	it.growth = steps
	return steps > 0


func _add_tower(t: TowerState) -> TowerView:
	var v: TowerView = TowerView.new()
	v.cell = t.cell
	v.sprite = _acquire_sprite()
	v.sprite.z_index = 0
	v.sprite.position = _ground_px(t.cell)
	v.sprite.scale = Vector2.ONE / _atlas.texel_scale
	_set_tower_look(v, t)
	v.born_t = -10.0 if _first_sync else _fx_time
	_towers[t.cell] = v
	return v


func _set_tower_look(v: TowerView, t: TowerState) -> void:
	v.type = t.type
	v.tier = t.tier
	v.spec = t.spec
	var key: String = MapAtlas.tower_key(t.type, t.tier, t.spec)
	if not _atlas.has_key(key):
		_atlas.add_tower(t.type, t.tier, t.spec)
		_rebake()
	var e: MapAtlas.Entry = _atlas.entry_for(key)
	v.sprite.region_rect = e.rect
	v.sprite.offset = -e.anchor * _atlas.texel_scale
	v.grow_step = 0
	if t.stats != null and "growth_step" in t.stats:
		v.grow_step = maxi(int(t.stats.get("growth_step")), 0)
	_grows = _grows or v.grow_step > 0


func _animate_tower(v: TowerView) -> void:
	var age: float = _fx_time - v.born_t
	var kick: float = _fx_time - v.kick_t
	if age >= 0.3 and kick >= v.kick_dur:
		if not v.at_rest:
			v.at_rest = true
			v.sprite.scale = Vector2.ONE / _atlas.texel_scale
			v.sprite.rotation = 0.0
		return
	v.at_rest = false
	var sx: float = 1.0
	var sy: float = 1.0
	if age < 0.3:
		var k: float = clampf(age / 0.22, 0.0, 1.0)
		var back: float = 1.0 + 2.70158 * pow(k - 1.0, 3.0) + 1.70158 * pow(k - 1.0, 2.0)
		sx = lerpf(0.6, 1.0, back)
		sy = sx
	var lean: float = 0.0
	if kick < v.kick_dur:
		# A quick snap, then a slower settle.
		var s: float = sin(PI * pow(clampf(kick / v.kick_dur, 0.0, 1.0), 0.6))
		sy *= 1.0 - v.kick_squash * s
		sx *= 1.0 + v.kick_squash * 0.6 * s
		lean = v.kick_lean * s
	v.sprite.rotation = lean
	v.sprite.scale = Vector2(sx, sy) / _atlas.texel_scale


# Creatures.

func _sync_creatures(alpha: float) -> void:
	_status_items.clear()
	_crack_cells.clear()
	_crack_progress.clear()
	for e: EnemyState in battle.enemies:
		var v: CreatureView = _creatures.get(e.id)
		if v == null:
			v = _add_creature(e)
		v.gen = _gen
		var p: Vector2 = Vector2(e.prev_pos).lerp(Vector2(e.pos), alpha)
		var c: Vector2 = p * PX_PER_SUB if v.flyer else _curve(p)
		# A jump (the end of a twin step, a blink) is not a walk: it must not turn the creature round.
		if c.distance_to(v.center) < JUMP_CELLS * CELL:
			if c.x < v.center.x - 0.05:
				v.left = true
			elif c.x > v.center.x + 0.05:
				v.left = false
		v.center = c
		if _layered or _has_twins:
			_place_walker(v, e, p * PX_PER_SUB)
		var napping: bool = e.nap_ticks > 0
		var f: int = 0
		if not napping:
			f = int(_fx_time * (FLAP_FPS if v.flyer else WALK_FPS) + float(e.id) * 0.37) & 3
		var look: int = _style_creature(v, e, c, f, napping)
		v.sprite.flip_h = v.left
		var it: MapStatus.Item = v.item
		it.size = v.size_px * v.grow
		# A grower grows from its feet, so the middle of its body rises.
		it.center = v.center + Vector2(0.0, v.feet * (1.0 - v.grow))
		it.ground_center = c
		it.hp = float(e.health) / float(maxi(e.max_health, 1))
		it.bar = e.health < e.max_health or v.boss
		it.drowsy = e.slow_ticks > 0 and e.slow_pct > 0
		it.bubble = e.bubble or v.bubble_hold > _fx_time
		it.frame = f
		var marks: int = 0
		if e.hidden:
			marks |= _bit_hidden
		if v.lying:
			marks |= _bit_napping
		if e.fright_ticks > 0:
			marks |= _bit_fright
		if e.awake:
			marks |= _bit_awake
		if look == LOOK_LOW:
			marks |= _bit_low
		for m: int in v.state_fields.size():
			if int(e.get(v.state_fields[m])) > 0:
				marks |= v.state_bits[m]
		it.marks = marks
		if (it.bar or it.drowsy or it.bubble or marks != 0) and v.alpha >= 0.5:
			_status_items.append(it)
		if e.breaking > 0:
			_note_breaker(e)
		elif not _break_total.is_empty():
			_break_total.erase(e.id)
	if _creatures.size() > battle.enemies.size():
		var gone_ids: Array[int] = []
		for id: int in _creatures:
			if _creatures[id].gen != _gen:
				gone_ids.append(id)
		for id: int in gone_ids:
			_gone[id] = _creatures[id]
			_creatures.erase(id)


## Gives a creature the picture and the pose its statuses call for (RULES 8.8): its dirt mound while
## it is dug under, its lowered picture while a lantern holds it low, larger as it grows, and on its
## side while it naps. Returns the look it wears (LOOK_). `c` is its place on the ground line of
## flight (a flyer's center, a walker's center); the sprite stands on its feet.
func _style_creature(v: CreatureView, e: EnemyState, c: Vector2, f: int, napping: bool) -> int:
	var look: int = LOOK_HIGH
	if e.dig_ticks > 0:
		look = LOOK_DUG
	elif v.flyer and e.low_ticks > 0:
		look = LOOK_LOW
		if not _atlas.low_rects.has(v.type):
			_atlas.add_enemy(v.type, true)
			_rebake()
	var grow: float = 1.0
	if v.grow_cap_pct > 0:
		grow = growth(e.start_health, e.max_health, v.grow_cap_pct)
	if look != v.look or grow != v.grow or f != v.frame:
		v.look = look
		v.grow = grow
		v.frame = f
		_set_picture(v, f)
	var lying: bool = napping and look != LOOK_DUG
	if lying:
		var dir: float = -1.0 if v.left else 1.0
		var size: float = v.size_px * grow
		v.sprite.position = Vector2(c.x - dir * LIE_SHIFT * size, c.y + LIE_DROP * size)
		v.sprite.rotation = dir * PI * 0.5
	else:
		v.sprite.position = Vector2(c.x, c.y + v.feet)
		if v.lying:
			v.sprite.rotation = 0.0
	v.lying = lying
	if look == LOOK_LOW:
		v.center = Vector2(c.x, c.y + MapAtlas.LOW_DROP * v.size_px)
	return look


## Sets the part of the sheet, its offset and its scale for a creature's look, growth and frame.
func _set_picture(v: CreatureView, f: int) -> void:
	var k: float = _atlas.texel_scale
	var frame: int = clampi(f, 0, 3)
	var s: float = v.grow / k
	if v.look == LOOK_DUG:
		# A digger's mound, or Old Midnight's night cloud, in place of the creature, on the same feet line.
		var mound: MapAtlas.Entry = _atlas.entry_for(MapAtlas.mark_key(&"night" if v.type == NIGHT_BOSS else &"dug", frame))
		v.sprite.region_rect = mound.rect
		v.sprite.offset = -mound.anchor * k
		s *= v.size_px / CELL
	else:
		var rects: Dictionary[StringName, Array] = _atlas.low_rects if v.look == LOOK_LOW else _atlas.enemy_rects
		v.sprite.region_rect = (rects[v.type] as Array)[frame]
		v.sprite.offset = -v.anchor * k
	v.sprite.scale = Vector2(s, s)


## How much larger a grower is drawn than its box, 1 to GROW_MAX (RULES 6.2, Grow): halfway to
## GROW_MAX when its max health is halfway between its starting max health and its cap. `cap_pct`
## is the cap as a percent of the starting max health, so the cap is `start * cap_pct / 100`
## truncated as the sim does (docs/ARCHITECTURE.md 14.5). A cap that is no higher than the start
## cannot be grown to, so the creature stays its own size.
static func growth(start_health: int, max_health: int, cap_pct: int) -> float:
	var span: int = start_health * cap_pct / 100 - start_health
	if span <= 0:
		return 1.0
	return 1.0 + (GROW_MAX - 1.0) * clampf(float(max_health - start_health) / float(span), 0.0, 1.0)


func _add_creature(e: EnemyState) -> CreatureView:
	var v: CreatureView = CreatureView.new()
	var type: EnemyType = battle.catalog.enemy(e.type)
	v.id = e.id
	v.type = e.type
	v.flyer = e.flying
	v.boss = type != null and type.boss
	v.grow_cap_pct = type.grow_cap_pct if type != null and type.grow_pct > 0 else 0
	v.size_px = Silhouettes.enemy_size(e.type, CELL)
	v.feet = Silhouettes.FEET * v.size_px
	for m: int in STATE_FIELDS.size():
		if STATE_FIELDS[m] in e and _mark_bit(STATE_MARKS[m]) != 0:
			v.state_fields.append(STATE_FIELDS[m])
			v.state_bits.append(_mark_bit(STATE_MARKS[m]))
	if not _atlas.enemy_rects.has(e.type):
		_add_enemy_pictures(e.type)
		_rebake()
	v.sprite = _acquire_sprite()
	v.sprite.z_index = Z_FLYER if v.flyer else 0
	v.sprite.flip_h = false
	v.sprite.rotation = 0.0
	v.anchor = _atlas.entry_for(MapAtlas.enemy_key(e.type, 0)).anchor
	v.sprite.offset = -v.anchor * _atlas.texel_scale
	v.sprite.scale = Vector2.ONE / _atlas.texel_scale
	v.center = Vector2(e.pos) * PX_PER_SUB
	_creatures[e.id] = v
	return v


## Creatures the sim removed that no event claimed (they got through): free them.
func _release_unclaimed() -> void:
	for id: int in _gone:
		_release_sprite(_gone[id].sprite)
	_gone.clear()


func _finish_dying() -> void:
	var i: int = 0
	while i < _dying.size():
		var v: CreatureView = _dying[i]
		if _fx_time >= v.pop_t:
			_pop(v)
			_dying.remove_at(i)
		else:
			i += 1


## A creature sent home hops away (HOP_COUNT hops, HOP_BOXES of its box, away from the base), fades over the end of
## the last hop, and is freed with a small puff. It costs nothing while nobody is going home.
func _sync_hops() -> void:
	var i: int = 0
	while i < _hops.size():
		var v: CreatureView = _hops[i]
		var k: float = (_fx_time - v.hop_t) / HOP_SECONDS
		if k >= 1.0:
			_sparkles.burst(Vector2(v.sprite.position.x, v.sprite.position.y), MapSparkles.Kind.DUST, 0.5)
			_release_sprite(v.sprite)
			_hops.remove_at(i)
			continue
		var run: float = k * HOP_BOXES * v.size_px * v.hop_side
		var hop: float = absf(sin(k * PI * float(HOP_COUNT))) * HOP_HEIGHT * v.size_px
		v.sprite.position = Vector2(v.center.x + run, v.center.y + v.feet - hop)
		v.sprite.rotation = 0.0
		v.sprite.flip_h = v.hop_side < 0.0
		var shown: float = 1.0 if k < 0.6 else 1.0 - (k - 0.6) / 0.4
		v.sprite.modulate = Color(shown, shown, shown, shown)
		i += 1


## A creature the sim already removed waits for its shot to land, and the effect clock stops
## in a pause. Hide it at once: the map then shows what the battle holds, and a tap on it
## cannot mislead. It stays hidden on resume and puffs when the shot lands. That is calmer
## than a whole creature showing again for a moment. It costs nothing per frame: _dying is
## empty unless a pop was waiting, and a hidden sprite stays hidden.
func _hide_dying() -> void:
	for v: CreatureView in _dying:
		v.sprite.visible = false


func _pop(v: CreatureView) -> void:
	var strength: float = 1.5 if v.boss else clampf(v.size_px / (CELL * 0.58), 0.6, 1.2)
	_sparkles.burst(v.center, MapSparkles.Kind.DEFEAT, strength)
	_release_sprite(v.sprite)


## Walkers follow the same round turns the roads are drawn with. `p` is in sub-units.
func _curve(p_sub: Vector2) -> Vector2:
	var p: Vector2 = p_sub * PX_PER_SUB
	var col: int = floori(p.x / CELL)
	var row: int = floori(p.y / CELL)
	if col < 0 or row < 0 or col >= Sim.MAP_COLUMNS or row >= level.rows:
		return p
	var t: int = _turn[row * Sim.MAP_COLUMNS + col]
	if t < 0:
		return p
	var a: Vector2 = Vector2(DIRS[t >> 2])
	var b: Vector2 = Vector2(DIRS[t & 3])
	var c: Vector2 = (Vector2(float(col), float(row)) + Vector2(0.5, 0.5)) * CELL
	var o: Vector2 = p - c
	var u: float = clampf(0.5 + (o.dot(b) - o.dot(a)) / CELL, 0.0, 1.0)
	var h: float = CELL * 0.5
	var corner: Vector2 = c + (a + b) * h
	var a0: float = (-b).angle()
	var delta: float = wrapf((-a).angle() - a0, -PI, PI)
	return corner + Vector2.from_angle(a0 + delta * u) * h


func _build_turns() -> void:
	_turn = PackedInt32Array()
	_turn.resize(Sim.MAP_COLUMNS * level.rows)
	_turn.fill(-1)
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			var at: Vector2i = Vector2i(c, r)
			if not level.is_road(at):
				continue
			var dirs: Array[int] = []
			for i: int in 4:
				var n: Vector2i = at + DIRS[i]
				var outside: bool = n.x < 0 or n.y < 0 or n.x >= Sim.MAP_COLUMNS or n.y >= level.rows
				if level.is_road(n) or (outside and level.kind_at(at) == LevelData.Kind.ENTRANCE):
					dirs.append(i)
			if dirs.size() == 2 and DIRS[dirs[0]] + DIRS[dirs[1]] != Vector2i.ZERO:
				_turn[r * Sim.MAP_COLUMNS + c] = dirs[0] * 4 + dirs[1]


## Finds the tunnels, bridges and stumps, so a map with none pays nothing each frame.
func _scan_features() -> void:
	_tunnels.clear()
	_layered = false
	_has_twins = false
	for r: int in level.rows:
		for c: int in Sim.MAP_COLUMNS:
			var at: Vector2i = Vector2i(c, r)
			match level.feature_at(at):
				LevelData.Feature.BRIDGE:
					_layered = true
				LevelData.Feature.STUMP:
					_has_twins = true
				LevelData.Feature.TUNNEL:
					_layered = true
					if not _tunnels.has(at):
						_add_tunnel(at)


## Records the straight run of tunnel tiles that starts at `first`, the way FeatureArt draws it.
func _add_tunnel(first: Vector2i) -> void:
	var run: TunnelRun = TunnelRun.new()
	run.vertical = MapArt.road_runs_vertically(level.grid, first)
	var step: Vector2i = Vector2i(0, 1) if run.vertical else Vector2i(1, 0)
	var last: Vector2i = first
	while level.feature_at(last + step) == LevelData.Feature.TUNNEL:
		last += step
	run.rect = Rect2(Vector2(first) * CELL, Vector2(last - first + Vector2i.ONE) * CELL)
	var at: Vector2i = first
	while true:
		_tunnels[at] = run
		if at == last:
			break
		at += step


## Which layer a walker is drawn in and how much of it shows. `px` is its place in local pixels
## before the road's turns. Under a bridge deck it is drawn below the deck; inside a tunnel it is
## drawn below the mound and fades out at the mouth it went in by and back in at the other; on a
## twin step it is not drawn, and a few sparkles show where it went in.
func _place_walker(v: CreatureView, e: EnemyState, px: Vector2) -> void:
	if v.flyer:
		return
	var under: bool = false
	var shown: float = 1.0
	# The step that ends this tick has progress UNIT and the walker already stands at the twin.
	var twin: bool = _has_twins and e.progress < Sim.UNIT and e.to_cell == battle.map.twin_of(e.from_cell)
	if twin and not v.twin:
		# A creature first seen on a twin step (a loaded game, a release) is not drawn at all.
		v.twin_t = _fx_time if v.placed else _fx_time - TWIN_FADE
		_sparkles.burst(_center_px(e.from_cell), MapSparkles.Kind.BUBBLE, 0.6)
	elif v.twin and not twin:
		v.landed_t = _fx_time
	v.twin = twin
	v.placed = true
	if twin:
		shown = clampf(1.0 - (_fx_time - v.twin_t) / TWIN_FADE, 0.0, 1.0)
	elif _layered:
		var cell: Vector2i = Vector2i(floori(px.x / CELL), floori(px.y / CELL))
		var feature: LevelData.Feature = level.feature_at(cell)
		if feature == LevelData.Feature.TUNNEL:
			under = true
			shown = _tunnel_shown(cell, px)
		elif feature == LevelData.Feature.BRIDGE and battle.map.under_bridge(e.from_cell, e.to_cell):
			under = true
	if not twin and _fx_time - v.landed_t < TWIN_FADE:
		shown = minf(shown, clampf((_fx_time - v.landed_t) / TWIN_FADE, 0.0, 1.0))
	if under != v.under:
		v.under = under
		v.sprite.reparent(_under if under else _entities, false)
	if shown != v.alpha:
		v.alpha = shown
		v.sprite.visible = shown > 0.0
		# The sheet is premultiplied, so fading scales every channel.
		v.sprite.modulate = Color(shown, shown, shown, shown)


## 1 at a tunnel's mouth, 0 TUNNEL_FADE cells inside it.
func _tunnel_shown(cell: Vector2i, px: Vector2) -> float:
	var run: TunnelRun = _tunnels.get(cell)
	if run == null:
		return 1.0
	var d: float = minf(px.y - run.rect.position.y, run.rect.end.y - px.y) if run.vertical else minf(px.x - run.rect.position.x, run.rect.end.x - px.x)
	return clampf(1.0 - d / (TUNNEL_FADE * CELL), 0.0, 1.0)


func _level_enemy_types() -> Array[StringName]:
	var out: Array[StringName] = []
	for w: WaveData in level.waves:
		for g: WaveGroup in w.groups:
			_add_enemy_closure(g.enemy, out)
	return out


## Adds `id` to `out` with every creature it can turn into or let out.
func _add_enemy_closure(id: StringName, out: Array[StringName]) -> void:
	var todo: Array[StringName] = [id]
	while not todo.is_empty():
		var next: StringName = todo.pop_back()
		if out.has(next):
			continue
		out.append(next)
		var t: EnemyType = battle.catalog.enemy(next)
		if t == null:
			continue
		if t.split_into != &"":
			todo.append(t.split_into)
		if not t.summon.is_empty():
			todo.append(StringName(t.summon["enemy"]))
		if not t.release.is_empty():
			todo.append(StringName(t.release["enemy"]))


## The highest tier a tower can reach in this battle (15.2): 3 on a level whose top tier is 3,
## else the lower of the level's top tier and the tower's own top.
func _look_top(id: StringName) -> int:
	if level.top_tier <= 3 or not battle.catalog.has_tower(id):
		return 3
	return mini(level.top_tier, battle.catalog.tower(id).top_tier())


## Makes sure the sheet has the pictures of what cards add: a tower from an `add_tower` card, and
## the creatures of a waiting risk card's `add_group`. Looks at the lists only when their sizes
## change. Returns true when the sheet grew and must be laid out again.
func _prepare_atlas() -> bool:
	var sizes: Vector2i = Vector2i(battle.card_effects.size(), battle.risk_waiting.size())
	if sizes == _prepared:
		return false
	_prepared = sizes
	var before: int = _atlas.entries.size()
	for effect: Dictionary in battle.card_effects:
		if String(effect.get("type", "")) == "add_tower":
			var added: StringName = StringName(effect.get("tower", ""))
			_atlas.add_tower_looks(added, _look_top(added))
			_lures = _lures or _lures_flyers(added)
	var wanted: Array[StringName] = []
	for card: Dictionary in battle.risk_waiting:
		if String(card.get("type", "")) == "add_group":
			_add_enemy_closure(StringName(card.get("enemy", "")), wanted)
	for id: StringName in wanted:
		_add_enemy_pictures(id)
	return _atlas.entries.size() != before


# Events.

func _on_fired(e: Dictionary) -> void:
	var tower: StringName = e["tower"]
	var cell: Vector2i = e["cell"]
	var spec: int = int(e["spec"])
	var look: int = MapShots.look_for(tower, spec)
	var v: TowerView = _towers.get(cell)
	var tier: int = 3
	var ids: Array = e["targets"]
	var ats: Array = e["at"]
	if v != null:
		v.kick_t = _fx_time
		v.kick_dur = KICK_TIME[look]
		v.kick_squash = KICK_SQUASH[look]
		# The tower leans away from its first target.
		var away: float = 1.0
		if not ats.is_empty() and Vector2(ats[0] as Vector2i).x * PX_PER_SUB > _center_px(cell).x:
			away = -1.0
		v.kick_lean = KICK_LEAN[look] * away
		tier = v.tier
	if look == MapShots.Look.THORNS:
		_fire_pulse(cell, ids, ats)
		return
	if look == MapShots.Look.SPARK:
		_fire_spark(cell, tier, spec, ids, ats)
		return
	if look == MapShots.Look.LIGHT:
		_fire_light(cell, tier, spec, ids, ats)
		return
	if MapShots.is_line(look):
		_fire_line(e, look, cell, ids, ats)
		return
	var splash_px: float = 0.0
	if MapShots.lands_on_spot(look):
		# A burst or a splash shows the tower's real splash, card effects included.
		var state: TowerState = battle.tower_at(cell)
		var splash: int = state.stats.splash if state != null and state.stats != null else 75
		splash_px = float(splash) / 100.0 * CELL
	for i: int in ids.size():
		var id: int = int(ids[i])
		var to: Vector2 = Vector2(ats[i] as Vector2i) * PX_PER_SUB
		var index: int = i
		if MapShots.has_sides(tower, tier, spec):
			index = 1 if to.x < _center_px(cell).x else 0
		var arrives: float = _shots.launch(look, MapShots.muzzle(tower, cell, tier, spec, index), to, id, _fx_time, splash_px)
		_arrival_ids[id] = maxf(float(_arrival_ids.get(id, 0.0)), arrives)
		_arrival_pos.append(to)
		_arrival_time.append(arrives)


## The Firefly Jar's spark: one bolt, a zigzag from the jar through each creature in hit order (the
## target, then its jumps). The bolt is one drawn shot, and a crackle shows on each creature as it
## reaches it.
func _fire_spark(cell: Vector2i, tier: int, spec: int, ids: Array, ats: Array) -> void:
	if ids.is_empty():
		return
	var from: Vector2 = MapShots.muzzle(&"firefly_jar", cell, tier, spec)
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in ids.size():
		points.append(Vector2(ats[i] as Vector2i) * PX_PER_SUB)
	var times: PackedFloat32Array = _shots.launch_spark(from, points, _fx_time)
	for i: int in ids.size():
		var before: Vector2 = from if i == 0 else points[i - 1]
		_note_arrival(int(ids[i]), points[i], times[i], i, MapShots.Look.SPARK, (points[i] - before).angle())


## The Lighthouse's beam: one beam to its target, as wide as the tower has built up (light_power), from the
## lamp, or from the reflector on the target's side for the Sweeping Lamp. The beam stays a moment, fading, so
## its width can be read. A hit mark shows on the creature at once.
func _fire_light(cell: Vector2i, tier: int, spec: int, ids: Array, ats: Array) -> void:
	if ids.is_empty():
		return
	var to: Vector2 = Vector2(ats[0] as Vector2i) * PX_PER_SUB
	var index: int = 1 if (MapShots.has_sides(&"lighthouse", tier, spec) and to.x < _center_px(cell).x) else 0
	var from: Vector2 = MapShots.muzzle(&"lighthouse", cell, tier, spec, index)
	var power: float = light_power(battle.tower_at(cell))
	var arrives: float = _shots.launch(MapShots.Look.LIGHT, from, to, int(ids[0]), _fx_time, 0.0, power, MapShots.LIGHT_HOLD)
	_note_arrival(int(ids[0]), to, arrives, 0, MapShots.Look.LIGHT, (to - from).angle())


## How much a Lighthouse has built up, 0 to 1: its `build` over its stats' `build_max`. Both are read by name,
## so a tower or a sim without them gives 0 and the beam is its narrowest.
static func light_power(state: Object) -> float:
	if state == null or not ("build" in state):
		return 0.0
	var stats: Object = state.get("stats") as Object
	if stats == null or not ("build_max" in stats):
		return 0.0
	var most: int = int(stats.get("build_max"))
	if most <= 0:
		return 0.0
	return clampf(float(int(state.get("build"))) / float(most), 0.0, 1.0)


## The Bramble Cottage's pulse: one ring of thorns that opens out from the cottage to its reach, and a
## hit mark on each creature as the ring reaches it. The ring is one drawn shot, however many it hits.
func _fire_pulse(cell: Vector2i, ids: Array, ats: Array) -> void:
	var state: TowerState = battle.tower_at(cell)
	var reach: float = float(state.stats.reach) / 100.0 * CELL if state != null and state.stats != null else CELL * 1.5
	var center: Vector2 = _center_px(cell)
	var arrives: float = _shots.launch(MapShots.Look.THORNS, center, center, -1, _fx_time, reach)
	for i: int in ids.size():
		var to: Vector2 = Vector2(ats[i] as Vector2i) * PX_PER_SUB
		var at_time: float = _fx_time + (arrives - _fx_time) * clampf(center.distance_to(to) / maxf(reach, 1.0), 0.2, 1.0)
		_note_arrival(int(ids[i]), to, at_time, i, MapShots.Look.THORNS, (to - center).angle())


## The Snow Fort's line: one snowball that rolls from the fort's center to the end of the sim's line
## (`to`), and a hit mark on each creature as it passes. The ball is as wide as the line. The Kite Post's line is one
## ribbon swept from its kite to the end of the line, in the same way, and it stays a moment after it arrives.
func _fire_line(e: Dictionary, look: int, cell: Vector2i, ids: Array, ats: Array) -> void:
	var state: TowerState = battle.tower_at(cell)
	var half: float = float(state.stats.line) / 200.0 * CELL if state != null and state.stats != null else CELL * 0.4
	var from: Vector2 = _center_px(cell)
	var hold: float = 0.0
	if look == MapShots.Look.KITE:
		var tv: TowerView = _towers.get(cell)
		from = MapShots.muzzle(&"kite_post", cell, tv.tier if tv != null else 1, tv.spec if tv != null else -1)
		hold = MapShots.RIBBON_HOLD
	var to: Vector2 = Vector2(e["to"] as Vector2i) * PX_PER_SUB if e.has("to") else from
	var arrives: float = _shots.launch(look, from, to, -1, _fx_time, half, 0.0, hold)
	var along: Vector2 = to - from
	for i: int in ids.size():
		var hit: Vector2 = Vector2(ats[i] as Vector2i) * PX_PER_SUB
		var u: float = clampf((hit - from).dot(along) / maxf(along.length_squared(), 1.0), 0.0, 1.0)
		_note_arrival(int(ids[i]), hit, _fx_time + (arrives - _fx_time) * u, i, look, along.angle())


## Remembers when the picture of a shot reaches creature `id` (so it puffs then, not before) and puts
## a hit mark there, for the first MapShots.MAX_MARKED creatures of a shot.
func _note_arrival(id: int, at: Vector2, at_time: float, index: int, look: int, angle: float) -> void:
	_arrival_ids[id] = maxf(float(_arrival_ids.get(id, 0.0)), at_time)
	_arrival_pos.append(at)
	_arrival_time.append(at_time)
	if index < MapShots.MAX_MARKED:
		_shots.add_hit(at, at_time, 1.0, look, angle)


func _on_popped(id: int) -> void:
	var v: CreatureView = _find_view(id)
	if v == null:
		return
	var delay: float = _delay_for(id, v.center)
	v.bubble_hold = _fx_time + delay
	_shots.add_ring(v.center, _fx_time + delay)
	_sparkles.burst(v.center, MapSparkles.Kind.BUBBLE, 0.7)


## A creature got through: a dull puff at the home and a heart that floats up (the sprite
## itself is freed by _release_unclaimed, as the sim already removed it).
func _on_leaked(e: Dictionary) -> void:
	var home: Vector2 = _center_px(level.base)
	var stolen: int = int(e.get("gold", 0))
	var boss: bool = _is_boss(e["enemy"])
	if int(e["lives"]) <= 0 and stolen > 0:
		# A steal (15.21) costs no life, so no heart: the pouch's coins spill out of the home and fly off.
		_sparkles.burst(home, MapSparkles.Kind.LEAK, 0.7)
		_shots.add_coins(home, _fx_time, WELL_COINS, 1.0)
		return
	var lives: int = maxi(int(e["lives"]), 1)
	_sparkles.burst(home, MapSparkles.Kind.LEAK, 1.4 if boss else (1.0 if lives > 1 else 0.8))
	_leaks.spawn(home, lives, boss, _fx_time)


## `extra` is the part of `gold` a Wishing Well added: round brass coins leap out of the defeat.
func _on_defeated(id: int, pos_sub: Vector2, gold: int, extra: int = 0) -> void:
	var v: CreatureView = _find_view(id)
	var at: Vector2 = pos_sub * PX_PER_SUB
	if v == null:
		_sparkles.burst(at, MapSparkles.Kind.DEFEAT, 1.0)
		if gold > 0:
			_shots.add_coin(at, _fx_time)
		if extra > 0:
			_shots.add_coins(at, _fx_time, WELL_COINS)
		return
	_gone.erase(id)
	_creatures.erase(id)
	v.center = at if v.flyer else _curve(pos_sub)
	v.sprite.position = Vector2(v.center.x, v.center.y + v.feet)
	v.item.bar = false
	var delay: float = _delay_for(id, v.center)
	v.pop_t = _fx_time + delay
	if gold > 0:
		_shots.add_coin(v.center, v.pop_t, 1.4 if v.boss else 1.0)
	if extra > 0:
		_shots.add_coins(v.center, v.pop_t, WELL_COINS + (2 if v.boss else 0), 1.3 if v.boss else 1.0)
	if delay <= 0.0:
		_pop(v)
	else:
		_dying.append(v)


## The Mender's ring spreads over its reach, and a "+" rises from each creature that gained health.
func _on_healed(e: Dictionary) -> void:
	var mender: CreatureView = _find_view(int(e["id"]))
	if mender != null:
		var type: EnemyType = battle.catalog.enemy(mender.type)
		var reach: float = float(type.heal_reach) / 100.0 * CELL if type != null else CELL
		_shots.add_pulse(mender.center, _fx_time, reach, MapShots.Hue.HEAL)
	var ids: Array = e["ids"]
	for i: int in mini(ids.size(), HEAL_MARKS):
		var v: CreatureView = _find_view(int(ids[i]))
		if v != null:
			_shots.add_plus(v.center, _fx_time)


## A poof where creatures are let out: a Puffball's split, a boss's summons or its health release.
func _on_released(e: Dictionary) -> void:
	var source: StringName = e["source"]
	var pos_sub: Vector2 = Vector2(e["pos"] as Vector2i)
	var type: EnemyType = battle.catalog.enemy(source)
	var at: Vector2 = pos_sub * PX_PER_SUB if type != null and type.flying else _curve(pos_sub)
	var boss: bool = type != null and type.boss
	_shots.add_pulse(at, _fx_time, CELL * (1.0 if boss else 0.5), MapShots.Hue.RELEASE)
	_sparkles.burst(at, MapSparkles.Kind.RELEASE, 1.4 if boss else 0.8)
	# Old Midnight calls Fluffles: a puff of pale seeds where they appear.
	if e.get("enemy", &"") == &"fluffle":
		_shots.add_seeds(at, _fx_time, 1.6 if boss else 1.0)


## Speed lines behind a boss that just got faster.
func _on_sped_up(id: int) -> void:
	var v: CreatureView = _find_view(id)
	if v == null:
		return
	_shots.add_whoosh(v.center, _fx_time, v.size_px, v.left)
	_sparkles.burst(Vector2(v.center.x, v.center.y + v.feet), MapSparkles.Kind.DUST, 1.0)


## A blink or a hop: sparkles where the creature was and where it landed. The creature itself snaps,
## because the sim holds the landing in `prev_pos`.
func _on_blinked(e: Dictionary) -> void:
	_sparkles.burst(_curve(Vector2(e["from"] as Vector2i)), MapSparkles.Kind.BUBBLE, 0.6)
	_sparkles.burst(_curve(Vector2(e["pos"] as Vector2i)), MapSparkles.Kind.BUBBLE, 0.6)


## A yawn: a soft ring spreads from the yawner, and a few sparkles show on the towers that doze (the
## doze mark itself shows on the next frame).
func _on_yawned(e: Dictionary) -> void:
	var at: Vector2 = _curve(Vector2(e["pos"] as Vector2i))
	_shots.add_pulse(at, _fx_time, CELL * (1.4 if _is_boss(e["enemy"]) else 0.8), MapShots.Hue.YAWN)
	var cells: Array = e["cells"]
	for i: int in mini(cells.size(), 3):
		_sparkles.burst(_tower_center(cells[i] as Vector2i) + Vector2(0.0, -CELL * 0.3), MapSparkles.Kind.BUBBLE, 0.4)


## A digger goes under or comes up: dirt at its feet.
func _on_dug(e: Dictionary, under: bool) -> void:
	var boss: bool = _is_boss(e["enemy"])
	var feet: Vector2 = _curve(Vector2(e["pos"] as Vector2i)) + Vector2(0.0, Silhouettes.FEET * Silhouettes.enemy_size(e["enemy"], CELL))
	if e["enemy"] == NIGHT_BOSS:
		# Old Midnight's cloak is a dig (15.19), but it pulls the night over itself, not dirt: pale sparkles.
		_sparkles.burst(feet, MapSparkles.Kind.BUBBLE, 1.2)
		if not under:
			_sparkles.burst(feet, MapSparkles.Kind.BUBBLE, 0.7)
		return
	_sparkles.burst(feet, MapSparkles.Kind.DUST, 1.2 if boss else 0.8)
	if not under:
		_sparkles.burst(feet, MapSparkles.Kind.DUST, 0.7)


func _on_break_started(cell: Vector2i) -> void:
	_shots.add_pulse(_center_px(cell), _fx_time, CELL * 0.45, MapShots.Hue.GATE)
	_sparkles.burst(_center_px(cell), MapSparkles.Kind.DUST, 0.6)


func _on_gate_broken(cell: Vector2i) -> void:
	var at: Vector2 = _center_px(cell)
	_shots.add_pulse(at, _fx_time, CELL * 0.8, MapShots.Hue.GATE)
	_sparkles.burst(at, MapSparkles.Kind.DUST, 1.5)
	_sparkles.burst(at, MapSparkles.Kind.SPLINTER, 1.2)


## A few small coins rise from the home when a wave pays its bonus.
func _on_wave_cleared(gold: int) -> void:
	if gold <= 0:
		return
	var home: Vector2 = _center_px(level.base)
	for i: int in 3:
		_shots.add_coin(home + Vector2((float(i) - 1.0) * 0.22 * CELL, 0.0), _fx_time + 0.12 * float(i), 1.1)


## A tower was hit (15.5): it jolts away from the creature. A creature that attacks every tower in
## reach (a stomp) makes one ring and one cloud of dust at its feet, however many towers it hits, and
## a puff on each tower. One that bites on foot shows teeth over the tower. A burst, a throw or a drop
## shows a small flash and a puff on the tower.
func _on_tower_hit(e: Dictionary) -> void:
	var cell: Vector2i = e["cell"]
	var at: Vector2 = _tower_center(cell)
	var id: int = int(e["id"])
	var attacker: CreatureView = _find_view(id)
	var tv: TowerView = _towers.get(cell)
	var type: EnemyType = battle.catalog.enemy(e["enemy"])
	var attack: Dictionary = type.tower_attack if type != null else {}
	var throw: int = MapShots.throw_look(e["enemy"])
	# A thrown rock hits when it lands, so the tower jolts then and not when the creature heaves.
	var thrown: bool = throw >= 0 and attacker != null and not attack.is_empty() and attack["pick"] != &"all"
	var lands: float = _fx_time
	if thrown:
		lands = _throw_at(attacker, throw, at)
	if tv != null:
		tv.kick_t = lands
		tv.kick_dur = HIT_KICK.x
		tv.kick_squash = HIT_KICK.y
		tv.kick_lean = HIT_KICK.z * (-1.0 if attacker != null and attacker.center.x > at.x else 1.0)
	if _is_decoy(StringName(e.get("tower", &""))):
		_shots.add_crumbs(at, lands)
	if thrown:
		return
	if _burst_at.has(id) and attack.is_empty():
		_spine_to(id, at, tv)
		return
	if attack.is_empty():
		_sparkles.burst(at, MapSparkles.Kind.DUST, 0.6)
		_shots.add_hit(at, _fx_time, 1.0, MapShots.Look.PEBBLE, 0.0)
	elif attack["pick"] == &"all":
		_sparkles.burst(_ground_px(cell), MapSparkles.Kind.DUST, 0.5)
		if not _stomped.has(id):
			_stomped[id] = true
			var feet: Vector2 = at
			if attacker != null:
				feet = Vector2(attacker.center.x, attacker.center.y + attacker.feet)
			_shots.add_pulse(feet, _fx_time, float(int(attack["reach"])) / 100.0 * CELL, MapShots.Hue.STOMP)
			_sparkles.burst(feet, MapSparkles.Kind.DUST, 1.4)
	elif not type.flying and int(attack["reach"]) <= BITE_REACH_MAX:
		_shots.add_bite(at, _fx_time)
	else:
		_sparkles.burst(at, MapSparkles.Kind.DUST, 0.6)
		_shots.add_hit(at, _fx_time, 1.0, MapShots.Look.PEBBLE, 0.0)


## A spine of a burst flies from where creature `id` burst to the tower at `at`, and the tower jolts when it lands.
## Only the first BURST_FLIERS fly in one call of play_events, so a crowd stays calm.
func _spine_to(id: int, at: Vector2, tv: TowerView) -> void:
	if _burst_fliers >= BURST_FLIERS:
		return
	_burst_fliers += 1
	var lands: float = _shots.launch(MapShots.Look.SPINE, _burst_at[id], at, -1, _fx_time)
	if tv != null:
		tv.kick_t = lands


## A creature heaves a rock at a tower: it arcs from the creature's raised hand to the tower and lands with
## rubble. A Dropper or Squallwing lets its stone fall from the net or the sack, a Goldnose nips from its snout tip
## and Grabblepaws reaches from the hand on the tower's side (MapShots.throw_from). Returns the time it lands.
func _throw_at(thrower: CreatureView, look: int, at: Vector2) -> float:
	var side: float = -1.0 if thrower.left else 1.0
	if look == MapShots.Look.GRAB:
		side = -1.0 if at.x < thrower.center.x else 1.0
	var from: Vector2 = thrower.center + MapShots.throw_from(look, thrower.size_px, side)
	return _shots.launch(look, from, at, -1, _fx_time)


## True for a Gingerbread House, or any tower whose kind is a decoy (15.21).
func _is_decoy(tower: StringName) -> bool:
	if tower == &"gingerbread_house":
		return true
	var type: TowerType = battle.catalog.tower(tower)
	return type != null and type.kind == &"decoy"


## Owed thorns land on a creature: a candy cane star opens round it. The creature may have left (a
## defeat in the same tick), so the star is put where the event says it stood.
func _on_thorns(e: Dictionary) -> void:
	var v: CreatureView = _find_view(int(e["id"]))
	var type: EnemyType = battle.catalog.enemy(e["enemy"])
	var pos_sub: Vector2 = Vector2(e["pos"] as Vector2i)
	var at: Vector2 = v.center if v != null else (pos_sub * PX_PER_SUB if type != null and type.flying else _curve(pos_sub))
	_shots.add_thorn_star(at, _fx_time)


## A Popthorn or Boomtum bursts (15.5): a ring of pale spines opens out where it stood, when it pops. The spines
## that reach towers come with the `tower_hit` events after it. Where it stood is where the event says, since the
## creature is already gone.
func _on_burst(e: Dictionary) -> void:
	var id: int = int(e["id"])
	var type: EnemyType = battle.catalog.enemy(e["enemy"])
	var pos_sub: Vector2 = Vector2(e["pos"] as Vector2i)
	var at: Vector2 = pos_sub * PX_PER_SUB if type != null and type.flying else _curve(pos_sub)
	var boss: bool = type != null and type.boss
	var when: float = _fx_time + _delay_for(id, at)
	_burst_at[id] = at
	_shots.add_spines(at, when, CELL * (BURST_RADIUS_BOSS if boss else BURST_RADIUS))


## A Cuckoo Clock holds creatures: the clock jolts and a brass ring opens out from it to its reach. The held
## creatures wear the `held` mark from their own state.
func _on_held(e: Dictionary) -> void:
	var cell: Vector2i = e["cell"]
	var tv: TowerView = _towers.get(cell)
	if tv != null:
		tv.kick_t = _fx_time
		tv.kick_dur = REPAIR_KICK.x
		tv.kick_squash = 0.05
		tv.kick_lean = 0.0
	var state: TowerState = battle.tower_at(cell)
	var reach: float = float(state.stats.reach) / 100.0 * CELL if state != null and state.stats != null and state.stats.reach > 0 else CELL
	_shots.add_pulse(_tower_center(cell), _fx_time, reach, MapShots.Hue.HOLD)


## A climber starts its step onto a closed gate: a little dust at the gate and a small hop ring.
func _on_climbed(cell: Vector2i) -> void:
	_sparkles.burst(_center_px(cell), MapSparkles.Kind.DUST, 0.6)
	_shots.add_pulse(_ground_px(cell), _fx_time, CELL * 0.45, MapShots.Hue.GATE)


## An attack or a burst was lost to a hush (15.23): a soft pale ring opens round the creature, with a small puff, so
## the quiet shows where it fell. A creature that has left the map is rung where the event says it stood.
func _on_hushed(e: Dictionary) -> void:
	var v: CreatureView = _find_view(int(e["id"]))
	var type: EnemyType = battle.catalog.enemy(e["enemy"])
	var pos_sub: Vector2 = Vector2(e["pos"] as Vector2i)
	var flies: bool = type != null and type.flying
	var at: Vector2 = v.center if v != null else (pos_sub * PX_PER_SUB if flies else _curve(pos_sub))
	var boss: bool = type != null and type.boss
	_shots.add_pulse(at, _fx_time, CELL * (0.9 if boss else 0.45), MapShots.Hue.HUSH)
	_sparkles.burst(at, MapSparkles.Kind.BUBBLE, 0.35)


## A Rooster Coop sends a walker home (15.22): it hops off, away from the base, in two small hops, and a small puff
## goes up where it stood and where it lands. Never hurt: no pop, no gold, no sparkles of a defeat. Its view is
## claimed here so it is not freed with the creatures that got through, and it is gone when the hops are done.
func _on_sent_home(e: Dictionary) -> void:
	var id: int = int(e["id"])
	var v: CreatureView = _find_view(id)
	var at: Vector2 = _curve(Vector2(e["pos"] as Vector2i))
	_sparkles.burst(Vector2(at.x, at.y + Silhouettes.FEET * Silhouettes.enemy_size(e["enemy"], CELL)), MapSparkles.Kind.DUST, 0.7)
	if v == null:
		return
	_gone.erase(id)
	_creatures.erase(id)
	v.hop_t = _fx_time
	v.hop_side = 1.0 if v.left else -1.0
	v.item.bar = false
	v.item.marks = 0
	v.alpha = 1.0
	v.center = at
	_hops.append(v)


## A Fluffle fluffs back to full health: a puff of pale seeds over it.
func _on_fluffed(e: Dictionary) -> void:
	var v: CreatureView = _find_view(int(e["id"]))
	var pos_sub: Vector2 = Vector2(e["pos"] as Vector2i)
	var at: Vector2 = v.center if v != null else _curve(pos_sub)
	_shots.add_seeds(at + Vector2(0.0, -CELL * 0.12), _fx_time, 1.0)


## A tower is knocked out: it jolts hard and a cloud of dust and a few twinkles rise from it. The dim
## look, the crack and the stars show from the next frame.
func _on_knocked_out(cell: Vector2i) -> void:
	var tv: TowerView = _towers.get(cell)
	if tv != null:
		tv.kick_t = _fx_time
		tv.kick_dur = OUT_KICK.x
		tv.kick_squash = OUT_KICK.y
		tv.kick_lean = OUT_KICK.z
	_sparkles.burst(_ground_px(cell), MapSparkles.Kind.DUST, 1.3)
	_sparkles.burst(_tower_center(cell) + Vector2(0.0, -CELL * 0.5), MapSparkles.Kind.BUBBLE, 0.5)


## A tower is repaired: a hop, a build sparkle at its foot and a "+" that rises from it.
func _on_repaired(cell: Vector2i) -> void:
	var tv: TowerView = _towers.get(cell)
	if tv != null:
		tv.kick_t = _fx_time
		tv.kick_dur = REPAIR_KICK.x
		tv.kick_squash = REPAIR_KICK.y
		tv.kick_lean = REPAIR_KICK.z
	_sparkles.burst(_ground_px(cell), MapSparkles.Kind.BUILD, 0.8)
	_shots.add_plus(_tower_center(cell), _fx_time)


## A Tinker's Shed mends: a hammer taps over each tower it mended (the first MEND_MARKS), a little
## later each, and the shed itself gives a small jolt.
func _on_mended(e: Dictionary) -> void:
	var cells: Array = e["cells"]
	for i: int in mini(cells.size(), MEND_MARKS):
		_shots.add_hammer(_tower_center(cells[i] as Vector2i), _fx_time + 0.06 * float(i))
	var shed: TowerView = _towers.get(e["cell"] as Vector2i)
	if shed != null:
		shed.kick_t = _fx_time
		shed.kick_dur = REPAIR_KICK.x
		shed.kick_squash = 0.06
		shed.kick_lean = 0.0


func _is_boss(id: StringName) -> bool:
	var type: EnemyType = battle.catalog.enemy(id)
	return type != null and type.boss


## A creature type's pictures; a flyer gets its lowered one too when a tower here can lure it.
func _add_enemy_pictures(id: StringName) -> void:
	var type: EnemyType = battle.catalog.enemy(id)
	_atlas.add_enemy(id, _lures and type != null and type.flying)


## True when this tower lures flyers (a Moth Lantern): lure_ms is on every stat block or none.
func _lures_flyers(tower: StringName) -> bool:
	var type: TowerType = battle.catalog.tower(tower)
	var stats: TowerStats = type.stats(1, -1) if type != null else null
	return stats != null and stats.lure_ms > 0


static func _mark_bit(mark: StringName) -> int:
	var i: int = Silhouettes.MARKS.find(mark)
	return (1 << i) if i >= 0 else 0


## Where a tower is drawn from, as Silhouettes.draw_tower takes it (the sheet draws it a little
## smaller about its ground line, MapAtlas.TOWER_SCALE).
func _tower_center(cell: Vector2i) -> Vector2:
	return _center_px(cell) + Vector2(0.0, Silhouettes.TOWER_GROUND * (1.0 - MapAtlas.TOWER_SCALE) * CELL)


func _find_view(id: int) -> CreatureView:
	var v: CreatureView = _creatures.get(id)
	if v == null:
		v = _gone.get(id)
	return v


## How long until the shot that hit this creature (or splashed it) arrives.
func _delay_for(id: int, at: Vector2) -> float:
	if _arrival_ids.has(id):
		return maxf(float(_arrival_ids[id]) - _fx_time, 0.0)
	var best: float = 0.0
	var best_d: float = CELL * 1.5
	for i: int in _arrival_pos.size():
		var d: float = _arrival_pos[i].distance_to(at)
		if d < best_d:
			best_d = d
			best = maxf(_arrival_time[i] - _fx_time, 0.0)
	return best


# Gates, layers and the sprite pool.

## The look of a placed gate (3.7): BROKEN while it is broken, then OPEN while the battle holds
## every gate open, then FIXED, else CLOSED.
static func gate_look(g: GateState, gates_open: bool) -> int:
	if g.broken:
		return MapArt.Gate.BROKEN
	if gates_open:
		return MapArt.Gate.OPEN
	return MapArt.Gate.FIXED if g.fixed else MapArt.Gate.CLOSED


## True for a gate with a sturdy share above 100 (a Gatehouse's reach holds it, 15.21). Read by name, so a sim
## without the field gives false.
static func is_sturdy(g: GateState) -> bool:
	return "sturdy_pct" in g and int(g.get("sturdy_pct")) > 100


func _sync_gates() -> void:
	var cells: Array[Vector2i] = []
	var looks: Array[int] = []
	var sturdy: Array[bool] = []
	var build: bool = battle.phase == Battle.Phase.BUILD
	var movable: bool = battle.gates_in_hand > 0 or not battle.gates.is_empty()
	var refused: bool = _refused_cell.x >= 0 and Time.get_ticks_msec() < _refused_until
	for s: Vector2i in level.sockets:
		var look: int = -1
		var strong: bool = false
		for g: GateState in battle.gates:
			if g.cell == s:
				look = gate_look(g, battle.gates_open)
				strong = is_sturdy(g)
		if look < 0 and build and movable:
			look = MapArt.Gate.SOCKET
		if refused and s == _refused_cell:
			look = MapArt.Gate.REFUSED
		if look >= 0:
			cells.append(s)
			looks.append(look)
			sturdy.append(strong)
	if not refused:
		_refused_cell = Vector2i(-1, -1)
	_gates.set_gates(cells, looks, sturdy)


## A breaker is working on the gate next to it: note which gate and how far along (0 to 1).
func _note_breaker(e: EnemyState) -> void:
	var total: int = maxi(int(_break_total.get(e.id, 0)), e.breaking)
	_break_total[e.id] = total
	var best: GateState = null
	var best_d: int = BREAK_REACH * BREAK_REACH
	for g: GateState in battle.gates:
		if g.broken:
			continue
		var d: Vector2i = Sim.center(g.cell) - e.pos
		var d2: int = d.x * d.x + d.y * d.y
		if d2 < best_d:
			best_d = d2
			best = g
	if best == null:
		return
	var progress: float = 1.0 - float(e.breaking) / float(total)
	var at: int = _crack_cells.find(best.cell)
	if at < 0:
		_crack_cells.append(best.cell)
		_crack_progress.append(progress)
	elif progress > _crack_progress[at]:
		_crack_progress[at] = progress


func _sync_layers() -> void:
	if not _shots.shots.is_empty():
		_track_shots()
	_shots.advance(_fx_time)
	_leaks.advance(_fx_time)
	_routes.advance(_real_dt)
	if _overpass != null and _routes.is_showing():
		_overpass.phase = _routes.phase
		_overpass.queue_redraw()
	if _marks.is_animated():
		_marks.set_pulse(0.5 + 0.5 * sin(float(Time.get_ticks_msec()) * 0.006))
	_gates.set_cracking(_crack_cells, _crack_progress, _fx_time)
	if not _crack_cells.is_empty() and _fx_time >= _dust_time:
		_dust_time = _fx_time + 0.3
		_dust_turn += 1
		_sparkles.burst(_center_px(_crack_cells[_dust_turn % _crack_cells.size()]), MapSparkles.Kind.DUST, 0.45)
	# Boost marks read each tower's own fields (3.1): the sim works them out when towers change.
	_boosted.clear()
	for t: TowerState in battle.towers:
		if t.kind == &"attack" and (t.got_pct > 0 or t.got_damage > 0):
			_boosted.append(_center_px(t.cell))
	_status.set_items(_status_items, _boosted, _dozing)
	if _damage or _grows:
		_status.set_towers(_tower_items)


## A shot follows its target while the target is still on the map. A pumpkin or a rocket comes down
## on its creature, which walks on while the shot flies, but never far from the spot the sim hit, so
## its splash area stays true (MapShots.aim_at).
func _track_shots() -> void:
	for s: MapShots.Shot in _shots.shots:
		var v: CreatureView = _creatures.get(s.target)
		if v != null:
			_shots.aim_at(s, v.center)


func _acquire_sprite() -> Sprite2D:
	var s: Sprite2D
	if _pool.is_empty():
		s = Sprite2D.new()
		s.centered = false
		s.region_enabled = true
		s.region_filter_clip_enabled = true
		s.texture = _atlas.get_texture()
		s.material = _premult
		_entities.add_child(s)
	else:
		s = _pool.pop_back()
		if s.get_parent() != _entities:
			s.reparent(_entities, false)
		s.modulate = Color.WHITE
	s.visible = true
	return s


func _release_sprite(s: Sprite2D) -> void:
	s.visible = false
	_pool.append(s)


## Called when the node enters the tree and after fit(): redraws the sheets only when the
## sharpness they need changed.
func _refresh_bake() -> void:
	if _atlas == null or not is_inside_tree():
		return
	var screen: float = get_viewport().get_final_transform().get_scale().x * get_global_transform_with_canvas().get_scale().x
	var wanted: float = clampf(roundf(screen * 4.0) / 4.0, 1.0, 2.0)
	if absf(wanted - _bake_scale) < 0.01:
		return
	_bake_scale = wanted
	_ground.bake(_bake_scale)
	if _features != null:
		_features.bake(_bake_scale)
	_rebake()


## Lays the sheet out again and refreshes every live sprite.
func _rebake() -> void:
	_atlas.bake(_bake_scale)
	_gates.refresh()
	var k: float = _atlas.texel_scale
	for cell: Vector2i in _towers:
		var v: TowerView = _towers[cell]
		var e: MapAtlas.Entry = _atlas.entry_for(MapAtlas.tower_key(v.type, v.tier, v.spec))
		v.sprite.region_rect = e.rect
		v.sprite.offset = -e.anchor * k
		v.sprite.scale = Vector2.ONE / k
		v.at_rest = true
	var all: Array[CreatureView] = []
	all.append_array(_creatures.values())
	all.append_array(_gone.values())
	all.append_array(_dying)
	all.append_array(_hops)
	for v: CreatureView in all:
		_set_picture(v, v.frame)


func _clear() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	_towers.clear()
	_creatures.clear()
	_gone.clear()
	_dying.clear()
	_hops.clear()
	_pool.clear()
	_status_items.clear()
	_boosted.clear()
	_dozing.clear()
	_tower_items.clear()
	_stomped.clear()
	_burst_at.clear()
	_crack_cells.clear()
	_crack_progress.clear()
	_break_total.clear()
	_atlas = null
	_ground = null
	_features = null
	_routes = null
	_overpass = null
	_under = null
	_tunnels.clear()
	_layered = false
	_has_twins = false
	_entities = null
	_shots = null
	_status = null
	_sparkles = null
	_leaks = null


func _center_px(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * CELL


func _ground_px(cell: Vector2i) -> Vector2:
	return _center_px(cell) + Vector2(0.0, Silhouettes.TOWER_GROUND * CELL)
