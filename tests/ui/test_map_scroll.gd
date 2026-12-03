# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## MapScroll, the vertical scroll of a map taller than 13 rows, as a pure class
## (docs/ARCHITECTURE.md 15.4): the range, the clamps, rows kept across a resize, a tap
## against a drag, following the finger with no fling, and a gate drag kept. Also the cell
## size rule, Layout.map_cell.


## A 20 row map on the Fold5 cover: cells of 154 px, a slot of 2100 px, 218 px of bottom room.
func _cover(rows: int = 20) -> MapScroll:
	var scroll: MapScroll = MapScroll.new()
	scroll.configure(rows, 154.0, 2100.0, 218.0)
	return scroll


# The range.

func test_a_map_of_thirteen_rows_or_fewer_never_scrolls() -> void:
	for rows: int in [8, 12, 13]:
		var scroll: MapScroll = MapScroll.new()
		scroll.configure(rows, 154.0, 600.0, 218.0)
		assert_false(scroll.is_tall(), "%d rows" % rows)
		assert_false(scroll.scrolls(), "%d rows" % rows)
		assert_eq(scroll.max_px(), 0.0)
		scroll.scroll_by(500.0)
		assert_eq(scroll.offset_px(), 0.0, "even in a slot too small for it")


func test_the_range_is_the_height_plus_the_bottom_room_less_the_slot() -> void:
	var scroll: MapScroll = _cover()
	assert_true(scroll.is_tall())
	assert_true(scroll.scrolls())
	assert_near(scroll.max_px(), 20.0 * 154.0 + 218.0 - 2100.0, 0.001)
	scroll.configure(20, 154.0, 2100.0, 0.0)
	assert_near(scroll.max_px(), 20.0 * 154.0 - 2100.0, 0.001, "no bottom room in landscape")


func test_a_tall_map_that_fits_the_slot_has_no_range() -> void:
	var scroll: MapScroll = MapScroll.new()
	scroll.configure(14, 154.0, 3000.0, 218.0)
	assert_true(scroll.is_tall(), "it still gets the dock rules of a tall map")
	assert_false(scroll.scrolls())
	assert_eq(scroll.max_px(), 0.0)


func test_the_last_row_can_rise_above_the_bottom_room() -> void:
	var scroll: MapScroll = _cover()
	scroll.scroll_by(99999.0)
	# The map's end is then the room's height above the slot's bottom.
	assert_near(float(20) * 154.0 - scroll.offset_px(), 2100.0 - 218.0, 0.001)


func test_the_offset_clamps_at_both_ends() -> void:
	var scroll: MapScroll = _cover()
	scroll.scroll_by(-500.0)
	assert_eq(scroll.offset_px(), 0.0)
	scroll.scroll_by(500.0)
	assert_near(scroll.offset_px(), 500.0, 0.001)
	scroll.scroll_by(99999.0)
	assert_near(scroll.offset_px(), scroll.max_px(), 0.001)
	scroll.set_offset_px(-1.0)
	assert_eq(scroll.offset_px(), 0.0)


func test_a_new_map_starts_with_row_zero_at_the_top() -> void:
	var scroll: MapScroll = _cover()
	assert_eq(scroll.offset_px(), 0.0)
	assert_eq(scroll.top_row(), 0)


# A resize.

func test_the_same_rows_stay_in_view_after_a_resize() -> void:
	var scroll: MapScroll = _cover()
	scroll.set_offset_px(154.0 * 5.5)
	assert_eq(scroll.top_row(), 5)
	# The inner screen: bigger cells, a shorter slot, no bottom room.
	scroll.configure(20, 167.0, 2250.0, 0.0)
	assert_near(scroll.offset_rows, 5.5, 0.001)
	assert_near(scroll.offset_px(), 167.0 * 5.5, 0.001)
	assert_eq(scroll.top_row(), 5)


func test_a_resize_clamps_to_the_new_range() -> void:
	var scroll: MapScroll = _cover()
	scroll.scroll_by(99999.0)
	scroll.configure(20, 154.0, 2900.0, 218.0)
	assert_near(scroll.offset_px(), scroll.max_px(), 0.001)
	scroll.configure(20, 154.0, 4000.0, 218.0)
	assert_eq(scroll.offset_px(), 0.0, "a slot that holds the map ends the range")


# The finger.

