# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapShots
extends Node2D
## Drawn projectiles and the short one-shot marks (muzzle puffs, hit flashes, splashes, pop rings,
## firework bursts, heal pluses, coin glints, speed lines, pulses), in one overlay redrawn every
## frame while something is flying (docs/ARCHITECTURE.md 9.3). The sim has no shots: a hit lands
## the tick a tower fires, and these are only the picture. They fly fast so they arrive at about
## the same time. Every mark has a shape of its own, so none of them is only a color. Each shot
## has three parts: a mark where it leaves, a body with a short trail in flight, and a mark where
## it lands. A lobbed shot (the catapult) also shows its true splash area on the ground while it
## flies. Internal to src/render/.

const CELL: float = 128.0
const MAX_SHOTS: int = 96
const MAX_FLASHES: int = 90

## The pictures of the shots. The Longbow Loft fires ARROW (its Triple Bow fires three at three
## targets) or GIANT_ARROW; the Firework Tower fires ROCKET with a small burst, BLOOM with a
## wide burst, or one heavy SKYROCKET. The Pumpkin Catapult lobs PUMPKIN, JAM (the jam pot) or
## PRIZE (the huge pumpkin). The Bramble Cottage sends one ring of THORNS out to its reach, the Snow
## Fort rolls one SNOWBALL (BIG_SNOWBALL for the Big Snowball path) from its center to the end of its
## line, and the Moth Lantern sends a BEAM of light to each flyer it lures. The Firefly Jar sends one
## SPARK: a zigzag bolt from the jar through each creature it jumps to, in hit order. The Lighthouse
## sends LIGHT, a beam that is wider and brighter the more it has built up. The Woodpecker Post flicks
## a PECK, a wood chip that leaves chips where it lands, and the Nettle Hut a STING, a nettle leaf that
## leaves pins. LOB and BOULDER are not towers' shots: the Lobber's pebble and Cragback's boulder fly
## from the creature to the tower they hit (tower damage, 15.5). The Dovecote's DOVE is a soft pale streak with a
## small dove at its head. SPINE is one spine of a Popthorn's or Boomtum's burst, flying from where it burst to a
## tower it hits. KITE is the Kite Post's sweep: a quick ribbon of honey and clay slats from the kite along the sim's
## line. POUNCE and POUNCE_SILVER are the Fox Den's leap, a streak from the den to its target (orange, or silver for
## the Silver Fox). ACORN is the Treehouse's nut, lobbed from its house. DROP and SACK are the stone a Dropper and
## Squallwing let fall on a tower, NIP the Goldnose's quick nip from its snout and GRAB the reach of Grabblepaws'
## near hand (tower damage, 15.5); none of them is a tower's shot.
enum Look { PEBBLE, STONE, PUMPKIN, JAM, ARROW, GIANT_ARROW, ROCKET, BLOOM, SKYROCKET, PRIZE, THORNS, SNOWBALL, BIG_SNOWBALL, BEAM, SPARK, LIGHT, PECK, STING, LOB, BOULDER, DOVE, SPINE, KITE, POUNCE, POUNCE_SILVER, ACORN, DROP, SACK, NIP, GRAB }
## The short marks, in the order of their lifetimes below. BITE is a creature's bite on a tower and
## HAMMER the Tinker's hammer spark on a tower it mended (tower damage, 15.5). CRUMBS is the shower
## of biscuit and icing a Gingerbread House gives when it is hit, and THORN_STAR the candy cane star
## its thorns leave on the creature that hit it. COINS is the fountain of round brass coins a Wishing Well adds to
## a defeat, and SPINES the ring of spines a Popthorn or Boomtum bursts into. SEEDS is the soft puff of pale seeds
## a Fluffle gives when it fluffs back to full health, and when Old Midnight calls Fluffles.
enum Fx { HIT, RING, BURST, PLUS, COIN, WHOOSH, PULSE, MUZZLE, SPLASH, BITE, HAMMER, CRUMBS, THORN_STAR, COINS, SPINES, SEEDS }
## PULSE colors: a heal ring, a release ring, a gate ring, a yawn ring, a stomp ring, a hold ring, a hush ring.
enum Hue { HEAL, RELEASE, GATE, YAWN, STOMP, HOLD, HUSH }

## Per look: speed in cells a second, the shortest and longest flight in seconds, the arc height
## in cells.
## A thorn ring has no length: it takes SHORTEST (= LONGEST) to open out to its reach.
const SPEED: Array[float] = [22.0, 18.0, 18.0, 18.0, 34.0, 30.0, 28.0, 28.0, 24.0, 16.0, 1.0, 14.0, 12.0, 40.0, 36.0, 60.0, 30.0, 26.0, 14.0, 12.0, 14.0, 14.0, 40.0, 44.0, 44.0, 20.0, 12.0, 11.0, 28.0, 14.0]
const SHORTEST: Array[float] = [0.05, 0.05, 0.11, 0.11, 0.05, 0.05, 0.05, 0.05, 0.05, 0.12, 0.3, 0.14, 0.16, 0.06, 0.08, 0.05, 0.06, 0.07, 0.18, 0.2, 0.18, 0.14, 0.12, 0.07, 0.07, 0.12, 0.2, 0.22, 0.08, 0.18]
const LONGEST: Array[float] = [0.16, 0.18, 0.16, 0.16, 0.14, 0.16, 0.13, 0.13, 0.2, 0.17, 0.3, 0.36, 0.4, 0.14, 0.2, 0.08, 0.14, 0.18, 0.22, 0.24, 0.24, 0.24, 0.2, 0.14, 0.14, 0.24, 0.24, 0.24, 0.14, 0.24]
const ARC: Array[float] = [0.08, 0.1, 0.9, 0.9, 0.0, 0.0, 0.1, 0.15, 0.05, 1.1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.05, 0.12, 0.7, 0.9, 0.25, 0.35, 0.05, 0.18, 0.18, 0.4, 0.22, 0.2, 0.0, 0.12]
## Per Fx: how long it lasts, in seconds.
const LIFE: Array[float] = [0.18, 0.28, 0.5, 0.6, 0.55, 0.35, 0.45, 0.26, 0.75, 0.34, 0.5, 0.6, 0.4, 0.9, 0.5, 0.8]
const BURST_COLORS: Array[Color] = [Palette.HONEY, Palette.ROOF_CLAY, Palette.SPARKLE, Palette.SPARKLE_LILAC]
const HUES: Array[Color] = [Palette.HP_FILL, Palette.SPARKLE_LILAC, Palette.SPARKLE, Palette.BUBBLE, Palette.ROOF_CLAY, Palette.BRASS, Palette.FLOUR]
## A bolt stays drawn this long after it reaches its last creature, fading, so the zigzag can be read.
const SPARK_HOLD: float = 0.14
## A Lighthouse beam stays this long, fading, so its width can be read. MapView gives it to launch().
const LIGHT_HOLD: float = 0.14
## A beam's full width at no build up and at the full build up, in cells. It widens as it builds.
const LIGHT_WIDTH_MIN: float = 0.16
const LIGHT_WIDTH_MAX: float = 0.5
## How many crumbs one hit on a decoy shows.
const CRUMB_COUNT: int = 9
## How many thorns the star of a thorn hit has.
const STAR_THORNS: int = 8
## A bolt's zigzag: segments to a leg (by length), and how far each bend leaves the line, in cells.
const SPARK_SEGMENT: float = 0.24
const SPARK_MAX_SEGMENTS: int = 6
const SPARK_BEND: float = 0.07
## The most coins one fountain shows, and how many spines a burst's ring has.
const MAX_COINS: int = 6
const RING_SPINES: int = 10
## How many hammers one `mended` shows, so the cap of MAX_FLASHES holds.
const MAX_HAMMERS: int = 8
## The most seeds one puff of fluff shows.
const SEED_COUNT: int = 7
## The Kite Post's ribbon: slats to the cell, and how far the ribbon waves off the line, in cells.
const RIBBON_SLAT: float = 0.16
const RIBBON_WAVE: float = 0.05
## How long the ribbon stays, fading, after it reaches the end of the line.
const RIBBON_HOLD: float = 0.1
## The most hit marks one pulse or one line makes, so a crowd stays calm and the cap of MAX_FLASHES holds.
const MAX_MARKED: int = 12
## A snowball is drawn this much smaller than the line it hits, which is as wide as the sim's.
const SNOW_FIT: float = 0.8
## How far the picture of a pumpkin or rocket landing may slide toward its creature, which walks on
## while the shot flies, as a fraction of the true splash radius. The splash area itself never moves.
const AIM_REACH: float = 0.35
## The farthest a single-target hit mark reaches from the creature's center at its peak, in cells.
## A heavy hit (Giant Bow, Skyrocket) reaches a little more. Twice the heavy reach is still less than
## the smallest creature (a Pip or a Puff, 0.4 of a cell), so a mark never hides one or its health bar.
const HIT_REACH: float = 0.15
const HIT_REACH_HEAVY: float = 0.19
## The ink edge makes a ring this much wider than the radius it is drawn at.
const RING_INK: float = 1.07


class Shot:
	extends RefCounted
	var look: int = 0
	var from: Vector2 = Vector2.ZERO
	## Where the picture of the shot ends. It follows its creature while the creature is on the map.
	var to: Vector2 = Vector2.ZERO
	## Where the sim hit, for the shots that land on a spot. The splash area stays centered here.
	var spot: Vector2 = Vector2.ZERO
	var t0: float = 0.0
	var t1: float = 0.0
	var target: int = -1
	## A shot that lands on a spot: the splash radius in pixels. A lobbed shot draws it on the ground
	## while it flies.
	var radius: float = 0.0
	## A bolt: its points, the jar first and then each creature it hit, and how long it stays drawn
	## after t1. Other shots have no points and hold 0.
	var path: PackedVector2Array = PackedVector2Array()
	var hold: float = 0.0
	## LIGHT: how much the Lighthouse has built up, 0 to 1. Other shots hold 0.
	var power: float = 0.0


class Flash:
	extends RefCounted
	var kind: int = 0
	var at: Vector2 = Vector2.ZERO
	var t0: float = 0.0
	var life: float = 0.14
	## HIT: a size multiplier. BURST, PULSE, SPLASH: the radius in pixels. COIN: a size
	## multiplier. WHOOSH: the creature's size in pixels.
	var size: float = 1.0
	## BURST: 1 for the wide Star Bloom burst. PULSE: a Hue. HIT, MUZZLE: the Look.
	## SPLASH: 0 pumpkin, 1 jam, 2 prize pumpkin.
	var hue: int = 0
	## WHOOSH: 1.0 when the creature faces right, -1.0 when it faces left.
	var dir: float = 1.0
	## HIT, MUZZLE: the direction the shot flew, in radians.
	var ang: float = 0.0
	## SPLASH, BURST: where the shot's picture landed, on the creature. It stays within AIM_REACH of
	## `at`, which is the center of the true splash area.
	var aim: Vector2 = Vector2.ZERO


## The sheet the pictures are cut from (set by MapView). Nothing draws without it.
var atlas: MapAtlas
var shots: Array[Shot] = []
var flashes: Array[Flash] = []
var now: float = 0.0
## For tests: how many shots of each look were launched, and how many marks of each Fx.
var launched: PackedInt32Array = PackedInt32Array()
var marked: PackedInt32Array = PackedInt32Array()
var _drawn_last: bool = false
var _tex: Texture2D
var _pieces: Array[MapAtlas.Entry] = []


func _init() -> void:
	launched.resize(Look.size())
	marked.resize(Fx.size())


