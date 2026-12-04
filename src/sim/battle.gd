# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name Battle
extends RefCounted
## One map being defended (docs/ARCHITECTURE.md 3.1). Every rule and number comes
## from docs/design/RULES.md; section numbers in comments are RULES sections.
##
## Every tower, creature and boss of RULES 5 and 6 runs here: attacking towers (with
## pulses, lines and lures since A12), Bells, Scarecrows and Bakeries; walkers, flyers
## and low flyers, bubbles, slows, frights, splits, heals, gate breakers, boss
## summons, speed ups and health releases; since A12 also regrow, mist, dazzle, naps and
## digging (regions 5 and 6), and growth, yawns and dozes, blinks and wake (regions 7 and
## 8). Twist, card and risk effects (contract 2.8) come in through create() and add_effects().
## Since A13: tiers 4 to 6, tower damage with knock-outs and repairs, and the level score
## (docs/ARCHITECTURE.md 15.2, 15.5, 15.6); and from region 9 on (A13c, 15.22), the Firefly
## Jar's jumps and the Tinker's Shed, the first support kind and beat tower; from region 10,
## hilltops, the Lighthouse's build up, the Gingerbread House (kind decoy) with decoys first
## and thorns, and cloaks (15.20, 15.22); from region 11, the Woodpecker Post's pecks, the
## Nettle Hut's stings, lends and the hit cap (15.22); from region 12, the Wishing Well, the
## Cuckoo Clock's holds and rests, bursts, drums and steals (15.5, 15.22); from region 13,
## stepping stones, the Gatehouse (kind guard) with its sturdy gates, the Dovecote's whole
## map, and climbers (15.20, 15.22); from region 14, the Weather Vane (kind vane), which bends
## flight lines and makes flyers hover (15.22); from region 15, the Library (kind hush) with its
## hushes, the Fox Den's pounce, and slippery creatures (15.22); from region 16, the Rooster
## Coop (kind crow), which sends walkers home, the Treehouse's growth, and fluff (15.22, 15.23).

enum Phase { BUILD, WAVE, WON, LOST }
const FORMAT: int = 1
const DONE: StringName = &"done"                       # a command was carried out

const PHASE_NAMES: PackedStringArray = ["build", "wave", "won", "lost"]
const AIM_NAMES: PackedStringArray = ["first", "last", "strong"]
## Load ceilings against tampered saves (contract 5.6). MAX_ENEMIES also holds the live
## creatures plus every creature still to come from releases, each counted with what it
## can still let out (a Puffball as 4, an Old Tusk that has not released as 5). Play
## stays far below it: one wave spawns at most 120 counting Puffs, at most 2 waves run
## at once, a release holds at most 4, and boss summons add a few dozen while a boss lives.
## It is also the most one group can hold with the Twist and its wave's risk card. Real
## groups stay at a tenth of it or less, with any real Twist or risk card (tests/save/).
const MAX_ENEMIES: int = 4000
## The most a wave's speed_pct effects (Twist and risk card) can make together: 10 times.
## A creature then moves at most (data speed plus speed ups) times 100 sub-units a tick,
## a few cells, and the move step's product stays near 10^10, far inside an int. Real
## play reaches 150 (tests/save/).
const MAX_SPEED_PCT: int = 1000
## The most any number of a tower's stat block may reach with the kept card effects:
## cost, reach, damage, reload_ms, splash, targets, boost_pct and boost_damage. Reach and
## splash times 200 are sub-units: 2 times 10^8 still fits a Vector2i, and its square an
## int. reload_ms times 100 is a saved reload timer, 10^8. Data allows at most 100,000
## and 128 tower_add effects (MAX_KEPT) at most 128,000 more, so only stacked tower_pct
## effects can pass it. Real cards stay at a tenth of it or less (tests/save/).
const MAX_TOWER_STAT: int = 1000000
## The most one gold gain may be with the kept card effects: the catalog's largest bounty,
## or a wave's clear bonus, at the wave's strength. Real play stays at a hundredth of it
## or less (tests/save/). Gold itself is held at most BIG, the most a save holds.
const MAX_GAIN: int = 1000000
const MAX_RELEASES: int = 1000
## Creatures that summon, and creatures that heal, that can be on the map at once after
## load. Each wave's tally holds its live creatures, its creatures still to come from
## releases and from its groups, each with what it can let out; a wave not started holds
## all of its groups. At most max_waves_running waves are on the map at once, so the
## largest that many tallies must stay within the ceiling. Play stays far below both:
## the two largest waves of any level hold 2 summoners (Double Trouble) and 12 healers
## (r4_l2), and of a run, with any risk card or every pack doubled, 2 and 14. A heal
## checks every creature on the map, so MAX_HEALERS keeps a heal tick cheap: 40 Menders
## among 4,000 creatures cost about 150 ms on the dev PC.
const MAX_SUMMONERS: int = 8
const MAX_HEALERS: int = 40
## Creatures that wake others (RULES 6.2, Wake), counted the same way (docs/ARCHITECTURE.md
## 14.7). The wake pass checks the creatures near each one, so this keeps a tampered save's
## wake pass cheap. Play stays far below: at most 6 Hootlings a wave (RULES 12.5).
const MAX_WAKERS: int = 40
## Creatures that lend armor or drum, counted the same way (docs/ARCHITECTURE.md 15.23); one
## that does both counts once. The aura passes measure the creatures near each one, so this
## keeps a tampered save's passes cheap. Play stays far below: at most 6 Potlids and 6
## Drumkins a wave (EXPANSION2 7.8), and a custom map at most 6 of each a wave and 2 bosses.
const MAX_AURAS: int = 40
## The most armor pecks can take from one creature (15.22): far above any armor and lend
## the data allows, so play never meets it.
const MAX_PECKS: int = 3000
## A sting lands every 10 ticks, 0.5 s (EXPANSION2 6.6), the first 0.5 s after the hit.
const STING_EVERY: int = 10
## The most one sting may deal a tick, as the data allows (15.21).
const MAX_STING: int = 100000
## The ids one heal event lists: the first in id order. The map marks at most 6. A `held`
## event lists as many (15.23).
const HEAL_EVENT_IDS: int = 6
## After a hold, 2.0 s before any Cuckoo Clock can hold the creature again (docs/ARCHITECTURE.md
## 15.22, EXPANSION2 6.8): a RULES number no balance pass tunes, so not in rules.json.
const REST_TICKS: int = 40
## What a hilltop adds to a tower's reach, in hundredths of a tile (docs/ARCHITECTURE.md
## 15.20, RULES 3.10): a RULES number no balance pass tunes, so not in rules.json.
const HILLTOP_REACH: int = 50
## How fast a walker moves on stepping stones, in percent (docs/ARCHITECTURE.md 15.20, RULES
## 3.11): a RULES number no balance pass tunes, so not in rules.json.
const STONE_PCT: int = 50
## A whole map tower's reach squared (15.22): above any distance squared on a map of
## MAP_ROWS_MAX rows, and far inside an int.
const WHOLE_MAP_SQ: int = 1 << 62
const NO_CELL: Vector2i = Vector2i(-1, -1)
const MAX_LIVES: int = 1000000
const ID_CEILING: int = 2147483648                     # 2^31
const BIG: int = 1000000000
## The highest score (docs/ARCHITECTURE.md 15.6, PROGRESSION 2.5), so play never makes a
## best that a save refuses.
const SCORE_MAX: int = 99999999
const SAVE_KEYS: PackedStringArray = [
	"format", "level", "relaxed", "twist", "effects", "risk", "tick", "phase", "waves_started",
	"running", "wave_start", "wave_risk", "gates_open", "gold", "lives", "start_lives",
	"gates_in_hand", "gates_added", "gates", "towers", "enemies", "releases", "next_id", "record",
]
const RECORD_KEYS: PackedStringArray = [
	"early_calls", "max_towers", "built", "max_tier", "max_gates_at_start", "gates_whole",
	"waves_cleared",
]
const ENEMY_KEYS: PackedStringArray = [
	"id", "type", "wave", "health", "max_health", "bubble", "bubble_ticks", "slow_pct",
	"slow_ticks", "summon_at", "heal_at", "breaking", "ups", "released",
]
## Optional on load and always written (docs/ARCHITECTURE.md 14.7); flyers add low_ticks.
const ENEMY_OPTIONAL: PackedStringArray = ["fright_pct", "fright_ticks"]
## Optional on load, 0 when missing, and written only when not 0, so a battle with none of
## them saves byte for byte as before (docs/ARCHITECTURE.md 15.23).
const ENEMY_IF_SET: PackedStringArray = ["pecks", "sting", "sting_ticks", "hold_ticks", "rest_ticks", "hush_ticks"]


## A batch of creatures being released at one spot (6.2). Internal.
class Release extends RefCounted:
	var enemy: StringName = &""
	var wave: int = 0
	var left: int = 0                                  # creatures still to come
	var next: int = 0                                  # the tick the next one appears
	var gap: int = 1                                   # ticks between two
	var from_cell: Vector2i = Vector2i.ZERO            # a released walker's step
	var to_cell: Vector2i = Vector2i.ZERO
	var progress: int = 0
	var to_node: int = -1                              # the node that step arrives at, never saved
	var pos: Vector2i = Vector2i.ZERO                  # a released flyer's start


## One wave with its effects folded in: the Twist plus the wave's risk card. Internal,
## worked out again on load.
class WaveMods extends RefCounted:
	var effects: Array[Dictionary] = []
	var groups: Array[WaveGroup] = []                  # counts changed, added groups last
	var speed_pct: int = 100


# Fixed for the whole battle. Read only.
var level: LevelData = null
var catalog: Catalog = null
var map: RoadMap = null
var relaxed: bool = false
var twist_effects: Array[Dictionary] = []              # the Twist, for the whole battle (13)

# State. Read only outside src/sim/.
var tick: int = 0
var phase: Phase = Phase.BUILD
var waves_started: int = 0                             # the next wave to start has this index
var running: Array[int] = []                           # indexes of the waves on the map, oldest first
var gold: int = 0
var lives: int = 0
var start_lives: int = 0
var gates_in_hand: int = 0
var gates: Array[GateState] = []                       # cell order
var towers: Array[TowerState] = []                     # cell order
var enemies: Array[EnemyState] = []                    # id order
var risk_waiting: Array[Dictionary] = []               # a risk card's effects waiting for the next wave; [] for none
var card_effects: Array[Dictionary] = []               # kept card effects, in the order taken (14.5, 14.6)
var gates_open: bool = false                           # a Gateless Night is on: gates block nothing (14.5)
var record_events: bool = true                         # bots set false for speed

var _wave_start: Array[int] = []                       # the tick each started wave began
var _wave_risk: Dictionary = {}                        # running wave index to its risk card's effects
var _wave_mods: Dictionary = {}                        # running wave index to its WaveMods
var _releases: Array[Release] = []                     # in the order they began
var _summoners: Array[EnemyState] = []                 # creatures with a summon, in id order
var _next_id: int = 0
var _crowd_most: int = 0                               # at least the crowd of _crowd(); never saved, load works it out
var _gates_added: int = 0                              # gates gained from cards (add_gates)
var _events: Array[Dictionary] = []
var _dist: PackedInt32Array = PackedInt32Array()       # walker distances per node for the closed set now
var _free_dist: PackedInt32Array = PackedInt32Array()  # distances per node with no gates (the breaker route)
var _closed_mask: PackedByteArray = PackedByteArray()  # per cell: 1 for a cell closed to walkers now
# Map features (14.2, RULES 3.5). On a map with none, no rule below costs anything a tick.
var _tunnel: PackedByteArray = PackedByteArray()       # per cell: 1 for a tunnel tile
var _stones: PackedByteArray = PackedByteArray()       # per cell: 1 for a stepping stone tile (15.20)
var _has_stones: bool = false                          # the map has stepping stones
var _has_stumps: bool = false                          # the map has twin steps
var _reach_features: bool = false                      # tunnels or stumps: walkers can be out of reach
var _has_rings: bool = false                          # a working Bell or Scarecrow stands
var _has_beats: bool = false                          # a working beat tower stands: a Cuckoo Clock, a Tinker's
                                                       # Shed or a Rooster Coop (15.22)
var _keeps_on: bool = false                            # some keep lamp's build up may be fading (15.22)
var _owing: Array[EnemyState] = []                     # creatures that owe thorns this tick, in id order (15.22)
var _cloakers: int = 0                                 # creatures with a cloak, on the map (15.22)
var _stings_on: bool = false                           # some creature may be stung (15.22)
var _lenders: Array[EnemyState] = []                   # creatures that lend armor, in id order (15.22)
var _lent_on: bool = false                             # some creature may hold a lend
var _drummers: Array[EnemyState] = []                  # creatures that drum, in id order (15.22)
var _drummed_on: bool = false                          # some creature may be drummed
var _holds_on: bool = false                            # some creature may be held or resting (15.22)
var _has_wells: bool = false                           # a working Wishing Well stands (15.22)
var _hovers_on: bool = false                           # some flyer may be hovering at a vane (15.22)
var _has_hushes: bool = false                          # a working Library stands (15.22)
var _hushes_on: bool = false                           # some creature may be hushed
var _fluffers: Array[EnemyState] = []                  # creatures that fluff, in id order (15.22)
# The aura passes, as the wake pass: per cell, a chain of the lenders (then the drummers)
# whose reach touches it.
var _aura_head: PackedInt32Array = PackedInt32Array()
var _aura_link: PackedInt32Array = PackedInt32Array()
var _aura_who: PackedInt32Array = PackedInt32Array()
# Tower damage (docs/ARCHITECTURE.md 15.5): the level's switch, and the creatures with a
# tower attack, in id order. Without the switch the list stays empty and nothing of 15.5 runs.
var _damage: bool = false
var _attackers: Array[EnemyState] = []
# Effects folded once (2.8), worked out again when they change.
var _banned: Array[StringName] = []
var _added_towers: Array[StringName] = []
var _tier_cap: int = 3
var _no_selling: bool = false
var _armor_add: int = 0
var _all_bubbles: bool = false
var _break_ms_of: Dictionary = {}                      # creature id to its Twist break time
var _gates_stay: bool = false
var _refund_pct: int = 0
var _stat_cache: Dictionary = {}                       # "type:tier:spec" to TowerStats with card effects
# What the star rules need (2.7).
var _early_calls: int = 0
var _max_towers: int = 0
var _built: Array[StringName] = []
var _max_tier: int = 0
var _max_gates_at_start: int = 0
var _gates_whole: bool = true
var _waves_cleared: int = 0
# Scratch for one tick: walkers bucketed by cell, and the flyers. Only creatures that can
# be hit are listed (docs/ARCHITECTURE.md 14.5). A bucket stays good until a creature
# moves, leaves the list, or starts or stops being out of reach, napping or low; so the
# towers step's bucket serves the next tick's rings when nothing of that happened.
var _head: PackedInt32Array = PackedInt32Array()
var _link: PackedInt32Array = PackedInt32Array()
var _flyer_list: PackedInt32Array = PackedInt32Array()
var _low_list: PackedInt32Array = PackedInt32Array()   # the low flyers (RULES 5.15), empty while none is low
var _bucket_ok: bool = false
var _removed: bool = false
# What a tick can skip (docs/ARCHITECTURE.md 14.12). None of this is saved: load works it out.
var _on_map: PackedInt32Array = PackedInt32Array()     # per wave: its creatures in `enemies`
var _downed: bool = false                              # a hit this tick took a creature to 0 health or less
var _frights_on: bool = false                          # some creature may be frightened
var _lows_on: bool = false                             # some flyer may be low
# Creatures with rules of their own (RULES 6.2, 6.3), in id order; gone ones leave at _compact().
var _watched: Array[EnemyState] = []                   # a speed up or a health release (6.3)
var _bubblers: Array[EnemyState] = []                  # a bubble (6.2, and Bubble Night)
var _actors: Array[EnemyState] = []                    # heals or breaks gates (6.2, 7.7)
var _timed: Array[EnemyState] = []                     # regrow, nap or dig
var _misters: Array[EnemyState] = []                   # mist
var _dazzlers: Array[EnemyState] = []                  # dazzle
var _nappers: int = 0                                  # creatures that nap, on the map
var _diggers: int = 0                                  # creatures that dig, on the map
var _misty: PackedByteArray = PackedByteArray()        # per cell: 1 when misty, worked out at the start of the towers step
var _hidden_set: bool = false                          # some creature may be marked hidden
var _yawners: Array[EnemyState] = []                   # a yawn (RULES 6.2)
var _wakers: Array[EnemyState] = []                    # a wake reach (RULES 6.2)
var _blinkers: int = 0                                 # creatures that blink, on the map
var _dozes_on: bool = false                            # some tower may be dozing
var _awake_set: bool = false                           # some creature may be marked awake
var _awake_list: Array[EnemyState] = []                # the creatures marked awake, to clear next time
# The wake pass: per cell, a chain of the wakers whose reach touches it (head, then links).
var _wake_head: PackedInt32Array = PackedInt32Array()
var _wake_link: PackedInt32Array = PackedInt32Array()
var _wake_who: PackedInt32Array = PackedInt32Array()   # the waker's offset in the pass's spots


## A Twist's effects apply first, then Relaxed (11, contract 3.1). Null when the level,
## the catalog or an effect is not valid, or when any wave with the Twist alone passes a
## wave effect ceiling of 5.6 (a battle no save of could load). Starting gold is held at
## most BIG, clamped after each step so no product can overflow.
static func create(level_data: LevelData, stats: Catalog, is_relaxed: bool, twist: Array[Dictionary]) -> Battle:
	if level_data == null or stats == null or stats.rules == null:
		return null
	if twist.size() > Modifiers.MAX_TWIST or not Modifiers.check(twist, stats, &"twist").is_empty():
		return null
	var battle: Battle = new()
	battle._setup(level_data, stats)
	battle.relaxed = is_relaxed
	battle.twist_effects = Modifiers.normalize_all(twist)
	for w: int in level_data.waves.size():
		if not battle._wave_effects_problem(w, []).is_empty():
			return null
	battle._fold()
	if not battle._tallies_fit():
		return null
	var rules: GameRules = stats.rules
	var lives_now: int = rules.start_lives
	var gold_now: int = level_data.start_gold
	for effect: Dictionary in battle.twist_effects:
		match String(effect["type"]):
			"start_gold_pct":
				gold_now = mini(gold_now * int(effect["pct"]) / 100 / 10 * 10, BIG)
			"set_lives":
				lives_now = effect["lives"]
	var given: int = battle._given_gates()
	var fixed: Array[Vector2i] = Modifiers.fixed_cells(battle.twist_effects)
	if fixed.size() > given or battle.map.seals(fixed):
		return null
	for cell: Vector2i in fixed:
		if not level_data.sockets.has(cell):
			return null
	battle.start_lives = lives_now
	battle.gold = gold_now
	if is_relaxed:
		# 11: Relaxed lives, and gold rounded up to a multiple of 10.
		battle.start_lives = lives_now * rules.relaxed_lives_pct / 100
		battle.gold = mini((gold_now * rules.relaxed_gold_pct + 999) / 1000 * 10, BIG)
	battle.lives = battle.start_lives
	for cell: Vector2i in fixed:
		var gate: GateState = GateState.new()
		gate.cell = cell
		gate.fixed = true
		battle.gates.append(gate)
	battle.gates_in_hand = given - fixed.size()
	battle._refresh_dist()
	return battle


func _setup(level_data: LevelData, stats: Catalog) -> void:
	level = level_data
	catalog = stats
	map = RoadMap.new(level_data)
	_free_dist = map.distances([])
	_head.resize(map.size())
	_closed_mask.resize(map.size())
	_tunnel.resize(map.size())
	_stones.resize(map.size())
	_misty.resize(map.size())
	_wake_head.resize(map.size())
	_aura_head.resize(map.size())
	_on_map.resize(level_data.waves.size())
	for i: int in map.size():
		match level.feature_at(Vector2i(i % Sim.MAP_COLUMNS, i / Sim.MAP_COLUMNS)):
			LevelData.Feature.TUNNEL:
				_tunnel[i] = 1
				_reach_features = true
			LevelData.Feature.STUMP:
				_has_stumps = true
				_reach_features = true
			LevelData.Feature.STONES:
				_stones[i] = 1
				_has_stones = true
	_refund_pct = stats.rules.refund_pct
	_damage = level_data.tower_damage


## One tick (8.1). Does nothing unless phase is WAVE. A battle at the tick ceiling (BIG,
## the most a save holds) is lost instead of passing it (contract 5.6): only a tampered
## save gets there, since a real battle would need years of play.
func step() -> void:
	if phase != Phase.WAVE:
		return
	if tick >= BIG:
		lives = 0
		phase = Phase.LOST
		_emit({"kind": &"lost"})
		return
	_spawn_step()
	_timer_step()
	_ring_step(true)
	if _has_hushes:
		_hush_step()
	if _has_beats:
		_beat_step()
	_move_step()
	if phase == Phase.LOST:
		_drop_thorns()
		tick += 1
		return
	_tower_step(true)
	_defeat_step()
	_wave_step()
	tick += 1


## The events since the last call, oldest first.
func take_events() -> Array[Dictionary]:
	var out: Array[Dictionary] = _events
	_events = []
	return out


# Player commands.

func place_tower(cell: Vector2i, type: StringName) -> StringName:
	if _over():
		return &"over"
	if level.kind_at(cell) != LevelData.Kind.SPOT:
		return &"not_a_spot"
	if tower_at(cell) != null:
		return &"occupied"
	if not _offered(type):
		return &"not_offered"
	var price: int = _tower_stats(type, 1, -1).cost
	if gold < price:
		return &"too_poor"
	gold -= price
	var tower: TowerState = TowerState.new()
	tower.cell = cell
	tower.type = type
	_pay(tower, price)
	var at: int = towers.size()
	for i: int in towers.size():
		if Sim.cell_before(cell, towers[i].cell):
			at = i
			break
	towers.insert(at, tower)
	_refresh_tower(tower)
	if _damage:
		tower.health = tower.stats.health                # 15.5: built at the full health of its tier
	_refresh_boosts()
	if not _built.has(type):
		_built.append(type)
	_max_towers = maxi(_max_towers, towers.size())
	_max_tier = maxi(_max_tier, 1)
	_emit({"kind": &"built", "cell": cell, "tower": type, "tier": 1, "spec": -1, "gold": price})
	return DONE


## spec 0 or 1 only from tier 2 to 3. Every other step takes -1 and keeps the tower's
## spec (docs/ARCHITECTURE.md 15.2).
func upgrade_tower(cell: Vector2i, spec: int = -1) -> StringName:
	if _over():
		return &"over"
	var tower: TowerState = tower_at(cell)
	if tower == null:
		return &"no_tower"
	var refusal: StringName = _upgrade_refusal(tower, spec)
	if refusal != &"":
		return refusal
	var next_spec: int = _next_spec(tower, spec)
	var price: int = _tower_stats(tower.type, tower.tier + 1, next_spec).cost
	gold -= price
	_pay(tower, price)
	tower.tier += 1
	tower.spec = next_spec
	var old_stats: TowerStats = tower.stats
	_refresh_tower(tower)
	_keep_damage(tower, old_stats.health)
	_fit_build(tower, old_stats)
	_fit_growth(tower)
	# 5.2: the timer keeps running but never stays above the new reload.
	tower.reload = mini(tower.reload, tower.stats.reload_ms * 100)
	_refresh_boosts()
	_max_tier = maxi(_max_tier, tower.tier)
	_emit({"kind": &"upgraded", "cell": cell, "tower": tower.type, "tier": tower.tier, "spec": tower.spec, "gold": price})
	return DONE


func sell_tower(cell: Vector2i) -> StringName:
	if _over():
		return &"over"
	var tower: TowerState = tower_at(cell)
	if tower == null:
		return &"no_tower"
	if _no_selling:
		return &"no_selling"
	var refund: int = sell_value(cell)
	gold = mini(gold + refund, BIG)
	towers.erase(tower)
	_refresh_boosts()
	_emit({"kind": &"sold", "cell": cell, "tower": tower.type, "tier": tower.tier, "spec": tower.spec, "gold": refund})
	return DONE


func set_aim(cell: Vector2i, aim: TowerState.Aim) -> StringName:
	if _over():
		return &"over"
	var tower: TowerState = tower_at(cell)
	if tower == null:
		return &"no_tower"
	if tower.kind != &"attack" or tower.stats.pulse:
		return &"no_aim"
	if aim < 0 or aim >= AIM_NAMES.size():
		return &"bad_aim"
	tower.aim = aim
	return DONE


## docs/ARCHITECTURE.md 15.5: repairs fully, only in a build phase, for repair_cost(cell).
## The price is not added to what the tower cost, so refunds do not change.
func repair_tower(cell: Vector2i) -> StringName:
	if _over():
		return &"over"
	var tower: TowerState = tower_at(cell)
	if tower == null:
		return &"no_tower"
	if not _damaged(tower):
		return &"not_damaged"
	if phase != Phase.BUILD:
		return &"repairs_locked"
	var price: int = _repair_price(tower)
	if gold < price:
		return &"too_poor"
	gold -= price
	if _mend(tower, price):
		_refresh_boosts()
	return DONE


## Every damaged tower, knocked out ones included, all or nothing, for repair_all_cost().
## One `repaired` event a tower, in spot order.
func repair_all() -> StringName:
	if _over():
		return &"over"
	var damaged: Array[TowerState] = []
	for tower: TowerState in towers:
		if _damaged(tower):
			damaged.append(tower)
	if damaged.is_empty():
		return &"not_damaged"
	if phase != Phase.BUILD:
		return &"repairs_locked"
	var cost: int = repair_all_cost()
	if gold < cost:
		return &"too_poor"
	gold -= cost
	var woke: bool = false
	for tower: TowerState in damaged:
		woke = _mend(tower, _repair_price(tower)) or woke
	if woke:
		_refresh_boosts()
	return DONE


func place_gate(cell: Vector2i) -> StringName:
	var refusal: StringName = _gate_refusal()
	if refusal != &"":
		return refusal
	if not level.sockets.has(cell):
		return &"not_a_socket"
	if _gate_at(cell) != null:
		return &"has_gate"
	if gates_in_hand <= 0:
		return &"no_gates_left"
	var closed: Array[Vector2i] = closed_cells()
	closed.append(cell)
	if map.seals(closed):
		return &"would_seal"
	gates_in_hand -= 1
	_add_gate(cell)
	_emit({"kind": &"gate_placed", "cell": cell})
	return DONE