func test_a_finger_that_lifts_within_the_dead_zone_taps() -> void:
	var scroll: MapScroll = _cover()
	scroll.press(Vector2(300.0, 900.0))
	assert_false(scroll.move(Vector2(300.0, 900.0 - (MapScroll.DEADZONE - 0.1))))
	assert_eq(scroll.release(Vector2(300.0, 890.0)), MapScroll.End.TAP)
	assert_eq(scroll.offset_px(), 0.0)


func test_the_dead_zone_is_the_one_of_every_other_target() -> void:
	assert_eq(MapScroll.DEADZONE, 24.0)
	assert_eq(MapScroll.DEADZONE, TapButton.DEADZONE)


func test_a_finger_that_moves_the_dead_zone_scrolls_and_does_not_tap() -> void:
	var scroll: MapScroll = _cover()
	scroll.press(Vector2(300.0, 900.0))
	assert_true(scroll.move(Vector2(300.0, 900.0 - MapScroll.DEADZONE)))
	assert_true(scroll.is_scrolling())
	assert_eq(scroll.release(Vector2(300.0, 876.0)), MapScroll.End.SCROLLED)


func test_the_map_follows_the_finger_one_to_one() -> void:
	var scroll: MapScroll = _cover()
	scroll.press(Vector2(300.0, 1000.0))
	scroll.move(Vector2(300.0, 900.0))
	assert_near(scroll.offset_px(), 100.0, 0.001, "a finger going up shows rows further down, all of it")
	scroll.move(Vector2(300.0, 700.0))
	assert_near(scroll.offset_px(), 300.0, 0.001)
	scroll.move(Vector2(300.0, 800.0))
	assert_near(scroll.offset_px(), 200.0, 0.001, "and back down")


func test_a_finger_going_down_scrolls_back_up() -> void:
	var scroll: MapScroll = _cover()
	scroll.set_offset_px(600.0)
	scroll.press(Vector2(300.0, 500.0))
	scroll.move(Vector2(300.0, 800.0))
	assert_near(scroll.offset_px(), 300.0, 0.001)


func test_past_the_end_the_map_moves_again_the_moment_the_finger_turns() -> void:
	var scroll: MapScroll = _cover()
	scroll.press(Vector2(300.0, 500.0))
	scroll.move(Vector2(300.0, 700.0))
	assert_eq(scroll.offset_px(), 0.0, "the top stops it")
	scroll.move(Vector2(300.0, 650.0))
	assert_near(scroll.offset_px(), 50.0, 0.001)


func test_a_sideways_drag_does_not_move_the_map() -> void:
	var scroll: MapScroll = _cover()
	scroll.set_offset_px(300.0)
	scroll.press(Vector2(300.0, 900.0))
	assert_true(scroll.move(Vector2(500.0, 900.0)), "it is a scroll gesture")
	assert_near(scroll.offset_px(), 300.0, 0.001, "but no sideways scroll")
	scroll.move(Vector2(500.0, 850.0))
	assert_near(scroll.offset_px(), 350.0, 0.001, "its up and down part still counts")


func test_there_is_no_fling() -> void:
	var scroll: MapScroll = _cover()
	scroll.press(Vector2(300.0, 1500.0))
	for y: int in range(1500, 500, -100):
		scroll.move(Vector2(300.0, float(y)))
	var at_lift: float = scroll.offset_px()
	assert_eq(scroll.release(Vector2(300.0, 500.0)), MapScroll.End.SCROLLED)
	assert_eq(scroll.offset_px(), at_lift, "the map stops where the finger lifts")
	assert_false(scroll.move(Vector2(300.0, 100.0)), "nothing follows a lifted finger")
	assert_eq(scroll.offset_px(), at_lift)


func test_a_map_that_does_not_scroll_moves_nothing_and_does_not_tap() -> void:
	var scroll: MapScroll = MapScroll.new()
	scroll.configure(13, 154.0, 2000.0, 218.0)
	scroll.press(Vector2(300.0, 900.0))
	assert_false(scroll.move(Vector2(300.0, 600.0)))
	assert_eq(scroll.offset_px(), 0.0)
	assert_eq(scroll.release(Vector2(300.0, 600.0)), MapScroll.End.MOVED, "it is not a tap, as today")