## Which look a tower's shot has. Bells and Bakeries never fire.
static func look_for(tower: StringName, spec: int) -> int:
	match tower:
		&"bramble_cottage":
			return Look.THORNS
		&"snow_fort":
			return Look.BIG_SNOWBALL if spec == 0 else Look.SNOWBALL
		&"moth_lantern":
			return Look.BEAM
		&"firefly_jar":
			return Look.SPARK
		&"lighthouse":
			return Look.LIGHT
		&"woodpecker_post":
			return Look.PECK
		&"nettle_hut":
			return Look.STING
		&"dovecote":
			return Look.DOVE
		&"kite_post":
			return Look.KITE
		&"fox_den":
			# The Silver Fox is the first path, the Leaping Fox the second.
			return Look.POUNCE_SILVER if spec == 0 else Look.POUNCE
		&"treehouse":
			return Look.ACORN
		&"sling_post":
			return Look.STONE if spec == 1 else Look.PEBBLE
		&"pumpkin_catapult":
			if spec == 0:
				return Look.PRIZE
			return Look.JAM if spec == 1 else Look.PUMPKIN
		&"longbow_loft":
			return Look.GIANT_ARROW if spec == 0 else Look.ARROW
		&"firework_tower":
			if spec == 0:
				return Look.BLOOM
			return Look.SKYROCKET if spec == 1 else Look.ROCKET
	return Look.PEBBLE


## True for the looks that follow the sim's line: the Snow Fort's one ball and the Kite Post's one ribbon.
static func is_line(look: int) -> bool:
	return look == Look.SNOWBALL or look == Look.BIG_SNOWBALL or look == Look.KITE


## True for the looks whose picture has a true size, kept in Shot.radius: a thorn ring's reach and a
## snowball's half width.
static func has_extent(look: int) -> bool:
	return look == Look.THORNS or is_line(look)


## True for the looks that make their hit marks when they are launched, on each target at the moment
## the picture passes it: the thorn ring, the rolling snowball and the Firefly Jar's bolt.
static func look_is_placed(look: int) -> bool:
	return look == Look.THORNS or is_line(look) or look == Look.SPARK or look == Look.LIGHT


## True for the towers that have two places a shot can leave from, one on each side, by their look:
## the Sweeping Lamp's two reflectors, Twin Beaks' two birds and the Nettle Patch's two clumps. The
## shot leaves from the side the target is on (muzzle's `index` 1 is the left one).
static func has_sides(tower: StringName, tier: int, spec: int) -> bool:
	if tier < 3 or spec != 1:
		return false
	return tower == &"lighthouse" or tower == &"woodpecker_post" or tower == &"nettle_hut"


## Which look a creature's throw at a tower has: the Lobber's pebble, Cragback's boulder. -1 for a
## creature that does not throw (a biter, a stomper, a dropper).
static func throw_look(enemy: StringName) -> int:
	match enemy:
		&"lobber":
			return Look.LOB
		&"cragback":
			return Look.BOULDER
		&"dropper":
			return Look.DROP
		&"squallwing":
			return Look.SACK
		&"goldnose":
			return Look.NIP
		&"grabblepaws":
			return Look.GRAB
	return -1


## Where a creature's throw, drop, nip or grab leaves from, from the middle of its box: `size` is the box side in
## pixels, `side` is 1 when it faces right and -1 when it faces left. The Lobber and Cragback heave from a raised hand,
## a Dropper and Squallwing let the stone go from the net or the sack below them, the Goldnose nips from its snout tip
## (the BONE dot) and Grabblepaws reaches from the hand of its near arm.
static func throw_from(look: int, size: float, side: float) -> Vector2:
	match look:
		Look.DROP:
			return Vector2(0.0, 0.2 * size)
		Look.SACK:
			return Vector2(0.0, 0.29 * size)
		Look.NIP:
			return Vector2(side * 0.48 * size, -0.07 * size)
		Look.GRAB:
			return Vector2(side * 0.4 * size, -0.19 * size)
	return Vector2(side * 0.2 * size, -0.12 * size)


## How wide the Lighthouse's beam is, in pixels, at `power` 0 to 1 of its build up.
static func light_width(power: float) -> float:
	return CELL * lerpf(LIGHT_WIDTH_MIN, LIGHT_WIDTH_MAX, clampf(power, 0.0, 1.0))


## True for the catapult's looks: they fly high, show their splash area and land with a splash.
static func is_lobbed(look: int) -> bool:
	return look == Look.PUMPKIN or look == Look.JAM or look == Look.PRIZE


## True for the looks that end in a burst or a splash at the spot the sim hit (the lobbed shots, the
## Rocket and the Bloom). Their picture follows the creature, which walks on, but only a short way
## (AIM_REACH of the splash radius), so the area itself stays centered on the spot the sim hit.
static func lands_on_spot(look: int) -> bool:
	return is_lobbed(look) or look == Look.ROCKET or look == Look.BLOOM


## Where a tower's shot leaves from, in map pixels. A tower stands higher on each tier (one stone
## step, 0.08 of a cell), so its top moves up. A Triple Bow (spec 1) sends shot `index` from its own
## bow: left, middle (a little higher), right.
static func muzzle(tower: StringName, cell: Vector2i, tier: int = 3, spec: int = -1, index: int = 0) -> Vector2:
	var at_full: Vector2 = _muzzle_full(tower, cell, tier, spec, index)
	# Towers are drawn at MapAtlas.TOWER_SCALE about their ground line, so the muzzle moves with them.
	var ground: Vector2 = (Vector2(cell) + Vector2(0.5, 0.5 + Silhouettes.TOWER_GROUND)) * CELL
	return ground + (at_full - ground) * MapAtlas.TOWER_SCALE


static func _muzzle_full(tower: StringName, cell: Vector2i, tier: int, spec: int, index: int) -> Vector2:
	var c: Vector2 = (Vector2(cell) + Vector2(0.5, 0.5)) * CELL
	var lift: float = 0.08 * float(clampi(tier, 1, 3) - 1)
	match tower:
		&"pumpkin_catapult":
			return c + Vector2(0.14, -0.42 - lift) * CELL
		&"longbow_loft":
			var x: float = 0.0
			var rise: float = 0.0
			if spec == 1 and tier >= 3:
				x = (float(index % 3) - 1.0) * 0.3
				rise = 0.06 if index % 3 == 1 else 0.0
			return c + Vector2(x, -0.56 - lift - rise) * CELL
		&"firework_tower":
			return c + Vector2(0.0, -0.58 - lift) * CELL
		&"firefly_jar":
			# The jar's middle on a short post, or the spark on the tip of the Far Flicker's tall jar.
			if tier >= 3 and spec == 1:
				return c + Vector2(0.0, -0.64 - lift) * CELL
			return c + Vector2(0.0, -0.24 - lift) * CELL
		&"moth_lantern":
			# Where the lantern hangs: one big one, or one of the three of the Garland.
			if tier >= 3 and spec == 0:
				return c + Vector2(0.08, -0.49 - lift) * CELL
			if tier >= 3 and spec == 1:
				var lamps: Array[Vector2] = [Vector2(0.30, -0.34), Vector2(0.35, -0.16), Vector2(0.44, 0.02)]
				return c + (lamps[index % 3] + Vector2(0.0, -lift)) * CELL
			return c + Vector2(0.30, -0.31 - lift) * CELL
		&"lighthouse":
			# The lantern room's middle, or the reflector on one side of the Sweeping Lamp (index 1 is left).
			if tier >= 3 and spec == 1:
				return c + Vector2(-0.31 if index == 1 else 0.31, -0.58 - lift) * CELL
			return c + Vector2(0.0, -0.435 if (tier >= 3 and spec == 0) else -0.40) * CELL + Vector2(0.0, -lift * CELL)
		&"woodpecker_post":
			# A bird's head: the one that clings low on the right, the one standing on the broken top, or
			# the second one low on the left of Twin Beaks (index 1).
			if tier >= 3 and spec == 0:
				return c + Vector2(0.20, -0.57 - lift) * CELL
			if tier >= 3 and spec == 1 and index == 1:
				return c + Vector2(-0.20, -0.03 - lift) * CELL
			return c + Vector2(0.19, -0.31 - lift) * CELL
		&"nettle_hut":
			# The crown, the top of the Great Nettle's stalk, or a clump of the Nettle Patch (index 1 is left).
			if tier >= 3 and spec == 0:
				return c + Vector2(0.0, -0.62 - lift) * CELL
			if tier >= 3 and spec == 1:
				return c + Vector2(-0.40 if index == 1 else 0.40, 0.08 - lift) * CELL
			return c + Vector2(0.0, -0.30 - lift) * CELL
		&"dovecote":
			# The crown of the cote, where the doves leave from.
			return c + Vector2(0.0, -0.56 - lift) * CELL
		&"kite_post":
			# The kite itself: the middle of the box kite, of the one diamond, or of the train.
			if tier >= 3 and spec == 0:
				return c + Vector2(0.32, -0.52 - lift) * CELL
			if tier >= 3 and spec == 1:
				return c + Vector2(0.28, -0.41 - lift) * CELL
			return c + Vector2(0.32, -0.46 - lift) * CELL
		&"fox_den":
			# The fox's head: the Silver Fox sitting up, the Leaping Fox in the air, or the sitting fox.
			if tier >= 3 and spec == 0:
				return c + Vector2(0.14, -0.39 - lift) * CELL
			if tier >= 3 and spec == 1:
				return c + Vector2(0.02, -0.34 - lift) * CELL
			return c + Vector2(0.11, -0.35 - lift) * CELL
		&"treehouse":
			# The window of the house in the crown, where the acorns are thrown from.
			return c + Vector2(0.25, -0.17 - lift) * CELL
	return c + Vector2(0.0, -0.5) * CELL


## Starts a shot and returns the time it arrives. `splash` is the splash radius in pixels of a shot
## that lands on a spot (a lobbed shot, a Rocket, a Bloom). A lobbed shot draws it on the ground while
## it flies, and the landing splash or burst has it. 0 draws no area. A mark is made where it leaves.
func launch(look: int, from: Vector2, to: Vector2, target: int, at_time: float, splash: float = 0.0, power: float = 0.0, hold: float = 0.0) -> float:
	var length_cells: float = from.distance_to(to) / CELL
	var flight: float = clampf(length_cells / SPEED[look], SHORTEST[look], LONGEST[look])
	if shots.size() >= MAX_SHOTS:
		shots.remove_at(0)
	var s: Shot = Shot.new()
	s.look = look
	s.from = from
	s.to = to
	s.spot = to
	s.t0 = at_time
	s.t1 = at_time + flight
	s.target = target
	s.radius = splash if (lands_on_spot(look) or has_extent(look)) else 0.0
	s.power = clampf(power, 0.0, 1.0)
	s.hold = hold
	shots.append(s)
	launched[look] += 1
	_add_flash(Fx.MUZZLE, from, at_time, 1.0, look, 1.0, (to - from).angle())
	_wake()
	return s.t1


## The Firefly Jar's bolt: one drawn shot, a zigzag from `from` through each point of `hits`, in hit
## order, however many jumps there are. Returns the time the bolt reaches each point (the sim hit them
## all at once, so these only time the picture).
func launch_spark(from: Vector2, hits: PackedVector2Array, at_time: float) -> PackedFloat32Array:
	var times: PackedFloat32Array = PackedFloat32Array()
	var s: Shot = Shot.new()
	s.look = Look.SPARK
	s.from = from
	s.to = hits[hits.size() - 1] if not hits.is_empty() else from
	s.spot = s.to
	s.t0 = at_time
	s.hold = SPARK_HOLD
	s.path.append(from)
	s.path.append_array(hits)
	var total: float = 0.0
	for i: int in range(1, s.path.size()):
		total += s.path[i - 1].distance_to(s.path[i])
	var flight: float = clampf(total / CELL / SPEED[Look.SPARK], SHORTEST[Look.SPARK], LONGEST[Look.SPARK])
	s.t1 = at_time + flight
	var run: float = 0.0
	for i: int in range(1, s.path.size()):
		run += s.path[i - 1].distance_to(s.path[i])
		times.append(at_time + flight * (run / maxf(total, 1.0)))
	if shots.size() >= MAX_SHOTS:
		shots.remove_at(0)
	shots.append(s)
	launched[Look.SPARK] += 1
	_add_flash(Fx.MUZZLE, from, at_time, 1.0, Look.SPARK, 1.0, (s.path[1] - from).angle() if s.path.size() > 1 else 0.0)
	_wake()
	return times


## A creature's bite on a tower: two rows of teeth that snap shut over it.
func add_bite(at: Vector2, at_time: float) -> void:
	_add_flash(Fx.BITE, at, at_time, 1.0, 0, 1.0)


## The Tinker's hammer over a tower it mended: two taps and a spark at each.
func add_hammer(at: Vector2, at_time: float) -> void:
	_add_flash(Fx.HAMMER, at, at_time, 1.0, 0, 1.0)