## One step: the gate leaves its socket and closes the new one at the same moment (7.2).
func move_gate(from: Vector2i, to: Vector2i) -> StringName:
	var refusal: StringName = _gate_refusal()
	if refusal != &"":
		return refusal
	var gate: GateState = _gate_at(from)
	if gate == null:
		return &"no_gate"
	if gate.fixed:
		return &"fixed_gate"
	if not level.sockets.has(to):
		return &"not_a_socket"
	if _gate_at(to) != null:
		return &"has_gate"
	var closed: Array[Vector2i] = closed_cells()
	closed.erase(from)
	closed.append(to)
	if map.seals(closed):
		return &"would_seal"
	gates.erase(gate)
	_add_gate(to)
	_emit({"kind": &"gate_removed", "cell": from})
	_emit({"kind": &"gate_placed", "cell": to})
	return DONE


func remove_gate(cell: Vector2i) -> StringName:
	var refusal: StringName = _gate_refusal()
	if refusal != &"":
		return refusal
	var gate: GateState = _gate_at(cell)
	if gate == null:
		return &"no_gate"
	if gate.fixed:
		return &"fixed_gate"
	gates.erase(gate)
	gates_in_hand += 1
	_refresh_dist()
	_emit({"kind": &"gate_removed", "cell": cell})
	return DONE


## From BUILD: starts the next wave. In WAVE: an early call with its bonus (4.9).
func start_next_wave() -> StringName:
	var refusal: StringName = _wave_refusal()
	if refusal != &"":
		return refusal
	var early: bool = phase == Phase.WAVE
	if early:
		gold = mini(gold + _early_bonus(), BIG)
		_early_calls += 1
	_max_gates_at_start = maxi(_max_gates_at_start, gates.size())
	if gates.size() < level.gates:
		_gates_whole = false
	# 4.6: from now on, this build phase's purchases refund at the refund percent.
	for tower: TowerState in towers:
		tower.spent_before = mini(tower.spent_before + tower.spent_now, BIG)
		tower.spent_now = 0
	var index: int = waves_started
	# A waiting risk card changes this wave only (14.4, contract 2.8).
	if not risk_waiting.is_empty():
		_wave_risk[index] = risk_waiting
		risk_waiting = []
	var mods: WaveMods = _make_mods(index, _wave_risk.get(index, []))
	_wave_mods[index] = mods
	# 14.6 Iron Gate: every placed gate locks for good.
	if _gates_stay:
		for gate: GateState in gates:
			gate.fixed = true
	# 14.5 Gateless Night: gates stand open until the next build phase.
	if not gates_open and Modifiers.has_type(mods.effects, "gates_open"):
		gates_open = true
		_refresh_dist()
	_wave_start.append(tick)
	waves_started += 1
	running.append(index)
	phase = Phase.WAVE
	_emit({"kind": &"wave_started", "wave": index, "early": early})
	return DONE


## A picked card: its effects, checked first (contract 2.8). risk: a risk card, whose
## effects wait for the next wave that starts; a risk card that would take that wave past
## a ceiling of 5.6 (MAX_ENEMIES, MAX_SPEED_PCT, max health BIG) is a bad effect. Instant
## effects change the state once; the rest are kept for the rest of the battle. A card
## whose kept effects would take a tower stat past MAX_TOWER_STAT or a gold gain past
## MAX_GAIN is a bad effect.
func add_effects(effects: Array[Dictionary], risk: bool) -> StringName:
	if _over():
		return &"over"
	if effects.is_empty() or not Modifiers.check(effects, catalog, &"risk" if risk else &"card").is_empty():
		return &"bad_effect"
	var clean: Array[Dictionary] = Modifiers.normalize_all(effects)
	if not _entrances_ok(clean):
		return &"bad_effect"
	if risk:
		if not risk_waiting.is_empty():
			return &"risk_waiting"
		if clean.size() > Modifiers.MAX_WAITING or _wave_effects_problem(waves_started, clean) != "":
			return &"bad_effect"
		risk_waiting = clean
		return DONE
	var kept: Array[Dictionary] = []
	for effect: Dictionary in clean:
		if not Modifiers.INSTANT.has(String(effect["type"])):
			kept.append(effect)
	if card_effects.size() + kept.size() > Modifiers.MAX_KEPT:
		return &"bad_effect"
	var all_kept: Array[Dictionary] = card_effects.duplicate()
	all_kept.append_array(kept)
	if _card_effects_problem(all_kept) != "":
		return &"bad_effect"
	for effect: Dictionary in clean:
		match String(effect["type"]):
			"add_gates":
				var room: int = catalog.rules.max_gates - gates.size() - gates_in_hand
				var gained: int = clampi(int(effect["count"]), 0, maxi(room, 0))
				gates_in_hand += gained
				_gates_added += gained
			"add_gold":
				gold = mini(gold + int(effect["amount"]) + int(effect["per_wave"]) * _waves_cleared, BIG)
			"add_lives":
				# RULES 4.4: never above the starting lives, and a gain never lowers lives.
				lives = maxi(lives, mini(lives + int(effect["amount"]), start_lives))
	if not kept.is_empty():
		card_effects.append_array(kept)
		_effects_changed()
	return DONE


# Queries.

func tower_at(cell: Vector2i) -> TowerState:
	for tower: TowerState in towers:
		if tower.cell == cell:
			return tower
	return null


func enemy_with_id(id: int) -> EnemyState:
	var lo: int = 0
	var hi: int = enemies.size() - 1
	while lo <= hi:
		var mid: int = (lo + hi) / 2
		var found: int = enemies[mid].id
		if found == id:
			return enemies[mid]
		if found < id:
			lo = mid + 1
		else:
			hi = mid - 1
	return null


## [{"tower", "cost", "affordable", "numbers"}] for a free build spot; [] otherwise.
func build_options(cell: Vector2i) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if level.kind_at(cell) != LevelData.Kind.SPOT or tower_at(cell) != null:
		return out
	for type: StringName in _offered_list():
		var stats: TowerStats = _tower_stats(type, 1, -1, cell)   # the reach counts a hilltop (15.20)
		out.append({"tower": type, "cost": stats.cost, "affordable": gold >= stats.cost, "numbers": stats.numbers()})
	return out


func tower_numbers(cell: Vector2i) -> Dictionary:
	var tower: TowerState = tower_at(cell)
	if tower == null:
		return {}
	var numbers: Dictionary = tower.stats.numbers()
	numbers["got_pct"] = tower.got_pct
	numbers["got_damage"] = tower.got_damage
	numbers["boosting"] = tower.boosting
	numbers["spent"] = tower.spent_now + tower.spent_before
	numbers["sell"] = sell_value(cell)
	numbers["aim"] = tower.aim
	numbers["doze_ms"] = tower.doze_ticks * Sim.MS_PER_TICK
	# 15.5: 0 or false without tower damage.
	numbers["health"] = tower.health
	numbers["repair"] = _repair_price(tower)
	numbers["knocked_out"] = tower.knocked_out
	numbers["build"] = tower.build                      # 15.23: the build up now, 0 without one
	numbers["growth"] = tower.growth                    # 15.23: the growth now, 0 without one
	return numbers


## One entry, or two for the step to tier 3: {"spec", "cost", "refusal", "before", "after"}.
## From tier 3 up, one entry with spec -1 for the next tier on the same path, or none at
## the tower's full top (docs/ARCHITECTURE.md 15.2).
func upgrade_options(cell: Vector2i) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var tower: TowerState = tower_at(cell)
	if tower == null or tower.tier >= _full_top(tower.type):
		return out
	var specs: Array[int] = []
	if tower.tier == 2:
		specs.append_array([0, 1])
	else:
		specs.append(-1)
	var before: Dictionary = tower.stats.numbers()
	for spec: int in specs:
		var after: TowerStats = _tower_stats(tower.type, tower.tier + 1, _next_spec(tower, spec), cell)
		var refusal: StringName = &"over" if _over() else _upgrade_refusal(tower, spec)
		out.append({"spec": spec, "cost": after.cost, "refusal": refusal, "before": before, "after": after.numbers()})
	return out


## 4.6: this build phase's purchases in full, plus the refund percent of the rest, rounded
## down; less the repair price, never below 0 (docs/ARCHITECTURE.md 15.5).
func sell_value(cell: Vector2i) -> int:
	var tower: TowerState = tower_at(cell)
	if tower == null:
		return 0
	return _sell_value(tower)


## 15.5: 0 at full health, with no tower, or without tower damage.
func repair_cost(cell: Vector2i) -> int:
	var tower: TowerState = tower_at(cell)
	if tower == null:
		return 0
	return _repair_price(tower)


## 15.5: the sum of repair_cost over every tower; 0 when none is damaged.
func repair_all_cost() -> int:
	var total: int = 0
	for tower: TowerState in towers:
		total += _repair_price(tower)
	return total


func enemy_numbers(id: int) -> Dictionary:
	var enemy: EnemyState = enemy_with_id(id)
	if enemy == null:
		return {}
	var type: EnemyType = catalog.enemy(enemy.type)
	return {
		"health": enemy.health, "max_health": enemy.max_health, "armor": enemy.armor,
		"speed": enemy.speed * enemy.speed_pct * (100 - enemy.slow_pct) * (100 + enemy.drum_pct) * _stone_pct(enemy) / 100000000,
		"base_speed": enemy.speed,
		"flying": enemy.flying, "lives": enemy.lives, "bounty": enemy.bounty,
		"heal": _scaled(type.heal, enemy.wave) if type.heal > 0 else 0,
		"slow_pct": enemy.slow_pct, "slow_ms": enemy.slow_ticks * Sim.MS_PER_TICK,
		"bubble": enemy.bubble, "bubble_ms": enemy.bubble_ticks * Sim.MS_PER_TICK,
		"breaking_ms": enemy.breaking / 100,
		"out_of_reach": enemy.out_of_reach, "hidden": enemy.hidden, "awake": enemy.awake,
		"nap_ms": enemy.nap_ticks * Sim.MS_PER_TICK,
		"fright_pct": enemy.fright_pct, "fright_ms": enemy.fright_ticks * Sim.MS_PER_TICK,
		"low_ms": enemy.low_ticks * Sim.MS_PER_TICK,
		# 15.23: the sting and its time left, the pecks taken and the best lend; armor above
		# counts the lend and the pecks.
		"sting": enemy.sting, "sting_ms": enemy.sting_ticks * Sim.MS_PER_TICK, "pecks": enemy.pecks, "lent": enemy.lent,
		# 15.23: the hold's time left and the best drum; speed above counts the drum. The steal
		# at its wave's strength, 0 for none (S19).
		"held_ms": enemy.hold_ticks * Sim.MS_PER_TICK, "drum_pct": enemy.drum_pct,
		"steal": _scaled(type.steal, enemy.wave) if type.steal > 0 else 0,
		# 15.23: the hover's time left while it hovers at a vane, 0 when not hovering.
		"hover_ms": enemy.hover_ticks * Sim.MS_PER_TICK if enemy.hovering else 0,
		# 15.23: the hush's time left, 0 when not hushed.
		"hushed_ms": enemy.hush_ticks * Sim.MS_PER_TICK,
	}


## The sockets closed to walkers right now, in cell order: placed gates that are not
## broken, and none while a Gateless Night is on (contract 4.2).
func closed_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if gates_open:
		return out
	for gate: GateState in gates:
		if not gate.broken:
			out.append(gate.cell)
	return out


