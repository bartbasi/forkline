# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name SceneryArt
extends RefCounted
## The scenery of each region's ground (docs/art/EXPANSION_LOOK.md 3), one
## ground cell at a time. Internal to src/theme/ and its tests, like InkPen:
## other areas call MapArt.draw_ground().
##
## The rules for every region: tall things (trees, bushes, walls, stones,
## ponds) only on cells with no road beside them; near roads only small, flat
## things, so creatures stay easy to see. No buildings: only towers are
## buildings. Nothing glows cool, and nothing looks like a creature's eye or
## sparkle. No moons, stars or lanterns in regions 2 to 4, and no mist in the
## fen. Water is dark with short ripple arcs, never chevrons.


## Draws the scenery of the ground cell centered on `center`. `h` is the
## cell's fixed hash, which picks the piece and its place. `near_road`: a
## road is beside the cell.
static func draw(pen: InkPen, center: Vector2, cell: float, h: int, near_road: bool, ground: StringName) -> void:
	pen.begin(center, cell / 100.0)
	var kind: int = h % 10
	var big: bool = not near_road and kind < 5
	match ground:
		&"millbrook":
			if big and kind < 2:
				_millpond(pen, h)
			elif big and kind < 4:
				_poplar(pen, Vector2(float(h % 9) - 4.0, 30), 0.7)
			elif big:
				_clump(pen, Palette.MILLBROOK_POPLAR, Palette.MILLBROOK_POPLAR_LIGHT)
			else:
				_small_things(pen, h, near_road, [Palette.MILLBROOK_KINGCUP, Palette.MILLBROOK_MEADOWSWEET, Palette.PLASTER], Palette.MILLBROOK_GROUND_DARK)
		&"willow_fen":
			if big and kind < 2:
				_willow(pen, Vector2(float(h % 9) - 4.0, 30), 0.72)
			elif big and kind < 4:
				_peat_pool(pen, h)
			elif big:
				_reeds(pen, Vector2(0, 26), 1.0)
			else:
				_small_things(pen, h, near_road, [Palette.FEN_MARIGOLD, Palette.FEN_LILY_FLOWER], Palette.FEN_GROUND_DARK)
		&"moonspire_keep":
			if big and kind < 2:
				_wall(pen, h)
			elif big and kind < 4:
				_yew(pen, Vector2(float(h % 9) - 4.0, 28), 0.7)
			elif big:
				_clump(pen, Palette.KEEP_YEW, Palette.KEEP_YEW_LIGHT)
				for k: int in 4:
					var hk: int = (h >> (k * 3)) & 63
					pen.detail_circle(Vector2(float(hk % 8) - 3.5, float(hk / 8) - 4.0) * 4.0 + Vector2(0, 8), 3.0, Palette.KEEP_ROSE)
			else:
				_flagstones(pen, h, near_road)
		&"hollow_lanes":
			if big and kind < 3:
				_hedge(pen, h)
			elif big:
				_round_tree(pen, Vector2(float(h % 9) - 4.0, 28), 0.66, Palette.LANES_HEDGE, Palette.LANES_HEDGE_LIGHT)
			else:
				_small_things(pen, h, near_road, [Palette.LANES_BLOSSOM, Palette.LANES_PRIMROSE, Palette.LANES_HAW], Palette.LANES_GROUND_DARK)
		&"russet_orchards":
			if big and kind < 3:
				_round_tree(pen, Vector2(float(h % 9) - 4.0, 28), 0.66, Palette.ORCHARD_CANOPY_DARK, Palette.ORCHARD_CANOPY)
				for k: int in 4:
					var hk: int = (h >> (k * 3)) & 63
					pen.detail_circle(Vector2(float(hk % 8) - 3.5, float(hk / 8) - 7.5) * 5.0, 3.2, Palette.ORCHARD_APPLE)
			elif big:
				_hay_bale(pen)
			else:
				_small_things(pen, h, near_road, [Palette.ORCHARD_LEAF_RUSSET, Palette.ORCHARD_LEAF_AMBER, Palette.ORCHARD_APPLE], Palette.ORCHARD_GROUND_DARK)
		&"frostpine_ridge":
			if big and kind < 3:
				_snow_pine(pen, Vector2(float(h % 9) - 4.0, 30), 0.7)
			elif big:
				pen.shadow(Vector2(0, 20), 24.0)
				pen.poly(PackedVector2Array([Vector2(-22, 18), Vector2(-14, -4), Vector2(6, -10), Vector2(22, 4), Vector2(20, 18)]), Palette.FROST_ROCK)
				pen.poly(PackedVector2Array([Vector2(-15, -2), Vector2(6, -11), Vector2(18, 0), Vector2(4, -2)]), Palette.FROST_SNOW_CAP, false)
			else:
				# Low drifts.
				for k: int in (1 if near_road else 3):
					var hk: int = (h >> (k * 3)) & 63
					var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
					pen.detail_poly(InkPen.arc_pts(p, 16.0, 5.0, PI, TAU, 10), Color(Palette.FROST_GROUND_LIGHT, 0.9))
		&"starglen":
			if big and kind < 2:
				_standing_stone(pen)
			elif big:
				for p: Vector3 in [Vector3(-12, 16, 10), Vector3(8, 10, 13), Vector3(20, 22, 8)]:
					_toadstool(pen, Vector2(p.x, p.y), p.z)
			else:
				for k: int in (1 if near_road else 3):
					var hk: int = (h >> (k * 3)) & 63
					var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
					if k % 2 == 0:
						for d: Vector2 in [Vector2(-5, -8), Vector2(0, -10), Vector2(5, -8)]:
							pen.detail(p, p + d, 2.0, Palette.GLEN_FERN)
					else:
						pen.detail_circle(p, 2.0, Palette.GLEN_MOTE)
				if not near_road:
					# A small warm mote: a dot, never a four point sparkle.
					var m: Vector2 = Vector2(float(h % 30) - 15.0, -20)
					pen.glow(m, 6.0, Palette.GLEN_MOTE, 0.8)
					pen.detail_circle(m, 1.8, Palette.GLEN_MOTE)
		&"copper_gorge":
			if big and kind < 2:
				_crags(pen, h)
			elif big and kind < 4:
				_fern_fan(pen, Vector2(float(h % 9) - 4.0, 26), 1.0)
			elif big:
				_fern_fan(pen, Vector2(-14, 22), 0.7)
				_fern_fan(pen, Vector2(16, 28), 0.6)
			else:
				_gorge_bits(pen, h, near_road)
		&"saltwind_heights":
			if big and kind < 3:
				_gorse(pen, h)
			elif big and kind == 3:
				_thrift(pen, Vector2(-14, 22), h)
				_thrift(pen, Vector2(15, 28), h >> 3)
			elif big:
				_slate_slabs(pen, h)
			else:
				_wind_grass(pen, h, near_road)
		&"heatherfold":
			if big and kind < 2:
				_birches(pen, h)
			elif big and kind < 4:
				_heather_mound(pen, h)
			elif big:
				_peat_stack(pen, h)
			else:
				_moor_bits(pen, h, near_road)
		&"fairmeadow":
			if big and kind < 2:
				_sunflowers(pen, h)
			elif big and kind < 4:
				_marigolds(pen, Vector2(float(h % 7) - 3.0, 26), h, 1.0)
			elif big:
				_marigolds(pen, Vector2(-12, 24), h, 0.7)
				_straw(pen, h >> 5, true)
			else:
				_straw(pen, h, near_road)
		&"tenfords":
			if big and kind < 2:
				_pollards(pen, h)
			elif big and kind < 4:
				_pool(pen, h)
			elif big:
				_irises(pen, Vector2(float(h % 9) - 4.0, 28), h)
			else:
				_ford_bits(pen, h, near_road)
		&"breezy_downs":
			if big and kind < 2:
				_hawthorn(pen, h)
			elif big and kind < 4:
				_cowslips(pen, Vector2(float(h % 9) - 4.0, 28), h, 1.0)
			elif big:
				_cowslips(pen, Vector2(-16, 24), h, 0.75)
				_cowslips(pen, Vector2(16, 30), h >> 3, 0.6)
			else:
				_downs_bits(pen, h, near_road)
		&"blossomvale":
			if big and kind < 2:
				_blossom_trees(pen, h)
			elif big and kind < 4:
				_primroses(pen, Vector2(float(h % 9) - 4.0, 26), h, 1.0)
				_petal_drift(pen, Vector2(float(h % 5) - 2.0, 34), h >> 4, 5)
			elif big:
				_primroses(pen, Vector2(-16, 22), h, 0.75)
				_primroses(pen, Vector2(16, 30), h >> 3, 0.6)
			else:
				_vale_bits(pen, h, near_road)
		&"dawnreach":
			if big and kind < 3:
				_stooks(pen, h)
			elif big:
				_poppies(pen, Vector2(float(h % 9) - 4.0, 28), h, 1.0)
				if kind == 4:
					_dawn_bits(pen, h >> 6, true)
			else:
				_dawn_bits(pen, h, near_road)
		_:
			if Palette.PLAIN_GROUNDS.has(ground):
				_plain(pen, h, near_road, kind, ground)
			else:
				_lantern_hill(pen, h, near_road, kind)