## The shower of crumbs a Gingerbread House gives when something hits it: biscuit and icing flying up
## and falling, with a few flat shards.
func add_crumbs(at: Vector2, at_time: float) -> void:
	_add_flash(Fx.CRUMBS, at, at_time, 1.0, 0, 1.0)


## The candy cane star of a thorn hit on a creature, round `at`.
func add_thorn_star(at: Vector2, at_time: float) -> void:
	_add_flash(Fx.THORN_STAR, at, at_time, 1.0, 0, 1.0)


## The coins a Wishing Well adds to a defeat: `count` round brass coins that leap out of `at` and fall.
func add_coins(at: Vector2, at_time: float, count: int, big: float = 1.0) -> void:
	_add_flash(Fx.COINS, at, at_time, big, clampi(count, 1, MAX_COINS), 1.0)


## The ring of spines a Popthorn or Boomtum bursts into at `at`, `radius` pixels wide at its widest.
func add_spines(at: Vector2, at_time: float, radius: float) -> void:
	_add_flash(Fx.SPINES, at, at_time, radius, 0, 1.0)


## The puff of pale seeds a Fluffle gives when it fluffs back, and when Old Midnight calls Fluffles. `size` 1.0 is
## a Fluffle's, a boss's is bigger.
func add_seeds(at: Vector2, at_time: float, size: float = 1.0) -> void:
	_add_flash(Fx.SEEDS, at, at_time, size, 0, 1.0)


## A bubble pop ring.
func add_ring(at: Vector2, at_time: float) -> void:
	_add_flash(Fx.RING, at, at_time, 1.0, 0, 1.0)


## A "+" that rises from a creature that was healed.
func add_plus(at: Vector2, at_time: float) -> void:
	_add_flash(Fx.PLUS, at, at_time, 1.0, 0, 1.0)


## A small coin that rises and twinkles. `scale` 1.0 is the glint of one creature.
func add_coin(at: Vector2, at_time: float, scale: float = 1.0) -> void:
	_add_flash(Fx.COIN, at, at_time, scale, 0, 1.0)


## Speed lines trailing a creature of `size` pixels that just got faster.
func add_whoosh(at: Vector2, at_time: float, size: float, facing_left: bool) -> void:
	_add_flash(Fx.WHOOSH, at, at_time, size, 0, -1.0 if facing_left else 1.0)


## A ring that spreads to `radius` pixels.
func add_pulse(at: Vector2, at_time: float, radius: float, hue: Hue) -> void:
	_add_flash(Fx.PULSE, at, at_time, radius, hue, 1.0)


## A hit mark. `big` makes it larger (the Giant Bow, the Skyrocket). `look` and `angle` (the
## direction the shot flew) pick its shape.
func add_hit(at: Vector2, at_time: float, big: float = 1.0, look: int = Look.PEBBLE, angle: float = 0.0) -> void:
	_add_flash(Fx.HIT, at, at_time, big, look, 1.0, angle)


## Points the picture of a shot at where its creature is now. A shot that lands on a spot slides at
## most AIM_REACH of its splash radius from the spot the sim hit, so the splash area stays honest.
func aim_at(s: Shot, p: Vector2) -> void:
	if lands_on_spot(s.look):
		s.to = s.spot + (p - s.spot).limit_length(s.radius * AIM_REACH)
	else:
		s.to = p


## Moves the clock on, ends the shots that arrived and starts their landing marks.
func advance(time_now: float) -> void:
	now = time_now
	var i: int = 0
	while i < shots.size():
		var s: Shot = shots[i]
		if now >= s.t1 + s.hold:
			_land(s)
			shots.remove_at(i)
		else:
			i += 1
	i = 0
	while i < flashes.size():
		if now - flashes[i].t0 > flashes[i].life:
			flashes.remove_at(i)
		else:
			i += 1
	if not shots.is_empty() or not flashes.is_empty():
		queue_redraw()
		_drawn_last = true
	elif _drawn_last:
		_drawn_last = false
		queue_redraw()


func is_busy() -> bool:
	return not shots.is_empty() or not flashes.is_empty()


func _wake() -> void:
	queue_redraw()
	_drawn_last = true


## The mark a shot makes where it lands: a splash for the catapult, a burst and a hit mark for the
## small fireworks, else a hit mark. The splash and the burst are centered on the spot the sim hit
## and show its true radius. What flies out of them lands on the creature.
func _land(s: Shot) -> void:
	if look_is_placed(s.look):
		return
	var radius: float = s.radius if s.radius > 0.0 else CELL * 0.75
	if is_lobbed(s.look):
		var hue: int = 1 if s.look == Look.JAM else (2 if s.look == Look.PRIZE else 0)
		_add_flash(Fx.SPLASH, s.spot, s.t1, radius, hue, 1.0).aim = s.to
		return
	if s.look == Look.ROCKET or s.look == Look.BLOOM:
		_add_flash(Fx.BURST, s.spot, s.t1, radius, 1 if s.look == Look.BLOOM else 0, 1.0).aim = s.to
	var heavy: float = 1.8 if (s.look == Look.GIANT_ARROW or s.look == Look.SKYROCKET) else 1.0
	_add_flash(Fx.HIT, s.to, s.t1, heavy, s.look, 1.0, (s.to - s.from).angle())


func _add_flash(kind: int, at: Vector2, t0: float, size: float, hue: int, dir: float, ang: float = 0.0) -> Flash:
	if flashes.size() >= MAX_FLASHES:
		flashes.remove_at(0)
	var f: Flash = Flash.new()
	f.kind = kind
	f.at = at
	f.t0 = t0
	f.life = LIFE[kind]
	f.size = size
	f.hue = hue
	f.dir = dir
	f.ang = ang
	f.aim = at
	flashes.append(f)
	marked[kind] += 1
	_wake()
	return f


func _point(s: Shot, u: float) -> Vector2:
	var arc: float = ARC[s.look] * CELL * 4.0 * u * (1.0 - u)
	return s.from.lerp(s.to, u) + Vector2(0.0, -arc)


func _draw() -> void:
	if not _prepare():
		return
	for s: Shot in shots:
		var u: float = clampf((now - s.t0) / maxf(s.t1 - s.t0, 0.001), 0.0, 1.0)
		var p: Vector2 = _point(s, u)
		var ahead: Vector2 = _point(s, minf(u + 0.05, 1.0))
		var dir: Vector2 = (ahead - p).normalized() if ahead != p else Vector2.RIGHT
		_draw_shot(s, p, dir, u)
	for f: Flash in flashes:
		if now < f.t0:
			continue
		var k: float = clampf((now - f.t0) / f.life, 0.0, 1.0)
		match f.kind:
			Fx.HIT:
				_draw_hit(f, k)
			Fx.RING:
				_ring(f.at, CELL * (0.12 + 0.3 * k), Color(Palette.BUBBLE, 1.0 - k))
			Fx.BURST:
				_draw_burst(f, k)
			Fx.PLUS:
				_draw_plus(f, k)
			Fx.COIN:
				_draw_coin(f, k)
			Fx.WHOOSH:
				_draw_whoosh(f, k)
			Fx.PULSE:
				_draw_pulse(f, k)
			Fx.MUZZLE:
				_draw_muzzle(f, k)
			Fx.SPLASH:
				_draw_splash(f, k)
			Fx.BITE:
				_draw_bite(f, k)
			Fx.HAMMER:
				_draw_hammer(f, k)
			Fx.CRUMBS:
				_draw_crumbs(f, k)
			Fx.THORN_STAR:
				_draw_thorn_star(f, k)
			Fx.COINS:
				_draw_coins(f, k)
			Fx.SPINES:
				_draw_spines(f, k)
			Fx.SEEDS:
				_draw_seeds(f, k)


# Drawing. Every part is a quad of the MapAtlas sheet (ShotPieces), so a whole frame of shots and
# marks batches into a very few draw calls.

## Looks up the pieces on the sheet. False while the view has not given this overlay its sheet.
func _prepare() -> bool:
	if atlas == null:
		return false
	if _pieces.is_empty():
		for i: int in ShotPieces.Piece.size():
			var e: MapAtlas.Entry = atlas.entry_for(ShotPieces.key(i))
			if e == null:
				_pieces.clear()
				return false
			_pieces.append(e)
		_tex = atlas.get_texture()
	return true


