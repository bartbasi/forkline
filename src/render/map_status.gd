# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name MapStatus
extends Node2D
## Health bars for hurt creatures, the drowsy and bubble marks, the boost marks and, with tower
## damage, a damaged tower's bar and crack or its knocked out stars, and a grown Treehouse's acorns, in one overlay
## (docs/ARCHITECTURE.md 9.3, 15.13). The marks are regions of the MapAtlas texture. The overlay is
## redrawn only while something needs it. Internal to src/render/.

const CELL: float = 128.0
## A creature wears its marks this much smaller than its box, so a crowd stays readable, but never
## smaller than MARK_MIN_SIZE (in cells), so a Pip's mark can still be read. The low ring marks the
## shadow line, which is 0.40 of the full box below the creature, so it is never made smaller.
const MARK_SCALE: float = 0.8
const MARK_MIN_SIZE: float = 0.5
## The tower the doze mark is drawn for is the tower's own drawing (MapAtlas.TOWER_SCALE).
const DOZE_SCALE: float = MapAtlas.TOWER_SCALE
## A damaged tower's bar sits just under its feet, inside its own cell, so it never covers the
## tower, the crack on its body or the stars over its top. It is this wide and this thick (cells),
## and the thickness is never under BAR_MIN px.
const TOWER_BAR_WIDTH: float = 0.62
const TOWER_BAR_THICK: float = 0.085
const TOWER_BAR_MIN: float = 6.0
## How far below the tower's ground line (cells) the bar's middle is.
const TOWER_BAR_DROP: float = 0.13


## What to draw for one creature this frame.
class Item:
	extends RefCounted
	var center: Vector2 = Vector2.ZERO
	var size: float = 0.0
	var hp: float = 1.0
	var bar: bool = false
	var drowsy: bool = false
	var bubble: bool = false
	var frame: int = 0
	## Status marks: bit i is Silhouettes.MARKS[i]. Not &"dug" and not &"doze" (see MapView).
	var marks: int = 0
	## Where the shadow line of a flyer is measured from: its flight line, above the body when it is low.
	var ground_center: Vector2 = Vector2.ZERO


## What to draw for one tower this frame: a damaged or knocked out one (tower damage, 15.5) and a Treehouse that has
## grown (15.25).
class TowerItem:
	extends RefCounted
	## The tower's cell center, as draw_tower takes it.
	var center: Vector2 = Vector2.ZERO
	## Health left, 0 to 1. The bar's length.
	var hp: float = 1.0
	## 0 for no mark, 1 for `damaged`, 2 for `knocked_out`. Never both.
	var mark: int = 0
	## The turn of the knocked out ring, 0 to 3.
	var frame: int = 0
	## Whether the health bar shows. A Treehouse with no damage shows only its acorns.
	var bar: bool = true
	## How many growth acorns it wears, 0 to the most Silhouettes.draw_growth shows.
	var growth: int = 0


const MARK_NONE: int = 0
const MARK_DAMAGED: int = 1
const MARK_KNOCKED_OUT: int = 2

var items: Array[Item] = []
var towers: Array[TowerItem] = []
var boosted: Array[Vector2] = []
## Centers (as draw_tower takes them) of the towers that doze.
var dozing: Array[Vector2] = []
var atlas: MapAtlas
var _drawn_last: bool = false
var _tower_sig: int = 0
var _towers_last: bool = false


## Replaces the lists. Redraws while they are not empty, and once more when they empty.
func set_items(new_items: Array[Item], new_boosted: Array[Vector2], new_dozing: Array[Vector2] = []) -> void:
	items = new_items
	boosted = new_boosted
	dozing = new_dozing
	var busy: bool = not items.is_empty() or not boosted.is_empty() or not dozing.is_empty()
	if busy or _drawn_last:
		queue_redraw()
	_drawn_last = busy


## Replaces the damaged towers. Redraws only when what they show changed (a hit, a repair, a turn of
## the stars), and once more when the last one is gone.
func set_towers(new_towers: Array[TowerItem]) -> void:
	towers = new_towers
	var sig: int = towers.size()
	for t: TowerItem in towers:
		sig = sig * 31 + int(t.center.x) * 7 + int(t.center.y) * 13 + int(t.hp * 1000.0) + t.mark * 1009 + t.frame * 4001 + t.growth * 8009 + (1 if t.bar else 0) * 16001
	if sig != _tower_sig or (towers.is_empty() and _towers_last):
		_tower_sig = sig
		queue_redraw()
	_towers_last = not towers.is_empty()