# Lantern Hill, as it has always been.

static func _lantern_hill(pen: InkPen, h: int, near_road: bool, kind: int) -> void:
	if not near_road and kind < 3:
		_tree(pen, Vector2(float(h % 9) - 4.0, 28), 0.62 + float(h % 3) * 0.06, kind == 0)
	elif not near_road and kind < 5:
		_clump(pen, Palette.TREE_DARK, Palette.TREE)
	else:
		# Flowers and tufts only near roads, so creatures stay easy to see.
		var n: int = 2 if near_road else 4
		var petals: Array[Color] = [Palette.PLASTER, Palette.SPARKLE_LILAC, Palette.HONEY, Palette.HEART]
		for k: int in n:
			var hk: int = (h >> (k * 3)) & 63
			var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
			if k % 2 == 0:
				pen.detail(p, p + Vector2(-4, -7), 2.0, Palette.MEADOW_DARK)
				pen.detail(p, p + Vector2(0, -9), 2.0, Palette.MEADOW_DARK)
				pen.detail(p, p + Vector2(4, -7), 2.0, Palette.MEADOW_DARK)
			else:
				pen.detail_circle(p, 3.2, petals[(h + k) % petals.size()])
				pen.detail_circle(p, 1.3, Palette.LANTERN)


## The provisional scenery of regions 9 to 16 (Palette.PLAIN_GROUNDS): round
## trees and bushes in the ground's own dark and light, and tufts with cream
## flowers near the roads. Step E{r}.0 replaces it with the region's own.
static func _plain(pen: InkPen, h: int, near_road: bool, kind: int, ground: StringName) -> void:
	var dark: Color = Palette.ground_color(ground, "GROUND_DARK").darkened(0.2)
	var light: Color = Palette.ground_color(ground, "GROUND_LIGHT")
	if not near_road and kind < 3:
		_round_tree(pen, Vector2(float(h % 9) - 4.0, 28), 0.62 + float(h % 3) * 0.05, dark, light)
	elif not near_road and kind < 5:
		_clump(pen, dark, light)
	else:
		_small_things(pen, h, near_road, [Palette.PLASTER, Palette.HONEY], Palette.ground_color(ground, "GROUND_DARK"))


static func _tree(pen: InkPen, foot: Vector2, k: float, pine: bool) -> void:
	if pine:
		pen.shadow(foot, 22.0 * k)
		pen.box(foot.x - 4 * k, foot.y - 12 * k, foot.x + 4 * k, foot.y, Palette.TIMBER)
		pen.poly(PackedVector2Array([foot + Vector2(-24, -10) * k, foot + Vector2(24, -10) * k, foot + Vector2(0, -46) * k]), Palette.TREE_DARK)
		pen.poly(PackedVector2Array([foot + Vector2(-18, -34) * k, foot + Vector2(18, -34) * k, foot + Vector2(0, -72) * k]), Palette.TREE)
	else:
		_round_tree(pen, foot, k, Palette.TREE_DARK, Palette.TREE)


## Two round bushes side by side.
static func _clump(pen: InkPen, dark: Color, light: Color) -> void:
	pen.shadow(Vector2(0, 24), 22.0)
	pen.circle(Vector2(-9, 14), 14.0, dark)
	pen.circle(Vector2(9, 12), 15.0, light)


static func _round_tree(pen: InkPen, foot: Vector2, k: float, dark: Color, light: Color) -> void:
	pen.shadow(foot, 22.0 * k)
	pen.box(foot.x - 5 * k, foot.y - 26 * k, foot.x + 5 * k, foot.y, Palette.TIMBER)
	pen.circle(foot + Vector2(-13, -36) * k, 17.0 * k, dark)
	pen.circle(foot + Vector2(13, -38) * k, 17.0 * k, dark)
	pen.circle(foot + Vector2(0, -52) * k, 20.0 * k, light)


## Tufts of grass and small flowers.
static func _small_things(pen: InkPen, h: int, near_road: bool, petals: Array[Color], grass: Color) -> void:
	var n: int = 2 if near_road else 4
	for k: int in n:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
		if k % 2 == 0:
			for d: Vector2 in [Vector2(-4, -7), Vector2(0, -9), Vector2(4, -7)]:
				pen.detail(p, p + d, 2.0, grass)
		else:
			pen.detail_circle(p, 3.2, petals[(h + k) % petals.size()])


# 2 Millbrook.

## A millpond inside one ground cell: a dark pool in a darker grass bank, two
## ripple arcs (never dots, so nothing looks like an eye) and kingcups.
static func _millpond(pen: InkPen, h: int) -> void:
	var c: Vector2 = Vector2(float(h % 7) - 3.0, 6)
	pen.ellipse(c, 42.0, 26.0, Palette.MILLBROOK_GROUND_DARK, false)
	pen.ellipse(c, 36.0, 20.0, Palette.MILLBROOK_WATER)
	pen.detail_path(InkPen.arc_pts(c + Vector2(-8, -2), 14.0, 4.0, PI * 1.15, PI * 1.85, 8), 2.0, Palette.MILLBROOK_RIPPLE)
	pen.detail_path(InkPen.arc_pts(c + Vector2(12, 8), 10.0, 3.0, PI * 1.15, PI * 1.85, 8), 2.0, Palette.MILLBROOK_RIPPLE)
	for p: Vector2 in [Vector2(-34, -10), Vector2(-30, 14), Vector2(32, 16)]:
		pen.detail_circle(c + p, 3.4, Palette.MILLBROOK_KINGCUP)


## A tall, narrow poplar: one feathery spindle, unlike the round trees and the
## layered pines.
static func _poplar(pen: InkPen, foot: Vector2, k: float) -> void:
	pen.shadow(foot, 16.0 * k)
	pen.box(foot.x - 4 * k, foot.y - 14 * k, foot.x + 4 * k, foot.y, Palette.TIMBER)
	var crown: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		var a: float = TAU * float(i) / 24.0
		var wob: float = 1.0 if i % 2 == 0 else 0.9
		crown.append(foot + Vector2(cos(a) * 17.0 * wob, -52.0 + sin(a) * 44.0 * wob) * k)
	pen.poly(crown, Palette.MILLBROOK_POPLAR)
	pen.detail_poly(InkPen.ellipse_pts(foot + Vector2(-5, -60) * k, 7.0 * k, 28.0 * k, 12), Palette.MILLBROOK_POPLAR_LIGHT)


# 3 Willow Fen.

## A weeping willow: a trunk under a round crown, with long fronds hanging
## past the crown on both sides nearly to the ground. Open strands, not a solid
## dome, so it never reads as a bell.
static func _willow(pen: InkPen, foot: Vector2, k: float) -> void:
	pen.shadow(foot, 26.0 * k)
	pen.box(foot.x - 5 * k, foot.y - 40 * k, foot.x + 5 * k, foot.y, Palette.TIMBER)
	pen.circle(foot + Vector2(-14, -50) * k, 16.0 * k, Palette.FEN_WILLOW_DARK)
	pen.circle(foot + Vector2(14, -50) * k, 16.0 * k, Palette.FEN_WILLOW_DARK)
	pen.circle(foot + Vector2(0, -60) * k, 18.0 * k, Palette.FEN_WILLOW_DARK)
	for x: float in [-30.0, -22.0, 22.0, 30.0, -8.0, 8.0]:
		var top: Vector2 = foot + Vector2(x * 0.8, -50) * k
		var tip: Vector2 = foot + Vector2(x * 1.1, -10.0 + absf(x) * 0.2) * k
		pen.stroke(top, tip, 3.6 * k, Palette.FEN_WILLOW)
	pen.detail_poly(InkPen.ellipse_pts(foot + Vector2(-6, -66) * k, 12.0 * k, 6.0 * k, 12), Palette.FEN_WILLOW)