## One piece with its anchor at `at`, `sx` and `sy` times its natural size, tinted by `col`, turned
## by `rot` radians about the anchor.
func _q(piece: int, at: Vector2, sx: float, sy: float, col: Color, rot: float = 0.0) -> void:
	var e: MapAtlas.Entry = _pieces[piece]
	var size: Vector2 = Vector2(e.tile.x * sx, e.tile.y * sy)
	var origin: Vector2 = Vector2(e.anchor.x * sx, e.anchor.y * sy)
	# The sheet is premultiplied and drawn with the premultiplied blend, so the tint is too.
	var tint: Color = Color(col.r * col.a, col.g * col.a, col.b * col.a, col.a)
	if rot != 0.0:
		draw_set_transform(at, rot, Vector2.ONE)
		draw_texture_rect_region(_tex, Rect2(-origin, size), e.rect, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture_rect_region(_tex, Rect2(at - origin, size), e.rect, tint)


## A soft filled disc of radius `r` pixels.
func _disc(at: Vector2, r: float, col: Color) -> void:
	var s: float = r / (ShotPieces.DISC_R * CELL)
	_q(ShotPieces.Piece.DISC, at, s, s, col)


## A ring of radius `r` pixels, edged in ink. Its thickness grows with its radius.
func _ring(at: Vector2, r: float, col: Color) -> void:
	var s: float = r / (ShotPieces.RING_R * CELL)
	_q(ShotPieces.Piece.RING, at, s, s, col)


## A ring of eight dashes, turned by `rot`.
func _dashes(at: Vector2, r: float, rot: float, col: Color) -> void:
	var s: float = r / (ShotPieces.RING_R * CELL)
	_q(ShotPieces.Piece.DASH, at, s, s, col, rot)


## A bead of visible radius `r` pixels with an ink edge.
func _bead(at: Vector2, r: float, col: Color) -> void:
	var s: float = r / (0.17 * CELL)
	_q(ShotPieces.Piece.BEAD, at, s, s, col)


## A line from `a` to `b`, `width` pixels thick with ink along its sides.
func _bar(a: Vector2, b: Vector2, width: float, col: Color) -> void:
	var length: float = a.distance_to(b)
	if length < 0.5:
		return
	_q(ShotPieces.Piece.BAR, a, length / CELL, width / (0.11 * CELL), col, (b - a).angle())


## A star whose tips reach `r` pixels, turned by `rot`. `wide` picks the eight point star.
func _star(at: Vector2, r: float, wide: bool, rot: float, col: Color) -> void:
	var s: float = r / (0.45 * CELL)
	_q(ShotPieces.Piece.STAR8 if wide else ShotPieces.Piece.STAR4, at, s, s, col, rot)


## A fading streak that ends at `head` and runs back `length` pixels along `angle`.
func _streak(head: Vector2, angle: float, length: float, width: float, col: Color) -> void:
	_q(ShotPieces.Piece.TRAIL, head, length / CELL, width / (0.3 * CELL), col, angle)


## A puff of smoke of radius `r` pixels.
func _puff(at: Vector2, r: float, a: float) -> void:
	var s: float = r / (0.4 * CELL)
	_q(ShotPieces.Piece.PUFF, at, s, s, Color(1, 1, 1, a))


# Where a shot leaves.

## Per look, what shows at the tower when it fires: a flick and dust for the sling, a swung arm and
## dust for the catapult, a twang for the bows, smoke and sparks for the fireworks.
func _draw_muzzle(f: Flash, k: float) -> void:
	var d: Vector2 = Vector2.from_angle(f.ang)
	var a: float = 1.0 - k
	var e: float = 1.0 - (1.0 - k) * (1.0 - k)
	match f.hue:
		Look.PEBBLE, Look.STONE:
			var big: float = 1.0 if f.hue == Look.PEBBLE else 1.5
			_disc(f.at, CELL * 0.1 * big * (1.0 + 0.5 * k), Color(Palette.PLASTER, 0.75 * a))
			for j: int in 3:
				var dd: Vector2 = d.rotated((float(j) - 1.0) * 0.6)
				_bar(f.at + dd * CELL * (0.07 + 0.05 * e) * big, f.at + dd * CELL * (0.15 + 0.17 * e) * big, CELL * 0.045 * big, Color(Palette.SPARKLE, a))
		Look.PUMPKIN, Look.JAM, Look.PRIZE:
			var big: float = 1.35 if f.hue == Look.PRIZE else 1.0
			var r: float = CELL * (0.2 + 0.14 * e) * big
			_q(ShotPieces.Piece.ARC, f.at, r / (0.8 * CELL), r / (0.8 * CELL), Color(Palette.SPARKLE, a), f.ang + PI - 0.3)
			for j: int in 3:
				var off: Vector2 = Vector2((float(j) - 1.0) * 0.13, -0.05 - 0.22 * e - 0.04 * float(j % 2)) * CELL * big
				_puff(f.at + off, CELL * (0.05 + 0.07 * k) * big, 0.9 * a)
			var fleck: Color = Palette.JAM if f.hue == Look.JAM else Palette.PUMPKIN
			for j: int in 3:
				var fp: Vector2 = f.at + d.rotated((float(j) - 1.0) * 0.5) * CELL * (0.1 + 0.22 * e) * big
				_bead(fp, CELL * 0.03 * big, Color(fleck, a))
		Look.ARROW, Look.GIANT_ARROW:
			var big: float = 1.7 if f.hue == Look.GIANT_ARROW else 1.0
			var back: Vector2 = f.at - d * CELL * 0.06 * big
			for j: int in 2:
				var r: float = CELL * (0.12 + 0.16 * e + 0.1 * float(j)) * big
				_q(ShotPieces.Piece.ARC, back, r / (0.8 * CELL), r / (0.8 * CELL), Color(Palette.BONE, a * (1.0 - 0.3 * float(j))), f.ang)
			var side: Vector2 = Vector2(-d.y, d.x)
			for j: int in 2:
				var o: Vector2 = side * (float(j) * 2.0 - 1.0) * CELL * 0.06 * big
				_streak(f.at + o, f.ang + PI, CELL * (0.16 + 0.2 * e) * big, CELL * 0.05 * big, Color(Palette.SPARKLE, 0.8 * a))
		Look.THORNS:
			# Four thorns pop up from the ground round the cottage and a puff of leaf dust.
			for j: int in 4:
				var up: float = TAU * (float(j) + 0.5) / 4.0
				var o: Vector2 = f.at + Vector2.from_angle(up) * CELL * (0.1 + 0.1 * e)
				_q(ShotPieces.Piece.THORN, o, 0.5, 0.5, Color(Palette.HOLLY.lightened(0.3), a), up)
			_puff(f.at, CELL * (0.12 + 0.1 * k), 0.6 * a)
		Look.SNOWBALL, Look.BIG_SNOWBALL:
			var big: float = 1.4 if f.hue == Look.BIG_SNOWBALL else 1.0
			for j: int in 3:
				var off: Vector2 = Vector2((float(j) - 1.0) * 0.14, -0.04 - 0.14 * e - 0.04 * float(j % 2)) * CELL * big
				_disc(f.at + off, CELL * (0.07 + 0.07 * k) * big, Color(Palette.SNOW_WARM, 0.85 * a))
			for j: int in 3:
				var fp: Vector2 = f.at + d.rotated((float(j) - 1.0) * 0.5) * CELL * (0.1 + 0.22 * e) * big
				_bead(fp, CELL * 0.03 * big, Color(Palette.SNOW_WARM, a))
		Look.BEAM, Look.SPARK:
			# The lantern flares: a soft glow and a four point twinkle.
			_disc(f.at, CELL * 0.2 * (1.0 - 0.4 * k), Color(Palette.GLOW, 0.55 * a))
			_disc(f.at, CELL * 0.08 * (1.0 - 0.4 * k), Color(Palette.LANTERN_CORE, a))
			_star(f.at, CELL * 0.16 * (0.6 + 0.4 * e), false, k * 1.2, Color(Palette.LANTERN_CORE, a))
		Look.LIGHT:
			# The lamp flares wider than a lantern: a big glow, a core and an eight point star.
			_disc(f.at, CELL * 0.3 * (1.0 - 0.4 * k), Color(Palette.GLOW, 0.6 * a))
			_disc(f.at, CELL * 0.11 * (1.0 - 0.4 * k), Color(Palette.LANTERN_CORE, a))
			_star(f.at, CELL * 0.24 * (0.6 + 0.4 * e), true, k * 0.8, Color(Palette.LANTERN_CORE, a))
		Look.PECK:
			# Two quick taps at the beak: short strokes either side of the way it points, and a speck of dust.
			for j: int in 2:
				var dd: Vector2 = d.rotated((float(j) * 2.0 - 1.0) * 0.7)
				_bar(f.at + dd * CELL * (0.05 + 0.04 * e), f.at + dd * CELL * (0.12 + 0.1 * e), CELL * 0.035, Color(Palette.BARK_TOP, a))
			_puff(f.at, CELL * (0.05 + 0.05 * k), 0.6 * a)
		Look.STING:
			# A leaf flicks off the clump: a puff and three green flecks fanned along the throw.
			_puff(f.at, CELL * (0.06 + 0.07 * k), 0.6 * a)
			for j: int in 3:
				var fp: Vector2 = f.at + d.rotated((float(j) - 1.0) * 0.55) * CELL * (0.08 + 0.2 * e)
				_bead(fp, CELL * 0.03, Color(Palette.NETTLE, a))
		Look.LOB, Look.BOULDER:
			# A heave: an arc where the arm swung and dust at the feet.
			var big: float = 1.5 if f.hue == Look.BOULDER else 1.0
			var r: float = CELL * (0.16 + 0.12 * e) * big
			_q(ShotPieces.Piece.ARC, f.at, r / (0.8 * CELL), r / (0.8 * CELL), Color(Palette.PLASTER, a), f.ang + PI - 0.3)
			_puff(f.at + Vector2(0.0, CELL * 0.1 * big), CELL * (0.06 + 0.08 * k) * big, 0.7 * a)
		Look.DOVE:
			# The doves take off: a soft puff, two wing arcs and a few feathers that drift.
			_puff(f.at, CELL * (0.08 + 0.1 * k), 0.55 * a)
			for j: int in 2:
				var side: float = float(j) * 2.0 - 1.0
				var r: float = CELL * (0.14 + 0.1 * e)
				_q(ShotPieces.Piece.ARC, f.at, r / (0.8 * CELL), r / (0.8 * CELL), Color(Palette.PLASTER, 0.8 * a), f.ang + side * 1.9)
			for j: int in 3:
				var fp: Vector2 = f.at + d.rotated((float(j) - 1.0) * 0.8) * CELL * (0.06 + 0.16 * e) + Vector2(0.0, CELL * 0.1 * k)
				_bead(fp, CELL * 0.026, Color(Palette.PLASTER, a))
		Look.KITE:
			# The kite tugs: a honey glint, and two clay flecks that fly off it.
			_disc(f.at, CELL * 0.14 * (1.0 - 0.4 * k), Color(Palette.HONEY, 0.5 * a))
			_star(f.at, CELL * 0.13 * (0.6 + 0.4 * e), false, k * 1.2, Color(Palette.HONEY, a))
			for j: int in 2:
				var fp: Vector2 = f.at + d.rotated((float(j) * 2.0 - 1.0) * 0.8) * CELL * (0.06 + 0.12 * e)
				_bead(fp, CELL * 0.026, Color(Palette.ROOF_CLAY, a))
		Look.POUNCE, Look.POUNCE_SILVER:
			# The fox leaps: a puff of dust where it pushed off and three tufts of fur fanned behind it.
			var fur: Color = Palette.FOX_SILVER if f.hue == Look.POUNCE_SILVER else Palette.FOX
			_puff(f.at + Vector2(0.0, CELL * 0.05), CELL * (0.07 + 0.09 * k), 0.6 * a)
			for j: int in 3:
				var fp: Vector2 = f.at + d.rotated(PI + (float(j) - 1.0) * 0.6) * CELL * (0.05 + 0.14 * e)
				_bead(fp, CELL * 0.028, Color(fur, a))
		Look.ACORN:
			# The nut leaves the window: a small puff and three green leaf flecks fanned along the throw.
			_puff(f.at, CELL * (0.05 + 0.06 * k), 0.55 * a)
			for j: int in 3:
				var fp: Vector2 = f.at + d.rotated((float(j) - 1.0) * 0.6) * CELL * (0.07 + 0.16 * e)
				_q(ShotPieces.Piece.LEAF, fp, 0.22, 0.22, Color(Palette.OAK_LIGHT, a), d.angle() + float(j) - 1.0)
		Look.DROP, Look.SACK:
			# The net or the sack lets go: a small puff and two stone chips that fall.
			var big: float = 1.4 if f.hue == Look.SACK else 1.0
			_puff(f.at, CELL * (0.04 + 0.05 * k) * big, 0.5 * a)
			for j: int in 2:
				var fp: Vector2 = f.at + Vector2((float(j) * 2.0 - 1.0) * CELL * 0.05 * big, CELL * 0.12 * e * big)
				_q(ShotPieces.Piece.CHIP, fp, 0.24 * big, 0.24 * big, Color(Palette.BOSS_CRAG_ROCK, a), float(j) + k * 5.0)
		Look.NIP:
			# A quick snap at the snout: three bone flecks fanned along the nip.
			for j: int in 3:
				var fp: Vector2 = f.at + d.rotated((float(j) - 1.0) * 0.55) * CELL * (0.04 + 0.1 * e)
				_bead(fp, CELL * 0.024, Color(Palette.BONE, a))
		Look.GRAB:
			# The hand opens: a soft puff and three round fingertips spread ahead of it.
			_puff(f.at, CELL * (0.06 + 0.07 * k), 0.5 * a)
			for j: int in 3:
				var fp: Vector2 = f.at + d.rotated((float(j) - 1.0) * 0.6) * CELL * (0.08 + 0.1 * e)
				_bead(fp, CELL * 0.03, Color(Palette.FLOUR, a))
		Look.SPINE:
			# A few pale spines fly off the burst in the direction of the throw.
			for j: int in 3:
				var dd: Vector2 = d.rotated((float(j) - 1.0) * 0.5)
				_q(ShotPieces.Piece.THORN, f.at + dd * CELL * (0.05 + 0.1 * e), 0.4, 0.4, Color(Palette.CREATURE_POP_SPINE, a), dd.angle())
		_:
			var big: float = 1.0
			if f.hue == Look.SKYROCKET:
				big = 1.5
			elif f.hue == Look.BLOOM:
				big = 1.2
			var glow: Color = Palette.HONEY if f.hue == Look.BLOOM else Palette.GLOW
			_disc(f.at, CELL * 0.2 * big * (1.0 - 0.5 * k), Color(glow, 0.6 * a))
			_disc(f.at, CELL * 0.09 * big * (1.0 - 0.5 * k), Color(Palette.LANTERN_CORE, a))
			for j: int in 7:
				var dd: Vector2 = Vector2.from_angle(PI * 0.5 + (float(j) - 3.0) * 0.38)
				_bar(f.at + dd * CELL * 0.1 * big, f.at + dd * CELL * (0.16 + 0.2 * e) * big, CELL * 0.035 * big, Color(Palette.SPARKLE if j % 2 == 0 else glow, a))
			for j: int in 3:
				var off: Vector2 = Vector2((float(j) - 1.0) * 0.1 * big, -0.1 - (0.12 + 0.1 * float(j)) * e * big) * CELL
				_puff(f.at + off, CELL * (0.05 + 0.07 * k) * big, 0.85 * a)


# Where it lands.

## How far a single-target hit mark reaches from the creature's center, in pixels, `k` of the way
## through its life (0 to 1). Every part of it (flash, star, ring, chips, puffs) stays inside this
## radius, ink edge included.
static func hit_reach(heavy: bool, k: float) -> float:
	var e: float = 1.0 - (1.0 - k) * (1.0 - k)
	return CELL * (HIT_REACH_HEAVY if heavy else HIT_REACH) * (0.6 + 0.4 * e)


## How much larger than a creature's hit mark the mark of a look is: a thrown rock lands on a tower, which is
## far bigger than any creature.
static func _hit_scale(look: int) -> float:
	if look == Look.LOB:
		return 2.6
	if look == Look.BOULDER:
		return 3.6
	if look == Look.SPINE or look == Look.GRAB:
		return 2.6
	if look == Look.DROP or look == Look.NIP:
		return 2.2
	if look == Look.SACK:
		return 3.0
	return 1.0


## Per look, a hit mark: a small flash on the creature, a star, and chips, a ring, a stuck arrow or
## a bang to suit the shot. It is smaller than the smallest creature and quick, so it never hides a
## creature or its health bar for long.
func _draw_hit(f: Flash, k: float) -> void:
	var a: float = 1.0 - k
	var e: float = 1.0 - (1.0 - k) * (1.0 - k)
	var heavy: bool = f.hue == Look.GIANT_ARROW or f.hue == Look.SKYROCKET
	var r: float = hit_reach(heavy, k) * _hit_scale(f.hue)
	_disc(f.at, r * 0.8, Color(Palette.SPARKLE, 0.55 * a))
	var col: Color = Palette.LANTERN if f.hue == Look.SKYROCKET else Palette.SPARKLE
	if f.hue == Look.BEAM or f.hue == Look.SPARK:
		col = Palette.GLOW
	elif f.hue == Look.SNOWBALL or f.hue == Look.BIG_SNOWBALL:
		col = Palette.SNOW_WARM
	elif f.hue == Look.KITE:
		col = Palette.HONEY
	elif f.hue == Look.POUNCE:
		col = Palette.FOX
	elif f.hue == Look.POUNCE_SILVER:
		col = Palette.FOX_SILVER
	# A star's drawn tips reach 1.11 times the size given. A dove's, a spine's and a hand's marks have none: they are soft.
	if f.hue != Look.DOVE and f.hue != Look.SPINE and f.hue != Look.GRAB:
		_star(f.at, r / 1.11, heavy or f.hue == Look.STONE, PI / 4.0, Color(col, a))
	match f.hue:
		Look.PEBBLE:
			for j: int in 4:
				var d: Vector2 = Vector2.from_angle(TAU * float(j) / 4.0 + 0.2)
				var cp: Vector2 = f.at + d * (r - CELL * 0.045) + Vector2(0.0, -sin(PI * k) * CELL * 0.04)
				_bead(cp, CELL * 0.022, Color(Palette.PLASTER, a))
		Look.STONE:
			for j: int in 4:
				var d: Vector2 = Vector2.from_angle(TAU * float(j) / 4.0 + 0.5)
				var cp: Vector2 = f.at + d * maxf(r - CELL * 0.075, 0.0) + Vector2(0.0, -sin(PI * k) * CELL * 0.03)
				_bead(cp, CELL * 0.035, Color(Palette.STONE, a))
			_ring(f.at, r / RING_INK, Color(Palette.STONE, 0.9 * a))
		Look.ARROW, Look.GIANT_ARROW:
			var wob: float = sin(k * 38.0) * 0.14 * a
			var big: float = 1.15 if f.hue == Look.GIANT_ARROW else 1.0
			var fade: float = 1.0 if k < 0.65 else 1.0 - (k - 0.65) / 0.35
			_q(ShotPieces.Piece.ARROW, f.at, big, big, Color(1, 1, 1, fade), f.ang + wob)
			if heavy:
				_ring(f.at, r / RING_INK, Color(Palette.SPARKLE, a))
		Look.SKYROCKET:
			_disc(f.at, r * 0.5 * (1.0 - 0.6 * k), Color(Palette.LANTERN_CORE, a))
			_ring(f.at, r / RING_INK, Color(Palette.GLOW, a))
			for j: int in 3:
				var off: Vector2 = Vector2((float(j) - 1.0) * 0.4 * r, -(0.35 + 0.2 * e) * r)
				_puff(f.at + off, r * 0.26, 0.7 * a)
		Look.THORNS:
			# Four thorns round the creature, tips inward, all inside the reach r.
			var len_k: float = r * 0.6 / (ShotPieces.THORN_LENGTH * CELL)
			for j: int in 4:
				var up: float = TAU * float(j) / 4.0 + 0.4
				_q(ShotPieces.Piece.THORN, f.at + Vector2.from_angle(up) * r * 0.92, len_k, len_k, Color(Palette.HOLLY.lightened(0.3), a), up + PI)
		Look.SNOWBALL, Look.BIG_SNOWBALL:
			for j: int in 4:
				var d: Vector2 = Vector2.from_angle(TAU * float(j) / 4.0 + 0.2)
				var cp: Vector2 = f.at + d * (r - CELL * 0.045) + Vector2(0.0, -sin(PI * k) * CELL * 0.04)
				_bead(cp, CELL * 0.026, Color(Palette.SNOW_WARM, a))
			_ring(f.at, r / RING_INK, Color(Palette.SNOW_WARM, 0.9 * a))
		Look.SPARK:
			# A crackle: a ring that opens and a bright core, so each jump is marked where it lands.
			_ring(f.at, r / RING_INK * (0.5 + 0.5 * e), Color(Palette.LANTERN_CORE, a))
			_disc(f.at, r * 0.45 * (1.0 - 0.6 * k), Color(Palette.LANTERN_CORE, a))
		Look.BEAM:
			# The flyer is pulled down: a ring closes in on it.
			_ring(f.at, r / RING_INK * (1.0 - 0.35 * e), Color(Palette.BUBBLE, a))
			_disc(f.at, r * 0.45 * (1.0 - 0.6 * k), Color(Palette.LANTERN_CORE, a))
		Look.LIGHT:
			# The light lands: a bright core and a ring that opens, so a wider beam reads as a wider mark.
			_ring(f.at, r / RING_INK * (0.5 + 0.5 * e), Color(Palette.LANTERN_CORE, a))
			_disc(f.at, r * 0.5 * (1.0 - 0.6 * k), Color(Palette.LANTERN_CORE, a))
		Look.PECK:
			# Wood chips fly off the hit: long flat splinters, light and dark, that spin and fall.
			for j: int in 5:
				var d: Vector2 = Vector2.from_angle(TAU * float(j) / 5.0 + f.ang)
				var cp: Vector2 = f.at + d * r * (0.5 + 1.1 * e) + Vector2(0.0, sin(PI * k * 0.5) * CELL * 0.05)
				var wood: Color = Palette.BARK_TOP if j % 2 == 0 else Palette.TIMBER
				_q(ShotPieces.Piece.CHIP, cp, 0.3, 0.3, Color(wood, a), TAU * float(j) / 5.0 + k * 5.0)
		Look.STING:
			# Three pins stuck in, tips toward the creature, and a leaf that rises and fades.
			for j: int in 3:
				var up: float = f.ang + PI + (float(j) - 1.0) * 0.9
				_q(ShotPieces.Piece.PIN, f.at + Vector2.from_angle(up) * (r * 0.3 + CELL * 0.015), 0.3, 0.3, Color(Palette.FLOUR, a), up + PI)
			_q(ShotPieces.Piece.LEAF, f.at + Vector2(0.0, -r * (0.3 + 0.9 * e)), 0.3, 0.3, Color(Palette.NETTLE, a), -PI * 0.5 + 0.6 * sin(k * 9.0))
		Look.LOB, Look.BOULDER, Look.DROP, Look.SACK:
			# Rubble on the tower: rock chips fly out and fall, and a ring of dust opens. A dropped stone also raises a
			# small puff of dust.
			var chip: float = 0.34 if (f.hue == Look.LOB or f.hue == Look.DROP) else 0.5
			for j: int in 6:
				var d: Vector2 = Vector2.from_angle(TAU * float(j) / 6.0 + 0.3)
				var cp: Vector2 = f.at + d * r * (0.5 + 0.7 * e) + Vector2(0.0, -sin(PI * k) * CELL * 0.07 + k * CELL * 0.06)
				_q(ShotPieces.Piece.CHIP, cp, chip, chip, Color(Palette.BOSS_CRAG_ROCK, a), TAU * float(j) / 6.0 + k * 7.0)
			_ring(f.at, r / RING_INK * (0.6 + 0.4 * e), Color(Palette.PLASTER, 0.8 * a))
			if f.hue == Look.DROP or f.hue == Look.SACK:
				_puff(f.at + Vector2(0.0, r * 0.25), r * (0.45 + 0.25 * e), 0.55 * a)
		Look.KITE:
			# A honey ring opens and two clay flecks fly off the hit.
			_ring(f.at, r / RING_INK * (0.5 + 0.5 * e), Color(Palette.HONEY, a))
			for j: int in 2:
				var d: Vector2 = Vector2.from_angle(TAU * float(j) / 2.0 + 0.7)
				_bead(f.at + d * r * (0.4 + 0.5 * e), CELL * 0.026, Color(Palette.ROOF_CLAY, a))
		Look.POUNCE, Look.POUNCE_SILVER:
			# A soft puff and fur tufts: the fox's pounce lands. Orange, or silver, and never red.
			var fur: Color = Palette.FOX_SILVER if f.hue == Look.POUNCE_SILVER else Palette.FOX
			_puff(f.at, r * (0.6 + 0.3 * e), 0.5 * a)
			for j: int in 4:
				var d: Vector2 = Vector2.from_angle(TAU * float(j) / 4.0 + f.ang)
				_bead(f.at + d * r * (0.4 + 0.5 * e) + Vector2(0.0, k * CELL * 0.04), CELL * 0.026, Color(fur, a))
		Look.ACORN:
			# The nut bounces off: leaf flecks and two bits of cap and nut fly out.
			for j: int in 3:
				var d: Vector2 = Vector2.from_angle(TAU * float(j) / 3.0 + 0.4)
				_q(ShotPieces.Piece.LEAF, f.at + d * r * (0.4 + 0.8 * e), 0.26, 0.26, Color(Palette.OAK_LIGHT, a), d.angle() + k * 4.0)
			_bead(f.at + Vector2(r * 0.5 * e, -r * 0.5 * e - sin(PI * k) * CELL * 0.05), CELL * 0.03, Color(Palette.ACORN, a))
			_bead(f.at + Vector2(-r * 0.5 * e, -r * 0.4 * e - sin(PI * k) * CELL * 0.04), CELL * 0.024, Color(Palette.ACORN_CAP, a))
		Look.NIP:
			# Three bone nips stuck in the tower, tips toward it, and a soft ring.
			var len_k: float = r * 0.4 / (ShotPieces.THORN_LENGTH * CELL)
			for j: int in 3:
				var up: float = TAU * float(j) / 3.0 + 0.6
				_q(ShotPieces.Piece.THORN, f.at + Vector2.from_angle(up) * r * (0.55 + 0.2 * e), len_k, len_k, Color(Palette.BONE, a), up + PI)
			_ring(f.at, r / RING_INK * (0.5 + 0.5 * e), Color(Palette.BONE, 0.7 * a))
		Look.GRAB:
			# Three round fingers close in on the tower and a soft ring opens round it. No claws, no points.
			_puff(f.at, r * (0.5 + 0.3 * e), 0.5 * a)
			for j: int in 3:
				var up: float = TAU * float(j) / 3.0 + 1.1
				var pull: float = 1.0 - 0.45 * minf(k / 0.4, 1.0)
				_bead(f.at + Vector2.from_angle(up) * r * 0.75 * pull, CELL * 0.05, Color(Palette.FLOUR, a))
			_ring(f.at, r / RING_INK * (0.5 + 0.5 * e), Color(Palette.FLOUR, 0.8 * a))
		Look.DOVE:
			# A soft puff and feathers that drift down and fade. No star, and no hard ring.
			_puff(f.at, r * (0.7 + 0.3 * e), 0.6 * a)
			for j: int in 5:
				var d: Vector2 = Vector2.from_angle(TAU * float(j) / 5.0 + f.ang)
				var fp: Vector2 = f.at + d * r * (0.35 + 0.8 * e) + Vector2(0.0, k * CELL * 0.14)
				_bead(fp, CELL * 0.024, Color(Palette.PLASTER, a))
		Look.SPINE:
			# Spines stuck in the tower, tips toward it, and a soft ring of dust. Never red.
			var len_k: float = r * 0.4 / (ShotPieces.THORN_LENGTH * CELL)
			for j: int in 5:
				var up: float = TAU * float(j) / 5.0 + 0.3
				_q(ShotPieces.Piece.THORN, f.at + Vector2.from_angle(up) * r * (0.55 + 0.25 * e), len_k, len_k, Color(Palette.CREATURE_POP_SPINE, a), up + PI)
			_ring(f.at, r / RING_INK * (0.5 + 0.5 * e), Color(Palette.CREATURE_POP_SPINE, 0.7 * a))


## A lobbed shot lands: the splash area spreads out to its true radius around the spot the sim hit
## (a filled disc with a ring on its edge). The splat, the chunks and the sparkles are centered on
## where the pumpkin came down on its creature (`aim`, inside the area), so it reads as a hit even
## though the creature walked on while the pumpkin flew. A jam splash leaves a sticky puddle that
## fades slowly, as its jam slows what it touches.
func _draw_splash(f: Flash, k: float) -> void:
	var radius: float = f.size
	var jam: bool = f.hue == 1
	var main: Color = Palette.JAM if jam else Palette.PUMPKIN
	var light: Color = Palette.SPARKLE_LILAC if jam else Palette.HONEY
	var grow: float = 1.0 - pow(1.0 - minf(k / 0.13, 1.0), 3.0)
	var r: float = radius * (0.2 + 0.8 * grow)
	var fade: float = 1.0 - maxf((k - 0.5) / 0.5, 0.0)
	_disc(f.at, r, Color(main, 0.3 * fade))
	_disc(f.at, r * 0.6, Color(light, 0.2 * fade))
	_ring(f.at, r, Color(light, fade))
	# The splat where the pumpkin came down. It stays inside the area.
	var centre: Vector2 = f.aim
	var room: float = maxf(radius - f.at.distance_to(centre), 0.0)
	var splat: float = minf(radius * 0.34, room * 0.9) * (0.4 + 0.6 * grow)
	var puddle: float = 1.0 if jam else maxf(1.0 - k * 1.8, 0.0)
	if puddle > 0.0:
		var s: float = splat / (0.34 * CELL)
		_q(ShotPieces.Piece.SPLAT, centre, s, s, Color(main, puddle * fade))
	# Chunks fly out and fall.
	if k < 0.62:
		var kc: float = k / 0.62
		var n: int = 14 if f.hue == 2 else 10
		for j: int in n:
			var ang: float = TAU * float(j) / float(n) + 0.35 * float(j % 3)
			var reach: float = room * (0.5 + 0.4 * float(j % 3) / 2.0) * (1.0 - pow(1.0 - kc, 2.0))
			var up: float = sin(PI * kc) * CELL * (0.3 + 0.14 * float(j % 2))
			var pos: Vector2 = centre + Vector2.from_angle(ang) * reach + Vector2(0.0, -up)
			var cr: float = CELL * (0.055 + 0.025 * float(j % 2)) * (1.0 - 0.4 * kc)
			var col: Color = main if j % 2 == 0 else (light if jam else Palette.BONE)
			_bead(pos, cr, Color(col, 1.0 - kc * kc))
	# Sparkles.
	if k > 0.08 and k < 0.6:
		var tw: float = sin(PI * (k - 0.08) / 0.52)
		for j: int in 5:
			var v: Vector2 = Vector2.from_angle(TAU * float(j) / 5.0 + 0.9)
			var pos: Vector2 = centre + v * room * (0.5 + 0.1 * float(j)) + Vector2(0.0, -CELL * 0.2 * k)
			_star(pos, CELL * 0.1 * tw, false, PI / 4.0, Color(Palette.SPARKLE, tw))


## Spokes that reach the splash radius at the end, with a bead on each tip, and a faint disc of the
## true splash area, all around the spot the sim hit. The bright flash is where the rocket came down
## on its creature (`aim`). The Star Bloom has more spokes and a second ring.
func _draw_burst(f: Flash, k: float) -> void:
	var fade: float = 1.0 - k * k
	var reach: float = f.size * (0.5 + 0.5 * (1.0 - pow(1.0 - minf(k / 0.5, 1.0), 2.0)))
	var spokes: int = 12 if f.hue == 1 else 8
	_disc(f.at, reach, Color(Palette.SPARKLE, 0.16 * fade))
	if k < 0.4:
		_disc(f.aim, CELL * 0.22 * (1.0 - k / 0.4), Color(Palette.LANTERN_CORE, 1.0 - k / 0.4))
	for j: int in spokes:
		var d: Vector2 = Vector2.from_angle(TAU * float(j) / float(spokes) + 0.2)
		var col: Color = BURST_COLORS[j % BURST_COLORS.size()]
		var inner: float = reach * (0.3 + 0.4 * k)
		_bar(f.at + d * inner, f.at + d * reach, CELL * 0.055, Color(col, fade))
		_bead(f.at + d * reach, CELL * 0.042, Color(col, fade))
	_ring(f.at, reach, Color(Palette.SPARKLE, 0.8 * fade))
	if f.hue == 1:
		_ring(f.at, reach * 0.55, Color(Palette.HONEY, 0.6 * fade))


func _draw_plus(f: Flash, k: float) -> void:
	var p: Vector2 = f.at + Vector2(0.0, -CELL * (0.28 + 0.3 * k))
	var a: float = 1.0 if k < 0.5 else 1.0 - (k - 0.5) * 2.0
	var arm: float = CELL * 0.09 * (0.7 + 0.5 * minf(k * 4.0, 1.0))
	_bar(p + Vector2(-arm, 0.0), p + Vector2(arm, 0.0), CELL * 0.05, Color(Palette.HP_FILL, a))
	_bar(p + Vector2(0.0, -arm), p + Vector2(0.0, arm), CELL * 0.05, Color(Palette.HP_FILL, a))


## A small coin that rises, with a four point twinkle at the start. It is round with a mark in
## the middle, so it reads without its color.
func _draw_coin(f: Flash, k: float) -> void:
	var rise: float = 1.0 - (1.0 - k) * (1.0 - k)
	var p: Vector2 = f.at + Vector2(0.0, -CELL * (0.12 + 0.34 * rise * f.size))
	var a: float = 1.0 if k < 0.6 else 1.0 - (k - 0.6) / 0.4
	var r: float = CELL * 0.07 * f.size
	_bead(p, r, Color(Palette.COIN, a))
	_bead(p, r * 0.45, Color(Palette.ROOF_CLAY, a))
	if k < 0.45:
		var tw: float = sin(PI * k / 0.45)
		_star(p + Vector2(r * 0.9, -r * 0.9), r * (1.2 + 0.6 * tw), false, 0.0, Color(Palette.SPARKLE, a))


## The Wishing Well's coins: `hue` round brass coins leap out of the defeat, fan out and fall, each a little
## later than the one before, and fade at the end. Round discs only, no sparkle.
func _draw_coins(f: Flash, k: float) -> void:
	var n: int = f.hue
	for j: int in n:
		var lag: float = 0.05 * float(j)
		var kj: float = clampf((k - lag) / (1.0 - lag - 0.05), 0.0, 1.0)
		if kj <= 0.0:
			continue
		var side: float = (float(j) - float(n - 1) * 0.5) / maxf(float(n), 1.0)
		var x: float = side * CELL * 1.0 * f.size * kj
		var rise: float = sin(PI * minf(kj * 1.15, 1.0)) * CELL * (0.38 + 0.08 * float(j % 2)) * f.size
		var a: float = 1.0 if kj < 0.7 else 1.0 - (kj - 0.7) / 0.3
		var s: float = f.size * (0.72 + 0.1 * float(j % 2))
		_q(ShotPieces.Piece.COIN, f.at + Vector2(x, -CELL * 0.12 - rise + kj * CELL * 0.1), s, s, Color(1, 1, 1, a))


## The ring of spines of a burst: RING_SPINES pale spines fly straight out from the middle, tips first, with a
## thin ring behind them that opens to the same radius. Pale violet, never red.
func _draw_spines(f: Flash, k: float) -> void:
	var e: float = 1.0 - (1.0 - k) * (1.0 - k)
	var a: float = 1.0 - k * k
	var reach: float = f.size * (0.25 + 0.75 * e)
	var len_k: float = f.size * 0.3 / (ShotPieces.THORN_LENGTH * CELL)
	for j: int in RING_SPINES:
		var ang: float = TAU * float(j) / float(RING_SPINES) + 0.15
		_q(ShotPieces.Piece.THORN, f.at + Vector2.from_angle(ang) * reach * 0.7, len_k, len_k, Color(Palette.CREATURE_POP_SPINE, a), ang)
	_ring(f.at, reach * 0.8, Color(Palette.CREATURE_POP_SPINE, 0.5 * a))


## The soft puff of pale seeds a Fluffle gives: a pale glow and `SEED_COUNT` round seeds, each on a fine stem, that drift
## up and out and fade. They are round beads on stems, never sparkles. Pale, never red.
func _draw_seeds(f: Flash, k: float) -> void:
	var e: float = 1.0 - (1.0 - k) * (1.0 - k)
	var a: float = 1.0 - k * k
	_disc(f.at, CELL * (0.1 + 0.2 * e) * f.size, Color(Palette.CREATURE_FLUFF_HEAD, 0.35 * a))
	for j: int in SEED_COUNT:
		var ang: float = -PI * 0.5 + (float(j) - float(SEED_COUNT - 1) * 0.5) * 0.5
		var dist: float = CELL * (0.1 + 0.42 * e) * f.size * (0.7 + 0.15 * float(j % 3))
		var at: Vector2 = f.at + Vector2.from_angle(ang) * dist + Vector2(sin(k * 6.0 + float(j)) * CELL * 0.025, -CELL * 0.08 * k)
		_bar(at, at + Vector2(0.0, CELL * 0.07), CELL * 0.018, Color(Palette.CREATURE_FLUFF_SEED, a))
		_bead(at, CELL * 0.03, Color(Palette.CREATURE_FLUFF_HEAD, a))


## The Kite Post's sweep: from the kite to the head, a ribbon of slats in honey and clay in turn that waves a little
## off the line, as wide as the sim's line. Honey and clay only, never red. It fades once it has reached the end.
func _draw_ribbon(s: Shot, p: Vector2, dir: Vector2, u: float) -> void:
	var length: float = s.from.distance_to(p)
	if length < 1.0:
		return
	var fade: float = 1.0 - clampf((now - s.t1) / maxf(s.hold, 0.001), 0.0, 1.0)
	var side: Vector2 = Vector2(-dir.y, dir.x)
	var slats: int = clampi(roundi(length / (RIBBON_SLAT * CELL)), 2, 24)
	var width: float = maxf(s.radius * 0.8, CELL * 0.1)
	var prev: Vector2 = s.from
	for j: int in range(1, slats + 1):
		var t: float = float(j) / float(slats)
		var wave: float = sin(t * TAU * 1.5 + now * 30.0) * CELL * RIBBON_WAVE * (0.3 + 0.7 * t)
		var at: Vector2 = s.from.lerp(p, t) + side * wave
		_bar(prev, at, width, Color(Palette.HONEY if j % 2 == 1 else Palette.ROOF_CLAY, fade))
		prev = at
	if u < 1.0:
		_star(prev, CELL * 0.13, false, now * 10.0, Color(Palette.HONEY, 1.0))


## Three speed lines behind the creature.
func _draw_whoosh(f: Flash, k: float) -> void:
	var a: float = 1.0 - k
	var s: float = f.size
	for j: int in 3:
		var y: float = (float(j) - 1.0) * 0.2 * s
		var start: Vector2 = f.at + Vector2(-f.dir * (0.4 + 0.2 * k) * s, y)
		var end: Vector2 = start + Vector2(-f.dir * s * (0.35 + 0.25 * float(1 - absi(j - 1))), 0.0)
		_bar(start, end, CELL * 0.04, Color(Palette.SPARKLE, a))


func _draw_pulse(f: Flash, k: float) -> void:
	var e: float = 1.0 - (1.0 - k) * (1.0 - k)
	_ring(f.at, f.size * (0.25 + 0.75 * e), Color(HUES[f.hue], 1.0 - k))


# Shots in flight.

func _draw_shot(s: Shot, p: Vector2, dir: Vector2, u: float) -> void:
	var white: Color = Color.WHITE
	var angle: float = dir.angle()
	if s.look == Look.LOB or s.look == Look.BOULDER or s.look == Look.DROP or s.look == Look.SACK:
		# The shadow stays on the ground under the arc, as a lobbed shot's does.
		var lift_k: float = 4.0 * u * (1.0 - u)
		var sk: float = (0.17 if (s.look == Look.BOULDER or s.look == Look.SACK) else 0.11) * (1.0 - 0.3 * lift_k) / ShotPieces.DISC_R
		_q(ShotPieces.Piece.DISC, s.from.lerp(s.to, u), sk, sk * 0.45, Color(Palette.INK_LINE, 0.4))
	if is_lobbed(s.look):
		_draw_landing_mark(s, u)
		# The shadow stays on the ground under the arc and shrinks as the shot climbs.
		var lift: float = 4.0 * u * (1.0 - u)
		var sr: float = (0.17 if s.look == Look.PRIZE else 0.12) * (1.0 - 0.3 * lift) / ShotPieces.DISC_R
		_q(ShotPieces.Piece.DISC, s.from.lerp(s.to, u), sr, sr * 0.45, Color(Palette.INK_LINE, 0.4))
	match s.look:
		Look.PEBBLE:
			_streak(p, angle + PI, CELL * 0.35, CELL * 0.05, Color(Palette.PLASTER, 0.7))
			var k: float = 0.09 / ShotPieces.PEBBLE_R
			_q(ShotPieces.Piece.PEBBLE, p, k, k, white)
		Look.STONE:
			_streak(p, angle + PI, CELL * 0.4, CELL * 0.09, Color(Palette.STONE, 0.7))
			var k: float = 0.115 / ShotPieces.STONE_R
			_q(ShotPieces.Piece.STONE, p, k, k, white)
		Look.PUMPKIN:
			_streak(p, angle + PI, CELL * 0.3, CELL * 0.08, Color(Palette.HONEY, 0.5))
			var k: float = 0.17 / ShotPieces.PUMPKIN_R
			_q(ShotPieces.Piece.PUMPKIN, p, k, k, white, u * TAU * 1.5)
		Look.PRIZE:
			_streak(p, angle + PI, CELL * 0.3, CELL * 0.12, Color(Palette.HONEY, 0.55))
			var k: float = 0.26 / ShotPieces.PUMPKIN_R
			_q(ShotPieces.Piece.PUMPKIN, p, k, k, white, u * TAU * 1.5)
		Look.JAM:
			_streak(p, angle + PI, CELL * 0.3, CELL * 0.08, Color(Palette.SPARKLE_LILAC, 0.5))
			var k: float = 0.15 / ShotPieces.JAR_R
			_q(ShotPieces.Piece.JAR, p, k, k, white, u * TAU * 1.5)
			# Jam drops fly behind it.
			var side: Vector2 = Vector2(-dir.y, dir.x)
			for i: int in 3:
				var back: Vector2 = p - dir * CELL * 0.15 * (1.8 + 1.0 * float(i)) + side * sin(u * 30.0 + float(i) * 2.0) * CELL * 0.075
				_bead(back, CELL * 0.15 * (0.4 - 0.08 * float(i)), Palette.JAM)
		Look.ARROW:
			_draw_arrow(p, dir, 1.0)
		Look.GIANT_ARROW:
			_draw_arrow(p, dir, 2.0)
		Look.THORNS:
			_draw_thorns(s, u)
		Look.SNOWBALL, Look.BIG_SNOWBALL:
			_draw_snowball(s, p, dir, u)
		Look.BEAM:
			_draw_beam(s, p, dir, u)
		Look.SPARK:
			_draw_spark(s, u)
		Look.LIGHT:
			_draw_light(s, u)
		Look.PECK:
			_streak(p, angle + PI, CELL * 0.22, CELL * 0.05, Color(Palette.BARK_TOP, 0.7))
			_q(ShotPieces.Piece.CHIP, p, 0.55, 0.55, Palette.BARK_TOP, angle + u * 9.0)
		Look.STING:
			_streak(p, angle + PI, CELL * 0.2, CELL * 0.05, Color(Palette.NETTLE, 0.6))
			_q(ShotPieces.Piece.LEAF, p, 0.62, 0.62, Palette.NETTLE, angle + sin(u * 30.0) * 0.5)
		Look.LOB:
			_streak(p, angle + PI, CELL * 0.25, CELL * 0.07, Color(Palette.PLASTER, 0.4))
			_q(ShotPieces.Piece.ROCK, p, 0.65, 0.65, Palette.BOSS_CRAG_ROCK, u * TAU * 2.0)
		Look.BOULDER:
			_streak(p, angle + PI, CELL * 0.3, CELL * 0.12, Color(Palette.PLASTER, 0.4))
			_q(ShotPieces.Piece.ROCK, p, 1.15, 1.15, Palette.BOSS_CRAG_ROCK, u * TAU * 1.5)
		Look.DOVE:
			# A soft wide streak that fades behind, a thinner one over it, and the dove at its head.
			_streak(p, angle + PI, CELL * 0.62, CELL * 0.2, Color(Palette.PLASTER, 0.28))
			_streak(p, angle + PI, CELL * 0.46, CELL * 0.11, Color(Palette.PLASTER, 0.55))
			var flap: float = 1.0 + 0.18 * sin(u * 40.0)
			_q(ShotPieces.Piece.DOVE, p, 0.62, 0.62 * flap, Color.WHITE, angle)
		Look.SPINE:
			_streak(p, angle + PI, CELL * 0.3, CELL * 0.07, Color(Palette.CREATURE_POP_SPINE, 0.6))
			_q(ShotPieces.Piece.THORN, p, 0.8, 0.8, Palette.CREATURE_POP_SPINE, angle)
		Look.KITE:
			_draw_ribbon(s, p, dir, u)
		Look.POUNCE, Look.POUNCE_SILVER:
			# A quick streak with a fur colored head: a soft wide band, a thinner one over it, a round head and a cream tip.
			var fur: Color = Palette.FOX_SILVER if s.look == Look.POUNCE_SILVER else Palette.FOX
			_streak(p, angle + PI, CELL * 0.55, CELL * 0.18, Color(fur, 0.3))
			_streak(p, angle + PI, CELL * 0.4, CELL * 0.1, Color(fur, 0.65))
			_bead(p, CELL * 0.075, fur)
			_bead(p - dir * CELL * 0.14, CELL * 0.032, Palette.PLASTER)
		Look.ACORN:
			_streak(p, angle + PI, CELL * 0.22, CELL * 0.05, Color(Palette.ACORN, 0.5))
			_q(ShotPieces.Piece.ACORN, p, 0.9, 0.9, Color.WHITE, u * TAU * 2.0)
		Look.DROP:
			_streak(p, angle + PI, CELL * 0.25, CELL * 0.07, Color(Palette.PLASTER, 0.4))
			_q(ShotPieces.Piece.ROCK, p, 0.65, 0.65, Palette.BOSS_CRAG_ROCK, u * TAU * 2.0)
		Look.SACK:
			_streak(p, angle + PI, CELL * 0.3, CELL * 0.11, Color(Palette.PLASTER, 0.4))
			_q(ShotPieces.Piece.ROCK, p, 1.0, 1.0, Palette.BOSS_CRAG_ROCK, u * TAU * 1.5)
		Look.NIP:
			_streak(p, angle + PI, CELL * 0.2, CELL * 0.04, Color(Palette.BONE, 0.6))
			_q(ShotPieces.Piece.THORN, p, 0.55, 0.55, Palette.BONE, angle)
		Look.GRAB:
			# A soft round palm with three round fingers ahead of it, and a pale trail.
			_streak(p, angle + PI, CELL * 0.3, CELL * 0.1, Color(Palette.FLOUR, 0.35))
			_bead(p, CELL * 0.08, Palette.FLOUR)
			for j: int in 3:
				_bead(p + dir.rotated((float(j) - 1.0) * 0.7) * CELL * 0.1, CELL * 0.04, Palette.FLOUR)
		Look.SKYROCKET:
			_draw_rocket(p, dir, u, 1.9, false)
		Look.BLOOM:
			_draw_rocket(p, dir, u, 1.4, true)
		_:
			_draw_rocket(p, dir, u, 1.2, false)


## The Bramble Cottage's pulse: a ring of thorns opens out from the cottage to its true reach. The
## thorns point inward, so the ring's outer edge is exactly where the sim stops.
func _draw_thorns(s: Shot, u: float) -> void:
	var e: float = 1.0 - (1.0 - u) * (1.0 - u)
	var r: float = s.radius * (0.2 + 0.8 * e)
	var fade: float = 1.0 - maxf(u - 0.6, 0.0) / 0.4
	var color: Color = Palette.HOLLY.lightened(0.3)
	_disc(s.from, r, Color(Palette.HOLLY, 0.2 * fade))
	_ring(s.from, r / RING_INK, Color(color, fade))
	var n: int = 14
	var len_k: float = minf(0.55, r * 0.5 / (ShotPieces.THORN_LENGTH * CELL))
	for j: int in n:
		var a: float = TAU * float(j) / float(n) + 0.5 * u
		_q(ShotPieces.Piece.THORN, s.from + Vector2.from_angle(a) * r / RING_INK, len_k, len_k, Color(color, fade), a + PI)


## The Snow Fort's line: a faint band as wide as the line the sim used, and one snowball rolling along
## it from the fort to the end, with a spray of snow behind it.
func _draw_snowball(s: Shot, p: Vector2, dir: Vector2, u: float) -> void:
	var angle: float = dir.angle()
	var length: float = s.from.distance_to(s.to)
	var half: float = s.radius
	var band_alpha: float = 0.2 * (1.0 - 0.5 * u)
	var width_k: float = half / (ShotPieces.DISC_R * CELL)
	_q(ShotPieces.Piece.DISC, s.from.lerp(s.to, 0.5), length / (2.0 * ShotPieces.DISC_R * CELL), width_k, Color(Palette.SNOW_WARM, band_alpha), angle)
	var ball: float = half * SNOW_FIT
	var k: float = ball / (ShotPieces.SNOW_R * CELL)
	_streak(p, angle + PI, CELL * 0.6, ball * 1.5, Color(Palette.SNOW_WARM, 0.45))
	for j: int in 3:
		var back: Vector2 = p - dir * (ball * (1.2 + 0.9 * float(j))) + Vector2(-dir.y, dir.x) * sin(u * 24.0 + float(j) * 2.0) * ball * 0.5
		_disc(back, ball * (0.4 - 0.08 * float(j)), Color(Palette.SNOW_WARM, 0.7 - 0.15 * float(j)))
	var fade: float = 1.0 - maxf(u - 0.85, 0.0) / 0.15
	_q(ShotPieces.Piece.SNOWBALL, p, k, k, Color(1, 1, 1, fade), (u * length) / maxf(ball, 1.0))


## The Moth Lantern's light: a soft beam from the lantern to the flyer, with a bright head.
func _draw_beam(s: Shot, p: Vector2, dir: Vector2, u: float) -> void:
	var angle: float = dir.angle()
	var length: float = s.from.distance_to(p)
	_streak(p, angle + PI, length, CELL * 0.16, Color(Palette.GLOW, 0.5))
	_streak(p, angle + PI, length, CELL * 0.055, Color(Palette.LANTERN_CORE, 0.95))
	_disc(p, CELL * 0.11, Color(Palette.GLOW, 0.8))
	_star(p, CELL * 0.1, false, u * TAU, Color(Palette.LANTERN_CORE, 1.0))


## The splash area of a lobbed shot, on the ground where it will land (the spot the sim hit): a dashed ring of the true
## splash radius that closes in a little and turns as the shot comes down.
func _draw_landing_mark(s: Shot, u: float) -> void:
	if s.radius <= 0.0:
		return
	var r: float = s.radius * (1.1 - 0.1 * u)
	var at: Vector2 = landing_mark_center(s)
	_disc(at, r, Color(Palette.SPARKLE, 0.1))
	_dashes(at, r, u * 1.5, Color(1, 1, 1, 0.95))


## Where the ground mark of a lobbed shot is centered: on the spot the sim hit, where the splash will
## be. It never slides with the picture of the shot (`s.to`), which follows the creature.
static func landing_mark_center(s: Shot) -> Vector2:
	return s.spot


## An arrow whose head is at `p`. The Giant Bow's is twice as long and thick. Speed streaks run
## behind it.
func _draw_arrow(p: Vector2, dir: Vector2, k: float) -> void:
	var angle: float = dir.angle()
	var tail: Vector2 = p - dir * CELL * 0.46 * k
	var side: Vector2 = Vector2(-dir.y, dir.x)
	for j: int in 2:
		var o: Vector2 = side * (float(j) * 2.0 - 1.0) * CELL * 0.055 * k
		_streak(tail + o, angle + PI, CELL * 0.3 * k, CELL * 0.03 * k, Color(Palette.SPARKLE, 0.6))
	_q(ShotPieces.Piece.ARROW, p, k, k, Color.WHITE, angle)


## A rocket whose head is at `p`, `big` times the normal size, with a flame and three puffs of
## smoke behind it.
func _draw_rocket(p: Vector2, dir: Vector2, u: float, big: float, honey: bool) -> void:
	var angle: float = dir.angle()
	for j: int in 3:
		var back: Vector2 = p - dir * CELL * (0.34 + 0.15 * float(j)) * big
		_puff(back, CELL * (0.05 + 0.02 * float(j)) * big, 0.8 - 0.22 * float(j))
	var tail: Vector2 = p - dir * CELL * 0.18 * big
	var flick: float = 0.8 + 0.2 * sin(u * 60.0)
	_q(ShotPieces.Piece.FLAME, tail, big * flick, big, Color.WHITE, angle)
	_q(ShotPieces.Piece.ROCKET_HONEY if honey else ShotPieces.Piece.ROCKET, p, big, big, Color.WHITE, angle)


## The Firefly Jar's bolt: a zigzag from the jar through each creature it hit, drawn as far as the
## bolt has come, with a bright head. After it arrives the whole bolt stays and fades. Each leg bends
## a little every segment, left and right in turn, and the bends shimmer a few times a second. Two
## bars to a segment (a glow and a core), at most SPARK_MAX_SEGMENTS segments a leg.
func _draw_spark(s: Shot, u: float) -> void:
	var total: float = 0.0
	for i: int in range(1, s.path.size()):
		total += s.path[i - 1].distance_to(s.path[i])
	if total < 1.0:
		return
	var fade: float = 1.0 - clampf((now - s.t1) / maxf(s.hold, 0.001), 0.0, 1.0)
	var reached: float = total * u
	var flicker: int = int(now * 24.0)
	var run: float = 0.0
	var head: Vector2 = s.path[0]
	for i: int in range(1, s.path.size()):
		var a: Vector2 = s.path[i - 1]
		var b: Vector2 = s.path[i]
		var length: float = a.distance_to(b)
		if length < 1.0:
			continue
		var shown: float = clampf((reached - run) / length, 0.0, 1.0)
		run += length
		if shown <= 0.0:
			break
		var side: Vector2 = Vector2(-(b - a).y, (b - a).x) / length
		var segments: int = clampi(roundi(length / (SPARK_SEGMENT * CELL)), 2, SPARK_MAX_SEGMENTS)
		var prev: Vector2 = a
		for j: int in range(1, segments + 1):
			var t: float = float(j) / float(segments)
			if t > shown + 0.0001 and float(j - 1) / float(segments) >= shown:
				break
			var bend: float = 0.0
			if j < segments:
				var wobble: float = 0.75 + 0.25 * sin(float(i * 7 + j * 3 + flicker * 5))
				bend = (SPARK_BEND * CELL * wobble) * (1.0 if j % 2 == 1 else -1.0)
			var at: Vector2 = a.lerp(b, minf(t, shown)) + side * bend * (1.0 if t <= shown else 0.0)
			_bar(prev, at, CELL * 0.12, Color(Palette.GLOW, 0.6 * fade))
			_bar(prev, at, CELL * 0.05, Color(Palette.LANTERN_CORE, fade))
			prev = at
		head = prev
	if u < 1.0:
		_star(head, CELL * 0.16, false, now * 14.0, Color(Palette.LANTERN_CORE, 1.0))
		_disc(head, CELL * 0.07, Color(Palette.GLOW, 0.8))


## A bite: a row of teeth drops from above and one rises from below, and they snap shut over the
## tower, then open and fade, with a flash where they meet. The teeth are the thorn piece, so they
## read by their points, not by color.
func _draw_bite(f: Flash, k: float) -> void:
	var close: float = clampf(k / 0.3, 0.0, 1.0)
	var gap: float = CELL * (0.4 - 0.3 * close * close)
	var open: float = maxf((k - 0.55) / 0.45, 0.0)
	var a: float = 1.0 - open
	gap += CELL * 0.1 * open
	for j: int in 3:
		var x: float = (float(j) - 1.0) * CELL * 0.13
		_q(ShotPieces.Piece.THORN, f.at + Vector2(x, -gap), 0.65, 0.65, Color(Palette.BONE, a), PI * 0.5)
		_q(ShotPieces.Piece.THORN, f.at + Vector2(x, gap), 0.65, 0.65, Color(Palette.BONE, a), -PI * 0.5)
	if k > 0.25 and k < 0.6:
		var tw: float = sin(PI * (k - 0.25) / 0.35)
		_star(f.at, CELL * 0.15 * tw, false, PI / 4.0, Color(Palette.SPARKLE, tw))


## The Tinker's hammer over a mended tower: a small hammer taps twice (down at 0.25 and 0.75 of its
## life) with a spark and four short rays at each tap. Its head is a block, so it reads without color.
func _draw_hammer(f: Flash, k: float) -> void:
	var a: float = 1.0 if k < 0.85 else 1.0 - (k - 0.85) / 0.15
	var tap: float = absf(cos(k * TAU))
	var swing: float = 1.25 - 2.1 * tap
	var pivot: Vector2 = f.at + Vector2(CELL * 0.02, -CELL * 0.1)
	var head: Vector2 = pivot + Vector2.from_angle(-PI * 0.5 + swing) * CELL * 0.3
	var side: Vector2 = Vector2.from_angle(-PI * 0.5 + swing + PI * 0.5) * CELL * 0.07
	_bar(pivot, head, CELL * 0.05, Color(Palette.WOOD, a))
	_bar(head - side, head + side, CELL * 0.11, Color(Palette.STONE_DARK, a))
	for hit: float in [0.25, 0.75]:
		var d: float = (k - hit) / 0.16
		if d < 0.0 or d > 1.0:
			continue
		var e: float = 1.0 - (1.0 - d) * (1.0 - d)
		_star(head, CELL * 0.16 * (1.0 - 0.4 * d), false, d * 0.8, Color(Palette.LANTERN_CORE, a * (1.0 - d)))
		for j: int in 4:
			var dir: Vector2 = Vector2.from_angle(-PI * 0.5 + (float(j) - 1.5) * 0.7)
			_bar(head + dir * CELL * (0.08 + 0.1 * e), head + dir * CELL * (0.14 + 0.2 * e), CELL * 0.03, Color(Palette.SPARKLE, a * (1.0 - d)))


## The Lighthouse's beam: a lens of light from the lamp to its creature, in three layers, and it grows with
## the build up. Its width goes from LIGHT_WIDTH_MIN to LIGHT_WIDTH_MAX cells, and the more it has built the more
## rays fan out beside it (two from a third up, four from two thirds), so the build up reads by shape and
## size and never only by brightness. It reaches the creature at once and fades over its hold.
func _draw_light(s: Shot, u: float) -> void:
	var length: float = s.from.distance_to(s.to)
	if length < 1.0:
		return
	var fade: float = 1.0 - clampf((now - s.t1) / maxf(s.hold, 0.001), 0.0, 1.0)
	var angle: float = (s.to - s.from).angle()
	var reach: float = length * clampf(u * 1.4, 0.0, 1.0)
	var width: float = light_width(s.power)
	var mid: Vector2 = s.from + Vector2.from_angle(angle) * reach * 0.5
	var along: float = reach / (2.0 * ShotPieces.DISC_R * CELL)
	var rays: int = 0 if s.power < 0.34 else (2 if s.power < 0.67 else 4)
	for j: int in rays:
		var turn: float = (float(j / 2) + 1.0) * 0.12 * (1.0 if j % 2 == 0 else -1.0)
		var ray_mid: Vector2 = s.from + Vector2.from_angle(angle + turn) * reach * 0.5
		_q(ShotPieces.Piece.DISC, ray_mid, along, width * 0.28 / (2.0 * ShotPieces.DISC_R * CELL), Color(Palette.LANTERN_CORE, 0.55 * fade), angle + turn)
	_q(ShotPieces.Piece.DISC, mid, along, width / (2.0 * ShotPieces.DISC_R * CELL), Color(Palette.GLOW, (0.55 + 0.25 * s.power) * fade), angle)
	_q(ShotPieces.Piece.DISC, mid, along, width * 0.55 / (2.0 * ShotPieces.DISC_R * CELL), Color(Palette.LANTERN_CORE, (0.75 + 0.2 * s.power) * fade), angle)
	_q(ShotPieces.Piece.DISC, mid, along, width * 0.2 / (2.0 * ShotPieces.DISC_R * CELL), Color(1, 1, 1, fade), angle)
	_disc(s.from, CELL * (0.1 + 0.12 * s.power), Color(Palette.GLOW, 0.8 * fade))


## A shower of crumbs from a hit Gingerbread House: round biscuit and icing crumbs and flat shards fly up
## and fall back, fading. The shards are splinters and the crumbs round, so the two never read as one thing.
func _draw_crumbs(f: Flash, k: float) -> void:
	var e: float = 1.0 - (1.0 - k) * (1.0 - k)
	var a: float = 1.0 - k * k
	var base: Vector2 = f.at + Vector2(0.0, -CELL * 0.12)
	var tints: Array[Color] = [Palette.GINGER, Palette.ICING, Palette.GINGER, Palette.GUMDROP_A, Palette.ICING, Palette.GUMDROP_B]
	for j: int in CRUMB_COUNT:
		var t: float = float(j) / float(CRUMB_COUNT - 1)
		var dir: Vector2 = Vector2.from_angle(lerpf(-PI * 0.9, -PI * 0.1, t))
		var speed: float = CELL * (0.3 + 0.16 * float(j % 3))
		var pos: Vector2 = base + dir * speed * e + Vector2(0.0, CELL * 0.55 * k * k)
		var col: Color = Color(tints[j % tints.size()], a)
		if j % 3 == 2:
			_q(ShotPieces.Piece.CHIP, pos, 0.32, 0.32, col, float(j) + k * 6.0)
		else:
			_bead(pos, CELL * (0.03 + 0.012 * float(j % 2)), col)
	if k < 0.4:
		_puff(base, CELL * (0.1 + 0.12 * k), 0.5 * (1.0 - k / 0.4))


## The star of a thorn hit: eight thorns of candy cane (cream and red in turn) open outward round the
## creature and spin a little, with a bright eight point core. It is quick and small, so the creature stays
## in view.
func _draw_thorn_star(f: Flash, k: float) -> void:
	var e: float = 1.0 - (1.0 - k) * (1.0 - k)
	var a: float = 1.0 if k < 0.55 else 1.0 - (k - 0.55) / 0.45
	var r: float = CELL * (0.1 + 0.16 * e)
	for j: int in STAR_THORNS:
		var ang: float = TAU * float(j) / float(STAR_THORNS) + k * 1.2
		var col: Color = Palette.CANE if j % 2 == 0 else Palette.HEART
		_q(ShotPieces.Piece.THORN, f.at + Vector2.from_angle(ang) * r * 0.55, 0.5, 0.5, Color(col, a), ang)
	_star(f.at, CELL * 0.15 * (1.0 - 0.4 * k), true, k * 1.5, Color(Palette.CANE, a))
	_disc(f.at, CELL * 0.05, Color(Palette.HEART, a))
