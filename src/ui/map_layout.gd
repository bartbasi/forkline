# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapLayout
extends RefCounted
## Where everything sits on the campaign map. A pure function of the number of levels in each
## region and the width, so any number of regions fits and a test can check it without a
## screen. The road climbs: region 1 is at the bottom, the last region at the top. In each
## region the levels run along rows, and the rows snake: left to right, then right to left,
## and so on across the whole map, so the road never jumps from one side to the other. The
## number of columns follows the width: 3 on a phone, 6 on a wide window.
##
## Inside a region, from the bottom: its sign (head), then its rows of levels.

## A level's touch area: the disc, the Next or Saved tag above it and the stars under it.
const NODE_W: float = 190.0
const NODE_H: float = 298.0
## The disc inside it. 156 px is 50 dp on the Fold5 cover, and the whole node is touchable.
const DISC_R: float = 80.0
const DISC_TOP: float = 56.0
## One row of levels. Wider than a node and its sideways wobble, so rows never overlap.
const ROW_H: float = 380.0
const WOBBLE: float = 30.0
const MIN_SLOT: float = 300.0
const HEAD_H: float = 160.0
const HEAD_GAP: float = 20.0
const TOP_PAD: float = 30.0
const BOTTOM_PAD: float = 24.0
const MAX_WIDTH: float = 2000.0

## The whole map's size.
var size: Vector2 = Vector2.ZERO
## Per region, bottom to top: the band it fills, its sign, and the centers of its discs.
var bands: Array[Rect2] = []
var heads: Array[Rect2] = []
var centers: Array[PackedVector2Array] = []
var columns: Array[int] = []
## Every disc center in play order, for the road.
var flat: PackedVector2Array = PackedVector2Array()
## Index into `flat` of each region's first level.
var first: Array[int] = []


## The columns of a region of `count` levels at `width`: as many as fit, then evened out so
## the last row is not nearly empty.
static func columns_for(count: int, width: float) -> int:
	if count <= 1:
		return 1
	var fit: int = clampi(int(width / MIN_SLOT), 2, count)
	var rows: int = ceili(float(count) / float(fit))
	return ceili(float(count) / float(rows))


## The width the map uses: the safe width less the padding, never above MAX_WIDTH.
static func width_for(window_width: float, safe: Rect2, pad: float) -> float:
	var usable: float = minf(window_width, safe.size.x) - 2.0 * pad
	return minf(MAX_WIDTH, maxf(Layout.MIN_TOUCH, usable))


## Lays the map out. `counts` is the number of levels of each region in campaign order.
static func compute(counts: Array[int], width: float) -> MapLayout:
	var out: MapLayout = MapLayout.new()
	var heights: Array[float] = []
	var total: float = BOTTOM_PAD
	for count: int in counts:
		var cols: int = columns_for(count, width)
		var rows: int = ceili(float(maxi(count, 1)) / float(cols))
		out.columns.append(cols)
		var h: float = HEAD_H + HEAD_GAP + float(rows) * ROW_H + TOP_PAD
		heights.append(h)
		total += h
	out.size = Vector2(width, total)
	var bottom: float = total - BOTTOM_PAD
	var row_parity: int = 0
	for r: int in counts.size():
		var cols: int = out.columns[r]
		var band: Rect2 = Rect2(0.0, bottom - heights[r], width, heights[r])
		out.bands.append(band)
		out.heads.append(Rect2(0.0, bottom - HEAD_H, width, HEAD_H))
		out.first.append(out.flat.size())
		var slot: float = width / float(cols)
		var list: PackedVector2Array = PackedVector2Array()
		for i: int in counts[r]:
			@warning_ignore("integer_division")
			var row: int = i / cols
			var col: int = i % cols
			var flipped: bool = (row_parity + row) % 2 == 1
			var x: float = slot * (float(cols - 1 - col if flipped else col) + 0.5)
			var slot_top: float = bottom - HEAD_H - HEAD_GAP - float(row + 1) * ROW_H
			var wobble: float = sin(float(out.flat.size()) * 2.3) * WOBBLE
			var y: float = slot_top + (ROW_H - NODE_H) * 0.5 + DISC_TOP + DISC_R + wobble
			list.append(Vector2(x, y))
			out.flat.append(Vector2(x, y))
		out.centers.append(list)
		row_parity += ceili(float(maxi(counts[r], 1)) / float(cols))
		bottom -= heights[r]
	return out


## The touch area of one level.
func node_rect(region: int, index: int) -> Rect2:
	var c: Vector2 = centers[region][index]
	return Rect2(c.x - NODE_W * 0.5, c.y - DISC_TOP - DISC_R, NODE_W, NODE_H)


## The road from level `i` to level `i + 1` (positions in `flat`), as a smooth curve of short
## straight pieces. A hairpin at the edge bulges a little outward, like a road would.
func road_between(i: int) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if i < 0 or i + 1 >= flat.size():
		return out
	var p1: Vector2 = flat[i]
	var p2: Vector2 = flat[i + 1]
	var p0: Vector2 = flat[i - 1] if i > 0 else p1 - (p2 - p1)
	var p3: Vector2 = flat[i + 2] if i + 2 < flat.size() else p2 + (p2 - p1)
	const STEPS: int = 10
	for s: int in STEPS + 1:
		var t: float = float(s) / float(STEPS)
		var t2: float = t * t
		var t3: float = t2 * t
		out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	return out


## The ground a region is drawn on. A region the art does not know yet (a new region added to
## campaign.json) takes the known grounds in turn, so it still looks different from its
## neighbors until the art director gives it its own.
static func ground_of(region_id: StringName, index: int) -> StringName:
	if Palette.GROUND_PREFIX.has(region_id):
		return region_id
	var known: Array = Palette.GROUND_PREFIX.keys()
	return known[index % known.size()] as StringName