## A dark peat pool with lily pads and a few reeds at its back.
static func _peat_pool(pen: InkPen, h: int) -> void:
	var c: Vector2 = Vector2(float(h % 7) - 3.0, 10)
	_reeds(pen, c + Vector2(18, -8), 0.6)
	pen.ellipse(c, 38.0, 20.0, Palette.FEN_PEAT)
	for p: Vector3 in [Vector3(-14, 2, 7), Vector3(8, 6, 6), Vector3(-2, -8, 5)]:
		var pc: Vector2 = c + Vector2(p.x, p.y)
		var pad: PackedVector2Array = InkPen.arc_pts(pc, p.z, p.z * 0.6, 0.5, TAU - 0.1, 10)
		pad.append(pc)
		pen.detail_poly(pad, Palette.FEN_LILY)
	pen.detail_circle(c + Vector2(-14, 0), 2.6, Palette.FEN_LILY_FLOWER)


## A clump of reeds: thin stems and cattail heads.
static func _reeds(pen: InkPen, foot: Vector2, k: float) -> void:
	for i: int in 6:
		var x: float = (float(i) - 2.5) * 6.0
		var top: Vector2 = foot + Vector2(x * 1.4, -46.0 - float((i * 7) % 3) * 8.0) * k
		pen.detail(foot + Vector2(x, 0) * k, top, 2.4 * k, Palette.FEN_REED)
		if i % 2 == 1:
			pen.detail_poly(InkPen.ellipse_pts(top + Vector2(0, 10) * k, 3.4 * k, 8.0 * k, 10), Palette.FEN_REED_HEAD)


# 4 Moonspire Keep.

## A low, broken length of old wall with ivy. The top slopes where it broke:
## no merlons, which belong to the Longbow Loft and the Snow Fort.
static func _wall(pen: InkPen, h: int) -> void:
	var flip: float = 1.0 if h % 2 == 0 else -1.0
	pen.shadow(Vector2(0, 22), 36.0)
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(-34, 20), Vector2(-34, -6), Vector2(-12, -6), Vector2(-4, -2), Vector2(8, 4), Vector2(20, 2), Vector2(34, 10), Vector2(34, 20)])
	for i: int in pts.size():
		pts[i] = Vector2(pts[i].x * flip, pts[i].y)
	pen.poly(pts, Palette.STONE)
	for y: float in [4.0, 12.0]:
		pen.detail(Vector2(-31 * flip, y), Vector2(30 * flip, y), 1.4, Palette.STONE_DARK)
	for p: Vector2 in [Vector2(-22, -6), Vector2(-4, 4), Vector2(14, 12), Vector2(-14, 12)]:
		pen.detail(Vector2(p.x * flip, p.y), Vector2(p.x * flip, p.y + 8.0), 1.4, Palette.STONE_DARK)
	for p: Vector3 in [Vector3(-30, -4, 7), Vector3(-24, 4, 6), Vector3(-30, 12, 6), Vector3(-18, -4, 4)]:
		pen.detail_circle(Vector2(p.x * flip, p.y), p.z, Palette.KEEP_IVY)


## A clipped yew: a smooth cone with a round tip.
static func _yew(pen: InkPen, foot: Vector2, k: float) -> void:
	pen.shadow(foot, 18.0 * k)
	var cone: PackedVector2Array = PackedVector2Array([foot + Vector2(-20, -4) * k])
	cone.append_array(InkPen.arc_pts(foot + Vector2(0, -66) * k, 6.0 * k, 6.0 * k, PI, TAU, 6))
	cone.append(foot + Vector2(20, -4) * k)
	pen.poly(cone, Palette.KEEP_YEW)
	pen.detail_poly(PackedVector2Array([foot + Vector2(-14, -10) * k, foot + Vector2(-3, -62) * k, foot + Vector2(-4, -12) * k]), Palette.KEEP_YEW_LIGHT)


## Old flagstones set flat in the turf, with a few rose petals and tufts.
static func _flagstones(pen: InkPen, h: int, near_road: bool) -> void:
	for k: int in (1 if near_road else 2):
		var hk: int = (h >> (k * 4)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 8.0
		var w: float = 9.0 + float(hk % 3) * 3.0
		pen.detail_poly(PackedVector2Array([p + Vector2(-w, -6), p + Vector2(w - 2, -7), p + Vector2(w, 6), p + Vector2(-w + 2, 7)]), Palette.KEEP_FLAG)
	_small_things(pen, h >> 5, near_road, [Palette.KEEP_ROSE, Palette.PLASTER], Palette.KEEP_GROUND_DARK)


# 5 Hollow Lanes.

## A hedge clump with blackberries and red haws.
static func _hedge(pen: InkPen, h: int) -> void:
	pen.shadow(Vector2(0, 26), 34.0)
	for p: Vector3 in [Vector3(-16, 8, 18), Vector3(16, 6, 19), Vector3(0, -8, 22)]:
		pen.circle(Vector2(p.x, p.y), p.z, Palette.LANES_HEDGE if p.y > 0.0 else Palette.LANES_HEDGE_LIGHT)
	for k: int in 5:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 4.5) * 5.0
		pen.detail_circle(p, 3.0, Palette.LANES_BERRY if k % 2 == 0 else Palette.LANES_HAW)


# 6 Russet Orchards.

## A round hay bale seen from the side, its rolled end to the left.
static func _hay_bale(pen: InkPen) -> void:
	pen.shadow(Vector2(0, 24), 24.0)
	pen.box(-20, -4, 20, 22, Palette.ORCHARD_HAY)
	pen.ellipse(Vector2(-20, 9), 7.0, 13.0, Palette.ORCHARD_HAY_DARK)
	pen.detail_path(_closed(InkPen.ellipse_pts(Vector2(-20, 9), 3.5, 7.0, 10)), 1.4, Palette.ORCHARD_HAY)
	pen.detail(Vector2(-8, -4), Vector2(-8, 22), 1.4, Palette.ORCHARD_HAY_DARK)
	pen.detail(Vector2(8, -4), Vector2(8, 22), 1.4, Palette.ORCHARD_HAY_DARK)


# 7 Frostpine Ridge.

static func _snow_pine(pen: InkPen, foot: Vector2, k: float) -> void:
	pen.shadow(foot, 22.0 * k)
	pen.box(foot.x - 4 * k, foot.y - 12 * k, foot.x + 4 * k, foot.y, Palette.TIMBER)
	pen.poly(PackedVector2Array([foot + Vector2(-26, -10) * k, foot + Vector2(26, -10) * k, foot + Vector2(0, -50) * k]), Palette.FROST_PINE)
	pen.poly(PackedVector2Array([foot + Vector2(-19, -36) * k, foot + Vector2(19, -36) * k, foot + Vector2(0, -78) * k]), Palette.FROST_PINE_LIGHT)
	pen.poly(PackedVector2Array([foot + Vector2(-9, -60) * k, foot + Vector2(9, -60) * k, foot + Vector2(0, -78) * k]), Palette.FROST_SNOW_CAP, false)
	pen.detail_poly(PackedVector2Array([foot + Vector2(-20, -11) * k, foot + Vector2(-6, -19) * k, foot + Vector2(8, -14) * k,
		foot + Vector2(22, -11) * k, foot + Vector2(6, -12) * k, foot + Vector2(-6, -13) * k]), Palette.FROST_SNOW_CAP)


# 8 Starglen.

## A tall standing stone with moss at its foot.
static func _standing_stone(pen: InkPen) -> void:
	pen.shadow(Vector2(0, 28), 18.0)
	pen.poly(PackedVector2Array([Vector2(-13, 28), Vector2(-15, -10), Vector2(-6, -36), Vector2(8, -32), Vector2(14, -6), Vector2(13, 28)]), Palette.GLEN_STONE)
	pen.detail_poly(PackedVector2Array([Vector2(-13, 28), Vector2(-14, 8), Vector2(0, 14), Vector2(13, 6), Vector2(13, 28)]), Palette.GLEN_STONE_MOSS)
	pen.detail_path(PackedVector2Array([Vector2(-4, -20), Vector2(2, -12), Vector2(-3, -4)]), 1.6, Palette.STONE_DARK)


## A toadstool that glows warm peach, never cool.
static func _toadstool(pen: InkPen, foot: Vector2, r: float) -> void:
	pen.glow(foot + Vector2(0, -r), r * 2.2, Palette.GLEN_CAP_GLOW, 0.8)
	pen.box(foot.x - r * 0.25, foot.y - r * 0.9, foot.x + r * 0.25, foot.y, Palette.GLEN_STEM)
	pen.poly(InkPen.arc_pts(foot + Vector2(0, -r * 0.8), r, r * 0.75, PI, TAU, 12), Palette.GLEN_CAP)
	pen.detail_circle(foot + Vector2(-r * 0.3, -r * 1.15), r * 0.15, Palette.GLEN_CAP_GLOW)


# 9 Copper Gorge.