## Route lines (docs/ARCHITECTURE.md 4.8), one entry per entrance. "The next wave"
## includes the Twist and a waiting risk card; with gates_open waiting, every gate
## shows open (RULES 14.5). From region 13 (15.23) the break line also shows for a wave
## with a climber from that entrance. On it `cracks` holds the closed gates a breaker or a
## `break` climber would break, and the sturdy ones an `over` climber must break; `steps`
## holds the other closed gates an `over` climber would climb. So no gate is in both, and a
## gate that a climber and a breaker both reach is a crack. Sturdy is read for each socket
## from the towers now. From region 14 (15.23) `fly_via` is the cell of the vane that would
## bend a flyer from that entrance now, (-1, -1) for none.
func routes(closed: Array[Vector2i]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var next: WaveMods = _mods_for(waves_started) if waves_started < level.waves.size() else null
	var shut: Array[Vector2i] = closed
	if next != null and Modifiers.has_type(next.effects, "gates_open"):
		shut = []
	var dist: PackedInt32Array = map.distances(shut)
	for i: int in level.entrances.size():
		var fly: bool = false
		var breaker: bool = false
		var climber: bool = false
		if next != null:
			for group: WaveGroup in next.groups:
				if group.entrance != i:
					continue
				var type: EnemyType = catalog.enemy(group.enemy)
				if type.flying:
					fly = true
				elif _break_ms(group.enemy) > 0:
					if type.climb == &"over":
						climber = true
					else:
						breaker = true
		var walk_line: Array[Vector2i] = map.route(level.entrances[i], dist)
		var break_line: Array[Vector2i] = []
		var cracks: Array[Vector2i] = []
		var steps: Array[Vector2i] = []
		if breaker or climber:
			break_line = map.route(level.entrances[i], _free_dist)
			for cell: Vector2i in break_line:
				if not shut.has(cell):
					continue
				if breaker or _sturdy_at(cell) > 100:
					cracks.append(cell)
				else:
					steps.append(cell)
		var vane: TowerState = _bend_vane(Sim.center(level.entrances[i]), Sim.center(level.base))
		var via: Vector2i = vane.cell if vane != null else NO_CELL
		out.append({"entrance": i + 1, "walk": walk_line, "break": break_line, "cracks": cracks, "steps": steps, "fly": fly,
			"fly_via": via})
	return out


func seals(closed: Array[Vector2i]) -> bool:
	return map.seals(closed)


func wave_count() -> int:
	return level.waves.size()


## One row per group in spawn order, at that wave's strength, with the Twist and, for
## the next wave, a waiting risk card (9.1). `steal` is a Pickpocket's take there, 0 for
## none (S19).
func wave_preview(index: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if index < 0 or index >= level.waves.size():
		return out
	var mods: WaveMods = _mods_for(index)
	for group: WaveGroup in mods.groups:
		var type: EnemyType = catalog.enemy(group.enemy)
		out.append({
			"enemy": group.enemy, "count": group.count, "entrance": group.entrance + 1,
			"health": _max_health(group.enemy, index, mods), "bounty": _bounty(type.bounty, index),
			"heal": _scaled(type.heal, index) if type.heal > 0 else 0,
			"steal": _scaled(type.steal, index) if type.steal > 0 else 0,
		})
	return out


## {"refusal": &"" when the next wave can start, "early", "bonus"}.
func next_wave_info() -> Dictionary:
	var early: bool = phase == Phase.WAVE
	return {"refusal": _wave_refusal(), "early": early, "bonus": _early_bonus() if early else 0}


## {"won", "stars" (bits: 1, 2, 4), "lives_left", "waves_cleared", "score", "score_life",
## "score_worth"}; won, stars and the three score numbers only once WON, 0 before
## (docs/ARCHITECTURE.md 15.6). score_life is a life's value, and score_worth the gold plus
## every tower's sell value, before Relaxed halves the score.
func result() -> Dictionary:
	var won: bool = phase == Phase.WON
	var parts: Array[int] = _score_parts() if won else ([0, 0, 0] as Array[int])
	return {
		"won": won, "stars": _stars() if won else 0, "lives_left": maxi(lives, 0), "waves_cleared": _waves_cleared,
		"score": parts[0], "score_life": parts[1], "score_worth": parts[2],
	}


## The level score (docs/ARCHITECTURE.md 15.6, PROGRESSION 2.2). 0 unless WON.
func score() -> int:
	if phase != Phase.WON:
		return 0
	return _score_parts()[0]


## [score, life, worth]: a life is worth the level file's Normal starting gold times
## score_life_pct over 100, whatever a Twist or Relaxed did to this battle's gold; the
## worth is the gold held plus every tower's sell value, damaged ones at their damaged
## value. Lives times life plus worth, times score_relaxed_pct over 100 on Relaxed, each
## rounded down, at most SCORE_MAX. Every product stays far inside an int: lives are at
## most MAX_LIVES, a life at most 10^6, and the worth below 10^11.
func _score_parts() -> Array[int]:
	var rules: GameRules = catalog.rules
	var life: int = level.start_gold * rules.score_life_pct / 100
	var worth: int = gold
	for tower: TowerState in towers:
		worth += _sell_value(tower)
	var total: int = maxi(lives, 0) * life + worth
	if relaxed:
		total = total * rules.score_relaxed_pct / 100
	return [mini(total, SCORE_MAX), life, worth]


## The stars this battle can still earn, as bits (1, 2, 4), for the star lines in play.
## Once WON: the stars earned. Once LOST: 0. Relaxed: star 1 only (10.4).
func stars_possible() -> int:
	if phase == Phase.LOST:
		return 0
	if phase == Phase.WON:
		return _stars()
	if relaxed:
		return 1
	var bits: int = 1
	if lives >= catalog.rules.star2_lives:
		bits |= 2
	var star3_open: bool = _star3_met()
	if level.star3["kind"] == &"early_calls_at_least":
		# Every wave still to start could yet be called early, except one started from a build phase.
		var left: int = level.waves.size() - waves_started - (1 if phase == Phase.BUILD else 0)
		star3_open = _early_calls + maxi(left, 0) >= int(level.star3["value"])
	if star3_open:
		bits |= 4
	return bits


## True only while star 3 can still be earned and the action would break it (contract
## 3.1). &"build": one more `tower`. &"upgrade": a tower reaching `tier`. &"gate": one
## more gate placed, which loses the star only if a wave starts that way. Changes nothing.
func loses_star3(action: StringName, tower: StringName = &"", tier: int = 0) -> bool:
	if stars_possible() & 4 == 0:
		return false
	var value: int = level.star3["value"]
	match action:
		&"build":
			match level.star3["kind"]:
				&"towers_at_most":
					return towers.size() >= value
				&"tower_ban":
					return tower == level.star3["tower"]
				&"kinds_at_most":
					return not _built.has(tower) and _built.size() >= value
		&"upgrade":
			return level.star3["kind"] == &"tier_at_most" and tier > value
		&"gate":
			return level.star3["kind"] == &"gates_at_most" and gates.size() >= value
	return false


# The tick.

## Step 1: group spawns in wave data order, waves in start order, then releases (8.1).
## Two load ceilings of contract 5.6 hold in play too, so a save made after any tick
## loads. Once the next id reaches ID_CEILING no creature appears: a group's creature or
## a release's is left out, and the release goes on. An id is never used twice, since
## events, render and the save's id order each take an id to name one creature. A
## group's creature or a boss summon that would take the crowd past MAX_ENEMIES is left
## out too (_crowd_room). Only a tampered save comes near either ceiling.
func _spawn_step() -> void:
	for w: int in running:
		var elapsed: int = tick - _wave_start[w]
		var mods: WaveMods = _wave_mods[w]
		for group: WaveGroup in mods.groups:
			var since: int = elapsed - group.at_tick
			if since < 0 or since % group.every_ticks != 0 or since / group.every_ticks >= group.count:
				continue
			if _next_id >= ID_CEILING or not _crowd_room(group.enemy, 1):
				continue
			var enemy: EnemyState = _new_enemy(group.enemy, w)
			var cell: Vector2i = level.entrances[group.entrance]
			if enemy.flying:
				_fly(enemy, Sim.center(cell))
			else:
				enemy.from_cell = cell
				enemy.to_cell = cell
				enemy.to_node = map.node_of(cell)
				enemy.progress = Sim.UNIT
				enemy.step_dir = Vector2i.ZERO
			_add_enemy(enemy)
	# Boss summons (6.3): a batch begins at the boss's spot now. Summoners are kept in
	# spawn order; gone ones (health 0 or less) drop out. A napping one does nothing: its
	# timer pauses and goes on where it was when it wakes (DM, 2026-10-27).
	if not _summoners.is_empty():
		var alive: Array[EnemyState] = []
		for boss: EnemyState in _summoners:
			if boss.health <= 0:
				continue
			alive.append(boss)
			if boss.nap_ticks > 0:
				boss.summon_at += 1
				continue
			if boss.summon_at > tick:
				continue
			var summon: Dictionary = catalog.enemy(boss.type).summon
			if _crowd_room(summon["enemy"], summon["count"]):
				_begin_release(boss, summon["enemy"], summon["count"], summon["gap_ms"] / Sim.MS_PER_TICK, tick)
			boss.summon_at += summon["every_ms"] / Sim.MS_PER_TICK
		_summoners = alive
	# Releases that are due. A begun release always finishes (6.2).
	var r: int = 0
	while r < _releases.size():
		var release: Release = _releases[r]
		if release.next > tick:
			r += 1
			continue
		if _next_id < ID_CEILING:
			var enemy: EnemyState = _new_enemy(release.enemy, release.wave)
			if enemy.flying:
				_fly(enemy, release.pos)
			else:
				enemy.from_cell = release.from_cell
				enemy.to_cell = release.to_cell
				enemy.to_node = release.to_node
				enemy.progress = release.progress
				enemy.step_dir = release.to_cell - release.from_cell
			_add_enemy(enemy)
		release.left -= 1
		release.next += release.gap
		if release.left <= 0:
			_releases.remove_at(r)
		else:
			r += 1


## A release of `count` creatures at the source's spot, the first on tick `first` (6.2).
## With MAX_RELEASES under way, the most a save holds, it is left out (contract 5.6).
## Only a tampered save's crowd can get there: a real wave has a few at once.
func _begin_release(source: EnemyState, type: StringName, count: int, gap: int, first: int) -> void:
	if _releases.size() >= MAX_RELEASES:
		return
	var release: Release = Release.new()
	release.enemy = type
	release.wave = source.wave
	release.left = count
	release.next = first
	release.gap = gap
	release.from_cell = source.from_cell
	release.to_cell = source.to_cell
	release.to_node = source.to_node
	release.progress = source.progress
	release.pos = source.pos
	_releases.append(release)
	_emit({"kind": &"released", "id": source.id, "source": source.type, "enemy": type, "count": count, "pos": source.pos})


## Step 2 (8.1, docs/ARCHITECTURE.md 14.5). (a) Per creature in id order: bubbles, slows,
## heals, break timers. (b) Per creature in id order: regrow, nap and dig, then the fright
## and low timers. (c) Per tower in spot order: doze timers, then a keep lamp's build_idle
## (15.22). (d) Per creature in id order: yawns. (e) Wake. (f) Lends and drums (15.22).
## (g) Per creature in id order: hold, rest and hover timers. (h) Fluff. (i) Tower attacks (15.5). Bubble,
## slow, fright and low timers change only their own creature and
## send nothing, and heals and breaks read none of them but a breaker's own slow, so each
## runs as its own pass with the same results and events. A pass over a list holds only
## the creatures it can change, and a pass with nothing to do is skipped. A napping
## breaker's timer pauses (DM, 2026-10-27).
func _timer_step() -> void:
	for enemy: EnemyState in _bubblers:
		if enemy.bubble_ticks > 0:
			enemy.bubble_ticks -= 1
			if enemy.bubble_ticks == 0:
				enemy.bubble = true
	for enemy: EnemyState in enemies:
		if enemy.slow_ticks > 0:
			enemy.slow_ticks -= 1
			if enemy.slow_ticks == 0:
				enemy.slow_pct = 0
	for enemy: EnemyState in _actors:
		if enemy.heal_at > 0 and enemy.heal_at <= tick:
			_heal(enemy)
		if enemy.breaking > 0 and enemy.nap_ticks == 0 and enemy.hold_ticks == 0:
			_break_tick(enemy)                         # a held one's stops too (15.22)
	for enemy: EnemyState in _timed:
		# Regrow, nap and dig (RULES 6.2, 6.3), in that order. A timer that moves on does
		# so whether its effect happened or not.
		if enemy.regrows and enemy.regrow_at <= tick:
			_regrow(enemy)
		if enemy.nap_ticks > 0:
			enemy.nap_ticks -= 1
			if enemy.nap_ticks == 0:
				_bucket_ok = false
				_emit({"kind": &"woke", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})
		if enemy.digs:
			if enemy.dig_ticks > 0:
				enemy.dig_ticks -= 1
				if enemy.dig_ticks == 0:
					enemy.out_of_reach = false             # a bucket on a map with features looks again
					_bucket_ok = false
					_emit({"kind": &"surfaced", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})
			if enemy.dig_at <= tick:
				_dig(enemy)
	if _frights_on or _lows_on:
		_status_timers()
	if _dozes_on:
		_doze_timers()
	if _keeps_on:
		_keep_timers()
	for enemy: EnemyState in _yawners:
		if enemy.yawn_at <= tick:
			_yawn(enemy)
	if _awake_set or not _wakers.is_empty():
		_work_out_wake(true)
	_work_out_auras()
	if _holds_on or _hovers_on or _hushes_on:
		_hold_timers()
	if not _fluffers.is_empty():
		_fluff_step()
	if not _attackers.is_empty():
		_attack_step()


## Step 2(h), fluff (docs/ARCHITECTURE.md 15.22): each creature that fluffs, in id order, counts a
## tick with no damage, up to its fluff_ticks. At fluff_ticks with health below its max, it is back
## to full health and `fluffed` is sent. Any damage of 1 or more sets the count to 0 (_hit,
## _strike, _sting_ticks); a bubble pop is not damage. Out of reach, it takes no damage, so the
## count runs. No creature naps and fluffs (Catalog).
func _fluff_step() -> void:
	for enemy: EnemyState in _fluffers:
		if enemy.calm_ticks < enemy.fluff_ticks:
			enemy.calm_ticks += 1
		if enemy.calm_ticks == enemy.fluff_ticks and enemy.health < enemy.max_health:
			enemy.health = enemy.max_health
			_emit({"kind": &"fluffed", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})


## Step 2(i), tower attacks (docs/ARCHITECTURE.md 15.5, 15.22): each creature with a tower
## attack, in id order, runs its timer down by 50 * (100 - slow) a tick, as a breaker's
## timer runs (RULES 7.7), unless it naps. At 0 or less the timer adds every_ms * 100, so it
## attacks at most once a tick, and between ticks the timer is 1 to every_ms * 100. Then it
## attacks, unless it is out of reach: then that attack is lost. A held or hovering
## creature's timer stops, as a napping one's (15.22); a hushed one's runs and its attack is
## lost (_attack). Only a battle with tower damage lists attackers.
func _attack_step() -> void:
	for enemy: EnemyState in _attackers:
		if enemy.nap_ticks > 0 or enemy.hold_ticks > 0 or enemy.hovering:
			continue
		enemy.attack_left -= Sim.MS_PER_TICK * (100 - enemy.slow_pct)
		if enemy.attack_left > 0:
			continue
		var attack: Dictionary = catalog.enemy(enemy.type).tower_attack
		enemy.attack_left += int(attack["every_ms"]) * 100
		if not _attack_out_of_reach(enemy):
			_attack(enemy, attack)


## RULES 8.8 as _bucket() works it out, without marking the creature: a walker dug under,
## in a tunnel tile or on a twin step that is not done. Flyers never are.
func _attack_out_of_reach(enemy: EnemyState) -> bool:
	if enemy.flying:
		return false
	if enemy.dig_ticks > 0:
		return true
	if not _reach_features:
		return false
	if _has_stumps and enemy.progress < Sim.UNIT and _is_twin_step(enemy):
		return true
	return _tunnel[_cell_index(enemy.pos)] == 1


## 15.5: the working towers whose cell centers are within reach of the creature's center,
## compared squared. `nearest`: the nearest, a tie to spot order. `costly`: the most gold
## paid in, then the nearer, then spot order. `all`: every one, in spot order. A `nearest`
## or `costly` pick takes a working decoy within reach first: the nearest one, a tie to spot
## order. An attack with no tower in reach does nothing. Damage never scales with strength.
## Each hit on a decoy with thorns, the one that knocks it out included, makes the
## attacker owe them (15.22). A hushed creature's attack is lost (15.22, Hushes): when it
## would have hit a tower, `hushed` is sent in place of the hits (the sim engineer's call,
## S22, so the "shh" shows only where a hit was stopped).
func _attack(enemy: EnemyState, attack: Dictionary) -> void:
	var reach: int = int(attack["reach"]) * 200
	var reach_sq: int = reach * reach
	var pick: StringName = attack["pick"]
	var damage: int = attack["damage"]
	var picked: Array[TowerState] = []
	var best: TowerState = null
	var best_sq: int = 0
	var best_paid: int = 0
	var decoy: TowerState = null
	var decoy_sq: int = 0
	for tower: TowerState in towers:
		if tower.knocked_out:
			continue
		var d: Vector2i = Sim.center(tower.cell) - enemy.pos
		var dist_sq: int = d.x * d.x + d.y * d.y
		if dist_sq > reach_sq:
			continue
		if pick == &"all":
			picked.append(tower)
			continue
		if tower.kind == &"decoy":
			if decoy == null or dist_sq < decoy_sq:
				decoy = tower
				decoy_sq = dist_sq
			continue
		var paid: int = tower.spent_now + tower.spent_before
		var better: bool = best == null
		if not better and pick == &"costly" and paid != best_paid:
			better = paid > best_paid
		elif not better:
			better = dist_sq < best_sq
		if better:
			best = tower
			best_sq = dist_sq
			best_paid = paid
	if decoy != null:
		picked.append(decoy)
	elif best != null:
		picked.append(best)
	if enemy.hush_ticks > 0:
		if not picked.is_empty():
			_emit({"kind": &"hushed", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})
		return
	for tower: TowerState in picked:
		var thorns: int = tower.stats.thorns
		_hurt(tower, enemy, damage)
		if thorns > 0:
			if enemy.thorns == 0:
				_owing.append(enemy)
			enemy.thorns += thorns


## One hit on a working tower: its damage off the tower's health, never below 0. At 0 the
## tower is knocked out at once, and the Bakery boosts are worked out again (15.5).
func _hurt(tower: TowerState, enemy: EnemyState, damage: int) -> void:
	var lost: int = mini(damage, tower.health)
	tower.health -= lost
	_emit({"kind": &"tower_hit", "cell": tower.cell, "tower": tower.type, "id": enemy.id, "enemy": enemy.type, "damage": lost,
		"health": tower.health})
	if tower.health > 0:
		return
	tower.knocked_out = true
	# It loses what it built up and its growth (15.5, 15.22).
	tower.build = 0
	tower.build_id = -1
	tower.build_idle = 0
	tower.growth = 0
	_emit({"kind": &"knocked_out", "cell": tower.cell, "tower": tower.type})
	_refresh_boosts()


## Doze timers run down (6.2, Yawn), before new yawns land.
func _doze_timers() -> void:
	var dozing: bool = false
	for tower: TowerState in towers:
		if tower.doze_ticks > 0:
			tower.doze_ticks -= 1
			dozing = dozing or tower.doze_ticks > 0
	_dozes_on = dozing


## 15.22, step 2(c): each keep lamp's build_idle above 0 runs down by 1, and at 0 its build
## up fades to 0.
func _keep_timers() -> void:
	var on: bool = false
	for tower: TowerState in towers:
		if tower.build_idle > 0:
			tower.build_idle -= 1
			if tower.build_idle == 0:
				tower.build = 0
			else:
				on = true
	_keeps_on = on


## RULES 6.2, Yawn: every attacking tower whose center is within the yawn's reach of the
## yawner's center dozes, keeping the longer time. Its next yawn is yawn_ms on, whether it
## yawned or not: a napping creature does nothing (DM, 2026-10-27).
func _yawn(enemy: EnemyState) -> void:
	var type: EnemyType = catalog.enemy(enemy.type)
	enemy.yawn_at += type.yawn_ms / Sim.MS_PER_TICK
	if enemy.nap_ticks > 0:
		return
	var reach: int = type.yawn_reach * 200
	var reach_sq: int = reach * reach
	var ticks: int = type.doze_ms / Sim.MS_PER_TICK
	var cells: Array[Vector2i] = []
	for tower: TowerState in towers:
		if tower.kind != &"attack" or tower.knocked_out:
			continue                                       # a knocked out tower does nothing, dozing included (15.5)
		var d: Vector2i = Sim.center(tower.cell) - enemy.pos
		if d.x * d.x + d.y * d.y > reach_sq:
			continue
		tower.doze_ticks = maxi(tower.doze_ticks, ticks)
		_dozes_on = true
		cells.append(tower.cell)
	_emit({"kind": &"yawned", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos, "cells": cells})


## RULES 6.2, Wake, last in the timers step: every creature whose center is within a
## waker's reach of that waker's center is awake for this tick, the waker itself and out
## of reach and napping ones included. In play (`end_slows`) an awake creature's slow ends;
## on load only the marks are worked out. Each cell lists the wakers whose reach touches
## it, so a creature is measured only against those, and only the creatures marked awake
## last time are cleared. Hootlings walk in clumps, so this per-creature pass costs less
## than one per waker over the bucket, which would measure a crowd once per waker.
func _work_out_wake(end_slows: bool) -> void:
	for enemy: EnemyState in _awake_list:
		enemy.awake = false
	_awake_list.clear()
	_awake_set = false
	if _wakers.is_empty():
		return
	_wake_head.fill(-1)
	_wake_link.resize(0)
	_wake_who.resize(0)
	var rows: int = map.rows
	var last: int = Sim.MAP_COLUMNS - 1
	var spots: PackedInt64Array = PackedInt64Array()      # x, y and reach squared of each waker
	for waker: EnemyState in _wakers:
		var p: Vector2i = waker.pos
		var reach: int = catalog.enemy(waker.type).wake_reach * 200
		var reach_sq: int = reach * reach
		var k: int = spots.size()
		spots.append_array([p.x, p.y, reach_sq])
		# Positions are never below 0; a flyer may stand on the map's far edge, and counts
		# in the last column or row.
		var low: Vector2i = Sim.cell_of(p - Vector2i(reach, reach))
		var high: Vector2i = Sim.cell_of(p + Vector2i(reach, reach))
		for row: int in range(maxi(low.y, 0), mini(high.y, rows - 1) + 1):
			for column: int in range(maxi(low.x, 0), mini(high.x, last) + 1):
				# Only cells whose nearest point is in reach. Each cell's range is closed, so
				# it holds every position counted in it, the map's far edge included.
				var nx: int = clampi(p.x, column * Sim.UNIT, (column + 1) * Sim.UNIT) - p.x
				var ny: int = clampi(p.y, row * Sim.UNIT, (row + 1) * Sim.UNIT) - p.y
				if nx * nx + ny * ny > reach_sq:
					continue
				var cell: int = row * Sim.MAP_COLUMNS + column
				_wake_link.append(_wake_head[cell])
				_wake_who.append(k)
				_wake_head[cell] = _wake_who.size() - 1
	for enemy: EnemyState in enemies:
		var p: Vector2i = enemy.pos
		var i: int = _wake_head[mini(p.y / Sim.UNIT, rows - 1) * Sim.MAP_COLUMNS + mini(p.x / Sim.UNIT, last)]
		while i >= 0:
			var k: int = _wake_who[i]
			var dx: int = p.x - spots[k]
			var dy: int = p.y - spots[k + 1]
			if dx * dx + dy * dy <= spots[k + 2]:
				enemy.awake = true
				_awake_list.append(enemy)
				if end_slows:
					enemy.slow_pct = 0
					enemy.slow_ticks = 0
				break
			i = _wake_link[i]
	_awake_set = not _awake_list.is_empty()


## Step 2(f), lends and drums (docs/ARCHITECTURE.md 15.22, EXPANSION2 7.2). Also on load, so
## the panels read right. Each pass runs only while a creature lends (drums), or one may
## still hold a lend (a drum) that must go back to 0.
func _work_out_auras() -> void:
	if not _lenders.is_empty() or _lent_on:
		_lent_on = _aura_pass(_lenders, false)
	if not _drummers.is_empty() or _drummed_on:
		_drummed_on = _aura_pass(_drummers, true)


## One aura pass. A creature's `lent` (`drum_pct` for drums) is the best lend (drum) among the
## other creatures in `sources` whose reach holds its center, compared squared, and its
## armor follows a lend. A source out of reach still gives; a napping one gives nothing (DM,
## 2026-10-27). As the wake pass does, each cell lists the sources whose reach touches it,
## so a creature is measured only against those. The sources go in from the smallest value
## up, and a list is read from its last one in, so it runs from the biggest value down and
## a creature stops at the first source in reach: that is the best. Only a creature whose
## lend changed has its armor worked out again. True when some creature holds one.
func _aura_pass(sources: Array[EnemyState], drum: bool) -> bool:
	var rows: int = map.rows
	var last: int = Sim.MAP_COLUMNS - 1
	var order: PackedInt64Array = PackedInt64Array()      # value * 2^16 + the source's place in sources
	for n: int in sources.size():
		var source: EnemyState = sources[n]
		if source.nap_ticks == 0:
			order.append((source.drum_give if drum else source.lend_armor) * 65536 + n)
	order.sort()                                       # sources holds at most MAX_ENEMIES, below 2^16
	var spots: PackedInt64Array = PackedInt64Array()      # x, y, reach squared, value and id of each source
	spots.resize(order.size() * 5)
	if not order.is_empty():
		_aura_head.fill(-1)
		_aura_link.resize(0)
		_aura_who.resize(0)
	var k: int = 0
	for item: int in order:
		var source: EnemyState = sources[item % 65536]
		var x: int = source.pos.x
		var y: int = source.pos.y
		var reach: int = source.drum_reach if drum else source.lend_reach
		var reach_sq: int = reach * reach
		spots[k] = x
		spots[k + 1] = y
		spots[k + 2] = reach_sq
		spots[k + 3] = item / 65536
		spots[k + 4] = source.id
		# Positions are never below 0; a flyer may stand on the map's far edge, and counts in
		# the last column or row. Only cells whose nearest point is in reach.
		var row_end: int = mini((y + reach) / Sim.UNIT, rows - 1)
		var col_start: int = maxi((x - reach) / Sim.UNIT, 0) if x >= reach else 0
		var col_end: int = mini((x + reach) / Sim.UNIT, last)
		for row: int in range((y - reach) / Sim.UNIT if y >= reach else 0, row_end + 1):
			var ny: int = clampi(y, row * Sim.UNIT, (row + 1) * Sim.UNIT) - y
			var room: int = reach_sq - ny * ny
			if room < 0:
				continue
			for column: int in range(col_start, col_end + 1):
				var nx: int = clampi(x, column * Sim.UNIT, (column + 1) * Sim.UNIT) - x
				if nx * nx > room:
					continue
				var cell: int = row * Sim.MAP_COLUMNS + column
				_aura_link.append(_aura_head[cell])
				_aura_who.append(k)
				_aura_head[cell] = _aura_who.size() - 1
		k += 5
	var giving: bool = not spots.is_empty()
	var any: bool = false
	for enemy: EnemyState in enemies:
		var best: int = 0
		if giving:
			var p: Vector2i = enemy.pos
			var i: int = _aura_head[mini(p.y / Sim.UNIT, rows - 1) * Sim.MAP_COLUMNS + mini(p.x / Sim.UNIT, last)]
			while i >= 0:
				var j: int = _aura_who[i]
				i = _aura_link[i]
				if spots[j + 4] == enemy.id:
					continue
				var dx: int = p.x - spots[j]
				var dy: int = p.y - spots[j + 1]
				if dx * dx + dy * dy <= spots[j + 2]:
					best = spots[j + 3]
					break
		if drum:
			enemy.drum_pct = best
		elif best != enemy.lent:
			enemy.lent = best
			enemy.armor = maxi(0, enemy.own_armor + best - enemy.pecks)      # _set_armor(), inlined
		any = any or best > 0
	return any


## Armor now (docs/ARCHITECTURE.md 15.22): its own, plus the best lend, less its pecks, never
## below 0. Worked out again whenever one of them changes.
static func _set_armor(enemy: EnemyState) -> void:
	enemy.armor = maxi(0, enemy.own_armor + enemy.lent - enemy.pecks)


## Step 2(g), holds, hushes and hovers (docs/ARCHITECTURE.md 15.22): each creature in id order
## runs its hold down a tick, and when the hold ends its rest of REST_TICKS begins; otherwise a
## rest runs down. So a hold and a rest are never both above 0. The hold runs down whether or
## not the creature naps. Then a hush runs down, and a hovering flyer's hover, and at 0 it
## flies on.
func _hold_timers() -> void:
	var on: bool = false
	var hovers: bool = false
	var hushes: bool = false
	for enemy: EnemyState in enemies:
		if enemy.hush_ticks > 0:
			enemy.hush_ticks -= 1
			hushes = hushes or enemy.hush_ticks > 0
		if enemy.hold_ticks > 0:
			enemy.hold_ticks -= 1
			if enemy.hold_ticks == 0:
				enemy.rest_ticks = REST_TICKS
			on = true
		elif enemy.rest_ticks > 0:
			enemy.rest_ticks -= 1
			on = on or enemy.rest_ticks > 0
		if enemy.hovering:
			enemy.hover_ticks -= 1
			if enemy.hover_ticks == 0:
				enemy.hovering = false
			else:
				hovers = true
	_holds_on = on
	_hovers_on = hovers
	_hushes_on = hushes


## RULES 6.2, Regrow: unless it naps, it gains its regrow at its wave's strength (rounded
## half up, at least 1, as a heal), up to its max health.
func _regrow(enemy: EnemyState) -> void:
	var type: EnemyType = catalog.enemy(enemy.type)
	enemy.regrow_at += type.regrow_ms / Sim.MS_PER_TICK
	if enemy.nap_ticks == 0:
		enemy.health = mini(enemy.health + _scaled(type.regrow, enemy.wave), enemy.max_health)


## RULES 6.3: it digs under for dig_ms, and its next dig is dig_every_ms on.
func _dig(enemy: EnemyState) -> void:
	var type: EnemyType = catalog.enemy(enemy.type)
	enemy.dig_ticks = type.dig_ms / Sim.MS_PER_TICK
	enemy.dig_at += type.dig_every_ms / Sim.MS_PER_TICK
	enemy.out_of_reach = true
	_bucket_ok = false
	_emit({"kind": &"burrowed", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})


## Fright and low timers (5.13, 5.15). A flyer that stops being low leaves the low list,
## so the bucket is made again.
func _status_timers() -> void:
	var frights: bool = false
	var lows: bool = false
	for enemy: EnemyState in enemies:
		if enemy.fright_ticks > 0:
			enemy.fright_ticks -= 1
			if enemy.fright_ticks == 0:
				enemy.fright_pct = 0
			else:
				frights = true
		if enemy.low_ticks > 0:
			enemy.low_ticks -= 1
			if enemy.low_ticks == 0:
				_bucket_ok = false
			else:
				lows = true
	_frights_on = frights
	_lows_on = lows


## 6.2: every other creature within reach gains the heal, up to its max health. The
## event lists the first HEAL_EVENT_IDS creatures that gained health, in id order.
func _heal(mender: EnemyState) -> void:
	var type: EnemyType = catalog.enemy(mender.type)
	mender.heal_at += type.heal_ms / Sim.MS_PER_TICK
	var amount: int = _scaled(type.heal, mender.wave)
	var reach: int = type.heal_reach * 200
	var reach_sq: int = reach * reach
	var ids: Array[int] = []
	for other: EnemyState in enemies:
		if other == mender or other.health >= other.max_health:
			continue
		var d: Vector2i = other.pos - mender.pos
		if d.x * d.x + d.y * d.y > reach_sq or other.nap_ticks > 0:
			continue                                   # no heal reaches a napping creature (6.2)
		other.health = mini(other.health + amount, other.max_health)
		if ids.size() < HEAL_EVENT_IDS:
			ids.append(other.id)
	if not ids.is_empty():
		_emit({"kind": &"healed", "id": mender.id, "ids": ids})


## 7.7: a breaker's timer runs at (1 minus its slow), divided by the gate's sturdy share
## over 100 (docs/ARCHITECTURE.md 15.22): today's rate at 100, never below 50 a tick, and a
## change mid-break changes the rate at once and keeps the time so far. When it runs out the
## gate ahead breaks now and distances are worked out again (7.8). If the gate ahead is no
## longer closed (another breaker broke it), or a climber's gate is no longer sturdy, the
## breaking is over and it walks on: a climber climbs it.
func _break_tick(enemy: EnemyState) -> void:
	var ahead: Vector2i = map.node_cell(map.next_node(enemy.to_node, _free_dist))
	var gate: GateState = _gate_at(ahead) if _is_closed(ahead) else null
	if gate == null or (enemy.climb != &"" and gate.sturdy_pct <= 100):
		enemy.breaking = 0
		return
	enemy.breaking -= Sim.MS_PER_TICK * (100 - enemy.slow_pct) * 100 / gate.sturdy_pct
	if enemy.breaking > 0:
		return
	enemy.breaking = 0
	_break_gate(gate)


## 7.6: the gate breaks now, open to every walker until the next build phase, and distances
## are worked out again (7.8). `sturdy` is true when the gate was sturdy as it broke (a Gatehouse
## held it, sturdy_pct above 100), for the heavier break sound (DM, S23).
func _break_gate(gate: GateState) -> void:
	var sturdy: bool = gate.sturdy_pct > 100
	gate.broken = true
	_gates_whole = false
	_refresh_dist()
	_emit({"kind": &"gate_broken", "cell": gate.cell, "sturdy": sturdy})


## Step 3, rings, towers in spot order: every creature of the right kind in a Bell's
## ring gets its slow with the Bell's time left (8.5), and in a Scarecrow's ring its
## fright (5.13). A low flyer counts as a walker (5.15). Neither is a hit, so bubbles do
## not stop them, and neither reaches a creature out of reach or napping (8.8). An awake
## creature gets no slow (6.2, Wake). In a tick (`reuse`), a bucket still good from the
## last towers step serves.
func _ring_step(reuse: bool = false) -> void:
	if not _has_rings:
		return
	if not (reuse and _bucket_ok):
		_bucket(false)
	for tower: TowerState in towers:
		if (tower.kind != &"slow" and tower.kind != &"fright") or tower.knocked_out:
			continue
		var stats: TowerStats = tower.stats
		var fright: bool = tower.kind == &"fright"
		var ticks: int = (stats.fright_ms if fright else stats.slow_ms) / Sim.MS_PER_TICK
		if ticks <= 0:
			continue
		if fright:
			_frights_on = true
		var reach: int = stats.reach * 200
		var reach_sq: int = reach * reach
		var center: Vector2i = Sim.center(tower.cell)
		var pct: int = stats.fright_pct if fright else stats.slow_pct
		var ring: PackedInt32Array = PackedInt32Array()
		if stats.hits_ground:
			for cell: int in tower.near_cells:
				var i: int = _head[cell]
				while i >= 0:
					ring.append(i)
					i = _link[i]
		ring.append_array(_flyer_list if stats.hits_air else _low_list)
		# The range check, _slow() and _fright() inlined: the busiest loop of the step.
		var wake: bool = _awake_set
		var cx: int = center.x
		var cy: int = center.y
		for i: int in ring:
			var enemy: EnemyState = enemies[i]
			var p: Vector2i = enemy.pos
			var dx: int = p.x - cx
			var dy: int = p.y - cy
			if dx * dx + dy * dy > reach_sq or enemy.health <= 0:
				continue
			if fright:
				var held: int = enemy.fright_pct
				if pct > held:
					enemy.fright_pct = pct
					enemy.fright_ticks = ticks
				elif pct == held and ticks > enemy.fright_ticks:
					enemy.fright_ticks = ticks
				continue
			if wake and enemy.awake:
				continue
			var slow: int = enemy.slow_pct
			if pct > slow:
				enemy.slow_pct = pct
				enemy.slow_ticks = ticks
			elif pct == slow and ticks > enemy.slow_ticks:
				enemy.slow_ticks = ticks


## Step 3, after Bells and Scarecrows and before the beat towers: Libraries, in spot order
## (docs/ARCHITECTURE.md 15.22, Hushes). Every tick, each creature of a working Library's hits
## kind in its ring that can be hit (the bucket, as a ring reads it: a low flyer counts as a
## walker, 5.15) gets hush_ticks of at least hush_ms / 50, so the hush lingers hush_ms after it
## leaves. Bosses too, for the whole time (EXPANSION2 6.13). A hush is not a hit and not a
## slow: hidden, cloaked, slippery, awake and held creatures are hushed too. No event: the
## render reads hush_ticks.
func _hush_step() -> void:
	if not _bucket_ok:
		_bucket(false)
	for tower: TowerState in towers:
		if tower.kind != &"hush" or tower.knocked_out:
			continue
		var stats: TowerStats = tower.stats
		var ticks: int = stats.hush_ms / Sim.MS_PER_TICK
		var reach: int = stats.reach * 200
		var reach_sq: int = reach * reach
		var center: Vector2i = Sim.center(tower.cell)
		var ring: PackedInt32Array = PackedInt32Array()
		if stats.hits_ground:
			for cell: int in tower.near_cells:
				var i: int = _head[cell]
				while i >= 0:
					ring.append(i)
					i = _link[i]
		ring.append_array(_flyer_list if stats.hits_air else _low_list)
		for i: int in ring:
			var enemy: EnemyState = enemies[i]
			var d: Vector2i = enemy.pos - center
			if enemy.health <= 0 or d.x * d.x + d.y * d.y > reach_sq:
				continue
			if ticks > enemy.hush_ticks:
				enemy.hush_ticks = ticks
				_hushes_on = true


## Step 3, after Bells and Scarecrows: the beat towers, each kind in spot order
## (docs/ARCHITECTURE.md 15.22): Cuckoo Clocks (region 12), then Tinker's Sheds (region 9), then
## Rooster Coops (region 16). A
## beat runs down 5,000 a tick, 50 ms at rate 100, and no boost ever speeds it. At 0 or less
## a tower with something to act on acts and adds its reload; one with nothing waits at 0,
## as a pulse does. A knocked out tower does nothing and its timer waits (15.5).
func _beat_step() -> void:
	for tower: TowerState in towers:
		if tower.kind != &"hold" or tower.knocked_out:
			continue
		tower.reload -= Sim.MS_PER_TICK * 100
		if tower.reload > 0:
			continue
		if not _bucket_ok:
			_bucket(false)
		var ids: Array[int] = _hold_from(tower)
		if ids.is_empty():
			tower.reload = 0
			continue
		_reloaded(tower, tower.stats)
		_emit({"kind": &"held", "cell": tower.cell, "ids": ids})
	for tower: TowerState in towers:
		if tower.kind != &"mend" or tower.knocked_out:
			continue
		tower.reload -= Sim.MS_PER_TICK * 100
		if tower.reload > 0:
			continue
		var cells: Array[Vector2i] = _mend_from(tower)
		if cells.is_empty():
			tower.reload = 0
			continue
		_reloaded(tower, tower.stats)
		_emit({"kind": &"mended", "cell": tower.cell, "cells": cells})
	for tower: TowerState in towers:
		if tower.kind != &"crow" or tower.knocked_out:
			continue
		tower.reload -= Sim.MS_PER_TICK * 100
		if tower.reload > 0:
			continue
		if not _bucket_ok:
			_bucket(false)                             # again after a crow before it sent some home
		var sent: Array[EnemyState] = _crow_from(tower)
		if sent.is_empty():
			tower.reload = 0
			continue
		_reloaded(tower, tower.stats)
		for enemy: EnemyState in sent:
			_emit({"kind": &"sent_home", "cell": tower.cell, "tower": tower.type, "spec": tower.spec, "id": enemy.id,
				"enemy": enemy.type, "pos": enemy.pos})
			enemy.health = 0
		_removed = true
		_compact()


## 15.22, Crows: the walkers in the coop's ring that can be hit (in the bucket: not out of reach,
## not napping) and are not bosses, hidden, cloaked, slippery and held ones included, since
## crowing is not a hit. Up to `targets` of them with the most health left, a tie to the lower
## id, in that order; [] for none. Flyers never go home, low ones included: the coop acts on
## walkers (the sim engineer's call, S23). The caller removes them at once, with no bounty, no
## lives, and no burst, split or release.
func _crow_from(coop: TowerState) -> Array[EnemyState]:
	var stats: TowerStats = coop.stats
	var reach: int = stats.reach * 200
	var reach_sq: int = reach * reach
	var center: Vector2i = Sim.center(coop.cell)
	var found: Array[EnemyState] = []
	for cell: int in coop.near_cells:
		var i: int = _head[cell]
		while i >= 0:
			var enemy: EnemyState = enemies[i]
			i = _link[i]
			var d: Vector2i = enemy.pos - center
			if enemy.health <= 0 or d.x * d.x + d.y * d.y > reach_sq or catalog.enemy(enemy.type).boss:
				continue
			found.append(enemy)
	var sent: Array[EnemyState] = []
	while sent.size() < stats.targets and not found.is_empty():
		var best: int = 0
		for k: int in range(1, found.size()):
			var a: EnemyState = found[k]
			var b: EnemyState = found[best]
			if a.health > b.health or (a.health == b.health and a.id < b.id):
				best = k
		sent.append(found[best])
		found.remove_at(best)
	return sent


## 15.22, Holds: every creature of the clock's hits kind in its ring that can be hit (the
## bucket, as a ring reads it: a low flyer counts as a walker, 5.15) and is not held, hovering
## or resting gets hold_ms / 50 ticks of hold, a boss hold_ms / 100 (EXPANSION2 6.8: half,
## rounded down to a multiple of 50 ms). A boss whose half rounds to 0 is not held. Hidden,
## cloaked and awake creatures are held too: a hold is not a hit and not a slow. Returns
## the ids of the first HEAL_EVENT_IDS held, in id order; [] when it held none.
func _hold_from(clock: TowerState) -> Array[int]:
	var stats: TowerStats = clock.stats
	var reach: int = stats.reach * 200
	var reach_sq: int = reach * reach
	var center: Vector2i = Sim.center(clock.cell)
	var ring: PackedInt32Array = PackedInt32Array()
	if stats.hits_ground:
		for cell: int in clock.near_cells:
			var i: int = _head[cell]
			while i >= 0:
				ring.append(i)
				i = _link[i]
	ring.append_array(_flyer_list if stats.hits_air else _low_list)
	var ticks: int = stats.hold_ms / Sim.MS_PER_TICK
	var boss_ticks: int = stats.hold_ms / (2 * Sim.MS_PER_TICK)
	var held: PackedInt32Array = PackedInt32Array()
	for i: int in ring:
		var enemy: EnemyState = enemies[i]
		if enemy.health <= 0 or enemy.hold_ticks > 0 or enemy.rest_ticks > 0 or enemy.hovering:
			continue
		var d: Vector2i = enemy.pos - center
		if d.x * d.x + d.y * d.y > reach_sq:
			continue
		var length: int = boss_ticks if catalog.enemy(enemy.type).boss else ticks
		if length <= 0:
			continue
		enemy.hold_ticks = length
		held.append(i)
	var ids: Array[int] = []
	if held.is_empty():
		return ids
	_holds_on = true
	held.sort()                                        # indexes in enemies run in id order
	for n: int in mini(held.size(), HEAL_EVENT_IDS):
		ids.append(enemies[held[n]].id)
	return ids


## 15.22, Mend: the working towers other than the shed whose centers are within its reach
## and that are damaged. With mend_all every one; otherwise the one with the lowest health
## as a share of its max (health * other max compared, below 10^12), a tie to spot order.
## Each gains `mend`, up to its max. Returns their cells in spot order; [] for none. Without
## tower damage no tower is ever damaged.
func _mend_from(shed: TowerState) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not _damage:
		return cells
	var stats: TowerStats = shed.stats
	var reach: int = stats.reach * 200
	var reach_sq: int = reach * reach
	var center: Vector2i = Sim.center(shed.cell)
	var picked: Array[TowerState] = []
	var best: TowerState = null
	for other: TowerState in towers:
		if other == shed or other.knocked_out or not _damaged(other):
			continue
		var d: Vector2i = Sim.center(other.cell) - center
		if d.x * d.x + d.y * d.y > reach_sq:
			continue
		if stats.mend_all:
			picked.append(other)
		elif best == null or other.health * best.stats.health < best.health * other.stats.health:
			best = other
	if best != null:
		picked.append(best)
	for other: TowerState in picked:
		other.health = mini(other.health + stats.mend, other.stats.health)
		cells.append(other.cell)
	return cells


## Step 4: movement, in id order. A creature at the base center is removed and costs its
## lives, or takes its steal (15.22). A napping or held creature stays where it is (6.2,
## 15.22). A blink that is due comes first, then the usual move (6.2, Blink), with any drum,
## and at STONE_PCT for a walker whose center is on stepping stones when that move starts
## (15.20, 15.22). Climbers climb in _walk(). A flyer flies its line, both legs of a bent one,
## and one whose hover is still to come stops at the vane for the rest of its move and hovers
## there; a hovering flyer stays (15.22).
func _move_step() -> void:
	_bucket_ok = false
	var naps: bool = _nappers > 0
	var blinks: bool = _blinkers > 0
	var holds: bool = _holds_on
	var stones: bool = _has_stones
	for enemy: EnemyState in enemies:
		var pos: Vector2i = enemy.pos
		enemy.prev_pos = pos
		if blinks and enemy.blinks and enemy.blink_at <= tick:
			if _blink(enemy):
				if _leak(enemy):
					return
				continue
			pos = enemy.pos
		if naps and enemy.nap_ticks > 0:
			continue
		if holds and enemy.hold_ticks > 0:
			continue                                   # a held creature stays (15.22)
		if enemy.hovering:
			continue                                   # so does a hovering one
		# rate is speed * 10 * speed_pct, so this is the move of speed * 10 * speed_pct * (100 - slow) / 10000,
		# and with a drum times (100 + drum) / 100 (15.22, Speed): the same number when the drum is 0.
		var amount: int = enemy.rate * (100 - enemy.slow_pct) / 10000 if enemy.drum_pct == 0 \
				else enemy.rate * (100 - enemy.slow_pct) * (100 + enemy.drum_pct) / 1000000
		# 15.22, Speed: on a stone, the whole product over 10^8, which is the line above at 100.
		if stones and not enemy.flying and _stones[_cell_index(pos)] == 1:
			amount = enemy.rate * (100 - enemy.slow_pct) * (100 + enemy.drum_pct) * STONE_PCT / 100000000
		var through: bool = false
		if enemy.flying:
			enemy.flown += amount
			if enemy.hover_ticks > 0 and enemy.flown >= enemy.fly_leg:
				enemy.flown = enemy.fly_leg                # a hover is only ever ahead on the first leg
				enemy.hovering = true
				_hovers_on = true
			elif enemy.flown >= enemy.fly_length:
				enemy.flown = enemy.fly_length
				through = true
			_place(enemy)
		else:
			var progress: int = enemy.progress + amount
			if progress < Sim.UNIT and not (_has_stumps and _is_twin_step(enemy)):
				# Inside its step: the position moves exactly `amount` along the step.
				enemy.progress = progress
				enemy.pos = pos + enemy.step_dir * amount
				continue
			through = _walk(enemy, amount)
		if through and _leak(enemy):
			return
	_compact()


## A creature that reached the base is removed and costs its lives, or takes its steal.
## True when that loses the game (lives 0 or less), which ends the movement step at once.
func _leak(enemy: EnemyState) -> bool:
	enemy.health = 0
	_removed = true
	lives -= enemy.lives
	# 15.22, Steal: a creature with a steal costs no lives (its lives are 0) and takes its
	# steal at its wave's strength, at most the gold held.
	var taken: int = 0
	var steal: int = catalog.enemy(enemy.type).steal
	if steal > 0:
		taken = mini(_scaled(steal, enemy.wave), gold)
		gold -= taken
	_emit({"kind": &"leaked", "id": enemy.id, "enemy": enemy.type, "lives": enemy.lives, "gold": taken})
	if lives > 0:
		return false
	phase = Phase.LOST
	_compact()
	_emit({"kind": &"lost"})
	return true


## RULES 6.2, Blink: its next blink is blink_ms on. Unless it naps, it walks blink_tiles
## tiles along its route at once, with no slow, deciding and growing at centers as it
## walks (a twin step is one tile), and lands there: prev_pos is the landing point.
## Returns true when the blink reaches the base.
func _blink(enemy: EnemyState) -> bool:
	var type: EnemyType = catalog.enemy(enemy.type)
	enemy.blink_at += type.blink_ms / Sim.MS_PER_TICK
	if enemy.nap_ticks > 0 or enemy.hold_ticks > 0:
		return false                                   # lost while napping or held (15.22)
	var from: Vector2i = enemy.pos
	var through: bool = _walk(enemy, type.blink_tiles * Sim.UNIT)
	enemy.prev_pos = enemy.pos
	_emit({"kind": &"blinked", "id": enemy.id, "enemy": enemy.type, "from": from, "pos": enemy.pos})
	return through


## Moves a walker along the node graph, deciding at cell centers (7.3, docs/ARCHITECTURE.md
## 14.3). Returns true when it reaches the base. A breaker whose next node holds a closed
## gate stops at this center and starts breaking it (7.7); the rest of its movement this
## tick is lost. A climber does that only at a sturdy gate: at any other closed gate it walks
## on into the gate's cell, sending `climbed`, and the gate stays closed for everyone else. A
## `break` climber breaks the closed gate whose center it leaves (15.22). A twin step done
## this tick sets prev_pos to the twin's center, where it landed, so nothing is drawn across
## the jump. A grower grows at each center it reaches (6.2, Grow).
func _walk(enemy: EnemyState, amount: int) -> bool:
	var dist: PackedInt32Array = _free_dist if enemy.breaker else _dist
	var budget: int = amount
	while true:
		if enemy.progress >= Sim.UNIT:
			if enemy.to_cell == level.base:
				_place(enemy)
				return true
			var next: int = map.next_node(enemy.to_node, dist)
			var next_cell: Vector2i = map.node_cell(next)
			var climbs: bool = false
			if enemy.breaker and _is_closed(next_cell):
				climbs = enemy.climb != &"" and _gate_at(next_cell).sturdy_pct <= 100
				if not climbs:
					# It starts breaking the moment it reaches the center (7.7).
					if enemy.breaking == 0:
						enemy.breaking = enemy.break_ms * 100
						_emit({"kind": &"break_started", "id": enemy.id, "cell": next_cell})
					break
			if budget <= 0 or next == enemy.to_node:
				break
			if enemy.climb == &"break" and _is_closed(enemy.to_cell):
				_break_gate(_gate_at(enemy.to_cell))
			enemy.breaking = 0
			enemy.from_cell = enemy.to_cell
			enemy.to_cell = next_cell
			enemy.to_node = next
			enemy.progress = 0
			enemy.step_dir = next_cell - enemy.from_cell
			if climbs:
				_emit({"kind": &"climbed", "id": enemy.id, "cell": next_cell})
		var room: int = Sim.UNIT - enemy.progress
		if budget < room:
			enemy.progress += budget
			break
		enemy.progress = Sim.UNIT
		budget -= room
		if enemy.grows and enemy.max_health < enemy.grow_cap:
			var added: int = mini(enemy.grow_step, enemy.grow_cap - enemy.max_health)
			enemy.max_health += added
			enemy.health += added
		if _has_stumps and _is_twin_step(enemy):
			enemy.prev_pos = Sim.center(enemy.to_cell)
	_place(enemy)
	return false


## A step between two stumps that are not neighbors (14.2 keeps twins apart).
static func _is_twin_step(enemy: EnemyState) -> bool:
	var gap: Vector2i = enemy.to_cell - enemy.from_cell
	return absi(gap.x) + absi(gap.y) > 1


## Step 5: sting ticks and owed thorns (15.22), then hiding, then attacking towers in spot
## order. Hits land at once (5.2, 8.2 to 8.6). Out of reach and hidden are worked out every tick they can be
## on. With neither, in a tick (`reuse`), the bucket waits for the first tower that is
## ready. Cloaks are checked as each tower aims (_pick_targets).
func _tower_step(reuse: bool = false) -> void:
	if _stings_on:
		_sting_ticks()
	if not _owing.is_empty():
		_land_thorns()
	var bucketed: bool = false
	if not reuse or _reach_features or not _misters.is_empty() or _hidden_set:
		_bucket(true)
		bucketed = true
	for tower: TowerState in towers:
		if tower.kind != &"attack" or tower.doze_ticks > 0 or tower.knocked_out:
			continue                                   # a dozing tower skips its turn (6.2, Yawn); a knocked out one's reload waits (15.5)
		var stats: TowerStats = tower.stats
		# 5.2, 8.6: the timer runs down by the tick times the rate multiplier.
		tower.reload -= Sim.MS_PER_TICK * (100 + tower.got_pct)
		if tower.reload > 0:
			continue
		if not bucketed:
			_bucket(true)
			bucketed = true
		if stats.pulse:
			_pulse(tower, stats)
			continue
		var picks: Array[int] = _pick_targets(tower, stats)
		if picks.is_empty():
			tower.reload = 0
			continue
		_reloaded(tower, stats)
		if stats.line > 0:
			_line_shot(tower, stats, picks[0])
			continue
		if stats.jumps > 0:
			_chain_shot(tower, stats, picks[0])
			continue
		# 15.22: a Lighthouse adds its build up before the Bakery bonus. It has one target
		# and no splash (15.21).
		var bonus: int = _shot_bonus(tower, stats)
		if stats.build_step > 0:
			bonus += _build_up(tower, stats, enemies[picks[0]].id)
		_fired(tower, picks)
		for index: int in picks:
			var target: EnemyState = enemies[index]
			if target.health <= 0:
				continue                               # already defeated by this shot's splash
			if stats.splash <= 0:
				_hit(index, stats, bonus)
				continue
			for victim: int in _splash_victims(target.pos, stats):
				if victim != index and enemies[victim].slippery:
					continue                               # 15.22: a splash's other victims skip a slippery one
				_hit(victim, stats, bonus)


## docs/ARCHITECTURE.md 15.22, Build up (the Lighthouse), for a hit on the creature with
## this id: the hit continues the build up when the tower has a keep and its build_idle is
## above 0, or has none and the creature is build_id. A continuing hit first raises build by
## build_step, up to build_max; any other hit sets it to 0. Then build_id becomes the
## creature (no keep) or build_idle the keep time (keep). Returns what the hit adds. A hit a
## bubble blocks still counts: it is a hit on that creature.
func _build_up(tower: TowerState, stats: TowerStats, id: int) -> int:
	var keep: bool = stats.build_keep_ms > 0
	var going: bool = tower.build_idle > 0 if keep else tower.build_id == id
	if going:
		tower.build = mini(tower.build + stats.build_step, stats.build_max)
	else:
		tower.build = 0
	if keep:
		tower.build_idle = stats.build_keep_ms / Sim.MS_PER_TICK
		_keeps_on = true
	else:
		tower.build_id = id
	return tower.build


## A tower's build up after its stats changed (an upgrade or a card; 15.22): kept, at most
## the new build_max. The step onto a keep path sets build_id to -1, and build_idle to the
## keep time when anything is built; a keep path keeps its time, at most the new keep. A
## step off a keep, which no data has, starts again at 0.
func _fit_build(tower: TowerState, old: TowerStats) -> void:
	var stats: TowerStats = tower.stats
	if stats.build_step <= 0:
		tower.build = 0
		tower.build_id = -1
		tower.build_idle = 0
		return
	tower.build = mini(tower.build, stats.build_max)
	if stats.build_keep_ms > 0:
		var most: int = stats.build_keep_ms / Sim.MS_PER_TICK
		if old.build_keep_ms <= 0:
			tower.build_id = -1
			tower.build_idle = most if tower.build > 0 else 0
		else:
			tower.build_idle = mini(tower.build_idle, most)
		_keeps_on = _keeps_on or tower.build_idle > 0
	elif old.build_keep_ms > 0:
		tower.build = 0
		tower.build_id = -1
		tower.build_idle = 0


## 15.22: thorns owed this tick land at the start of the towers step, in creature id
## order, as one hit of each creature's sum. They are lost when it has left the map, cannot
## be hit (out of reach or napping), or is slippery (15.22).
func _land_thorns() -> void:
	for enemy: EnemyState in _owing:
		var owed: int = enemy.thorns
		enemy.thorns = 0
		if enemy.health <= 0 or enemy.nap_ticks > 0 or enemy.slippery or _attack_out_of_reach(enemy):
			continue
		_emit({"kind": &"thorns", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})
		_strike(enemy, owed)
	_owing.clear()


## 15.22, Stings, first in the towers step: each stung creature, in id order, runs its sting
## down a tick. When the ticks left are a multiple of STING_EVERY (every 0.5 s, the first
## 0.5 s after the hit) a sting tick lands: the sting less armor, at least 1, then fright and
## the cap. No bubble blocks it, and it never pops one. Nothing lands while the creature
## cannot be hit (out of reach or napping), but the sting runs down. At 0 it ends.
func _sting_ticks() -> void:
	var on: bool = false
	for enemy: EnemyState in enemies:
		if enemy.sting_ticks <= 0:
			continue
		enemy.sting_ticks -= 1
		if enemy.sting_ticks % STING_EVERY == 0 and enemy.health > 0 and enemy.nap_ticks == 0 \
				and not _attack_out_of_reach(enemy):
			var taken: int = maxi(1, enemy.sting - enemy.armor)
			if enemy.fright_pct > 0:
				taken = Sim.pct_half_up(taken, 100 + enemy.fright_pct)
			if enemy.cap_pct > 0:
				taken = mini(taken, _cap_of(enemy))
			enemy.health -= taken
			enemy.calm_ticks = 0                       # 15.22, Fluff: damage starts the count again
			if enemy.health <= 0:
				_downed = true
		if enemy.sting_ticks == 0:
			enemy.sting = 0
		else:
			on = true
	_stings_on = on


## The most one hit, sting tick or thorns takes from a capped creature (15.22): its cap
## percent of its max health, rounded half up, at least 1.
static func _cap_of(enemy: EnemyState) -> int:
	return maxi(1, Sim.pct_half_up(enemy.max_health, enemy.cap_pct))


## A tick that ends before its towers step (the battle is lost) owes nothing after it.
func _drop_thorns() -> void:
	for enemy: EnemyState in _owing:
		enemy.thorns = 0
	_owing.clear()


## One hit of `damage` that is not a tower's (8.3): a bubble pops and blocks it; else armor,
## then fright, then the cap (15.22). No slow, lure or Bakery bonus.
func _strike(enemy: EnemyState, damage: int) -> void:
	if enemy.bubble:
		enemy.bubble = false
		enemy.bubble_ticks = catalog.rules.bubble_ms / Sim.MS_PER_TICK
		_emit({"kind": &"popped", "id": enemy.id})
		return
	var taken: int = maxi(1, damage - enemy.armor)
	if enemy.fright_pct > 0:
		taken = Sim.pct_half_up(taken, 100 + enemy.fright_pct)
	if enemy.cap_pct > 0:
		taken = mini(taken, _cap_of(enemy))
	enemy.health -= taken
	enemy.calm_ticks = 0                               # 15.22, Fluff: damage starts the count again
	if enemy.health <= 0:
		_downed = true


## What a shot adds to its tower's damage before armor: the best Bakery bonus (8.6), and for a
## Treehouse its growth (15.22), which multiplies the damage before the bonus. So the damage a
## hit deals is Sim.pct_half_up(damage, 100 + growth) plus the bonus.
static func _shot_bonus(tower: TowerState, stats: TowerStats) -> int:
	if tower.growth <= 0:
		return tower.got_damage
	return tower.got_damage + Sim.pct_half_up(stats.damage, 100 + tower.growth) - stats.damage


## 5.2: a shot adds the reload time, and at most one shot a tick, so a timer still below
## 0 after a shot waits at 0.
static func _reloaded(tower: TowerState, stats: TowerStats) -> void:
	tower.reload += stats.reload_ms * 100
	if tower.reload < 0:
		tower.reload = 0


## One `fired` event: every creature the shot hits or aims at, with its position now.
## A line adds `to`, the end of its segment (docs/ARCHITECTURE.md 14.6).
func _fired(tower: TowerState, hit: Array[int], to: Variant = null) -> void:
	if not record_events:
		return
	var ids: Array[int] = []
	var at: Array[Vector2i] = []
	for index: int in hit:
		ids.append(enemies[index].id)
		at.append(enemies[index].pos)
	var event: Dictionary = {"kind": &"fired", "cell": tower.cell, "tower": tower.type, "spec": tower.spec, "targets": ids, "at": at}
	if to != null:
		event["to"] = to
	_events.append(event)


## 5.12: a pulse hits every creature the tower can hit within its ring, in id order, with
## no aim, so never a slippery one (15.22). With none there, its timer waits at 0.
func _pulse(tower: TowerState, stats: TowerStats) -> void:
	var reach: int = stats.reach * 200
	var reach_sq: int = reach * reach
	var center: Vector2i = Sim.center(tower.cell)
	var victims: Array[int] = _without_slippery(_in_reach(tower.near_cells, center, reach_sq, stats), -1)
	if victims.is_empty():
		tower.reload = 0
		return
	_reloaded(tower, stats)
	var bonus: int = _shot_bonus(tower, stats)
	victims.sort()
	_fired(tower, victims)
	for index: int in victims:
		_hit(index, stats, bonus)


## 5.14: the line from the tower's center through the target, as long as the tower's
## reach or up to the map's edge, hits every creature the tower can hit whose center is
## within half the line width of it, in id order, the target always among them. The rest of
## the line skips slippery creatures (15.22). Integer math only (docs/ARCHITECTURE.md 14.5):
## one isqrt, and every product below 10^14.
func _line_shot(tower: TowerState, stats: TowerStats, target: int) -> void:
	var a: Vector2i = Sim.center(tower.cell)
	var d: Vector2i = enemies[target].pos - a
	var end: Vector2i = a
	var victims: Array[int] = []
	if d != Vector2i.ZERO:
		var n: int = Sim.isqrt(d.x * d.x + d.y * d.y)
		end = _line_end(a, d, n, stats.reach * 200, map.rows)
		victims = _without_slippery(_line_victims(a, end, d, n, stats), target)
	if not victims.has(target):
		victims.append(target)
	var bonus: int = _shot_bonus(tower, stats)
	victims.sort()
	_fired(tower, victims, end)
	for index: int in victims:
		_hit(index, stats, bonus)


## docs/ARCHITECTURE.md 15.22, Jumps (the Firefly Jar): after the hit on its target, the
## hit jumps up to `jumps` times. Each jump goes to the creature nearest the center of the
## one just hit, within jump_reach, that the tower can hit, that can be hit (not out of
## reach, not napping), is above 0 health and was not hit by this shot; a tie goes to the
## lower id. Each jump is a full hit, hidden creatures too, and a bubble that blocks one
## still lets the spark jump on. One `fired` lists the target and the jumps in hit order,
## ahead of what the hits send. Only the bucket cells within a jump's reach are read.
func _chain_shot(tower: TowerState, stats: TowerStats, target: int) -> void:
	var bonus: int = _shot_bonus(tower, stats)
	var at: int = _events.size()
	var hit: Array[int] = [target]
	_hit(target, stats, bonus)
	var reach: int = stats.jump_reach * 200
	var reach_sq: int = reach * reach
	var last: int = target
	for j: int in stats.jumps:
		var next: int = _jump_to(enemies[last].pos, reach, reach_sq, stats, hit)
		if next < 0:
			break
		hit.append(next)
		_hit(next, stats, bonus)
		last = next
	if record_events:
		_fired(tower, hit)
		_events.insert(at, _events.pop_back())


## The index of the creature a jump from `from` goes to, or -1: the nearest within
## reach_sq that the tower can hit, is in the bucket (so can be hit), is above 0 health, is
## not slippery (15.22) and is not in `hit`; a tie to the lower id. Bucket cells are read
## only within reach.
func _jump_to(from: Vector2i, reach: int, reach_sq: int, stats: TowerStats, hit: Array[int]) -> int:
	var found: PackedInt32Array = PackedInt32Array()
	if stats.hits_ground:
		for cell: int in _cells_around(from, reach):
			var i: int = _head[cell]
			while i >= 0:
				found.append(i)
				i = _link[i]
	var next: int = -1
	var next_sq: int = 0
	for list: PackedInt32Array in [found, _flyer_list if stats.hits_air else _low_list]:
		for i: int in list:
			var enemy: EnemyState = enemies[i]
			if enemy.health <= 0 or enemy.slippery:
				continue
			var d: Vector2i = enemy.pos - from
			var dist_sq: int = d.x * d.x + d.y * d.y
			if dist_sq > reach_sq or (next >= 0 and (dist_sq > next_sq or (dist_sq == next_sq and enemy.id > enemies[next].id))):
				continue
			if hit.has(i):
				continue
			next = i
			next_sq = dist_sq
	return next


## `victims` without the slippery creatures, except the tower's own pick `aimed` (-1 for none),
## in the same order (15.22). The list itself when none is slippery.
func _without_slippery(victims: Array[int], aimed: int) -> Array[int]:
	var first: int = -1
	for k: int in victims.size():
		if victims[k] != aimed and enemies[victims[k]].slippery:
			first = k
			break
	if first < 0:
		return victims
	var out: Array[int] = victims.slice(0, first)
	for k: int in range(first + 1, victims.size()):
		var index: int = victims[k]
		if index == aimed or not enemies[index].slippery:
			out.append(index)
	return out


## The end B of a line from a along d (not (0, 0)), `length` sub-units long, pulled back
## to the map's edge (docs/ARCHITECTURE.md 14.5, steps 2 and 3). n is the isqrt of d's
## squared length.
static func _line_end(a: Vector2i, d: Vector2i, n: int, length: int, rows: int) -> Vector2i:
	var bx: int = d.x * length / n                     # B - A, truncated toward zero
	var by: int = d.y * length / n
	# The smallest fraction p / q of B - A that stays inside the map, 1 when B is inside.
	var p: int = 1
	var q: int = 1
	var high: Vector2i = Vector2i(Sim.MAP_COLUMNS * Sim.UNIT, rows * Sim.UNIT)
	for axis: int in 2:
		var from: int = a[axis]
		var step: int = bx if axis == 0 else by
		var edge_p: int = 0
		if from + step < 0:
			edge_p = from
		elif from + step > high[axis]:
			edge_p = high[axis] - from
		else:
			continue
		var edge_q: int = absi(step)
		if edge_p * q < p * edge_q:
			p = edge_p
			q = edge_q
	return Vector2i(a.x + bx * p / q, a.y + by * p / q)


## Steps 4 and 5 of docs/ARCHITECTURE.md 14.5: the candidates near the segment from a
## to b that it hits. d is the target's offset from a and n the isqrt of its squared length.
func _line_victims(a: Vector2i, b: Vector2i, d: Vector2i, n: int, stats: TowerStats) -> Array[int]:
	var r: int = stats.line * 100
	var r_sq: int = r * r
	var ex: int = b.x - a.x
	var ey: int = b.y - a.y
	var e_sq: int = ex * ex + ey * ey
	var candidates: Array[int] = []
	if stats.hits_ground:
		var low: Vector2i = Sim.cell_of(Vector2i(mini(a.x, b.x) - r, mini(a.y, b.y) - r))
		var high: Vector2i = Sim.cell_of(Vector2i(maxi(a.x, b.x) + r, maxi(a.y, b.y) + r))
		for row: int in range(maxi(low.y, 0), mini(high.y, map.rows - 1) + 1):
			for column: int in range(maxi(low.x, 0), mini(high.x, Sim.MAP_COLUMNS - 1) + 1):
				var i: int = _head[row * Sim.MAP_COLUMNS + column]
				while i >= 0:
					candidates.append(i)
					i = _link[i]
	for i: int in (_flyer_list if stats.hits_air else _low_list):
		candidates.append(i)
	var victims: Array[int] = []
	for i: int in candidates:
		var enemy: EnemyState = enemies[i]
		if enemy.health <= 0:
			continue
		var vx: int = enemy.pos.x - a.x
		var vy: int = enemy.pos.y - a.y
		var t: int = vx * ex + vy * ey
		var hit: bool = false
		if t <= 0:
			hit = vx * vx + vy * vy <= r_sq
		elif t >= e_sq:
			var wx: int = enemy.pos.x - b.x
			var wy: int = enemy.pos.y - b.y
			hit = wx * wx + wy * wy <= r_sq
		else:
			hit = absi(vx * d.y - vy * d.x) <= r * n
		if hit:
			victims.append(i)
	return victims


## Step 6: in id order, a creature that is down naps instead if it still can (6.2), and
## defeats pay their bounties with any Well's extra, burst (15.5) and Puffballs queue their
## Puffs (4.5, 6.2); then boss
## health events, in id order: speed ups from the next tick, health releases starting on
## the next tick, even if the same hit defeated the boss (6.3). In play only a hit lowers
## health (_hit), so with no creature down the defeats need no pass.
func _defeat_step() -> void:
	if _downed:
		_downed = false
		for enemy: EnemyState in enemies:
			if enemy.health > 0:
				continue
			if enemy.naps and not enemy.napped:
				_nap(enemy)
				continue
			# 15.22, Wells: the best working Well whose ring holds it adds its percent of the
			# bounty, rounded down, and `extra` is that part of `gold`.
			var extra: int = _well_extra(enemy) if _has_wells else 0
			gold = mini(gold + enemy.bounty + extra, BIG)
			_removed = true
			_emit({"kind": &"defeated", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos, "gold": enemy.bounty + extra,
				"extra": extra})
			var type: EnemyType = catalog.enemy(enemy.type)
			if _damage and not type.burst.is_empty():
				if enemy.hush_ticks > 0:
					# 15.22, Hushes: a hushed creature's burst is lost, and `hushed` takes the
					# place of `burst`.
					_emit({"kind": &"hushed", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})
				else:
					_burst(enemy, type.burst)
			if type.split_into != &"":
				_begin_release(enemy, type.split_into, type.split_count, type.split_gap_ms / Sim.MS_PER_TICK, tick + 1)
	for enemy: EnemyState in _watched:
		_health_events(enemy)
	_compact()


## 15.22, Wells: the bounty times the best well_pct among the working Wishing Wells whose
## reach holds the creature's center, compared squared, over 100, rounded down. 0 when none.
## The bounty is at most MAX_GAIN and the percent 1,000, so the product stays small.
func _well_extra(enemy: EnemyState) -> int:
	var best: int = 0
	for tower: TowerState in towers:
		if tower.kind != &"well" or tower.knocked_out or tower.stats.well_pct <= best:
			continue
		var reach: int = tower.stats.reach * 200
		var d: Vector2i = enemy.pos - Sim.center(tower.cell)
		if d.x * d.x + d.y * d.y <= reach * reach:
			best = tower.stats.well_pct
	return enemy.bounty * best / 100


## 15.5, Bursts: in the defeats step, after its bounty, the `burst` event, then every working
## tower within the burst's reach of the creature's center takes its damage, in spot order,
## decoys included, with no thorns. Only with tower damage, and never while hushed (15.22).
func _burst(enemy: EnemyState, burst: Dictionary) -> void:
	_emit({"kind": &"burst", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})
	var reach: int = int(burst["reach"]) * 200
	var reach_sq: int = reach * reach
	var damage: int = burst["damage"]
	for tower: TowerState in towers:
		if tower.knocked_out:
			continue
		var d: Vector2i = Sim.center(tower.cell) - enemy.pos
		if d.x * d.x + d.y * d.y <= reach_sq:
			_hurt(tower, enemy, damage)


## RULES 6.2, Nap: instead of its first defeat it wakes later with half its max health,
## rounded half up. Its slow and fright end. No bounty, no release.
func _nap(enemy: EnemyState) -> void:
	enemy.health = Sim.pct_half_up(enemy.max_health, 50)
	enemy.napped = true
	enemy.nap_ticks = catalog.enemy(enemy.type).nap_ms / Sim.MS_PER_TICK
	enemy.slow_pct = 0
	enemy.slow_ticks = 0
	enemy.fright_pct = 0
	enemy.fright_ticks = 0
	_bucket_ok = false
	_emit({"kind": &"napped", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})


## Speed ups and a health release. A napping creature does nothing: they wait until it
## wakes (DM, 2026-10-27).
func _health_events(enemy: EnemyState) -> void:
	if enemy.nap_ticks > 0:
		return
	var type: EnemyType = catalog.enemy(enemy.type)
	if not type.speed_up.is_empty() and enemy.health > 0:
		var crossed: int = 0
		for pct: int in type.speed_up["at_pct"]:
			if enemy.health * 100 <= enemy.max_health * pct:
				crossed += 1
		if crossed > enemy.ups:
			enemy.ups = crossed
			_derive(enemy)
			_emit({"kind": &"sped_up", "id": enemy.id, "speed": enemy.speed})
	if not type.release.is_empty() and not enemy.released \
			and enemy.health * 100 <= enemy.max_health * int(type.release["at_pct"]):
		enemy.released = true
		_begin_release(enemy, type.release["enemy"], type.release["count"], int(type.release["gap_ms"]) / Sim.MS_PER_TICK, tick + 1)


## Step 7: wave checks (4.1, 4.5, 8.1). A cleared wave first grows the Treehouses (15.22).
func _wave_step() -> void:
	var on_map: PackedInt32Array = _on_map if _releases.is_empty() else _on_map.duplicate()
	for release: Release in _releases:
		on_map[release.wave] += 1
	for w: int in running.duplicate():
		if on_map[w] > 0 or not _spawned_all(w, tick - _wave_start[w]):
			continue
		running.erase(w)
		_grow_treehouses()
		var bonus: int = _clear_bonus(w)
		gold = mini(gold + bonus, BIG)
		_wave_risk.erase(w)
		_wave_mods.erase(w)
		_waves_cleared += 1
		_emit({"kind": &"wave_cleared", "wave": w, "gold": bonus})
	if not running.is_empty():
		return
	if waves_started >= level.waves.size() and lives > 0:
		phase = Phase.WON
		_emit({"kind": &"won"})
		return
	# A new build phase. Broken gates mend, closed, on their sockets (7.6), a Gateless
	# Night ends (14.5), and every doze ends (DM, 2026-10-27).
	phase = Phase.BUILD
	for gate: GateState in gates:
		gate.broken = false
	gates_open = false
	for tower: TowerState in towers:
		tower.doze_ticks = 0
	_dozes_on = false
	_refresh_dist()
	# 14.6 Piggy Bank: a share of unspent gold, rounded down, up to its most.
	var interest: int = 0
	for effect: Dictionary in card_effects:
		if effect["type"] == "interest":
			interest += mini(gold * int(effect["pct"]) / 100, int(effect["max"]))
	if interest > 0:
		gold = mini(gold + interest, BIG)
		_emit({"kind": &"interest", "gold": interest})
	_emit({"kind": &"build_started", "wave": waves_started})


## 15.22, Growth: each tower with growth_step raises its growth by it, up to its growth_max:
## always without tower damage, and only at full health with it, so never while knocked out.
## No event: the render and the panels read growth.
func _grow_treehouses() -> void:
	for tower: TowerState in towers:
		var stats: TowerStats = tower.stats
		if stats.growth_step > 0 and not _damaged(tower):
			tower.growth = mini(tower.growth + stats.growth_step, stats.growth_max)


## A tower's growth after its stats changed (an upgrade or a card; 15.22): kept, at most the
## new growth_max, and 0 on stats with no growth.
static func _fit_growth(tower: TowerState) -> void:
	tower.growth = mini(tower.growth, tower.stats.growth_max) if tower.stats.growth_step > 0 else 0


# Combat.

## Buckets walkers by the cell they stand on, so a tower checks only cells in its reach,
## and lists the flyers and the low flyers (5.15). Out of reach is worked out here, and
## creatures out of reach or napping are left out, so no tower, splash or ring reaches
## them (RULES 8.8, 6.2). For the towers step (`aim`) hiding is worked out first (6.2).
## With no feature, no napper or digger and no Mistwisp, none of that costs anything.
func _bucket(aim: bool = false) -> void:
	_head.fill(-1)
	_link.resize(enemies.size())
	_flyer_list.resize(0)
	_low_list.resize(0)
	var features: bool = _reach_features
	var naps: bool = _nappers > 0
	var away: bool = naps or _diggers > 0
	var mist: bool = aim and _work_out_mist()
	var rows: int = map.rows
	var i: int = -1
	for enemy: EnemyState in enemies:
		i += 1
		var p: Vector2i = enemy.pos
		var column: int = p.x / Sim.UNIT                # positions are never below 0
		var row: int = p.y / Sim.UNIT
		var cell: int = row * Sim.MAP_COLUMNS + column
		if mist:
			# A flyer may stand on the map's far edge, outside every tile.
			enemy.hidden = column < Sim.MAP_COLUMNS and row < rows and _misty[cell] == 1 and not enemy.mist
		if enemy.flying:
			if naps and enemy.nap_ticks > 0:
				continue
			_flyer_list.append(i)
			if enemy.low_ticks > 0:
				_low_list.append(i)
			continue
		if features:
			# _out_of_reach() inlined. Without features only digging puts a walker out of
			# reach, and _dig() and the timers step keep that up to date.
			var twin: bool = _has_stumps and enemy.progress < Sim.UNIT and _is_twin_step(enemy)
			enemy.out_of_reach = _tunnel[cell] == 1 or twin or enemy.dig_ticks > 0
			if enemy.out_of_reach:
				continue
		if away and (enemy.dig_ticks > 0 or enemy.nap_ticks > 0):
			continue
		_link[i] = _head[cell]
		_head[cell] = i
	_bucket_ok = true


## A creature that just appeared joins a good bucket (step 1), as _bucket() would list it.
func _bucket_add(i: int) -> void:
	var enemy: EnemyState = enemies[i]
	_link.resize(enemies.size())
	if enemy.flying:
		_flyer_list.append(i)
		if enemy.low_ticks > 0:
			_low_list.append(i)
		return
	var cell: int = _cell_index(enemy.pos)
	if _reach_features and _out_of_reach(enemy, cell):
		return
	_link[i] = _head[cell]
	_head[cell] = i


## RULES 8.8: a walker whose center is in a tunnel tile (`cell`), on a twin step that is
## not done, or dug under is out of reach. Sets out_of_reach and returns it.
func _out_of_reach(enemy: EnemyState, cell: int) -> bool:
	var twin: bool = _has_stumps and enemy.progress < Sim.UNIT and _is_twin_step(enemy)
	enemy.out_of_reach = _tunnel[cell] == 1 or twin or enemy.dig_ticks > 0
	return enemy.out_of_reach


static func _cell_index(pos: Vector2i) -> int:
	return (pos.y / Sim.UNIT) * Sim.MAP_COLUMNS + pos.x / Sim.UNIT


## RULES 6.2, Mist: the tile of every creature with mist, and its four neighbors inside
## the map, are misty. False with no such creature, after clearing any hidden marks left.
func _work_out_mist() -> bool:
	if _misters.is_empty():
		if _hidden_set:
			for enemy: EnemyState in enemies:
				enemy.hidden = false
			_hidden_set = false
		return false
	_misty.fill(0)
	var rows: int = map.rows
	var last: int = Sim.MAP_COLUMNS - 1
	for mister: EnemyState in _misters:
		# Positions are never below 0; a flyer may stand on the far edge, outside every
		# tile, with its neighbors inside.
		var column: int = mister.pos.x / Sim.UNIT
		var row: int = mister.pos.y / Sim.UNIT
		var cell: int = row * Sim.MAP_COLUMNS + column
		var inside_row: bool = row < rows
		var inside_column: bool = column <= last
		if inside_row and inside_column:
			_misty[cell] = 1
		if inside_column and row > 0 and row - 1 < rows:
			_misty[cell - Sim.MAP_COLUMNS] = 1
		if inside_column and row + 1 < rows:
			_misty[cell + Sim.MAP_COLUMNS] = 1
		if inside_row and column > 0 and column - 1 <= last:
			_misty[cell - 1] = 1
		if inside_row and column + 1 <= last:
			_misty[cell + 1] = 1
	_hidden_set = true
	return true


## Up to `targets` different creatures in reach that can be aimed at, in the tower's aim
## order (8.2). Low flyers count for a tower that hits walkers (5.15). Hidden creatures
## are left out (6.2), and so are cloaked ones whose cloak does not reach the tower's
## center (15.22; checked only for a cloaked creature already in reach). A dazzling
## creature among them is the first target (6.2, Dazzle); for a lure that comes before its
## rule of flyers that are not low first, for a Woodpecker Post before its rule of creatures
## with armor first, for a Nettle Hut before its rule of creatures with no sting first, and
## for a Fox Den before its rule of slowed, held, hovering or frightened creatures first
## (15.22). A block holds at most one of the four (15.21).
func _pick_targets(tower: TowerState, stats: TowerStats) -> Array[int]:
	var reach: int = stats.reach * 200
	var reach_sq: int = WHOLE_MAP_SQ if stats.whole_map else reach * reach    # 15.22, Whole map
	var center: Vector2i = Sim.center(tower.cell)
	var found: PackedInt32Array = PackedInt32Array()
	var to_go: PackedInt32Array = PackedInt32Array()
	var hiding: bool = _hidden_set
	var dazzle: bool = not _dazzlers.is_empty()
	var dazzled: bool = false
	var cloaks: bool = _cloakers > 0
	if stats.hits_ground:
		for cell: int in tower.near_cells:
			var next: int = _head[cell]
			while next >= 0:
				var i: int = next
				next = _link[i]
				var enemy: EnemyState = enemies[i]
				if enemy.health <= 0 or (hiding and enemy.hidden):
					continue
				var d: Vector2i = enemy.pos - center
				var dist_sq: int = d.x * d.x + d.y * d.y
				if dist_sq <= reach_sq and not (cloaks and enemy.cloak_sq > 0 and dist_sq > enemy.cloak_sq):
					found.append(i)
					# _to_go() for a walker, inlined: this loop is the hottest in the sim.
					var dist: PackedInt32Array = _free_dist if enemy.breaker else _dist
					to_go.append(dist[enemy.to_node] * Sim.UNIT + Sim.UNIT - enemy.progress)
					if dazzle and enemy.dazzle:
						dazzled = true
	for i: int in (_flyer_list if stats.hits_air else _low_list):
		var enemy: EnemyState = enemies[i]
		if enemy.health <= 0 or (hiding and enemy.hidden):
			continue
		var d: Vector2i = enemy.pos - center
		var dist_sq: int = d.x * d.x + d.y * d.y
		if dist_sq <= reach_sq and not (cloaks and enemy.cloak_sq > 0 and dist_sq > enemy.cloak_sq):
			found.append(i)
			to_go.append(enemy.fly_length - enemy.flown)
			if dazzle and enemy.dazzle:
				dazzled = true
	var picks: Array[int] = []
	var lure: bool = stats.lure_ms > 0
	var peck: bool = stats.peck > 0
	var sting: bool = stats.sting > 0
	var pounce: bool = stats.pounce_pct > 0
	var strong: bool = tower.aim == TowerState.Aim.STRONG
	var last: bool = tower.aim == TowerState.Aim.LAST
	while picks.size() < stats.targets and not found.is_empty():
		# _better() inlined, with dazzle for the first pick and the lure's rule before it.
		var best: int = 0
		var b: EnemyState = enemies[found[0]]
		var b_go: int = to_go[0]
		for k: int in range(1, found.size()):
			var a: EnemyState = enemies[found[k]]
			var a_go: int = to_go[k]
			var better: bool = false
			if dazzled and a.dazzle != b.dazzle:
				better = a.dazzle
			elif lure and (a.low_ticks > 0) != (b.low_ticks > 0):
				better = b.low_ticks > 0
			elif peck and (a.armor > 0) != (b.armor > 0):
				better = a.armor > 0
			elif sting and (a.sting_ticks > 0) != (b.sting_ticks > 0):
				better = b.sting_ticks > 0
			elif pounce and _pounceable(a) != _pounceable(b):
				better = _pounceable(a)
			elif strong and a.max_health != b.max_health:
				better = a.max_health > b.max_health
			elif a_go != b_go:
				better = a_go > b_go if last else a_go < b_go
			else:
				better = a.id < b.id
			if better:
				best = k
				b = a
				b_go = a_go
		picks.append(found[best])
		found.remove_at(best)
		to_go.remove_at(best)
		dazzled = false
	return picks


## The creatures in the bucket cells `cells` (if the tower hits ground) and in the flyer
## or low list that are not down and whose centers are within reach_sq of `at`: what a
## pulse or a splash reaches (8.4, 5.12), hidden or not.
func _in_reach(cells: PackedInt32Array, at: Vector2i, reach_sq: int, stats: TowerStats) -> Array[int]:
	var out: Array[int] = []
	if stats.hits_ground:
		for cell: int in cells:
			var i: int = _head[cell]
			while i >= 0:
				var enemy: EnemyState = enemies[i]
				var d: Vector2i = enemy.pos - at
				if enemy.health > 0 and d.x * d.x + d.y * d.y <= reach_sq:
					out.append(i)
				i = _link[i]
	for i: int in (_flyer_list if stats.hits_air else _low_list):
		var enemy: EnemyState = enemies[i]
		var d: Vector2i = enemy.pos - at
		if enemy.health > 0 and d.x * d.x + d.y * d.y <= reach_sq:
			out.append(i)
	return out


## Every creature of a kind the tower hits, within the splash radius of the target's
## center, the target included, in id order (8.4).
func _splash_victims(at: Vector2i, stats: TowerStats) -> Array[int]:
	var radius: int = stats.splash * 200
	var radius_sq: int = radius * radius
	var cells: PackedInt32Array = _cells_around(at, radius) if stats.hits_ground else PackedInt32Array()
	var victims: Array[int] = _in_reach(cells, at, radius_sq, stats)
	victims.sort()
	return victims


## The indexes of the map cells inside the square of `radius` sub-units around `at`.
func _cells_around(at: Vector2i, radius: int) -> PackedInt32Array:
	var cells: PackedInt32Array = PackedInt32Array()
	var low: Vector2i = Sim.cell_of(at - Vector2i(radius, radius))
	var high: Vector2i = Sim.cell_of(at + Vector2i(radius, radius))
	for row: int in range(maxi(low.y, 0), mini(high.y, map.rows - 1) + 1):
		for column: int in range(maxi(low.x, 0), mini(high.x, Sim.MAP_COLUMNS - 1) + 1):
			cells.append(row * Sim.MAP_COLUMNS + column)
	return cells


## One hit on the creature at `index` (8.3): a bubble pops and blocks it; else a pounce,
## armor, fright, the cap (15.22), damage, then a peck, a sting, a slow or a lure. bonus is
## the best Bakery damage bonus on the tower (8.6), counted before armor; a sting never takes
## it, and a slippery creature takes no sting (15.22). A pounce (the Fox Den) multiplies the
## damage and bonus by pounce_pct over 100, rounded half up, before armor, against a creature
## that is slowed, held, hovering or frightened when the hit lands. A lure counts at once: the
## flyer joins the low flyers for the towers that act after this one (5.15). A peck counts at
## once too, for the hits after it.
func _hit(index: int, stats: TowerStats, bonus: int) -> void:
	var enemy: EnemyState = enemies[index]
	if enemy.bubble:
		enemy.bubble = false
		enemy.bubble_ticks = catalog.rules.bubble_ms / Sim.MS_PER_TICK
		_emit({"kind": &"popped", "id": enemy.id})
		return
	var damage: int = stats.damage + bonus
	if stats.pounce_pct > 0 and _pounceable(enemy):
		damage = Sim.pct_half_up(damage, stats.pounce_pct)
	var taken: int = damage if stats.pierce else maxi(1, damage - enemy.armor)
	if enemy.fright_pct > 0:
		taken = Sim.pct_half_up(taken, 100 + enemy.fright_pct)
	if enemy.cap_pct > 0:
		taken = mini(taken, _cap_of(enemy))
	enemy.health -= taken
	enemy.calm_ticks = 0                               # 15.22, Fluff: damage starts the count again
	if enemy.health <= 0:
		_downed = true
	if stats.peck > 0:
		enemy.pecks = mini(enemy.pecks + stats.peck, MAX_PECKS)
		_set_armor(enemy)
	if stats.sting > 0 and not enemy.slippery:
		_sting(enemy, stats.sting, stats.sting_ms / Sim.MS_PER_TICK)
	if stats.slow_pct > 0:
		_slow(enemy, stats.slow_pct, stats.slow_ms / Sim.MS_PER_TICK)
	if stats.lure_ms > 0 and enemy.flying:
		if enemy.low_ticks == 0:
			_low_list.append(index)
		enemy.low_ticks = maxi(enemy.low_ticks, stats.lure_ms / Sim.MS_PER_TICK)
		_lows_on = true


## 15.22, Stings: one sting per creature. A stronger one replaces it, an equal one keeps
## the longer time, a weaker one changes nothing. A slippery creature takes none (_hit).
func _sting(enemy: EnemyState, sting: int, ticks: int) -> void:
	if sting > enemy.sting:
		enemy.sting = sting
		enemy.sting_ticks = ticks
	elif sting == enemy.sting:
		enemy.sting_ticks = maxi(enemy.sting_ticks, ticks)
	_stings_on = true


## 15.22, Pounce: slowed, held, hovering or frightened. Stones, hushes and lends are none of
## these.
static func _pounceable(enemy: EnemyState) -> bool:
	return enemy.slow_pct > 0 or enemy.hold_ticks > 0 or enemy.hovering or enemy.fright_pct > 0


## One slow slot per creature: a stronger slow replaces it, an equal one keeps the
## longer time, a weaker one changes nothing (8.5). An awake creature gets none (6.2).
func _slow(enemy: EnemyState, pct: int, ticks: int) -> void:
	if ticks <= 0 or enemy.awake:
		return
	if pct > enemy.slow_pct:
		enemy.slow_pct = pct
		enemy.slow_ticks = ticks
	elif pct == enemy.slow_pct:
		enemy.slow_ticks = maxi(enemy.slow_ticks, ticks)


## One fright slot per creature, as for slows: a higher percent replaces it, an equal one
## keeps the longer time (5.13). The rings step does the same inline.
func _fright(enemy: EnemyState, pct: int, ticks: int) -> void:
	if ticks <= 0:
		return
	_frights_on = true
	if pct > enemy.fright_pct:
		enemy.fright_pct = pct
		enemy.fright_ticks = ticks
	elif pct == enemy.fright_pct:
		enemy.fright_ticks = maxi(enemy.fright_ticks, ticks)


# Effects.

## Folds the Twist and the kept card effects into plain fields (contract 2.8).
func _fold() -> void:
	_banned.clear()
	_added_towers.clear()
	_tier_cap = level.top_tier                         # 15.2: lowered by a Twist's tier_cap
	_no_selling = false
	_armor_add = 0
	_all_bubbles = false
	_break_ms_of.clear()
	_gates_stay = false
	_refund_pct = catalog.rules.refund_pct
	_stat_cache.clear()
	for effect: Dictionary in twist_effects:
		match String(effect["type"]):
			"ban_tower":
				_banned.append(StringName(String(effect["tower"])))
			"tier_cap":
				_tier_cap = mini(_tier_cap, int(effect["tier"]))
			"no_selling":
				_no_selling = true
			"armor_add":
				_armor_add += int(effect["amount"])
			"all_bubbles":
				_all_bubbles = true
			"break_ms":
				_break_ms_of[StringName(String(effect["enemy"]))] = int(effect["ms"])
	for effect: Dictionary in card_effects:
		match String(effect["type"]):
			"add_tower":
				var type: StringName = StringName(String(effect["tower"]))
				if not _added_towers.has(type):
					_added_towers.append(type)
			"refund_pct":
				_refund_pct = effect["pct"]
			"gates_stay":
				_gates_stay = true


## Card effects changed: tower stats, reaches and boosts again; a changed reload never
## leaves a timer above the new reload (5.2); creature numbers again (bounties).
func _effects_changed() -> void:
	_fold()
	for tower: TowerState in towers:
		var old_stats: TowerStats = tower.stats
		_refresh_tower(tower)
		_keep_damage(tower, old_stats.health)
		_fit_build(tower, old_stats)
		_fit_growth(tower)
		if tower.kind == &"attack" or tower.kind == &"mend" or tower.kind == &"hold" or tower.kind == &"crow":
			tower.reload = mini(tower.reload, tower.stats.reload_ms * 100)
	_refresh_boosts()
	for enemy: EnemyState in enemies:
		_derive(enemy)


## A tower's own stats with card effects (2.8), and on a hilltop cell its reach bonus when
## it has a reach (docs/ARCHITECTURE.md 15.20). Without either, the catalog's. The cache
## key holds the hilltop, so a tower type's stats on a plain spot and on a hilltop differ.
func _tower_stats(type: StringName, tier: int, spec: int, cell: Vector2i = NO_CELL) -> TowerStats:
	var base: TowerStats = catalog.tower(type).stats(tier, spec)
	if base == null:
		return base
	var hill: bool = base.reach > 0 and level.is_hilltop(cell)
	if card_effects.is_empty() and not hill:
		return base
	var key: String = "%s:%d:%d:%d" % [type, tier, spec, 1 if hill else 0]
	if not _stat_cache.has(key):
		var out: TowerStats = base.copy() if card_effects.is_empty() else Modifiers.tower_stats(base, type, card_effects, tier == 1)
		if hill:
			out.reach += HILLTOP_REACH
		_stat_cache[key] = out
	return _stat_cache[key]


## The Twist plus a risk card for wave w (contract 2.8): counts, added groups, speed.
func _make_mods(w: int, risk: Array) -> WaveMods:
	var mods: WaveMods = WaveMods.new()
	mods.effects.append_array(twist_effects)
	for effect: Dictionary in risk:
		mods.effects.append(effect)
	var last: bool = w == level.waves.size() - 1
	var last_start: int = 0
	for group: WaveGroup in level.waves[w].groups:
		last_start = maxi(last_start, group.at_tick)
	# count_pct changes only the wave's own groups. An added group keeps its card's count (RULES 14.5).
	for group: WaveGroup in level.waves[w].groups:
		var count: int = Modifiers.group_count(mods.effects, group.count, catalog.enemy(group.enemy).flying, last)
		if count == group.count:
			mods.groups.append(group)
			continue
		var changed: WaveGroup = WaveGroup.new()
		changed.enemy = group.enemy
		changed.count = count
		changed.entrance = group.entrance
		changed.at_tick = group.at_tick
		changed.every_ticks = group.every_ticks
		mods.groups.append(changed)
	for effect: Dictionary in mods.effects:
		if effect["type"] != "add_group":
			continue
		var added: WaveGroup = WaveGroup.new()
		added.enemy = StringName(String(effect["enemy"]))
		added.count = effect["count"]
		added.entrance = int(effect["entrance"]) - 1
		added.at_tick = int(effect["at_ms"]) / Sim.MS_PER_TICK + (last_start if effect["after_last"] else 0)
		added.every_ticks = int(effect["every_ms"]) / Sim.MS_PER_TICK
		mods.groups.append(added)
	mods.speed_pct = Modifiers.speed_pct(mods.effects)
	return mods


## A started wave's mods, or for a wave to come: the Twist, plus the waiting risk card
## for the next wave.
func _mods_for(w: int) -> WaveMods:
	if _wave_mods.has(w):
		return _wave_mods[w]
	if w == waves_started:
		return _make_mods(w, risk_waiting)
	return _make_mods(w, [])


## "" when wave w, with the Twist and a risk card, stays inside the ceilings of 5.6: no
## group above MAX_ENEMIES, speed effects at most MAX_SPEED_PCT, and no creature's max
## health above BIG (what a saved creature may hold), judged by every creature of the
## catalog so splits, releases and summons are covered, and growers at their cap
## (docs/ARCHITECTURE.md 14.7). Play never comes near them; a tampered save or bad card
## data does.
func _wave_effects_problem(w: int, risk: Array) -> String:
	if w < 0 or w >= level.waves.size():
		return ""
	var effects: Array[Dictionary] = []
	effects.append_array(twist_effects)
	for effect: Dictionary in risk:
		effects.append(effect)
	for group: WaveGroup in level.waves[w].groups:
		if Modifiers.group_count(effects, group.count, catalog.enemy(group.enemy).flying, w == level.waves.size() - 1) > MAX_ENEMIES:
			return "a group passes %d creatures" % MAX_ENEMIES
	if Modifiers.speed_pct(effects) > MAX_SPEED_PCT:
		return "speed passes %d percent" % MAX_SPEED_PCT
	# Scaling keeps order, so the largest health decides for creatures that do not grow.
	# Each grower is judged at its cap.
	var most: int = 1
	for id: StringName in catalog.enemy_ids():
		var type: EnemyType = catalog.enemy(id)
		most = maxi(most, type.health)
		if type.grow_pct > 0:
			var start: int = maxi(1, Modifiers.scale_all(effects, "health_pct", _scaled(type.health, w)))
			if start * type.grow_cap_pct / 100 > BIG:
				return "max health at its growth cap passes %d" % BIG
	if Modifiers.scale_all(effects, "health_pct", _scaled(most, w)) > BIG:
		return "max health passes %d" % BIG
	return ""


## "" when the kept card effects stay inside the ceilings of 5.6: every stat block of
## every tower in the catalog, as a build price and as an upgrade price, at most
## MAX_TOWER_STAT in each number; and in every wave, the catalog's largest bounty and the
## clear bonus at most MAX_GAIN. Interest needs no check: each effect gains at most its
## max, 1,000. In a battle with tower damage, every tower an add_tower names has health
## (docs/ARCHITECTURE.md 15.5).
func _card_effects_problem(effects: Array[Dictionary]) -> String:
	if _damage:
		for effect: Dictionary in effects:
			if effect["type"] != "add_tower":
				continue
			var first: TowerStats = catalog.tower(StringName(String(effect["tower"]))).stats(1, -1)
			if first == null or first.health <= 0:
				return "add_tower names %s, which has no health, in a battle with tower damage" % String(effect["tower"])
	for id: StringName in catalog.tower_ids():
		var type: TowerType = catalog.tower(id)
		for step: Array in [[1, -1], [2, -1], [3, 0], [3, 1], [4, 0], [4, 1], [5, 0], [5, 1], [6, 0], [6, 1]]:
			var base: TowerStats = type.stats(step[0], step[1])
			if base == null:
				continue
			for first_step: bool in [true, false]:
				var s: TowerStats = Modifiers.tower_stats(base, id, effects, first_step)
				for value: int in [s.cost, s.reach, s.damage, s.reload_ms, s.splash, s.targets, s.boost_pct, s.boost_damage, s.health]:
					if value > MAX_TOWER_STAT:
						return "a %s stat passes %d" % [id, MAX_TOWER_STAT]
	var most: int = 1
	for id: StringName in catalog.enemy_ids():
		most = maxi(most, catalog.enemy(id).bounty)
	var rules: GameRules = catalog.rules
	for w: int in level.waves.size():
		var strength: int = level.waves[w].strength
		var bounty: int = Modifiers.scale_all(effects, "bounty_pct", _scaled(most, w))
		var bonus: int = Modifiers.scale_all(effects, "clear_bonus_pct",
			Sim.pct_half_up(rules.clear_bonus + rules.clear_bonus_per_wave * (w + 1), strength))
		if maxi(bounty, bonus) > MAX_GAIN:
			return "a gold gain in wave %d passes %d" % [w, MAX_GAIN]
	return ""


## Every add_group names an entrance of this map.
func _entrances_ok(effects: Array[Dictionary]) -> bool:
	for effect: Dictionary in effects:
		if effect["type"] == "add_group" and int(effect["entrance"]) > level.entrances.size():
			return false
	return true


func _given_gates() -> int:
	var given: int = level.gates
	for effect: Dictionary in twist_effects:
		if effect["type"] == "set_gates":
			given = effect["count"]
	return given


## A creature's gate breaking time with the Twist (7.7, 13); 0 for flyers and others.
func _break_ms(type: StringName) -> int:
	var data: EnemyType = catalog.enemy(type)
	if data.flying:
		return 0
	return _break_ms_of.get(type, data.break_ms)


# Helpers.

func _over() -> bool:
	return phase == Phase.WON or phase == Phase.LOST


func _emit(event: Dictionary) -> void:
	if record_events:
		_events.append(event)


## The towers this battle offers: the level's, plus run cards, minus a Twist's ban.
func _offered(type: StringName) -> bool:
	return (level.towers.has(type) or _added_towers.has(type)) and catalog.has_tower(type) and not _banned.has(type)


func _offered_list() -> Array[StringName]:
	var out: Array[StringName] = []
	for type: StringName in level.towers + _added_towers:
		if _offered(type) and not out.has(type):
			out.append(type)
	return out


## Spent gold is held at most BIG, the most a save holds, as gold is (contract 5.6).
func _pay(tower: TowerState, price: int) -> void:
	if phase == Phase.BUILD:
		tower.spent_now = mini(tower.spent_now + price, BIG)
	else:
		tower.spent_before = mini(tower.spent_before + price, BIG)


## 15.5: after its max health changed (an upgrade or a card) a tower keeps the damage it
## took: health is the new max less that damage, at least 1. A knocked out tower stays at 0.
func _keep_damage(tower: TowerState, old_max: int) -> void:
	if not _damage or tower.knocked_out:
		return
	tower.health = maxi(tower.stats.health - (old_max - tower.health), 1)


## 15.5: with tower damage, below its max health (knocked out included).
func _damaged(tower: TowerState) -> bool:
	return _damage and tower.health < tower.stats.health


## 15.5: (spent_now + spent_before) * repair_pct * (max - health) over 100 * max, rounded up;
## 0 at full health or without tower damage. The product stays below 2 * 10^18: spent gold
## below 2 * 10^9, repair_pct at most 1,000 and max health at most MAX_TOWER_STAT.
func _repair_price(tower: TowerState) -> int:
	if not _damaged(tower):
		return 0
	var most: int = tower.stats.health
	var paid: int = tower.spent_now + tower.spent_before
	var over: int = 100 * most
	return (paid * catalog.rules.repair_pct * (most - tower.health) + over - 1) / over


## Back to full health; sends `repaired`. True when it was knocked out, so the caller
## works the boosts out again.
func _mend(tower: TowerState, price: int) -> bool:
	var was_out: bool = tower.knocked_out
	tower.health = tower.stats.health
	tower.knocked_out = false
	_emit({"kind": &"repaired", "cell": tower.cell, "tower": tower.type, "gold": price})
	return was_out


func _sell_value(tower: TowerState) -> int:
	return maxi(tower.spent_now + tower.spent_before * _refund_pct / 100 - _repair_price(tower), 0)


## A tower's kind, stats with card effects and reach cells.
func _refresh_tower(tower: TowerState) -> void:
	tower.kind = catalog.tower(tower.type).kind
	tower.stats = _tower_stats(tower.type, tower.tier, tower.spec, tower.cell)
	_refresh_reach(tower)


## 8.6: each attacking tower takes the best rate boost and the best damage bonus of the
## Bakeries whose reach covers its tile center. Bells, Bakeries and the Bakery itself
## get nothing. A knocked out tower gives and gets nothing (docs/ARCHITECTURE.md 15.5).
## Worked out again whenever a tower or a card effect changes, and at each knock-out and
## repair, with what a tick can skip: rings, beats, Wells and Libraries (15.22); and with
## them the sturdy gates (15.22).
func _refresh_boosts() -> void:
	_refresh_sturdy()
	_has_rings = false
	_has_beats = false
	_has_wells = false
	_has_hushes = false
	for tower: TowerState in towers:
		tower.got_pct = 0
		tower.got_damage = 0
		tower.boosting = 0
		if (tower.kind == &"slow" or tower.kind == &"fright") and not tower.knocked_out:
			_has_rings = true
		if (tower.kind == &"mend" or tower.kind == &"hold" or tower.kind == &"crow") and not tower.knocked_out:
			_has_beats = true
		if tower.kind == &"well" and not tower.knocked_out:
			_has_wells = true
		if tower.kind == &"hush" and not tower.knocked_out:
			_has_hushes = true
	for bakery: TowerState in towers:
		if bakery.kind != &"boost" or bakery.knocked_out:
			continue
		var reach: int = bakery.stats.reach * 200
		var center: Vector2i = Sim.center(bakery.cell)
		for tower: TowerState in towers:
			if tower.kind != &"attack" or tower.knocked_out:
				continue
			var d: Vector2i = Sim.center(tower.cell) - center
			if d.x * d.x + d.y * d.y > reach * reach:
				continue
			bakery.boosting += 1
			tower.got_pct = maxi(tower.got_pct, bakery.stats.boost_pct)
			tower.got_damage = maxi(tower.got_damage, bakery.stats.boost_damage)


## Refusals in the order of docs/ARCHITECTURE.md 15.2: knocked out (15.5), the full top,
## the cap, then the path and the price. So on a top tier of 3 without tower damage every
## refusal is what it was before A13.
func _upgrade_refusal(tower: TowerState, spec: int) -> StringName:
	if tower.knocked_out:
		return &"knocked_out"
	if tower.tier >= _full_top(tower.type):
		return &"top_tier"
	if tower.tier + 1 > _tier_cap:
		return &"tier_cap"
	if tower.tier == 2 and spec == -1:
		return &"pick_spec"
	if tower.tier == 2 and spec != 0 and spec != 1:
		return &"bad_spec"
	if tower.tier != 2 and spec != -1:
		return &"bad_spec"
	if gold < _tower_stats(tower.type, tower.tier + 1, _next_spec(tower, spec)).cost:
		return &"too_poor"
	return &""


## A tower's full top (15.2): 3 on a level whose top tier is 3, else its type's top tier.
func _full_top(type: StringName) -> int:
	if level.top_tier == LevelData.TOP_TIER_MIN:
		return LevelData.TOP_TIER_MIN
	return catalog.tower(type).top_tier()


## The spec a tower has after its next upgrade: the one picked on the step to tier 3,
## else the one it has.
static func _next_spec(tower: TowerState, spec: int) -> int:
	return spec if tower.tier == 2 else tower.spec


func _gate_refusal() -> StringName:
	if _over():
		return &"over"
	if phase != Phase.BUILD:
		return &"gates_locked"
	return &""


func _gate_at(cell: Vector2i) -> GateState:
	for gate: GateState in gates:
		if gate.cell == cell:
			return gate
	return null


func _add_gate(cell: Vector2i) -> void:
	var gate: GateState = GateState.new()
	gate.cell = cell
	var at: int = gates.size()
	for i: int in gates.size():
		if Sim.cell_before(cell, gates[i].cell):
			at = i
			break
	gates.insert(at, gate)
	_refresh_dist()


func _refresh_dist() -> void:
	var closed: Array[Vector2i] = closed_cells()
	_dist = map.distances(closed)
	_closed_mask.fill(0)
	for cell: Vector2i in closed:
		_closed_mask[map.index(cell)] = 1
	_refresh_sturdy()


## docs/ARCHITECTURE.md 15.22, Sturdy gates: each gate's sturdy_pct, worked out whenever a
## tower or a gate changes (through _refresh_boosts and _refresh_dist) and on load.
func _refresh_sturdy() -> void:
	for gate: GateState in gates:
		gate.sturdy_pct = _sturdy_at(gate.cell)


## The best sturdy_pct of the working Gatehouses whose reach, a hilltop's included, holds the
## socket's center; 100 when none does. For any socket, so routes() can ask for one with no
## gate yet.
func _sturdy_at(cell: Vector2i) -> int:
	var best: int = 100
	var center: Vector2i = Sim.center(cell)
	for tower: TowerState in towers:
		if tower.kind != &"guard" or tower.knocked_out or tower.stats.sturdy_pct <= best:
			continue
		var reach: int = tower.stats.reach * 200
		var d: Vector2i = Sim.center(tower.cell) - center
		if d.x * d.x + d.y * d.y <= reach * reach:
			best = tower.stats.sturdy_pct
	return best


## 15.22, Speed: STONE_PCT for a walker whose center is on stepping stones, 100 otherwise.
func _stone_pct(enemy: EnemyState) -> int:
	if _has_stones and not enemy.flying and _stones[_cell_index(enemy.pos)] == 1:
		return STONE_PCT
	return 100


func _is_closed(cell: Vector2i) -> bool:
	return map.inside(cell) and _closed_mask[map.index(cell)] == 1


func _wave_refusal() -> StringName:
	if _over():
		return &"over"
	if waves_started >= level.waves.size():
		return &"no_more_waves"
	if phase == Phase.WAVE:
		var newest: int = waves_started - 1
		if not _spawned_all(newest, tick - 1 - _wave_start[newest]):
			return &"still_spawning"
		if running.size() >= catalog.rules.max_waves_running:
			return &"too_many_waves"
	return &""


## True when every group of wave w has spawned by `elapsed` ticks after it began.
func _spawned_all(w: int, elapsed: int) -> bool:
	for group: WaveGroup in _mods_for(w).groups:
		if group.at_tick + (group.count - 1) * group.every_ticks > elapsed:
			return false
	return true


## 4.9: the early call bonus percent of the bounties of the newest wave's creatures
## still on the map, rounded up.
func _early_bonus() -> int:
	if waves_started <= 0:
		return 0
	var newest: int = waves_started - 1
	var total: int = 0
	for enemy: EnemyState in enemies:
		if enemy.wave == newest and enemy.health > 0:
			total += enemy.bounty
	return Sim.pct_up(total, catalog.rules.early_bonus_pct)


## 4.5: (20 + 5 x wave number) x strength / 100, rounded half up, with Feast Days; plus
## a risk card's reward at the wave's strength (14.5).
func _clear_bonus(w: int) -> int:
	var rules: GameRules = catalog.rules
	var bonus: int = Sim.pct_half_up(rules.clear_bonus + rules.clear_bonus_per_wave * (w + 1), level.waves[w].strength)
	bonus = Modifiers.scale_all(card_effects, "clear_bonus_pct", bonus)
	for effect: Dictionary in _wave_risk.get(w, []):
		if effect["type"] == "reward_gold":
			bonus += Sim.pct_half_up(int(effect["amount"]), level.waves[w].strength)
	return bonus


## A base number at wave w's strength, rounded half up, at least 1 (6.4).
func _scaled(base_value: int, w: int) -> int:
	return maxi(1, Sim.pct_half_up(base_value, level.waves[w].strength))


## Max health: the data, then strength, then the wave's health effects (6.4, 2.8).
func _max_health(type: StringName, w: int, mods: WaveMods) -> int:
	return maxi(1, Modifiers.scale_all(mods.effects, "health_pct", _scaled(catalog.enemy(type).health, w)))


## Bounty: the data, then strength, then card effects (6.4, 14.5).
func _bounty(base_value: int, w: int) -> int:
	return maxi(1, Modifiers.scale_all(card_effects, "bounty_pct", _scaled(base_value, w)))


func _new_enemy(type: StringName, w: int) -> EnemyState:
	var enemy: EnemyState = EnemyState.new()
	enemy.id = _next_id
	_next_id += 1
	enemy.type = type
	enemy.wave = w
	_derive(enemy)
	enemy.max_health = _max_health(type, w, _wave_mods[w])
	enemy.health = enemy.max_health
	var data: EnemyType = catalog.enemy(type)
	enemy.bubble = data.bubble or _all_bubbles
	if not data.summon.is_empty():
		enemy.summon_at = tick + int(data.summon["every_ms"]) / Sim.MS_PER_TICK
	if data.heal > 0:
		enemy.heal_at = tick + data.heal_ms / Sim.MS_PER_TICK
	if data.regrow > 0:
		enemy.regrow_at = tick + data.regrow_ms / Sim.MS_PER_TICK
	if data.dig_ms > 0:
		enemy.dig_at = tick + data.dig_first_ms / Sim.MS_PER_TICK
	if data.yawn_ms > 0:
		enemy.yawn_at = tick + data.yawn_ms / Sim.MS_PER_TICK
	if data.blink_ms > 0:
		enemy.blink_at = tick + data.blink_ms / Sim.MS_PER_TICK
	if _damage and not data.tower_attack.is_empty():
		enemy.attack_left = int(data.tower_attack["every_ms"]) * 100    # 15.5
	_set_start(enemy, enemy.max_health)
	return enemy


## Its max health when it appeared (RULES 6.2, Grow), and for a grower its cap and its
## growth at each center (docs/ARCHITECTURE.md 14.5). At spawn and on load.
func _set_start(enemy: EnemyState, start: int) -> void:
	enemy.start_health = start
	if enemy.grows:
		var data: EnemyType = catalog.enemy(enemy.type)
		enemy.grow_cap = start * data.grow_cap_pct / 100
		enemy.grow_step = Sim.pct_half_up(start, data.grow_pct)


## Numbers worked out from the type, the wave and the effects (6.4, 2.8): the same at
## spawn, after a card, and on load. Max health is saved, so it is not here.
func _derive(enemy: EnemyState) -> void:
	var data: EnemyType = catalog.enemy(enemy.type)
	enemy.own_armor = data.armor + _armor_add
	_set_armor(enemy)                                  # its lend and pecks stay (15.22)
	enemy.cap_pct = data.cap_pct
	enemy.lend_armor = int(data.lend["armor"]) if not data.lend.is_empty() else 0
	enemy.lend_reach = int(data.lend["reach"]) * 200 if not data.lend.is_empty() else 0
	enemy.drum_give = int(data.drum["pct"]) if not data.drum.is_empty() else 0
	enemy.drum_reach = int(data.drum["reach"]) * 200 if not data.drum.is_empty() else 0
	enemy.speed = data.speed
	if not data.speed_up.is_empty():
		enemy.speed += enemy.ups * int(data.speed_up["add"])
	enemy.speed_pct = (_wave_mods[enemy.wave] as WaveMods).speed_pct
	enemy.rate = enemy.speed * 10 * enemy.speed_pct
	enemy.lives = data.lives
	enemy.bounty = _bounty(data.bounty, enemy.wave)
	enemy.flying = data.flying
	enemy.break_ms = _break_ms(enemy.type)
	enemy.breaker = enemy.break_ms > 0
	enemy.climb = data.climb
	enemy.slippery = data.slippery
	enemy.fluff_ticks = data.fluff_ms / Sim.MS_PER_TICK
	enemy.watched = not data.speed_up.is_empty() or not data.release.is_empty()
	enemy.mist = data.mist
	enemy.dazzle = data.dazzle
	enemy.naps = data.nap_ms > 0
	enemy.digs = data.dig_ms > 0
	enemy.regrows = data.regrow > 0
	enemy.timed = enemy.regrows or enemy.naps or enemy.digs
	enemy.grows = data.grow_pct > 0
	enemy.yawns = data.yawn_ms > 0
	enemy.blinks = data.blink_ms > 0
	enemy.wakes = data.wake_reach > 0
	var cloak: int = data.cloak * 200
	enemy.cloak_sq = cloak * cloak


## A flyer flies straight from `start` to the base center (6.5), with no bend.
func _launch(enemy: EnemyState, start: Vector2i) -> void:
	enemy.fly_from = start
	enemy.fly_to = Sim.center(level.base)
	var d: Vector2i = enemy.fly_to - start
	enemy.fly_length = Sim.isqrt(d.x * d.x + d.y * d.y)
	enemy.flown = 0
	enemy.fly_via = NO_CELL
	enemy.fly_leg = 0
	enemy.hover_ticks = 0
	enemy.hovering = false


## A flyer that appears (from an entrance, a release or a summon): its line from `start` to
## the base, bent by the first working vane along it, with that vane's hover (15.22). The
## line, the bend and the hover stay for its life, whatever happens to the vane.
func _fly(enemy: EnemyState, start: Vector2i) -> void:
	_launch(enemy, start)
	var vane: TowerState = _bend_vane(start, enemy.fly_to)
	if vane == null:
		return
	_bend(enemy, vane.cell)
	var hover_ms: int = vane.stats.hover_ms
	if hover_ms > 0:
		# A boss hovers half as long, rounded down to whole ticks (EXPANSION2 6.11).
		enemy.hover_ticks = hover_ms / (2 * Sim.MS_PER_TICK) if catalog.enemy(enemy.type).boss else hover_ms / Sim.MS_PER_TICK


## docs/ARCHITECTURE.md 15.22, Vanes: the working vane that bends a flight line from a to b, or
## null. A vane bends it when its center V is within its reach (a hilltop's included) of the
## segment, by the line test of 14.5 step 4 with E = D = b - a; the first is the one with the
## smallest (V - a) . D clamped to 0 to D . D, a tie to spot order. A vane at a or at b would
## make a leg of 0, so it bends nothing and the next one may (the sim engineer's call, S21):
## so flyers released at a vane fly on, and a vane further along can still bend them. One
## isqrt, and every product below 10^17: positions below 5 * 10^5, reach below 2.1 * 10^8.
func _bend_vane(a: Vector2i, b: Vector2i) -> TowerState:
	var d: Vector2i = b - a
	var dd: int = d.x * d.x + d.y * d.y
	var best: TowerState = null
	var best_t: int = 0
	var n: int = -1
	for tower: TowerState in towers:
		if tower.kind != &"vane" or tower.knocked_out:
			continue
		var v: Vector2i = Sim.center(tower.cell)
		if v == a or v == b:
			continue
		if n < 0:
			n = Sim.isqrt(dd)
		var r: int = tower.stats.reach * 200
		var vx: int = v.x - a.x
		var vy: int = v.y - a.y
		var t: int = vx * d.x + vy * d.y
		var near: bool = false
		if t <= 0:
			near = vx * vx + vy * vy <= r * r
		elif t >= dd:
			var wx: int = v.x - b.x
			var wy: int = v.y - b.y
			near = wx * wx + wy * wy <= r * r
		else:
			near = absi(vx * d.y - vy * d.x) <= r * n
		if not near:
			continue
		var along: int = clampi(t, 0, dd)
		if best == null or along < best_t:
			best = tower
			best_t = along
	return best


## Bends a flyer's line at the vane on `cell`: two legs, the start to the vane's center and
## the vane's center to the base, each measured with isqrt (15.22). Both are above 0, as
## _bend_vane() and the load check make sure.
func _bend(enemy: EnemyState, cell: Vector2i) -> void:
	var v: Vector2i = Sim.center(cell)
	var first: Vector2i = v - enemy.fly_from
	var second: Vector2i = enemy.fly_to - v
	enemy.fly_via = cell
	enemy.fly_leg = Sim.isqrt(first.x * first.x + first.y * first.y)
	enemy.fly_length = enemy.fly_leg + Sim.isqrt(second.x * second.x + second.y * second.y)


func _add_enemy(enemy: EnemyState) -> void:
	_place(enemy)
	enemy.prev_pos = enemy.pos
	enemies.append(enemy)
	_track(enemy)
	if _bucket_ok:
		_bucket_add(enemies.size() - 1)
	_emit({"kind": &"spawned", "id": enemy.id, "enemy": enemy.type, "pos": enemy.pos})


## A creature joins the map's lists and counts (at spawn and on load).
func _track(enemy: EnemyState) -> void:
	_on_map[enemy.wave] += 1
	if enemy.summon_at > 0:
		_summoners.append(enemy)
	if enemy.watched:
		_watched.append(enemy)
	var data: EnemyType = catalog.enemy(enemy.type)
	if data.bubble or _all_bubbles:
		_bubblers.append(enemy)
	if data.heal > 0 or enemy.breaker:
		_actors.append(enemy)
	if enemy.timed:
		_timed.append(enemy)
	if enemy.naps:
		_nappers += 1
	if enemy.digs:
		_diggers += 1
	if enemy.mist:
		_misters.append(enemy)
	if enemy.dazzle:
		_dazzlers.append(enemy)
	if enemy.yawns:
		_yawners.append(enemy)
	if enemy.wakes:
		_wakers.append(enemy)
	if enemy.blinks:
		_blinkers += 1
	if enemy.cloak_sq > 0:
		_cloakers += 1
	if _damage and not data.tower_attack.is_empty():
		_attackers.append(enemy)
	if not data.lend.is_empty():
		_lenders.append(enemy)
	if not data.drum.is_empty():
		_drummers.append(enemy)
	if enemy.fluff_ticks > 0:
		_fluffers.append(enemy)


func _place(enemy: EnemyState) -> void:
	if enemy.flying:
		if enemy.fly_length <= 0:
			enemy.pos = enemy.fly_to
			return
		if enemy.fly_via != NO_CELL:
			# 15.22: on the first leg while flown is at most its length, then on the second.
			var v: Vector2i = Sim.center(enemy.fly_via)
			if enemy.flown <= enemy.fly_leg:
				var e: Vector2i = v - enemy.fly_from
				enemy.pos = enemy.fly_from + Vector2i(e.x * enemy.flown / enemy.fly_leg, e.y * enemy.flown / enemy.fly_leg)
				return
			var f: Vector2i = enemy.fly_to - v
			var gone: int = enemy.flown - enemy.fly_leg
			var rest: int = enemy.fly_length - enemy.fly_leg
			enemy.pos = v + Vector2i(f.x * gone / rest, f.y * gone / rest)
			return
		var d: Vector2i = enemy.fly_to - enemy.fly_from
		enemy.pos = enemy.fly_from + Vector2i(d.x * enemy.flown / enemy.fly_length, d.y * enemy.flown / enemy.fly_length)
		return
	var a: Vector2i = Sim.center(enemy.from_cell)
	var b: Vector2i = Sim.center(enemy.to_cell)
	if _has_stumps and enemy.progress < Sim.UNIT and _is_twin_step(enemy):
		enemy.pos = a                                  # it stands at the stump it entered (RULES 3.9)
		return
	enemy.pos = a + (b - a) * enemy.progress / Sim.UNIT


## Drops creatures marked gone (health 0 or less), keeping id order, from `enemies` and
## from the lists of creatures with rules of their own.
func _compact() -> void:
	if not _removed:
		return
	_removed = false
	_bucket_ok = false
	var kept: Array[EnemyState] = []
	for enemy: EnemyState in enemies:
		if enemy.health > 0:
			kept.append(enemy)
			continue
		_on_map[enemy.wave] -= 1
		if enemy.naps:
			_nappers -= 1
		if enemy.digs:
			_diggers -= 1
		if enemy.blinks:
			_blinkers -= 1
		if enemy.cloak_sq > 0:
			_cloakers -= 1
	enemies = kept
	if not _watched.is_empty():
		_watched = _alive(_watched)
	if not _bubblers.is_empty():
		_bubblers = _alive(_bubblers)
	if not _actors.is_empty():
		_actors = _alive(_actors)
	if not _timed.is_empty():
		_timed = _alive(_timed)
	if not _misters.is_empty():
		_misters = _alive(_misters)
	if not _dazzlers.is_empty():
		_dazzlers = _alive(_dazzlers)
	if not _yawners.is_empty():
		_yawners = _alive(_yawners)
	if not _wakers.is_empty():
		_wakers = _alive(_wakers)
	if not _attackers.is_empty():
		_attackers = _alive(_attackers)
	if not _lenders.is_empty():
		_lenders = _alive(_lenders)
	if not _drummers.is_empty():
		_drummers = _alive(_drummers)
	if not _fluffers.is_empty():
		_fluffers = _alive(_fluffers)


static func _alive(list: Array[EnemyState]) -> Array[EnemyState]:
	var out: Array[EnemyState] = []
	for enemy: EnemyState in list:
		if enemy.health > 0:
			out.append(enemy)
	return out


## The road cells a walker in reach could stand on (docs/ARCHITECTURE.md 9.3).
func _refresh_reach(tower: TowerState) -> void:
	tower.near_cells = PackedInt32Array()
	var reach: int = tower.stats.reach * 200
	var whole: bool = tower.stats.whole_map               # 15.22: every map cell is near it
	var center: Vector2i = Sim.center(tower.cell)
	for row: int in map.rows:
		for column: int in Sim.MAP_COLUMNS:
			var cell: Vector2i = Vector2i(column, row)
			if not map.is_road(cell):
				continue
			var nx: int = clampi(center.x, column * Sim.UNIT, (column + 1) * Sim.UNIT)
			var ny: int = clampi(center.y, row * Sim.UNIT, (row + 1) * Sim.UNIT)
			var dx: int = nx - center.x
			var dy: int = ny - center.y
			if whole or dx * dx + dy * dy <= reach * reach:
				tower.near_cells.append(map.index(cell))


func _stars() -> int:
	var bits: int = 1
	if relaxed:
		return bits
	if lives >= catalog.rules.star2_lives:
		bits |= 2
	if _star3_met():
		bits |= 4
	return bits


## 10.3 and docs/ARCHITECTURE.md 2.7.
func _star3_met() -> bool:
	var value: int = level.star3["value"]
	match level.star3["kind"]:
		&"no_lives_lost":
			return lives >= start_lives
		&"towers_at_most":
			return _max_towers <= value
		&"tower_ban":
			return not _built.has(level.star3["tower"])
		&"gates_at_most":
			return _max_gates_at_start <= value
		&"tier_at_most":
			return _max_tier <= value
		&"early_calls_at_least":
			return _early_calls >= value
		&"kinds_at_most":
			return _built.size() <= value
		&"gates_whole":
			return _gates_whole
	return false


# Save (docs/ARCHITECTURE.md 5.6).

func to_data() -> Dictionary:
	var gate_out: Array = []
	for gate: GateState in gates:
		gate_out.append({"cell": DataCheck.cell_data(gate.cell), "fixed": gate.fixed, "broken": gate.broken})
	var tower_out: Array = []
	for tower: TowerState in towers:
		var tower_item: Dictionary = {
			"cell": DataCheck.cell_data(tower.cell), "type": String(tower.type), "tier": tower.tier,
			"spec": tower.spec, "aim": AIM_NAMES[tower.aim], "reload": tower.reload,
			"spent_now": tower.spent_now, "spent_before": tower.spent_before, "doze_ticks": tower.doze_ticks,
		}
		if _damage:
			tower_item["health"] = tower.health          # 15.5: only with tower damage
		# 15.23: a Lighthouse's build up, each key only when it is not 0 (build_id not -1),
		# so every other tower, and a lamp that built nothing, saves as before.
		if tower.build != 0:
			tower_item["build"] = tower.build
		if tower.build_id != -1:
			tower_item["build_id"] = tower.build_id
		if tower.build_idle != 0:
			tower_item["build_idle"] = tower.build_idle
		if tower.growth != 0:
			tower_item["growth"] = tower.growth          # 15.23: a Treehouse's growth, only when not 0
		tower_out.append(tower_item)
	var enemy_out: Array = []
	for enemy: EnemyState in enemies:
		var item: Dictionary = {
			"id": enemy.id, "type": String(enemy.type), "wave": enemy.wave, "health": enemy.health,
			"max_health": enemy.max_health, "bubble": enemy.bubble, "bubble_ticks": enemy.bubble_ticks,
			"slow_pct": enemy.slow_pct, "slow_ticks": enemy.slow_ticks, "summon_at": enemy.summon_at,
			"heal_at": enemy.heal_at, "breaking": enemy.breaking, "ups": enemy.ups, "released": enemy.released,
			"fright_pct": enemy.fright_pct, "fright_ticks": enemy.fright_ticks,
		}
		# 14.7: keys for one kind of creature, on that kind only.
		var type: EnemyType = catalog.enemy(enemy.type)
		if type.regrow > 0:
			item["regrow_at"] = enemy.regrow_at
		if type.nap_ms > 0:
			item["napped"] = enemy.napped
			item["nap_ticks"] = enemy.nap_ticks
		if type.dig_ms > 0:
			item["dig_at"] = enemy.dig_at
			item["dig_ticks"] = enemy.dig_ticks
		if type.yawn_ms > 0:
			item["yawn_at"] = enemy.yawn_at
		if type.blink_ms > 0:
			item["blink_at"] = enemy.blink_at
		if _damage and not type.tower_attack.is_empty():
			item["attack_left"] = enemy.attack_left      # 15.5: only with tower damage
		if type.fluff_ms > 0:
			item["calm_ticks"] = enemy.calm_ticks        # 15.23: on a creature that fluffs, always
		# 15.23: pecks and a sting, each only when not 0.
		if enemy.pecks != 0:
			item["pecks"] = enemy.pecks
		if enemy.sting != 0:
			item["sting"] = enemy.sting
		if enemy.sting_ticks != 0:
			item["sting_ticks"] = enemy.sting_ticks
		# 15.23: a hold and a rest, each only when not 0.
		if enemy.hold_ticks != 0:
			item["hold_ticks"] = enemy.hold_ticks
		if enemy.rest_ticks != 0:
			item["rest_ticks"] = enemy.rest_ticks
		if enemy.hush_ticks != 0:
			item["hush_ticks"] = enemy.hush_ticks       # 15.23: a hush, only when not 0
		if enemy.flying:
			item["fly_from"] = DataCheck.cell_data(enemy.fly_from)
			item["flown"] = enemy.flown
			item["low_ticks"] = enemy.low_ticks
			# 15.23: a bent line's vane and a hover, each only when there is one.
			if enemy.fly_via != NO_CELL:
				item["fly_via"] = DataCheck.cell_data(enemy.fly_via)
			if enemy.hover_ticks != 0:
				item["hover_ticks"] = enemy.hover_ticks
		else:
			item["from"] = DataCheck.cell_data(enemy.from_cell)
			item["to"] = DataCheck.cell_data(enemy.to_cell)
			item["progress"] = enemy.progress
		enemy_out.append(item)
	var release_out: Array = []
	for release: Release in _releases:
		var item: Dictionary = {
			"enemy": String(release.enemy), "wave": release.wave, "left": release.left,
			"next": release.next, "gap": release.gap,
		}
		if catalog.enemy(release.enemy).flying:
			item["pos"] = DataCheck.cell_data(release.pos)
		else:
			item["from"] = DataCheck.cell_data(release.from_cell)
			item["to"] = DataCheck.cell_data(release.to_cell)
			item["progress"] = release.progress
		release_out.append(item)
	var risk_out: Array = []
	for w: int in running:
		if _wave_risk.has(w):
			risk_out.append({"wave": w, "effects": (_wave_risk[w] as Array).duplicate(true)})
	var built_out: Array = []
	for type: StringName in _built:
		built_out.append(String(type))
	return {
		"format": FORMAT, "level": level.to_data(), "relaxed": relaxed,
		"twist": twist_effects.duplicate(true), "effects": card_effects.duplicate(true),
		"risk": risk_waiting.duplicate(true),
		"tick": tick, "phase": PHASE_NAMES[phase], "waves_started": waves_started,
		"running": running.duplicate(), "wave_start": _wave_start.duplicate(), "wave_risk": risk_out,
		"gates_open": gates_open, "gold": gold, "lives": lives, "start_lives": start_lives,
		"gates_in_hand": gates_in_hand, "gates_added": _gates_added,
		"gates": gate_out, "towers": tower_out, "enemies": enemy_out, "releases": release_out,
		"next_id": _next_id,
		"record": {
			"early_calls": _early_calls, "max_towers": _max_towers, "built": built_out,
			"max_tier": _max_tier, "max_gates_at_start": _max_gates_at_start,
			"gates_whole": _gates_whole, "waves_cleared": _waves_cleared,
		},
	}


## Null when any field is invalid. All or nothing.
static func from_data(data: Variant, stats: Catalog) -> Battle:
	if stats == null or stats.rules == null:
		return null
	var chk: DataCheck = DataCheck.new("battle")
	var battle: Battle = new()
	if not battle._load(data, stats, chk) or not chk.ok():
		return null
	return battle


func _load(data: Variant, stats: Catalog, chk: DataCheck) -> bool:
	if not chk.object(data, "", SAVE_KEYS) or not chk.ok():
		return false
	var top: Dictionary = data
	chk.integer(top, "format", "", FORMAT, FORMAT)
	var level_data: LevelData = LevelData.from_data(top["level"], stats)
	if level_data == null:
		chk.fail("level", "is not a valid level")
		return false
	_setup(level_data, stats)
	var rules: GameRules = stats.rules
	relaxed = chk.boolean(top, "relaxed", "")
	if not _load_effects(top, chk):
		return false
	var card_problem: String = _card_effects_problem(card_effects)
	if card_problem != "":
		chk.fail("effects", card_problem)
		return false
	tick = chk.integer(top, "tick", "", 0, BIG)
	var phase_value: Variant = top["phase"]
	if not DataCheck.is_string(phase_value) or not ["build", "wave"].has(String(phase_value)):
		chk.fail("phase", "must be build or wave")
		return false
	phase = Phase.BUILD if String(phase_value) == "build" else Phase.WAVE
	var wave_total: int = level.waves.size()
	waves_started = chk.integer(top, "waves_started", "", 0, wave_total)
	var run_list: Array = chk.array(top, "running", "", 0, rules.max_waves_running)
	for i: int in run_list.size():
		var w: int = chk.whole(run_list[i], "running[%d]" % i, 0, waves_started - 1, 1, -1)
		if not running.is_empty() and w <= running.back():
			chk.fail("running[%d]" % i, "must be in start order")
		running.append(w)
	var start_list: Array = chk.array(top, "wave_start", "", waves_started, waves_started)
	for i: int in start_list.size():
		var at: int = chk.whole(start_list[i], "wave_start[%d]" % i, 0, tick)
		if not _wave_start.is_empty() and at < _wave_start.back():
			chk.fail("wave_start[%d]" % i, "must not be before the wave before it")
		_wave_start.append(at)
	if not chk.ok():
		return false
	if phase == Phase.BUILD and (not running.is_empty() or waves_started >= wave_total):
		chk.fail("phase", "a build phase has no wave running and a wave to come")
	if phase == Phase.WAVE and running.is_empty():
		chk.fail("phase", "a wave phase has a wave running")
	_load_wave_risk(top["wave_risk"], chk)
	if not chk.ok():
		return false
	# Before any wave's mods are made: each wave with the Twist and the risk card it took,
	# or the waiting one for the next wave to start.
	for w: int in level.waves.size():
		var risk: Array = _wave_risk.get(w, risk_waiting if w == waves_started else [])
		var problem: String = _wave_effects_problem(w, risk)
		if problem != "":
			chk.fail("risk", "wave %d with the Twist and risk card: %s" % [w, problem])
			return false
	for w: int in running:
		_wave_mods[w] = _make_mods(w, _wave_risk.get(w, []))
	gates_open = chk.boolean(top, "gates_open", "")
	if gates_open and phase == Phase.BUILD:
		chk.fail("gates_open", "gates close when a build phase begins")
	gold = chk.integer(top, "gold", "", 0, BIG)
	lives = chk.integer(top, "lives", "", 1, MAX_LIVES, 1, 1)
	start_lives = chk.integer(top, "start_lives", "", 1, MAX_LIVES, 1, 1)
	gates_in_hand = chk.integer(top, "gates_in_hand", "", 0, rules.max_gates)
	_gates_added = chk.integer(top, "gates_added", "", 0, rules.max_gates)
	_load_gates(top["gates"], chk)
	if not chk.ok():
		return false
	_refresh_dist()
	# Every placed gate, broken or not, whatever gates_open says: when the next build
	# phase begins they all close again (7.6, 14.5). In play they all come from a build
	# phase, where placing or moving a gate never seals, so play never fails this.
	var placed: Array[Vector2i] = []
	for gate: GateState in gates:
		placed.append(gate.cell)
	if map.seals(placed):
		chk.fail("gates", "seal every road")
	_load_towers(top["towers"], chk)
	_next_id = chk.integer(top, "next_id", "", 0, ID_CEILING)
	for tower: TowerState in towers:
		if tower.build_id >= _next_id:
			chk.fail("towers", "a build up belongs to a creature that has appeared")
	_load_enemies(top["enemies"], chk)
	_load_releases(top["releases"], chk)
	_check_crowd(chk)
	_load_record(top["record"], chk)
	if not chk.ok():
		return false
	_refresh_boosts()
	# Out of reach, hidden and awake are worked out again for the loaded battle
	# (docs/ARCHITECTURE.md 14.5), and lends and drums from where creatures stand (15.22).
	# Slows wait for the next timers step, as in play, and the next step 2(f) works the lends
	# and drums out again before anything reads them.
	_bucket(true)
	_work_out_wake(false)
	_work_out_auras()
	return true


## The Twist, the kept card effects and the waiting risk card, each checked for its use.
func _load_effects(top: Dictionary, chk: DataCheck) -> bool:
	var twist: Array = chk.array(top, "twist", "", 0, Modifiers.MAX_TWIST)
	var cards: Array = chk.array(top, "effects", "", 0, Modifiers.MAX_KEPT)
	var risk: Array = chk.array(top, "risk", "", 0, Modifiers.MAX_WAITING)
	for line: String in Modifiers.check(twist, catalog, &"twist"):
		chk.fail("twist", line)
	for line: String in Modifiers.check(cards, catalog, &"card"):
		chk.fail("effects", line)
	for line: String in Modifiers.check(risk, catalog, &"risk"):
		chk.fail("risk", line)
	if not chk.ok():
		return false
	twist_effects = Modifiers.normalize_all(twist)
	card_effects = Modifiers.normalize_all(cards)
	risk_waiting = Modifiers.normalize_all(risk)
	for effect: Dictionary in card_effects:
		if Modifiers.INSTANT.has(String(effect["type"])):
			chk.fail("effects", "instant effects are not kept")
	if not _entrances_ok(risk_waiting):
		chk.fail("risk", "names an entrance the map does not have")
	for cell: Vector2i in Modifiers.fixed_cells(twist_effects):
		if not level.sockets.has(cell):
			chk.fail("twist", "fixed gates must stand on sockets")
	_fold()
	return chk.ok()


## The risk card of each running wave that had one, in start order.
func _load_wave_risk(data: Variant, chk: DataCheck) -> void:
	var list: Array = chk.array_value(data, "wave_risk", 0, running.size())
	var last: int = -1
	for i: int in list.size():
		var path: String = "wave_risk[%d]" % i
		if not chk.object(list[i], path, ["wave", "effects"]) or not chk.ok():
			return
		var item: Dictionary = list[i]
		var w: int = chk.integer(item, "wave", path, 0, level.waves.size() - 1, 1, -1)
		if not running.has(w) or w <= last:
			chk.fail(path + ".wave", "must be a running wave, in start order")
			return
		last = w
		var effects: Array = chk.array(item, "effects", path, 1, Modifiers.MAX_WAITING)
		for line: String in Modifiers.check(effects, catalog, &"risk"):
			chk.fail(path, line)
		if not chk.ok():
			return
		var clean: Array[Dictionary] = Modifiers.normalize_all(effects)
		if not _entrances_ok(clean):
			chk.fail(path, "names an entrance the map does not have")
			return
		_wave_risk[w] = clean


func _load_gates(data: Variant, chk: DataCheck) -> void:
	var list: Array = chk.array_value(data, "gates", 0, level.sockets.size())
	var fixed_cells: Array[Vector2i] = Modifiers.fixed_cells(twist_effects)
	for i: int in list.size():
		var path: String = "gates[%d]" % i
		if not chk.object(list[i], path, ["cell", "fixed", "broken"]) or not chk.ok():
			return
		var item: Dictionary = list[i]
		var gate: GateState = GateState.new()
		gate.cell = chk.cell(item["cell"], path + ".cell", level.rows)
		if not level.sockets.has(gate.cell):
			chk.fail(path + ".cell", "must be a socket")
		if not gates.is_empty() and not Sim.cell_before(gates.back().cell, gate.cell):
			chk.fail(path + ".cell", "must be in cell order with one gate per socket")
		gate.fixed = chk.boolean(item, "fixed", path)
		gate.broken = chk.boolean(item, "broken", path)
		if gate.fixed and not fixed_cells.has(gate.cell) and not _gates_stay:
			chk.fail(path + ".fixed", "only a Twist or Iron Gate fixes a gate")
		if fixed_cells.has(gate.cell) and not gate.fixed:
			chk.fail(path + ".fixed", "the Twist fixes this gate")
		if gate.broken and phase == Phase.BUILD:
			chk.fail(path + ".broken", "gates mend when a build phase begins")
		gates.append(gate)
	for cell: Vector2i in fixed_cells:
		if _gate_at(cell) == null:
			chk.fail("gates", "the Twist's fixed gates must stand")
	var total: int = gates.size() + gates_in_hand
	if total != _given_gates() + _gates_added or total > catalog.rules.max_gates:
		chk.fail("gates", "placed and in hand must add up to the gates given")


func _load_towers(data: Variant, chk: DataCheck) -> void:
	var list: Array = chk.array_value(data, "towers", 0, level.spots.size())
	for i: int in list.size():
		var path: String = "towers[%d]" % i
		var keys: PackedStringArray = ["cell", "type", "tier", "spec", "aim", "reload", "spent_now", "spent_before"]
		# 15.5: health is required with tower damage and refused without it.
		if _damage:
			keys.append("health")
		# 14.7: doze_ticks is optional, 0 when missing, so older saves load. 15.23: so are the
		# three build up keys and growth, checked against the tower below.
		if not chk.object(list[i], path, keys, ["doze_ticks", "build", "build_id", "build_idle", "growth"]) or not chk.ok():
			return
		var item: Dictionary = list[i]
		var tower: TowerState = TowerState.new()
		tower.cell = chk.cell(item["cell"], path + ".cell", level.rows)
		if level.kind_at(tower.cell) != LevelData.Kind.SPOT:
			chk.fail(path + ".cell", "must be a build spot")
		if not towers.is_empty() and not Sim.cell_before(towers.back().cell, tower.cell):
			chk.fail(path + ".cell", "must be in cell order with one tower per spot")
		tower.type = chk.ident(item, "type", path)
		if not _offered(tower.type):
			chk.fail(path + ".type", "must be a tower this battle offers")
			continue
		# 15.2: up to the cap and to the tower's full top, so its stats exist.
		tower.tier = chk.integer(item, "tier", path, 1, mini(_tier_cap, _full_top(tower.type)), 1, 1)
		tower.spec = chk.integer(item, "spec", path, -1, 1, 1, -1)
		if (tower.tier < 3) != (tower.spec == -1):
			chk.fail(path + ".spec", "must be -1 below tier 3 and 0 or 1 from tier 3 on")
			continue
		var aim_value: Variant = item["aim"]
		if not DataCheck.is_string(aim_value) or not AIM_NAMES.has(String(aim_value)):
			chk.fail(path + ".aim", "must be first, last or strong")
		else:
			tower.aim = AIM_NAMES.find(String(aim_value)) as TowerState.Aim
		_refresh_tower(tower)
		# 5.2: between ticks a timer is always 0 up to the tower's own reload.
		tower.reload = chk.integer(item, "reload", path, 0, tower.stats.reload_ms * 100)
		tower.spent_now = chk.integer(item, "spent_now", path, 0, BIG)
		tower.spent_before = chk.integer(item, "spent_before", path, 0, BIG)
		if phase == Phase.WAVE and tower.spent_now != 0:
			chk.fail(path + ".spent_now", "is 0 during a wave")
		tower.doze_ticks = chk.integer(item, "doze_ticks", path, 0, 60000 / Sim.MS_PER_TICK)
		if tower.doze_ticks > 0 and tower.kind != &"attack":
			chk.fail(path + ".doze_ticks", "only an attacking tower dozes")
		if tower.doze_ticks > 0 and phase == Phase.BUILD:
			chk.fail(path + ".doze_ticks", "dozes end when a build phase begins")
		_dozes_on = _dozes_on or tower.doze_ticks > 0
		if _damage:
			tower.health = chk.integer(item, "health", path, 0, tower.stats.health)
			tower.knocked_out = tower.health == 0
		_load_build(tower, item, path, chk)
		_load_growth(tower, item, path, chk)
		towers.append(tower)


## 15.23: a Treehouse's growth, on towers with growth_step only, 0 to growth_max. As play leaves
## it, a knocked out tower has none (the sim engineer's call, S23, as for the build up).
func _load_growth(tower: TowerState, item: Dictionary, path: String, chk: DataCheck) -> void:
	if not item.has("growth"):
		return
	if tower.stats.growth_step <= 0:
		chk.fail(path + ".growth", "is not a key of this tower")
		return
	tower.growth = chk.integer(item, "growth", path, 0, tower.stats.growth_max)
	if tower.knocked_out and tower.growth != 0:
		chk.fail(path + ".growth", "a knocked out tower has no growth")


## 15.23: a Lighthouse's build up, on towers with build_step only: build 0 to build_max;
## build_id -1 to 2^31 - 1, only without a keep (below next_id, checked once it is read);
## build_idle 0 to the keep time, only with one. As play leaves them: anything built
## belongs to a creature (no keep) or is still fading (keep), and a knocked out tower has
## built nothing.
func _load_build(tower: TowerState, item: Dictionary, path: String, chk: DataCheck) -> void:
	var stats: TowerStats = tower.stats
	var keep: bool = stats.build_keep_ms > 0
	for key: String in ["build", "build_id", "build_idle"]:
		if item.has(key) and (stats.build_step <= 0 or (key == "build_id" and keep) or (key == "build_idle" and not keep)):
			chk.fail(path + "." + key, "is not a key of this tower")
			return
	tower.build = chk.integer(item, "build", path, 0, stats.build_max)
	tower.build_id = chk.integer(item, "build_id", path, -1, ID_CEILING - 1, 1, -1)
	tower.build_idle = chk.integer(item, "build_idle", path, 0, stats.build_keep_ms / Sim.MS_PER_TICK)
	if tower.build > 0 and ((keep and tower.build_idle == 0) or (not keep and tower.build_id < 0)):
		chk.fail(path + ".build", "a build up belongs to a creature, or is still fading")
	if tower.knocked_out and (tower.build != 0 or tower.build_id != -1 or tower.build_idle != 0):
		chk.fail(path + ".build", "a knocked out tower has built nothing")
	_keeps_on = _keeps_on or tower.build_idle > 0


func _load_enemies(data: Variant, chk: DataCheck) -> void:
	var list: Array = chk.array_value(data, "enemies", 0, MAX_ENEMIES)
	if phase == Phase.BUILD and not list.is_empty():
		chk.fail("enemies", "a build phase has no creatures")
		return
	for i: int in list.size():
		var path: String = "enemies[%d]" % i
		if typeof(list[i]) != TYPE_DICTIONARY:
			chk.fail(path, "must be an object")
			return
		var item: Dictionary = list[i]
		var enemy: EnemyState = EnemyState.new()
		enemy.type = chk.ident(item, "type", path)
		var type: EnemyType = catalog.enemy(enemy.type)
		if type == null:
			chk.fail(path + ".type", "names no creature")
			return
		var keys: PackedStringArray = ENEMY_KEYS.duplicate()
		keys.append_array(["fly_from", "flown"] if type.flying else ["from", "to", "progress"])
		# 14.7: keys for one kind of creature are required on that kind and refused on others.
		if type.regrow > 0:
			keys.append("regrow_at")
		if type.nap_ms > 0:
			keys.append_array(["napped", "nap_ticks"])
		if type.dig_ms > 0:
			keys.append_array(["dig_at", "dig_ticks"])
		if type.yawn_ms > 0:
			keys.append("yawn_at")
		if type.blink_ms > 0:
			keys.append("blink_at")
		# 15.5: attack_left is required with tower damage on a creature with a tower attack,
		# and refused anywhere else.
		if _damage and not type.tower_attack.is_empty():
			keys.append("attack_left")
		# 15.23: calm_ticks is required on a creature that fluffs, and refused anywhere else.
		if type.fluff_ms > 0:
			keys.append("calm_ticks")
		# 14.7: keys any creature may hold are optional, 0 when missing, so older saves load.
		var optional: PackedStringArray = ENEMY_OPTIONAL.duplicate()
		optional.append_array(ENEMY_IF_SET)
		if type.flying:
			optional.append_array(["low_ticks", "fly_via", "hover_ticks"])     # 15.23: flyers only
		if not chk.object(item, path, keys, optional) or not chk.ok():
			return
		enemy.id = chk.integer(item, "id", path, 0, ID_CEILING - 1)
		if enemy.id >= _next_id or (not enemies.is_empty() and enemy.id <= enemies.back().id):
			chk.fail(path + ".id", "must be in id order and below next_id")
		enemy.wave = chk.integer(item, "wave", path, 0, level.waves.size() - 1)
		if not running.has(enemy.wave):
			chk.fail(path + ".wave", "must be a running wave")
			return
		var ups_most: int = (type.speed_up["at_pct"] as Array).size() if not type.speed_up.is_empty() else 0
		enemy.ups = chk.integer(item, "ups", path, 0, ups_most)
		enemy.released = chk.boolean(item, "released", path)
		if enemy.released and type.release.is_empty():
			chk.fail(path + ".released", "only a creature with a health release releases")
		_derive(enemy)
		# A grower's max health is from its starting max health to its cap, as play leaves it.
		_set_start(enemy, _max_health(enemy.type, enemy.wave, _wave_mods[enemy.wave]))
		var least: int = enemy.start_health if enemy.grows else 1
		var most: int = enemy.grow_cap if enemy.grows else BIG
		enemy.max_health = chk.integer(item, "max_health", path, least, most, 1, least)
		enemy.health = chk.integer(item, "health", path, 1, enemy.max_health, 1, 1)
		var has_bubble: bool = type.bubble or _all_bubbles
		enemy.bubble = chk.boolean(item, "bubble", path)
		var bubble_cap: int = catalog.rules.bubble_ms / Sim.MS_PER_TICK if has_bubble else 0
		enemy.bubble_ticks = chk.integer(item, "bubble_ticks", path, 0, bubble_cap)
		if (enemy.bubble and not has_bubble) or (enemy.bubble and enemy.bubble_ticks > 0) \
				or (has_bubble and not enemy.bubble and enemy.bubble_ticks == 0):
			chk.fail(path + ".bubble", "does not match the bubble timer")
		enemy.slow_pct = chk.integer(item, "slow_pct", path, 0, 90)
		enemy.slow_ticks = chk.integer(item, "slow_ticks", path, 0, 60000 / Sim.MS_PER_TICK)
		if (enemy.slow_pct == 0) != (enemy.slow_ticks == 0):
			chk.fail(path + ".slow_ticks", "a slow has both a percent and a time")
		enemy.fright_pct = chk.integer(item, "fright_pct", path, 0, 1000)
		enemy.fright_ticks = chk.integer(item, "fright_ticks", path, 0, 60000 / Sim.MS_PER_TICK)
		if (enemy.fright_pct == 0) != (enemy.fright_ticks == 0):
			chk.fail(path + ".fright_ticks", "a fright has both a percent and a time")
		enemy.low_ticks = chk.integer(item, "low_ticks", path, 0, 60000 / Sim.MS_PER_TICK)
		if type.summon.is_empty():
			enemy.summon_at = chk.integer(item, "summon_at", path, 0, 0)
		else:
			var every: int = int(type.summon["every_ms"]) / Sim.MS_PER_TICK
			enemy.summon_at = chk.integer(item, "summon_at", path, tick, tick + every, 1, tick)
		if type.heal <= 0:
			enemy.heal_at = chk.integer(item, "heal_at", path, 0, 0)
		else:
			enemy.heal_at = chk.integer(item, "heal_at", path, tick, tick + type.heal_ms / Sim.MS_PER_TICK, 1, tick)
		enemy.breaking = chk.integer(item, "breaking", path, 0, enemy.break_ms * 100)
		_load_own_timers(enemy, type, item, path, chk)
		_load_marks(enemy, item, path, chk)
		if type.flying:
			var high: Vector2i = Vector2i(Sim.MAP_COLUMNS * Sim.UNIT, level.rows * Sim.UNIT)
			var start: Vector2i = chk.pair(item["fly_from"], path + ".fly_from", 0, maxi(high.x, high.y))
			if start.x > high.x or start.y > high.y:
				chk.fail(path + ".fly_from", "must be inside the map")
			_launch(enemy, start)
			if enemy.fly_length <= 0:
				chk.fail(path + ".fly_from", "must not be the base center")
			_load_bend(enemy, item, path, chk)
			enemy.flown = chk.integer(item, "flown", path, 0, maxi(enemy.fly_length - 1, 0))
			_load_hover(enemy, item, path, chk)
		else:
			_load_step(item, path, enemy.breaker, chk, enemy.climb)
			enemy.from_cell = _loaded_from
			enemy.to_cell = _loaded_to
			enemy.to_node = _loaded_node
			enemy.progress = _loaded_progress
			enemy.step_dir = _loaded_to - _loaded_from
			if enemy.breaking > 0 and enemy.progress != Sim.UNIT:
				chk.fail(path + ".breaking", "a breaker breaks from a cell center")
		if not chk.ok():
			return
		_place(enemy)
		enemy.prev_pos = enemy.pos
		enemies.append(enemy)
		_track(enemy)
		enemy.out_of_reach = enemy.dig_ticks > 0            # tunnels and stumps: _bucket() below
		_frights_on = _frights_on or enemy.fright_ticks > 0
		_lows_on = _lows_on or enemy.low_ticks > 0
		_stings_on = _stings_on or enemy.sting_ticks > 0
		_holds_on = _holds_on or enemy.hold_ticks > 0 or enemy.rest_ticks > 0
		_hovers_on = _hovers_on or enemy.hovering
		_hushes_on = _hushes_on or enemy.hush_ticks > 0


## 14.7: regrow, nap, dig, yawn and blink, each between ticks as play leaves it; the attack
## timer of 15.5; and the fluff count of 15.23.
func _load_own_timers(enemy: EnemyState, type: EnemyType, item: Dictionary, path: String, chk: DataCheck) -> void:
	if type.regrow > 0:
		enemy.regrow_at = chk.integer(item, "regrow_at", path, tick, tick + type.regrow_ms / Sim.MS_PER_TICK, 1, tick)
	if type.nap_ms > 0:
		enemy.napped = chk.boolean(item, "napped", path)
		enemy.nap_ticks = chk.integer(item, "nap_ticks", path, 0, type.nap_ms / Sim.MS_PER_TICK)
		if enemy.nap_ticks > 0 and not enemy.napped:
			chk.fail(path + ".nap_ticks", "only a creature whose nap is used naps")
	if type.dig_ms > 0:
		var most: int = maxi(type.dig_first_ms, type.dig_every_ms) / Sim.MS_PER_TICK
		enemy.dig_at = chk.integer(item, "dig_at", path, tick, tick + most, 1, tick)
		enemy.dig_ticks = chk.integer(item, "dig_ticks", path, 0, type.dig_ms / Sim.MS_PER_TICK)
	if type.yawn_ms > 0:
		enemy.yawn_at = chk.integer(item, "yawn_at", path, tick, tick + type.yawn_ms / Sim.MS_PER_TICK, 1, tick)
	if type.blink_ms > 0:
		enemy.blink_at = chk.integer(item, "blink_at", path, tick, tick + type.blink_ms / Sim.MS_PER_TICK, 1, tick)
	if _damage and not type.tower_attack.is_empty():
		var most_left: int = int(type.tower_attack["every_ms"]) * 100
		enemy.attack_left = chk.integer(item, "attack_left", path, 1, most_left, 1, most_left)
	# 15.23: the fluff count, 0 to fluff_ms / 50. As play leaves it, a creature at the full count
	# is at full health: the timers step fluffs it, and only damage, which sets the count to 0,
	# takes health away after that (the sim engineer's call, S23).
	if type.fluff_ms > 0:
		enemy.calm_ticks = chk.integer(item, "calm_ticks", path, 0, enemy.fluff_ticks)
		if enemy.calm_ticks == enemy.fluff_ticks and enemy.health < enemy.max_health:
			chk.fail(path + ".calm_ticks", "a creature at the full count is at full health")


## 15.23: pecks 0 to MAX_PECKS; a sting 0 to MAX_STING with 0 to 1,200 ticks left, both 0 or
## both above 0; a hold of 0 to 1,200 ticks and a rest of 0 to REST_TICKS, never both above
## 0; and a hush of 0 to 1,200 ticks. Any creature may hold them, but a slippery one never
## holds a sting, as play leaves it (the sim engineer's call, S22). The armor follows the
## pecks; the lend and the drum are worked out once every creature is loaded.
func _load_marks(enemy: EnemyState, item: Dictionary, path: String, chk: DataCheck) -> void:
	enemy.pecks = chk.integer(item, "pecks", path, 0, MAX_PECKS)
	enemy.sting = chk.integer(item, "sting", path, 0, MAX_STING)
	enemy.sting_ticks = chk.integer(item, "sting_ticks", path, 0, 60000 / Sim.MS_PER_TICK)
	if (enemy.sting == 0) != (enemy.sting_ticks == 0):
		chk.fail(path + ".sting_ticks", "a sting has both its damage and its time")
	if enemy.sting > 0 and enemy.slippery:
		chk.fail(path + ".sting", "a slippery creature takes no sting")
	enemy.hold_ticks = chk.integer(item, "hold_ticks", path, 0, 60000 / Sim.MS_PER_TICK)
	enemy.rest_ticks = chk.integer(item, "rest_ticks", path, 0, REST_TICKS)
	if enemy.hold_ticks > 0 and enemy.rest_ticks > 0:
		chk.fail(path + ".rest_ticks", "a creature rests only after its hold")
	enemy.hush_ticks = chk.integer(item, "hush_ticks", path, 0, 60000 / Sim.MS_PER_TICK)
	_set_armor(enemy)


## 15.23: a bent line's vane, on a flyer only, as play leaves it: a build spot of the map (a
## vane only stands on one; the sim engineer's call, S21, tighter than "a cell inside the map")
## whose bend gives two legs above 0, so not at the line's start. The line is then bent there.
func _load_bend(enemy: EnemyState, item: Dictionary, path: String, chk: DataCheck) -> void:
	if not item.has("fly_via") or not chk.ok():
		return
	var cell: Vector2i = chk.cell(item["fly_via"], path + ".fly_via", level.rows)
	if not chk.ok():
		return
	if level.kind_at(cell) != LevelData.Kind.SPOT:
		chk.fail(path + ".fly_via", "must be a build spot")
		return
	if Sim.center(cell) == enemy.fly_from or Sim.center(cell) == enemy.fly_to:
		chk.fail(path + ".fly_via", "must bend the line into two legs")
		return
	_bend(enemy, cell)


## 15.23: hover ticks, 0 to 1,200, only on a bent line, and above 0 only while flown is at
## most the first leg, as play leaves them. Hovering is worked out: at the bend with ticks
## left. A hovering flyer is never held: a clock holds no hovering creature, and a held one
## does not move to its vane.
func _load_hover(enemy: EnemyState, item: Dictionary, path: String, chk: DataCheck) -> void:
	enemy.hover_ticks = chk.integer(item, "hover_ticks", path, 0, 60000 / Sim.MS_PER_TICK)
	if enemy.hover_ticks == 0:
		return
	if enemy.fly_via == NO_CELL:
		chk.fail(path + ".hover_ticks", "a flyer hovers only on a bent line")
		return
	if enemy.flown > enemy.fly_leg:
		chk.fail(path + ".hover_ticks", "a hover is only ever ahead on the first leg")
		return
	enemy.hovering = enemy.flown == enemy.fly_leg
	if enemy.hovering and enemy.hold_ticks > 0:
		chk.fail(path + ".hold_ticks", "a hovering flyer is never held")


var _loaded_from: Vector2i = Vector2i.ZERO
var _loaded_to: Vector2i = Vector2i.ZERO
var _loaded_progress: int = 0
var _loaded_node: int = -1


## A walker's step (docs/ARCHITECTURE.md 14.3): a step of the graph, a neighbor step or a
## twin step, with progress 0 to UNIT; or one road cell that is not a bridge, with the
## walker at its center (old saves, and releases at an entrance). Neither cell is closed,
## and the node it is heading to has an open route on, on the distances it walks. A climber
## (15.23) may step onto a closed gate it climbs, and an `over` climber step off one too; a
## `break` climber broke the gate it stepped off.
func _load_step(item: Dictionary, path: String, breaker: bool, chk: DataCheck, climb: StringName = &"") -> void:
	_loaded_node = -1
	_loaded_from = chk.cell(item["from"], path + ".from", level.rows)
	_loaded_to = chk.cell(item["to"], path + ".to", level.rows)
	_loaded_progress = chk.integer(item, "progress", path, 0, Sim.UNIT)
	if not chk.ok():
		return
	if not map.is_road(_loaded_from) or not map.is_road(_loaded_to):
		chk.fail(path, "must stand on road cells")
		return
	if _loaded_from == _loaded_to:
		if level.feature_at(_loaded_to) == LevelData.Feature.BRIDGE:
			chk.fail(path, "must not stand still on a bridge")
			return
		if _loaded_progress != Sim.UNIT:
			chk.fail(path + ".progress", "must be at the cell center")
			return
	var node: int = map.arrival(_loaded_from, _loaded_to)
	if node < 0:
		chk.fail(path, "must walk between joined cells")
		return
	var dist: PackedInt32Array = _free_dist if breaker else _dist
	var from_ok: bool = not _is_closed(_loaded_from) or (climb == &"over" and _loaded_from != _loaded_to)
	var to_ok: bool = not _is_closed(_loaded_to) or climb != &""
	if not from_ok or not to_ok or dist[node] < 0:
		chk.fail(path, "must have an open route to the base")
		return
	_loaded_node = node


func _load_releases(data: Variant, chk: DataCheck) -> void:
	var list: Array = chk.array_value(data, "releases", 0, MAX_RELEASES)
	if phase == Phase.BUILD and not list.is_empty():
		chk.fail("releases", "a build phase has no releases")
		return
	for i: int in list.size():
		var path: String = "releases[%d]" % i
		if typeof(list[i]) != TYPE_DICTIONARY:
			chk.fail(path, "must be an object")
			return
		var item: Dictionary = list[i]
		var release: Release = Release.new()
		release.enemy = chk.ident(item, "enemy", path)
		var type: EnemyType = catalog.enemy(release.enemy)
		if type == null:
			chk.fail(path + ".enemy", "names no creature")
			return
		var keys: PackedStringArray = ["enemy", "wave", "left", "next", "gap"]
		keys.append_array(["pos"] if type.flying else ["from", "to", "progress"])
		if not chk.object(item, path, keys) or not chk.ok():
			return
		release.wave = chk.integer(item, "wave", path, 0, level.waves.size() - 1)
		if not running.has(release.wave):
			chk.fail(path + ".wave", "must be a running wave")
		release.left = chk.integer(item, "left", path, 1, 200, 1, 1)
		release.gap = chk.integer(item, "gap", path, 1, 60000 / Sim.MS_PER_TICK, 1, 1)
		release.next = chk.integer(item, "next", path, tick, tick + release.gap, 1, tick)
		if type.flying:
			var high: Vector2i = Vector2i(Sim.MAP_COLUMNS * Sim.UNIT, level.rows * Sim.UNIT)
			release.pos = chk.pair(item["pos"], path + ".pos", 0, maxi(high.x, high.y))
			if release.pos.x > high.x or release.pos.y > high.y:
				chk.fail(path + ".pos", "must be inside the map")
		else:
			_load_step(item, path, false, chk)
			release.from_cell = _loaded_from
			release.to_cell = _loaded_to
			release.to_node = _loaded_node
			release.progress = _loaded_progress
		if not chk.ok():
			return
		_releases.append(release)


## docs/ARCHITECTURE.md 15.9: true when the level's waves, each with all its groups still to
## come, stay inside the at once tallies that _check_crowd checks on load, counted the same
## way. So no battle starts that a save of could not load. Real levels never come near them.
func _tallies_fit() -> bool:
	var tallies: Array[Array] = []
	for w: int in level.waves.size():
		var tally: Array[int] = [0, 0, 0, 0, 0]
		for group: WaveGroup in _mods_for(w).groups:
			_tally(tally, group.enemy, group.count, true)
		tallies.append(tally)
	var healers: bool = _at_once(tallies, 1) <= MAX_HEALERS
	var auras: bool = _at_once(tallies, 4) <= MAX_AURAS
	return healers and auras and _at_once(tallies, 2) <= MAX_SUMMONERS and _at_once(tallies, 3) <= MAX_WAKERS


## Each creature and release can be in range while together they would freeze the game,
## so the crowd as a whole has a ceiling too (contract 5.6). The crowd is the live
## creatures and the creatures still to come from releases. Summoners and healers are
## counted per wave, the level's waves to come included, so play after load cannot pass
## their ceilings either.
func _check_crowd(chk: DataCheck) -> void:
	if not chk.ok():
		return
	var tallies: Array[Array] = []                     # per wave: [creatures, healers, summoners, wakers, auras]
	for w: int in level.waves.size():
		tallies.append([0, 0, 0, 0, 0] as Array[int])
	for enemy: EnemyState in enemies:
		_tally(tallies[enemy.wave], enemy.type, 1, not enemy.released)
	for release: Release in _releases:
		_tally(tallies[release.wave], release.enemy, release.left, true)
	var crowd: int = 0
	for tally: Array[int] in tallies:
		crowd += tally[0]
	_crowd_most = crowd
	if crowd > MAX_ENEMIES:
		chk.fail("releases", "live creatures and creatures still to come pass %d" % MAX_ENEMIES)
	for w: int in running:
		var elapsed: int = tick - _wave_start[w]
		for group: WaveGroup in (_wave_mods[w] as WaveMods).groups:
			_tally(tallies[w], group.enemy, _left_to_spawn(group, elapsed), true)
	for w: int in range(waves_started, level.waves.size()):
		for group: WaveGroup in _mods_for(w).groups:
			_tally(tallies[w], group.enemy, group.count, true)
	if _at_once(tallies, 1) > MAX_HEALERS:
		chk.fail("enemies", "more than %d creatures that heal can be on the map at once" % MAX_HEALERS)
	if _at_once(tallies, 2) > MAX_SUMMONERS:
		chk.fail("enemies", "more than %d creatures that summon can be on the map at once" % MAX_SUMMONERS)
	if _at_once(tallies, 3) > MAX_WAKERS:
		chk.fail("enemies", "more than %d creatures that wake others can be on the map at once" % MAX_WAKERS)
	if _at_once(tallies, 4) > MAX_AURAS:
		chk.fail("enemies", "more than %d creatures that lend armor or drum can be on the map at once" % MAX_AURAS)


## True when `count` more creatures of `type` to come keep the crowd at most MAX_ENEMIES,
## and then counts them. Only group spawns and boss summons make the crowd grow: a
## release's creature appearing keeps it, and a defeat, a leak or a release beginning
## lowers it or keeps it. So _crowd_most, set at load and raised here, never drops below
## the crowd, and the crowd is counted again only when _crowd_most would pass the
## ceiling. The answer is always what an exact count gives, so play stays deterministic
## and a battle played on after a save and load goes the same way.
func _crowd_room(type: StringName, count: int) -> bool:
	var tally: Array[int] = [0, 0, 0, 0, 0]
	_tally(tally, type, count, true)
	if _crowd_most + tally[0] > MAX_ENEMIES:
		_crowd_most = _crowd()
		if _crowd_most + tally[0] > MAX_ENEMIES:
			return false
	_crowd_most += tally[0]
	return true


## The live creatures and the creatures still to come from releases, each with what it
## can still let out, as _check_crowd counts them.
func _crowd() -> int:
	var tally: Array[int] = [0, 0, 0, 0, 0]
	for enemy: EnemyState in enemies:
		_tally(tally, enemy.type, 1, not enemy.released)
	for release: Release in _releases:
		_tally(tally, release.enemy, release.left, true)
	return tally[0]


## The most of tally entry `k` that the waves on the map at once can hold: the sum of the
## max_waves_running largest.
func _at_once(tallies: Array[Array], k: int) -> int:
	var values: Array[int] = []
	for tally: Array[int] in tallies:
		values.append(tally[k])
	values.sort()
	var total: int = 0
	for i: int in mini(catalog.rules.max_waves_running, values.size()):
		total += values[values.size() - 1 - i]
	return total


## Adds `count` creatures of `type` to tally ([creatures, healers, summoners, wakers, auras]),
## each with what it can still let out: a split, and a health release unless it has begun
## (`release`). Released creatures let out nothing (2.6), so this goes one level deep.
## Summons are left out: they come for as long as the boss lives, and MAX_SUMMONERS
## bounds the bosses. A summoned creature never heals, wakes others, lends or drums (2.6,
## 14.4, 15.21).
func _tally(tally: Array[int], type: StringName, count: int, release: bool) -> void:
	var data: EnemyType = catalog.enemy(type)
	var n: int = mini(count, ID_CEILING)                # a far cap, so no sum can overflow
	tally[0] += n
	if data.heal > 0:
		tally[1] += n
	if not data.summon.is_empty():
		tally[2] += n
	if data.wake_reach > 0:
		tally[3] += n
	if not data.lend.is_empty() or not data.drum.is_empty():
		tally[4] += n
	if data.split_into != &"":
		_tally(tally, data.split_into, n * data.split_count, false)
	if release and not data.release.is_empty():
		_tally(tally, data.release["enemy"], n * int(data.release["count"]), false)


## Creatures of `group` still to spawn `elapsed` ticks after its wave began. It spawns on
## the ticks at_tick + k * every_ticks after the start (8.1), and every tick before
## `elapsed` has run.
static func _left_to_spawn(group: WaveGroup, elapsed: int) -> int:
	if elapsed <= group.at_tick:
		return group.count
	return maxi(group.count - ((elapsed - 1 - group.at_tick) / group.every_ticks + 1), 0)


func _load_record(data: Variant, chk: DataCheck) -> void:
	if not chk.object(data, "record", RECORD_KEYS):
		return
	var item: Dictionary = data
	_early_calls = chk.integer(item, "early_calls", "record", 0, waves_started)
	_max_towers = chk.integer(item, "max_towers", "record", towers.size(), LevelData.MAX_SPOTS)
	var list: Array = chk.array(item, "built", "record", 0, _offered_list().size())
	for i: int in list.size():
		var type: StringName = chk.ident_value(list[i], "record.built[%d]" % i)
		if not _offered(type) or _built.has(type):
			chk.fail("record.built[%d]" % i, "must be a tower this battle offers, once")
		_built.append(type)
	for tower: TowerState in towers:
		if not _built.has(tower.type):
			chk.fail("record.built", "must hold every tower type on the map")
	_max_tier = chk.integer(item, "max_tier", "record", 0, level.top_tier)
	for tower: TowerState in towers:
		if tower.tier > _max_tier:
			chk.fail("record.max_tier", "must be at least every tower's tier")
	_max_gates_at_start = chk.integer(item, "max_gates_at_start", "record", 0, catalog.rules.max_gates)
	_gates_whole = chk.boolean(item, "gates_whole", "record", true)
	_waves_cleared = chk.integer(item, "waves_cleared", "record", 0, waves_started)