func test_a_finger_that_went_down_on_a_gate_socket_stays_a_gate_drag() -> void:
	var scroll: MapScroll = _cover()
	scroll.press(Vector2(300.0, 900.0), true)
	assert_false(scroll.move(Vector2(300.0, 400.0)), "a long drag from the socket never scrolls")
	assert_eq(scroll.offset_px(), 0.0)
	assert_eq(scroll.release(Vector2(300.0, 400.0)), MapScroll.End.GATE)


func test_a_tap_on_a_gate_socket_still_taps() -> void:
	var scroll: MapScroll = _cover()
	scroll.press(Vector2(300.0, 900.0), true)
	assert_eq(scroll.release(Vector2(305.0, 900.0)), MapScroll.End.TAP)


func test_the_next_finger_is_free_after_a_gate_drag() -> void:
	var scroll: MapScroll = _cover()
	scroll.press(Vector2(300.0, 900.0), true)
	scroll.release(Vector2(300.0, 400.0))
	scroll.press(Vector2(300.0, 900.0), false)
	assert_true(scroll.move(Vector2(300.0, 800.0)))
	assert_near(scroll.offset_px(), 100.0, 0.001)


func test_cancel_drops_a_touch_in_progress() -> void:
	var scroll: MapScroll = _cover()
	scroll.press(Vector2(300.0, 900.0))
	scroll.move(Vector2(300.0, 800.0))
	scroll.cancel()
	assert_eq(scroll.touch(), MapScroll.Touch.NONE)
	assert_false(scroll.move(Vector2(300.0, 700.0)))
	assert_eq(scroll.release(Vector2(300.0, 700.0)), MapScroll.End.NOTHING)
	assert_near(scroll.offset_px(), 100.0, 0.001, "what it scrolled stays")


# Bringing a row into view.

func test_reveal_row_makes_the_least_scroll() -> void:
	var scroll: MapScroll = _cover()
	scroll.reveal_row(3)
	assert_eq(scroll.offset_px(), 0.0, "a row in view does not move it")
	scroll.reveal_row(15)
	# Row 15's bottom edge sits at the bottom of the view, the slot less the room.
	assert_near(16.0 * 154.0 - scroll.offset_px(), 2100.0 - 218.0, 0.001)
	scroll.reveal_row(2)
	assert_near(scroll.offset_px(), 2.0 * 154.0, 0.001, "a row above comes to the top")


func test_every_row_can_be_scrolled_fully_into_view() -> void:
	var scroll: MapScroll = _cover()
	for row: int in 20:
		scroll.reveal_row(row)
		var top: float = float(row) * 154.0 - scroll.offset_px()
		assert_true(top >= -0.001, "row %d top at %s" % [row, top])
		assert_true(top + 154.0 <= 2100.0 - 218.0 + 0.001, "row %d bottom is above the bottom room" % row)


# The cell size, Layout.map_cell (docs/ARCHITECTURE.md 15.4).

func test_a_map_that_fits_takes_the_width_or_the_height() -> void:
	assert_near(Layout.map_cell(Vector2(1080.0, 2100.0), 11), 1080.0 / 7.0, 0.001)
	assert_near(Layout.map_cell(Vector2(1080.0, 1500.0), 13), 1500.0 / 13.0, 0.001, "a short slot limits it")


func test_a_tall_map_takes_the_cell_of_a_thirteen_row_map() -> void:
	# A wide slot of 1240 px and 2250 tall, as on the inner screen: 13 rows give 173 px.
	assert_near(Layout.map_cell(Vector2(1240.0, 2250.0), 20), 2250.0 / 13.0, 0.001)
	assert_near(Layout.map_cell(Vector2(1240.0, 2250.0), 14), Layout.map_cell(Vector2(1240.0, 2250.0), 13), 0.001)


func test_a_tall_map_is_raised_to_a_touch_target_where_the_width_allows() -> void:
	# A short slot would give 144 px at 13 rows. The width allows 160.
	assert_near(Layout.map_cell(Vector2(1260.0, 1872.0), 20), Layout.MIN_TOUCH, 0.001)
	# The width does not allow it: the cover's 154 px stays.
	assert_near(Layout.map_cell(Vector2(1080.0, 1872.0), 20), 1080.0 / 7.0, 0.001)


func test_a_slot_with_no_size_gives_no_cell() -> void:
	assert_eq(Layout.map_cell(Vector2.ZERO, 20), 0.0)
	assert_eq(Layout.map_cell(Vector2(1080.0, 2000.0), 0), 0.0)