## Split rock crags: two angular slabs leaning together and a small one at
## their foot. No bands and no cap, so they never read as a Lighthouse, and
## no flat pale oval, so never as a build spot.
static func _crags(pen: InkPen, h: int) -> void:
	var flip: float = 1.0 if h % 2 == 0 else -1.0
	pen.shadow(Vector2(0, 28), 34.0)
	var slabs: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-28, 28), Vector2(-8, 28), Vector2(6, -40), Vector2(-6, -44)]),
		PackedVector2Array([Vector2(2, 28), Vector2(26, 28), Vector2(8, -26), Vector2(-4, -22)]),
		PackedVector2Array([Vector2(20, 28), Vector2(36, 28), Vector2(32, 10), Vector2(22, 6)]),
	]
	for slab: PackedVector2Array in slabs:
		var pts: PackedVector2Array = PackedVector2Array()
		for p: Vector2 in slab:
			pts.append(Vector2(p.x * flip, p.y))
		pen.poly(pts, Palette.COPPER_ROCK)
		# The shaded face: the slab's right half, darker.
		pen.detail_poly(PackedVector2Array([(pts[0] + pts[1]) * 0.5 + Vector2(0, -2), pts[1] + Vector2(-2.0 * flip, -2), pts[2] + Vector2(-1.0 * flip, 3), (pts[2] + pts[3]) * 0.5 + Vector2(0, 4)]), Palette.COPPER_ROCK_SHADE)
	pen.detail_path(PackedVector2Array([Vector2(-16 * flip, 14), Vector2(-12 * flip, 2), Vector2(-14 * flip, -10)]), 1.6, Palette.COPPER_GROUND_DARK)
	pen.detail_path(PackedVector2Array([Vector2(12 * flip, 20), Vector2(9 * flip, 8)]), 1.6, Palette.COPPER_GROUND_DARK)


## A fan of fern fronds rising from one root, bright against the rust.
static func _fern_fan(pen: InkPen, foot: Vector2, k: float) -> void:
	pen.shadow(foot, 20.0 * k)
	for i: int in 5:
		var a: float = deg_to_rad(-158.0 + 34.0 * float(i))
		var length: float = (26.0 if i == 2 else 22.0) * k
		var tip: Vector2 = foot + Vector2(cos(a), sin(a)) * length
		var n: Vector2 = Vector2(-sin(a), cos(a)) * 5.0 * k
		var mid: Vector2 = (foot + tip) * 0.5
		pen.poly(PackedVector2Array([foot, mid + n, tip, mid - n]), Palette.COPPER_FERN)
		pen.detail(foot, tip, 1.2, Palette.COPPER_FERN_DARK)


## Rust chips and fern tufts: small, flat, no outline.
static func _gorge_bits(pen: InkPen, h: int, near_road: bool) -> void:
	var n: int = 2 if near_road else 4
	for k: int in n:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
		if k % 2 == 0:
			for d: Vector2 in [Vector2(-5, -6), Vector2(-1, -9), Vector2(3, -8), Vector2(6, -5)]:
				pen.detail(p, p + d, 2.0, Palette.COPPER_TUFT)
		else:
			pen.detail_poly(PackedVector2Array([p + Vector2(-4, 2), p + Vector2(0, -3), p + Vector2(4, 1), p + Vector2(1, 3)]), Palette.COPPER_CHIP)


# 10 Saltwind Heights.

## A gorse cushion bent by the wind: low and wide, its windward left side
## long and smooth, its crown pushed to the right where it drops steeply. A
## bumpy top, yellow flowers and a darker lee side. Never taller than a third
## of a cell, so nothing in the region reads as tall (against Copper Gorge's
## crags, EXPANSION2_LOOK.md 11.3).
static func _gorse(pen: InkPen, h: int) -> void:
	var x0: float = float(h % 7) - 3.0
	pen.shadow(Vector2(x0 + 2.0, 28), 36.0)
	var top: PackedVector2Array = PackedVector2Array()
	for i: int in 17:
		var t: float = float(i) / 16.0
		var x: float = lerpf(-36.0, 34.0, t)
		# A long rise to the crown at t 0.75, then a short steep drop.
		var rise: float = sin(t / 0.75 * PI * 0.5) if t < 0.75 else cos((t - 0.75) / 0.25 * PI * 0.5)
		var bump: float = 2.0 if i % 2 == 1 else 0.0
		top.append(Vector2(x0 + x, 28.0 - 24.0 * rise - bump * rise))
	pen.poly(top, Palette.SALTWIND_GORSE)
	pen.detail_poly(PackedVector2Array([Vector2(x0 + 16, 26), Vector2(x0 + 24, 8), Vector2(x0 + 31, 18), Vector2(x0 + 32, 26)]), Palette.SALTWIND_GORSE_SHADE)
	for k: int in 6:
		var hk: int = (h >> (k * 2)) & 15
		var p: Vector2 = Vector2(x0 - 24.0 + float(k) * 9.0 + float(hk % 4), 22.0 - float(k) * 2.6 - float(hk / 4) * 1.5)
		pen.detail_circle(p, 2.6, Palette.SALTWIND_GORSE_FLOWER)


## A thrift cushion: a small round tuft with pink flower heads on short
## stems, all leaning with the wind.
static func _thrift(pen: InkPen, foot: Vector2, h: int) -> void:
	pen.shadow(foot + Vector2(0, 2), 14.0)
	pen.poly(InkPen.arc_pts(foot, 14.0, 8.0, PI, TAU, 10), Palette.SALTWIND_THRIFT_LEAF)
	for k: int in 3:
		var base: Vector2 = foot + Vector2(-7.0 + 7.0 * float(k), -6.0)
		var tip: Vector2 = base + Vector2(3.0 + float((h >> k) & 1), -9.0 + float(k % 2) * 2.0)
		pen.detail(base, tip, 1.4, Palette.SALTWIND_GORSE_SHADE)
		pen.detail_circle(tip, 3.4, Palette.SALTWIND_THRIFT)


## Flat slate slabs lying in the turf: angular plates with a crack, never an
## oval (spots are ovals) and never with a dark front face (hilltops have one).
static func _slate_slabs(pen: InkPen, h: int) -> void:
	var flip: float = 1.0 if h % 2 == 0 else -1.0
	for slab: PackedVector2Array in [
			PackedVector2Array([Vector2(-30, 14), Vector2(-4, 10), Vector2(2, 20), Vector2(-26, 24)]),
			PackedVector2Array([Vector2(6, 22), Vector2(28, 18), Vector2(34, 28), Vector2(10, 31)])]:
		var pts: PackedVector2Array = PackedVector2Array()
		for p: Vector2 in slab:
			pts.append(Vector2(p.x * flip, p.y))
		if flip < 0.0:
			pts.reverse()
		pen.poly(pts, Palette.SALTWIND_SLATE)
	pen.detail_path(PackedVector2Array([Vector2(-18 * flip, 12), Vector2(-14 * flip, 17), Vector2(-17 * flip, 22)]), 1.4, Palette.SALTWIND_GROUND_DARK)
	pen.detail(Vector2(16 * flip, 21), Vector2(20 * flip, 29), 1.4, Palette.SALTWIND_GROUND_DARK)
	_wind_grass(pen, h >> 4, true)


## Grass streaks bent by the wind: long low strokes that rise and lie over
## to the right, and now and then a thrift head. Small and flat, so they may
## stand beside a road.
static func _wind_grass(pen: InkPen, h: int, near_road: bool) -> void:
	var n: int = 1 if near_road else 3
	for k: int in n:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 4.5, float(hk / 8) - 3.5) * 9.0
		for d: Vector2 in [Vector2(0, 0), Vector2(3, 4)]:
			pen.detail_path(PackedVector2Array([p + d, p + d + Vector2(4, -4), p + d + Vector2(11, -6), p + d + Vector2(17, -5)]), 1.8, Palette.SALTWIND_GRASS)
		if k == 1:
			pen.detail_circle(p + Vector2(-2, 5), 2.8, Palette.SALTWIND_THRIFT)


# 11 Heatherfold.