func _draw() -> void:
	if atlas == null:
		return
	var tex: Texture2D = atlas.get_texture()
	var bubble: MapAtlas.Entry = atlas.entry_for("m:bubble")
	var boost: MapAtlas.Entry = atlas.entry_for("m:boost")
	var drowsy: Array[MapAtlas.Entry] = []
	for f: int in 4:
		drowsy.append(atlas.entry_for("m:drowsy:%d" % f))
	# Textured marks first, then the bars: one texture in a row batches into one draw call.
	for it: Item in items:
		var k: float = it.size / CELL
		if it.bubble and bubble != null:
			draw_texture_rect_region(tex, Rect2(it.center - bubble.anchor * k, bubble.tile * k), bubble.rect)
		if it.drowsy:
			var d: MapAtlas.Entry = drowsy[it.frame & 3]
			if d != null:
				draw_texture_rect_region(tex, Rect2(it.center - d.anchor * k, d.tile * k), d.rect)
		if it.marks != 0:
			_draw_marks(tex, it)
	var doze: MapAtlas.Entry = atlas.entry_for(MapAtlas.mark_key(&"doze", 0))
	if doze != null:
		for t: Vector2 in dozing:
			draw_texture_rect_region(tex, Rect2(t - doze.anchor * DOZE_SCALE, doze.tile * DOZE_SCALE), doze.rect)
	if not towers.is_empty():
		_draw_tower_marks(tex)
	if boost != null:
		for b: Vector2 in boosted:
			draw_texture_rect_region(tex, Rect2(b - boost.anchor, boost.tile), boost.rect)
	for t: TowerItem in towers:
		if t.bar:
			_draw_tower_bar(t)
	for it: Item in items:
		if it.bar:
			var w: float = maxf(it.size * 0.7, CELL * 0.3)
			var h: float = maxf(it.size * 0.09, 5.0)
			var bar: Rect2 = Rect2(it.center.x - w * 0.5, it.center.y - it.size * 0.62, w, h)
			draw_rect(bar.grow(3.0), Palette.INK_LINE)
			draw_rect(bar, Palette.HP_BACK)
			draw_rect(Rect2(bar.position, Vector2(w * clampf(it.hp, 0.0, 1.0), h)), Palette.HP_FILL)


## The marks one creature wears. They are regions of the sheet, sized to the creature's box.
func _draw_marks(tex: Texture2D, it: Item) -> void:
	var small: float = maxf(it.size * MARK_SCALE, MARK_MIN_SIZE * CELL) / CELL
	var full: float = it.size / CELL
	for i: int in Silhouettes.MARKS.size():
		if it.marks & (1 << i) == 0:
			continue
		var e: MapAtlas.Entry = atlas.entry_for(MapAtlas.mark_key(Silhouettes.MARKS[i], 0))
		if e == null:
			continue
		var low: bool = Silhouettes.MARKS[i] == &"low"
		var k: float = full if low else small
		var at: Vector2 = it.ground_center if low else it.center
		draw_texture_rect_region(tex, Rect2(at - e.anchor * k, e.tile * k), e.rect)


## The growth acorns of the Treehouses, then the crack of the damaged towers and the stars of the knocked out ones, over
## the towers. Each tower wears one of the two marks, and the acorns come first so a mark covers them.
func _draw_tower_marks(tex: Texture2D) -> void:
	for t: TowerItem in towers:
		if t.growth > 0:
			var g: MapAtlas.Entry = atlas.entry_for(MapAtlas.growth_key(t.growth))
			if g != null:
				draw_texture_rect_region(tex, Rect2(t.center - g.anchor * DOZE_SCALE, g.tile * DOZE_SCALE), g.rect)
	var crack: MapAtlas.Entry = atlas.entry_for(MapAtlas.mark_key(&"damaged", 0))
	var stars: Array[MapAtlas.Entry] = []
	for f: int in 4:
		stars.append(atlas.entry_for(MapAtlas.mark_key(&"knocked_out", f)))
	for t: TowerItem in towers:
		var m: MapAtlas.Entry = null
		if t.mark == MARK_DAMAGED:
			m = crack
		elif t.mark == MARK_KNOCKED_OUT:
			# A sheet made without damage has only the first frame.
			m = stars[t.frame & 3] if stars[t.frame & 3] != null else stars[0]
		if m != null:
			draw_texture_rect_region(tex, Rect2(t.center - m.anchor * DOZE_SCALE, m.tile * DOZE_SCALE), m.rect)


## A damaged tower's bar: its length is the health left, with a notch at half, so the amount reads
## without color. The crack or the stars are the mark over the tower.
func _draw_tower_bar(t: TowerItem) -> void:
	var w: float = TOWER_BAR_WIDTH * CELL
	var h: float = maxf(TOWER_BAR_THICK * CELL, TOWER_BAR_MIN)
	var at: Vector2 = t.center + Vector2(0.0, (Silhouettes.TOWER_GROUND * MapAtlas.TOWER_SCALE + TOWER_BAR_DROP) * CELL)
	var bar: Rect2 = Rect2(at.x - w * 0.5, at.y - h * 0.5, w, h)
	draw_rect(bar.grow(3.0), Palette.INK_LINE)
	draw_rect(bar, Palette.HP_BACK)
	var hp: float = clampf(t.hp, 0.0, 1.0)
	if hp > 0.0:
		draw_rect(Rect2(bar.position, Vector2(maxf(w * hp, 2.0), h)), Palette.HP_FILL)
	draw_rect(Rect2(bar.position.x + w * 0.5 - 1.0, bar.position.y, 2.0, h), Palette.INK_LINE if hp > 0.5 else Palette.BONE)