## Two or three thin white birches with dark dashes, each with a small airy
## crown of separate leaf tufts, never one round crown: straight lines and
## gaps, against Blossomvale's round blossom trees (EXPANSION2_LOOK.md 11.3).
## A thin pale trunk, never a thick bark log, so no birch reads as a
## Woodpecker Post.
static func _birches(pen: InkPen, h: int) -> void:
	var trees: Array[Vector3] = [Vector3(-14, 30, 68), Vector3(10, 26, 56)]
	if h % 3 == 0:
		trees.append(Vector3(27, 31, 40))
	pen.shadow(Vector2(0, 30), 30.0)
	for i: int in trees.size():
		var t: Vector3 = trees[i]
		var lean: float = 3.0 if i % 2 == 0 else -2.5
		var foot: Vector2 = Vector2(t.x, t.y)
		var top: Vector2 = foot + Vector2(lean, -t.z)
		pen.poly(PackedVector2Array([foot + Vector2(-3, 0), foot + Vector2(3, 0), top + Vector2(1.5, 0), top + Vector2(-1.5, 0)]), Palette.HEATHER_BIRCH)
		for k: int in 5:
			var f: float = 0.15 + 0.15 * float(k)
			var p: Vector2 = foot.lerp(top, f)
			var w: float = 1.5 + float((h >> (k + i)) & 1)
			pen.detail(p + Vector2(-w, 0), p + Vector2(w * 0.6, 0), 1.6, Palette.HEATHER_BIRCH_DASH)
		# The crown: small hanging tufts on short twigs up the top half of the
		# trunk, left and right in turn, and one at the tip. Spread out, so it
		# never reads as one round crown or as a palm's fan.
		for k: int in 6:
			var side: float = -1.0 if (k + i) % 2 == 0 else 1.0
			var from: Vector2 = foot.lerp(top, 0.48 + 0.09 * float(k))
			var reach: float = (7.0 + float((h >> (k + 2 * i)) & 3) * 1.5) * (0.6 + t.z / 150.0)
			var at: Vector2 = from + Vector2(side * reach, -2.0 - float(k % 2) * 2.0)
			pen.detail(from, at, 1.2, Palette.HEATHER_BIRCH_DASH)
			pen.ellipse(at + Vector2(0, 2.5), 3.6, 4.8, Palette.HEATHER_BIRCH_LEAF if k % 2 == 0 else Palette.HEATHER_BIRCH_LEAF_DARK, false)
		pen.ellipse(top + Vector2(0, -2), 3.2, 4.2, Palette.HEATHER_BIRCH_LEAF, false)


## A low, wide heather mound: a bumpy dome much wider than tall, its lee side
## shaded, flower dots along its top.
static func _heather_mound(pen: InkPen, h: int) -> void:
	var c: Vector2 = Vector2(float(h % 7) - 3.0, 28)
	pen.shadow(c + Vector2(0, 1), 36.0)
	var top: PackedVector2Array = PackedVector2Array()
	for i: int in 21:
		var a: float = PI + PI * float(i) / 20.0
		var bump: float = 2.0 if i % 2 == 1 and i > 0 and i < 20 else 0.0
		top.append(c + Vector2(cos(a) * 34.0, sin(a) * (15.0 + bump)))
	pen.poly(top, Palette.HEATHER_MOUND)
	pen.detail_poly(PackedVector2Array([c + Vector2(10, -1), c + Vector2(24, -8), c + Vector2(32, -2), c + Vector2(31, 0)]), Palette.HEATHER_MOUND_SHADE)
	for k: int in 7:
		var hk: int = (h >> k) & 3
		var x: float = -26.0 + float(k) * 8.5 + float(hk)
		var y: float = -sqrt(maxf(0.0, 1.0 - (x / 34.0) * (x / 34.0))) * 12.0 + float(hk % 2) * 3.0
		pen.detail_circle(c + Vector2(x, y), 2.3, Palette.HEATHER_FLOWER)


## A stack of cut peat drying on the moor: three bricks, then two, then one,
## their cut ends lighter. Square edges, never an oval.
static func _peat_stack(pen: InkPen, h: int) -> void:
	var flip: float = 1.0 if h % 2 == 0 else -1.0
	var x0: float = 4.0 * flip
	pen.shadow(Vector2(x0, 28), 26.0)
	for row: Vector2 in [Vector2(3, 28), Vector2(2, 20), Vector2(1, 12)]:
		var n: int = int(row.x)
		for k: int in n:
			var x: float = x0 + (float(k) - float(n - 1) * 0.5) * 13.0
			pen.box(x - 6.0, row.y - 8.0, x + 6.0, row.y, Palette.HEATHER_PEAT)
			pen.detail_poly(PackedVector2Array([Vector2(x - 5, row.y - 7), Vector2(x - 1, row.y - 7), Vector2(x - 1, row.y - 1), Vector2(x - 5, row.y - 1)]), Palette.HEATHER_PEAT_CUT)
	_moor_bits(pen, h >> 4, true)


## Moor grass tufts and heather chips: small, flat, no outline, so they may
## stand beside a road.
static func _moor_bits(pen: InkPen, h: int, near_road: bool) -> void:
	var n: int = 2 if near_road else 4
	for k: int in n:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
		if k % 2 == 0:
			for d: Vector2 in [Vector2(-4, -7), Vector2(-1, -10), Vector2(3, -8)]:
				pen.detail(p, p + d, 1.8, Palette.HEATHER_GRASS)
		else:
			for d: Vector2 in [Vector2(0, 0), Vector2(4, -2), Vector2(2, 3)]:
				pen.detail_circle(p + d, 1.9, Palette.HEATHER_FLOWER)


# 12 Fairmeadow. The fair itself (bunting, tents, lanterns, the well, the
# clock) stays off the map: no red triangle, no stripe, no light and no
# building, so nothing reads as a tier pennant or a tower
# (EXPANSION2_LOOK.md 11.2).

## A clump of three sunflowers on tall stems of different heights, a leaf or
## two on each, their heads turned this way and that. Each head is a ring of
## pointed petals round a seed disc, drawn as a tilted oval, so it never
## reads as a creature's round eye.
static func _sunflowers(pen: InkPen, h: int) -> void:
	var x0: float = float(h % 7) - 3.0
	pen.shadow(Vector2(x0, 30), 26.0)
	var stems: Array[Vector4] = [Vector4(-14, 52, -0.25, 9.5), Vector4(4, 62, 0.15, 11.0), Vector4(18, 42, 0.35, 8.5)]
	for i: int in stems.size():
		var st: Vector4 = stems[i]
		var foot: Vector2 = Vector2(x0 + st.x, 30)
		var top: Vector2 = foot + Vector2(st.z * 14.0, -st.y)
		pen.stroke(foot, top, 2.4, Palette.FAIR_LEAF)
		var mid: Vector2 = foot.lerp(top, 0.45)
		var side: float = 1.0 if (i + h) % 2 == 0 else -1.0
		pen.poly(PackedVector2Array([mid, mid + Vector2(7.0 * side, -7), mid + Vector2(14.0 * side, -3), mid + Vector2(7.0 * side, 1)]), Palette.FAIR_LEAF)
		_sunflower_head(pen, top, st.w, st.z)


## One sunflower head centered on `c`, `r` units tall, turned by `turn`.
static func _sunflower_head(pen: InkPen, c: Vector2, r: float, turn: float) -> void:
	var squeeze: float = 0.78
	var petals: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		var a: float = TAU * float(i) / 24.0
		var k: float = 1.0 if i % 2 == 0 else 0.68
		petals.append(c + Vector2(cos(a) * r * k * squeeze, sin(a) * r * k).rotated(turn))
	pen.poly(petals, Palette.FAIR_SUNFLOWER)
	var disc: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in InkPen.ellipse_pts(Vector2.ZERO, r * 0.45 * squeeze, r * 0.45, 14):
		disc.append(c + p.rotated(turn))
	pen.detail_poly(disc, Palette.FAIR_SUNFLOWER_SEED)


## A low marigold patch: a cushion of dark leaves, wider than tall, with
## ruffled orange flower heads along its top.
static func _marigolds(pen: InkPen, c: Vector2, h: int, k: float) -> void:
	pen.shadow(c + Vector2(0, 2), 26.0 * k)
	var top: PackedVector2Array = PackedVector2Array()
	for i: int in 17:
		var a: float = PI + PI * float(i) / 16.0
		var bump: float = 2.0 if i % 2 == 1 else 0.0
		top.append(c + Vector2(cos(a) * 26.0, sin(a) * (11.0 + bump)) * k)
	pen.poly(top, Palette.FAIR_MARIGOLD_LEAF)
	for j: int in 5:
		var hj: int = (h >> (j * 2)) & 3
		var x: float = -18.0 + float(j) * 9.0 + float(hj)
		var y: float = -sqrt(maxf(0.0, 1.0 - (x / 26.0) * (x / 26.0))) * 8.0 + float(hj % 2) * 2.0
		pen.detail_poly(_ruffle(c + Vector2(x, y) * k, 4.6 * k), Palette.FAIR_MARIGOLD)


## A ruffled round flower head `r` units across each way.
static func _ruffle(c: Vector2, r: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 12:
		var a: float = TAU * float(i) / 12.0
		pts.append(c + Vector2(cos(a), sin(a)) * r * (1.0 if i % 2 == 0 else 0.75))
	return pts


## Straw flecks from the fair's carts: short pale strokes lying every way,
## and now and then a fallen marigold petal. Small and flat, so they may lie
## beside a road.
static func _straw(pen: InkPen, h: int, near_road: bool) -> void:
	var n: int = 2 if near_road else 4
	for k: int in n:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
		for d: Vector2 in [Vector2(-5, -2), Vector2(1, -5), Vector2(6, 1)]:
			var a: float = float((hk + int(d.x)) % 5) * 0.6
			pen.detail(p + d, p + d + Vector2(cos(a), sin(a)) * 6.0, 1.8, Palette.FAIR_STRAW)
		if k == 1 and not near_road:
			pen.detail_circle(p + Vector2(0, 6), 2.2, Palette.FAIR_MARIGOLD)


# 13 Tenfords. Switches, sword leaves and water, never a round crown, so it
# stays apart from Blossomvale for a deuteranope (EXPANSION2_LOOK.md 11.3).
# Water never touches a road: pools stand only on cells with no road beside
# them, so the only water on a road is a stepping stone tile.

## One or two pollarded willows: a short thick trunk with a knobbly head, and
## from the head a broom of thin upright switches fanning out. Unlike Willow
## Fen's weeping willows, nothing hangs and there is no crown.
static func _pollards(pen: InkPen, h: int) -> void:
	var trees: Array[Vector3] = [Vector3(float(h % 7) - 3.0, 30, 1.0)]
	if h % 3 == 0:
		trees = [Vector3(-16, 30, 0.85), Vector3(17, 26, 0.7)]
	pen.shadow(Vector2(0, 30), 30.0)
	for t: Vector3 in trees:
		var foot: Vector2 = Vector2(t.x, t.y)
		var k: float = t.z
		var head: Vector2 = foot + Vector2(0, -28) * k
		for i: int in 9:
			var a: float = deg_to_rad(-34.0 + 8.5 * float(i))
			var length: float = (40.0 + float((h >> i) & 3) * 2.0 - absf(float(i) - 4.0) * 2.5) * k
			var tip: Vector2 = head + Vector2(sin(a), -cos(a)) * length
			pen.stroke(head + Vector2(sin(a), 0) * 4.0 * k, tip, 2.2 * k, Palette.TENFORDS_SWITCH if i % 2 == 0 else Palette.TENFORDS_SWITCH_DARK)
		pen.poly(PackedVector2Array([foot + Vector2(-6, 0) * k, foot + Vector2(6, 0) * k, head + Vector2(5, 2) * k, head + Vector2(-5, 2) * k]), Palette.TENFORDS_POLLARD)
		pen.ellipse(head, 9.5 * k, 4.5 * k, Palette.TENFORDS_POLLARD)
		pen.detail_path(PackedVector2Array([foot + Vector2(-2, -4) * k, foot + Vector2(1, -12) * k, foot + Vector2(-1, -18) * k]), 1.4, Palette.TENFORDS_GROUND_DARK)


## A small round pool within the cell: a reedy bank, much wider than tall,
## dark water inside it, two pale ripple arcs and a few reeds at one end.
## No stones in it, so it never reads as a stepping stone tile.
static func _pool(pen: InkPen, h: int) -> void:
	var c: Vector2 = Vector2(float(h % 7) - 3.0, 14)
	var flip: float = 1.0 if h % 2 == 0 else -1.0
	pen.ellipse(c, 34.0, 14.0, Palette.TENFORDS_IRIS_LEAF)
	pen.ellipse(c + Vector2(0, 1), 28.0, 9.5, Palette.STREAM, false)
	pen.detail_path(InkPen.arc_pts(c + Vector2(-8.0 * flip, 0), 10.0, 3.0, PI * 1.15, PI * 1.85, 8), 1.8, Palette.RIPPLE)
	pen.detail_path(InkPen.arc_pts(c + Vector2(9.0 * flip, 4), 7.0, 2.2, PI * 1.15, PI * 1.85, 6), 1.6, Palette.RIPPLE)
	for i: int in 3:
		var x: float = (26.0 + float(i) * 3.0) * flip
		pen.detail(c + Vector2(x, 2), c + Vector2(x + 2.0 * flip, -14.0 - float(i % 2) * 5.0), 1.8, Palette.TENFORDS_SWITCH_DARK)


## A clump of flag iris: upright sword leaves of different heights, each far
## taller than wide, and two or three yellow flowers on stems above them.
static func _irises(pen: InkPen, foot: Vector2, h: int) -> void:
	pen.shadow(foot + Vector2(0, 2), 20.0)
	for i: int in 6:
		var x: float = foot.x + (float(i) - 2.5) * 5.0
		var height: float = 28.0 + float((h >> i) & 3) * 3.0 - absf(float(i) - 2.5) * 2.0
		var lean: float = (float(i) - 2.5) * 2.2
		pen.poly(PackedVector2Array([Vector2(x - 2.2, foot.y), Vector2(x + 2.2, foot.y), Vector2(x + lean + 1.0, foot.y - height * 0.6),
			Vector2(x + lean * 1.4, foot.y - height), Vector2(x + lean - 1.0, foot.y - height * 0.6)]), Palette.TENFORDS_IRIS_LEAF)
	for j: int in 2 + h % 2:
		var x: float = foot.x - 7.0 + 8.0 * float(j)
		var top: Vector2 = Vector2(x + float(j) - 1.0, foot.y - 36.0 - float((h >> (j + 3)) & 3) * 2.0)
		pen.detail(Vector2(x, foot.y - 10.0), top, 1.6, Palette.TENFORDS_SWITCH_DARK)
		_iris_flower(pen, top)


## One flag iris flower centered on `c`: three drooping yellow petals and a
## small upright one, a few units across. No outline.
static func _iris_flower(pen: InkPen, c: Vector2) -> void:
	pen.detail_poly(PackedVector2Array([c + Vector2(-1.5, 0), c + Vector2(0, -6), c + Vector2(1.5, 0)]), Palette.TENFORDS_IRIS)
	for side: float in [-1.0, 1.0]:
		pen.detail_poly(PackedVector2Array([c, c + Vector2(4.5 * side, -1), c + Vector2(5.5 * side, 3), c + Vector2(2.0 * side, 3)]), Palette.TENFORDS_IRIS)
	pen.detail_poly(PackedVector2Array([c + Vector2(-1.8, 0), c + Vector2(1.8, 0), c + Vector2(1, 5), c + Vector2(-1, 5)]), Palette.TENFORDS_IRIS)


## Leaf tufts and iris tips: small, flat, no outline, so they may stand
## beside a road.
static func _ford_bits(pen: InkPen, h: int, near_road: bool) -> void:
	var n: int = 2 if near_road else 4
	for k: int in n:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
		if k % 2 == 0:
			for d: Vector2 in [Vector2(-3, -8), Vector2(0, -11), Vector2(3, -8)]:
				pen.detail(p, p + d, 1.8, Palette.TENFORDS_TUFT)
		else:
			pen.detail(p, p + Vector2(1, -9), 1.8, Palette.TENFORDS_IRIS_LEAF)
			pen.detail_poly(PackedVector2Array([p + Vector2(-1, -9), p + Vector2(1, -14), p + Vector2(3, -9), p + Vector2(1, -7)]), Palette.TENFORDS_IRIS)


# 14 Breezy Downs. The wind blows from the left, as on Saltwind Heights: every
# hawthorn leans right and streams its crown to the right. No pale chalk
# patch (spots are pale ovals), no sheep (Puffballs) and no blue flower.

## A hawthorn shaped by the wind: its trunk leaning hard downwind, and its
## crown a long, flat mass streaming off to the right of the trunk's top,
## clipped short on the windward side, with May blossom along its top. The
## crown never sits level on the trunk, which would read as a toadstool.
static func _hawthorn(pen: InkPen, h: int) -> void:
	var foot: Vector2 = Vector2(-32.0 + float(h % 4), 30)
	var top: Vector2 = foot + Vector2(26, -34)
	pen.shadow(Vector2(foot.x + 30.0, 30), 30.0)
	pen.poly(PackedVector2Array([foot + Vector2(-6, 0), foot + Vector2(6, 0), top + Vector2(3, 1), top + Vector2(-3, -1)]), Palette.DOWNS_THORN_TRUNK)
	pen.stroke(foot.lerp(top, 0.55), top + Vector2(18, 4), 2.4, Palette.DOWNS_THORN_TRUNK)
	# The crown: a leafy top edge in small lobes, rising from the clipped
	# windward end to a low peak and running long and flat downwind, over a
	# ragged underside.
	var upper: Array[Vector2] = [Vector2(-8, 0), Vector2(-6, -7), Vector2(1, -13), Vector2(12, -17), Vector2(25, -16), Vector2(36, -12),
		Vector2(44, -7), Vector2(48, -3)]
	var lower: Array[Vector2] = [Vector2(48, -3), Vector2(41, 1), Vector2(30, 3), Vector2(18, 4), Vector2(5, 5), Vector2(-5, 3)]
	var crown: PackedVector2Array = PackedVector2Array()
	for edge: int in 2:
		var pts: Array[Vector2] = upper if edge == 0 else lower
		var lobe: float = 3.0 if edge == 0 else 1.5
		for i: int in pts.size() - 1:
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var out: Vector2 = Vector2(b.y - a.y, a.x - b.x).normalized()
			var jitter: float = float((h >> (i + edge * 8)) & 1) * 0.6
			crown.append(top + a)
			crown.append(top + a.lerp(b, 0.5) + out * (lobe + jitter))
	pen.poly(crown, Palette.DOWNS_HAWTHORN)
	pen.detail_poly(PackedVector2Array([top + Vector2(-4, 1), top + Vector2(16, 0), top + Vector2(32, -2), top + Vector2(42, -4), top + Vector2(40, -1),
		top + Vector2(29, 1), top + Vector2(16, 3), top + Vector2(2, 4)]), Palette.DOWNS_HAWTHORN_SHADE)
	for k: int in 6:
		var x: float = -2.0 + 7.5 * float(k) + float((h >> (k + 2)) & 3)
		var y: float = -12.0 + absf(x - 13.0) * 0.24 + float((h >> k) & 1) * 3.0
		pen.detail_circle(top + Vector2(x, y), 1.8, Palette.DOWNS_MAY)


## A cowslip cluster: a low rosette of crinkled leaves and a few stems, each
## bending right under a nodding head of small yellow bells.
static func _cowslips(pen: InkPen, foot: Vector2, h: int, k: float) -> void:
	pen.shadow(foot + Vector2(0, 2), 18.0 * k)
	for leaf: Vector3 in [Vector3(-1, -0.25, 15), Vector3(1, -0.2, 16), Vector3(-0.5, -0.8, 11), Vector3(0.6, -0.9, 12)]:
		var dir: Vector2 = Vector2(leaf.x, leaf.y).normalized()
		var n: Vector2 = Vector2(-dir.y, dir.x)
		var tip: Vector2 = foot + dir * leaf.z * k
		var mid: Vector2 = foot.lerp(tip, 0.5)
		pen.poly(PackedVector2Array([foot, mid + n * 3.6 * k, tip, mid - n * 3.6 * k]), Palette.DOWNS_COWSLIP_LEAF)
	for j: int in 2 + h % 2:
		var base: Vector2 = foot + Vector2(-5.0 + 5.0 * float(j), -4.0) * k
		var head: Vector2 = base + Vector2(4.0 + float((h >> j) & 3), -22.0 - float((h >> (j + 2)) & 3) * 2.0) * k
		pen.detail_path(PackedVector2Array([base, base.lerp(head, 0.6) + Vector2(-1.5, 0) * k, head]), 1.6, Palette.DOWNS_COWSLIP_LEAF)
		for bell: Vector2 in [Vector2(-2, 1), Vector2(2, 0), Vector2(1, 3.5), Vector2(4.5, 2.5)]:
			var p: Vector2 = head + bell * k
			pen.detail_poly(PackedVector2Array([p, p + Vector2(1.6, 1.2) * k, p + Vector2(1.2, 4.5) * k, p + Vector2(-1.2, 4.5) * k, p + Vector2(-1.6, 1.2) * k]), Palette.DOWNS_COWSLIP)


## Turf combed by the wind: tufts whose blades all lie over to the right, a
## long low streak behind each, and now and then a cowslip head. Small and
## flat, no outline, so they may stand beside a road.
static func _downs_bits(pen: InkPen, h: int, near_road: bool) -> void:
	var n: int = 1 if near_road else 3
	for k: int in n:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 4.0, float(hk / 8) - 3.5) * 9.0
		for d: Vector2 in [Vector2(5, -7), Vector2(9, -5), Vector2(12, -2)]:
			pen.detail(p, p + d, 1.8, Palette.DOWNS_GRASS)
		pen.detail(p + Vector2(-12, 1), p + Vector2(-2, 1), 1.4, Palette.DOWNS_GRASS)
		if k == 1:
			for bell: Vector2 in [Vector2(-3, -6), Vector2(-1, -4)]:
				pen.detail_circle(p + bell, 1.6, Palette.DOWNS_COWSLIP)


# 15 Blossomvale. Round blossom crowns on short upright trunks, which no
# other region of 9 to 16 has: Heatherfold's birches are thin lines,
# Tenfords' pollards are brooms of switches and Breezy Downs' hawthorns lean
# with flat crowns. The light blossom and fallen petals are small dots only,
# so nothing pale and flat reads as a build spot, and no dot has a dark
# center, so nothing reads as an eye.

## One blossom tree, or two smaller ones side by side: a short upright trunk
## forking into the crown, a round scalloped crown with a darker lower edge
## and light blossom dots, and a few petals falling beside the trunk.
static func _blossom_trees(pen: InkPen, h: int) -> void:
	var trees: Array[Vector3] = [Vector3(float(h % 9) - 4.0, 32, 1.0)]
	if h % 3 == 0:
		trees = [Vector3(-20, 32, 0.68), Vector3(19, 28, 0.6)]
	pen.shadow(Vector2(0, 32), 30.0)
	for t: Vector3 in trees:
		var foot: Vector2 = Vector2(t.x, t.y)
		var k: float = t.z
		var fork: Vector2 = foot + Vector2(0, -24) * k
		pen.poly(PackedVector2Array([foot + Vector2(-5, 0) * k, foot + Vector2(5, 0) * k, fork + Vector2(3.5, 0) * k, fork + Vector2(-3.5, 0) * k]), Palette.BLOSSOM_TRUNK)
		pen.stroke(fork, fork + Vector2(-9, -12) * k, 2.6 * k, Palette.BLOSSOM_TRUNK)
		pen.stroke(fork, fork + Vector2(8, -14) * k, 2.6 * k, Palette.BLOSSOM_TRUNK)
		var c: Vector2 = foot + Vector2(0, -48) * k
		pen.poly(_round_crown(c, 25.0 * k, 23.0 * k, 9), Palette.BLOSSOM_TREE)
		pen.detail_poly(InkPen.arc_pts(c + Vector2(0, 5) * k, 21.0 * k, 15.0 * k, PI * 0.12, PI * 0.88, 10), Palette.BLOSSOM_TREE_SHADE)
		for j: int in 7:
			var hj: int = (h >> j) & 7
			var a: float = TAU * float(j) / 7.0 + float(hj) * 0.2
			var d: float = (6.0 + float(hj) * 1.8) * k
			pen.detail_circle(c + Vector2(cos(a) * d, sin(a) * d * 0.8 - 4.0 * k), 1.9 * k + 0.4, Palette.BLOSSOM_TREE_LIGHT)
		for j: int in 3:
			var p: Vector2 = foot + Vector2(-16.0 + 15.0 * float(j) + float((h >> (j + 4)) & 3), -10.0 - float((h >> (j + 1)) & 7) * 1.5) * k
			_petal(pen, p, 0.4 + 0.9 * float(j), Palette.BLOSSOM_TREE_LIGHT if j % 2 == 0 else Palette.BLOSSOM_TREE)


## A round crown with `bumps` soft scallops round its edge, `rx` and `ry`
## units across at the scallops' tips.
static func _round_crown(c: Vector2, rx: float, ry: float, bumps: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var n: int = bumps * 6
	for i: int in n:
		var a: float = TAU * float(i) / float(n)
		var k: float = 0.9 + 0.1 * absf(sin(a * float(bumps) * 0.5))
		pts.append(c + Vector2(cos(a) * rx * k, sin(a) * ry * k))
	return pts


## A low cushion of primrose leaves, much wider than tall, with leaf veins
## and a loose cluster of pale yellow flowers of different sizes on top,
## each a round dot with no center, never two alike side by side, so no
## pair reads as eyes.
static func _primroses(pen: InkPen, foot: Vector2, h: int, k: float) -> void:
	pen.shadow(foot + Vector2(0, 2), 20.0 * k)
	var cushion: PackedVector2Array = PackedVector2Array()
	for i: int in 31:
		var a: float = PI + PI * float(i) / 30.0
		var lobe: float = 1.0 + 0.12 * absf(sin(a * 5.0))
		cushion.append(foot + Vector2(cos(a) * 19.0, sin(a) * 10.0 * lobe) * k)
	pen.poly(cushion, Palette.BLOSSOM_LEAF)
	for x: float in [-9.0, 0.0, 9.0]:
		pen.detail(foot + Vector2(x * 0.4, -1) * k, foot + Vector2(x, -7.5 + absf(x) * 0.2) * k, 1.2, Palette.BLOSSOM_LEAF.darkened(0.25))
	var flowers: Array[Vector3] = [Vector3(-9, -7, 2.6), Vector3(-3, -11, 2.0), Vector3(2, -8, 2.8), Vector3(8, -10, 2.2), Vector3(11, -6, 1.8), Vector3(-5, -5, 1.7)]
	for j: int in 4 + h % 3:
		var f: Vector3 = flowers[j]
		pen.detail_circle(foot + Vector2(f.x, f.y) * k, f.z * maxf(k, 0.8), Palette.BLOSSOM_PRIMROSE)


## A low drift of `n` fallen petals lying close together on the grass.
static func _petal_drift(pen: InkPen, c: Vector2, h: int, n: int) -> void:
	for j: int in n:
		var hj: int = (h >> (j * 2)) & 15
		var p: Vector2 = c + Vector2(-16.0 + 8.0 * float(j) + float(hj % 4), float(hj / 4) - 1.5)
		_petal(pen, p, float(hj) * 0.4, Palette.BLOSSOM_TREE_LIGHT if j % 2 == 0 else Palette.BLOSSOM_TREE)


## One small petal at `c`, turned by `turn`: a little teardrop, no outline.
static func _petal(pen: InkPen, c: Vector2, turn: float, col: Color) -> void:
	var d: Vector2 = Vector2(cos(turn), sin(turn))
	var n: Vector2 = Vector2(-d.y, d.x)
	pen.detail_poly(PackedVector2Array([c - d * 2.2, c + n * 1.3, c + d * 2.0, c - n * 1.3]), col)


## Grass tufts and fallen petals: small, flat, no outline, so they may lie
## beside a road.
static func _vale_bits(pen: InkPen, h: int, near_road: bool) -> void:
	var n: int = 2 if near_road else 4
	for k: int in n:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
		if k % 2 == 0:
			for d: Vector2 in [Vector2(-3, -8), Vector2(0, -10), Vector2(3, -8)]:
				pen.detail(p, p + d, 1.8, Palette.BLOSSOM_GRASS)
		else:
			_petal(pen, p, float(hk) * 0.3, Palette.BLOSSOM_TREE_LIGHT)
			_petal(pen, p + Vector2(5, 2), float(hk) * 0.5 + 1.0, Palette.BLOSSOM_TREE)


# 16 Dawnreach. The dawn gold of the longest night is in the fields: pairs
# of hay stooks, poppies and gold tipped grass. No tree of any kind, so
# nothing reads as the Treehouse's oak (EXPANSION2_LOOK.md 11.2). A stook is
# a tall sheaf tied at the waist, never a cone or a tent, so it is not a
# triangle and not Russet Orchards' round bale.

## A pair of hay stooks standing side by side, of different heights, each
## leaning a little.
static func _stooks(pen: InkPen, h: int) -> void:
	var x0: float = float(h % 9) - 4.0
	pen.shadow(Vector2(x0, 32), 28.0)
	for k: int in 2:
		var foot: Vector2 = Vector2(x0 - 12.0 + 24.0 * float(k), 32.0 - 3.0 * float(k))
		var tall: float = 46.0 - 6.0 * float(k) + float((h >> (k * 2)) & 3) * 2.0
		var lean: float = (-2.0 if k == 0 else 2.5) + float((h >> 5) & 1)
		_stook(pen, foot, tall, lean)


## One stook with its foot center at `foot`, `tall` units tall, its top
## leaning `lean` units: a flared foot, a waist tied with a band, and a bushy
## head of ears with gold tips.
static func _stook(pen: InkPen, foot: Vector2, tall: float, lean: float) -> void:
	var shape: Array[Vector2] = [Vector2(-10, 0), Vector2(-5, -0.42), Vector2(-8.5, -0.72), Vector2(-9.5, -0.82), Vector2(-6.5, -0.94),
		Vector2(-3, -0.9), Vector2(0, -1.0), Vector2(3, -0.9), Vector2(6.5, -0.94), Vector2(9.5, -0.82), Vector2(8.5, -0.72),
		Vector2(5, -0.42), Vector2(10, 0)]
	var pts: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in shape:
		pts.append(foot + Vector2(p.x - lean * p.y, p.y * tall))
	pen.poly(pts, Palette.DAWN_STOOK)
	for x: float in [-6.0, -2.0, 2.0, 6.0]:
		var a: Vector2 = foot + Vector2(x, -2)
		var b: Vector2 = foot + Vector2(x * 0.45 + lean * 0.4, -0.4 * tall)
		pen.detail(a, b, 1.0, Palette.DAWN_STOOK_SHADE)
		pen.detail(b + Vector2(0, -0.08 * tall), foot + Vector2(x * 0.9 + lean * 0.75, -0.76 * tall), 1.0, Palette.DAWN_STOOK_SHADE)
	var waist: Vector2 = foot + Vector2(lean * 0.42, -0.42 * tall)
	pen.detail(waist + Vector2(-5.5, 0), waist + Vector2(5.5, 0), 2.6, Palette.DAWN_STOOK_BAND)
	for x: float in [-6.0, -3.0, 0.0, 3.0, 6.0]:
		var tip: Vector2 = foot + Vector2(x + lean, -0.93 * tall + absf(x) * 0.6)
		pen.detail(tip + Vector2(0, 3), tip, 1.4, Palette.DAWN_GRASS_TIP)


## A low patch of poppies: a feathery clump of leaves much wider than tall,
## and red cups on thin stems rising over it, a bud or two nodding. No dark
## centers, so no head reads as an eye.
static func _poppies(pen: InkPen, foot: Vector2, h: int, k: float) -> void:
	pen.shadow(foot + Vector2(0, 2), 24.0 * k)
	var clump: PackedVector2Array = PackedVector2Array()
	for i: int in 25:
		var a: float = PI + PI * float(i) / 24.0
		var frill: float = 1.0 + (0.22 if i % 2 == 1 else 0.0)
		clump.append(foot + Vector2(cos(a) * 22.0, sin(a) * 7.0 * frill) * k)
	pen.poly(clump, Palette.DAWN_POPPY_LEAF)
	var heads: Array[Vector3] = [Vector3(-14, -15, 0.2), Vector3(-5, -20, -0.1), Vector3(5, -17, 0.15), Vector3(14, -13, -0.2), Vector3(-1, -12, 0.0)]
	for j: int in 3 + h % 3:
		var head: Vector3 = heads[j]
		var top: Vector2 = foot + Vector2(head.x, head.y) * k
		pen.detail(foot + Vector2(head.x * 0.7, -4) * k, top + Vector2(0, 2), 1.2, Palette.DAWN_POPPY_LEAF.darkened(0.2))
		pen.detail_poly(_poppy_cup(top, 3.6 * maxf(k, 0.8), head.z), Palette.DAWN_POPPY)
	var bud: Vector2 = foot + Vector2(19, -9) * k
	pen.detail(foot + Vector2(15, -4) * k, bud, 1.2, Palette.DAWN_POPPY_LEAF.darkened(0.2))
	pen.detail_circle(bud + Vector2(1.2, 1.2), 1.7, Palette.DAWN_POPPY)


## One poppy cup centered on `c`, `r` units across each way, tilted by
## `turn`: a round bowl with a rim of two petal tips.
static func _poppy_cup(c: Vector2, r: float, turn: float) -> PackedVector2Array:
	var pts: PackedVector2Array = InkPen.arc_pts(Vector2.ZERO, r, r * 0.85, 0.0, PI, 8)
	pts.append(Vector2(-r * 0.5, -r * 0.55))
	pts.append(Vector2(0, -r * 0.1))
	pts.append(Vector2(r * 0.5, -r * 0.55))
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in pts:
		out.append(c + p.rotated(turn))
	return out


## Grass tufts whose blade tips catch the first light, gold, and now and
## then a fallen poppy petal. Small and flat, no outline, so they may stand
## beside a road.
static func _dawn_bits(pen: InkPen, h: int, near_road: bool) -> void:
	var n: int = 2 if near_road else 4
	for k: int in n:
		var hk: int = (h >> (k * 3)) & 63
		var p: Vector2 = Vector2(float(hk % 8) - 3.5, float(hk / 8) - 3.5) * 9.0
		for d: Vector2 in [Vector2(-3, -8), Vector2(0, -10), Vector2(3, -8)]:
			pen.detail(p, p + d, 1.6, Palette.DAWN_GRASS)
			pen.detail(p + d * 0.75, p + d, 1.8, Palette.DAWN_GRASS_TIP)
		if k == 1 and not near_road:
			pen.detail_poly(_poppy_cup(p + Vector2(7, 2), 2.0, 1.2), Palette.DAWN_POPPY)


static func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out: PackedVector2Array = pts.duplicate()
	out.append(pts[0])
	return out
