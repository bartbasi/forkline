# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## AU2: the sounds of the three tower damage events (architecture 15.5, 15.14),
## for an attacker with no sound of its own (regions 9 to 13 give some their own):
## mapping, the quiet and limited hit, the messages that always play, the
## toggle, and the mix.

const DAMAGE_EVENTS: Array[StringName] = [&"tower_hit", &"knocked_out", &"repaired"]

var service: AudioService = null


func before_each() -> void:
	service = AudioService.new()
	service.wait_until_ready()


func after_each() -> void:
	service.free()
	service = null


## An event shaped like the sim's (architecture 15.5).
func _event(kind: StringName, cell: Vector2i = Vector2i(2, 3)) -> Dictionary:
	match kind:
		&"tower_hit":
			return {"kind": kind, "cell": cell, "id": 4, "enemy": &"goldnose", "damage": 5, "health": 95}
		&"knocked_out":
			return {"kind": kind, "cell": cell, "tower": &"sling_post"}
	return {"kind": kind, "cell": cell, "tower": &"sling_post", "gold": 20}


func _events(kind: StringName, count: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in count:
		out.append(_event(kind, Vector2i(i % 7, i / 7)))
	return out


func _playing_players() -> int:
	var count: int = 0
	for child: Node in service.get_children():
		if child is AudioStreamPlayer and (child as AudioStreamPlayer).playing:
			count += 1
	return count


func test_each_damage_event_maps_to_its_own_sound() -> void:
	for kind: StringName in DAMAGE_EVENTS:
		assert_eq(AudioService.sound_for(_event(kind)), kind, kind)
		assert_true(SoundBank.EFFECTS.has(kind), kind)
		assert_not_null(SoundBank.render_effect(kind), kind)
		assert_not_null(service._bank.stream(kind), "%s has no stream" % kind)
		assert_false(AudioService.SHOT_IDS.has(kind), "%s should not count as a shot" % kind)
		assert_true(AudioService.GAIN_DB.has(kind))
		assert_true(AudioService.GAP_MS.has(kind))


func test_each_damage_event_plays_one_voice() -> void:
	for kind: StringName in DAMAGE_EVENTS:
		service.set_enabled(false)
		service.set_enabled(true)
		service.play_events([_event(kind)] as Array[Dictionary])
		assert_eq(service.voice_count(kind), 1, "%s made no sound" % kind)
		assert_eq(service.voice_count(), 1, "%s started more than one sound" % kind)


func test_malformed_damage_events_never_crash() -> void:
	for kind: StringName in DAMAGE_EVENTS:
		for bad: Variant in [null, 5, "x", &"y", Vector2i(1, 1), [1]]:
			service.play_events([{"kind": kind, "cell": bad, "id": bad}] as Array[Dictionary])
		service.play_events([{"kind": kind}] as Array[Dictionary])
	assert_eq(service._pitch_for(&"tower_hit", {"kind": &"tower_hit"}), 1.0)
	assert_true(service.voice_count() <= AudioService.VOICES)


func test_fifty_hits_in_one_frame_make_one_sound() -> void:
	for kind: StringName in DAMAGE_EVENTS:
		service.set_enabled(false)
		service.set_enabled(true)
		service.play_events(_events(kind, 50))
		assert_eq(service.voice_count(kind), 1, "%s stacked in one frame" % kind)


func test_hits_over_time_stay_under_the_caps() -> void:
	var gap: int = int(AudioService.GAP_MS[&"tower_hit"]) + 15
	var most: int = 0
	for i: int in 12:
		service.play_events(_events(&"tower_hit", 20))
		most = maxi(most, service.voice_count(&"tower_hit"))
		assert_true(service.voice_count(&"tower_hit") <= AudioService.MAX_SAME)
		assert_true(service.voice_count() <= AudioService.VOICES)
		OS.delay_msec(gap)
	assert_true(most >= 1)


func test_the_hit_is_quiet_limited_and_gives_way_but_the_messages_do_not() -> void:
	assert_true(AudioService.OTHER_COMMON.has(&"tower_hit"))
	assert_false(AudioService.OTHER_COMMON.has(&"knocked_out"))
	assert_false(AudioService.OTHER_COMMON.has(&"repaired"))
	assert_true(float(AudioService.GAIN_DB[&"tower_hit"]) <= -15.0)
	assert_true(int(AudioService.GAP_MS[&"tower_hit"]) >= 120)
	# The hit is the quietest and most spaced of the three.
	for kind: StringName in [&"knocked_out", &"repaired"]:
		assert_true(float(AudioService.GAIN_DB[kind]) > float(AudioService.GAIN_DB[&"tower_hit"]), kind)
		assert_true(int(AudioService.GAP_MS[kind]) >= int(AudioService.GAP_MS[&"tower_hit"]) or kind == &"repaired", kind)
		assert_true(float(AudioService.GAIN_DB[kind]) >= -12.0, "%s is too faint to read" % kind)
		assert_true(float(AudioService.GAIN_DB[kind]) <= -6.0, "%s is too loud" % kind)
	# With every voice busy on frequent sounds, a hit is dropped and the messages play.
	var frequent: Array[StringName] = [&"defeated", &"spawned", &"popped", &"healed"]
	for i: int in AudioService.VOICES:
		service._voice_sound[i] = frequent[i % frequent.size()]
		service._voice_end[i] = Time.get_ticks_msec() + 5000
	service.play_events([_event(&"tower_hit")] as Array[Dictionary])
	assert_eq(service.voice_count(&"tower_hit"), 0)
	service.play_events([_event(&"knocked_out"), _event(&"repaired")] as Array[Dictionary])
	assert_eq(service.voice_count(&"knocked_out"), 1)
	assert_eq(service.voice_count(&"repaired"), 1)
	assert_true(service.voice_count() <= AudioService.VOICES)


func test_hit_pitch_varies_by_tower_cell() -> void:
	var seen: Dictionary[float, bool] = {}
	for x: int in 6:
		seen[service._pitch_for(&"tower_hit", _event(&"tower_hit", Vector2i(x, 1)))] = true
	assert_eq(seen.size(), AudioService.PUFF_PITCHES.size())


func test_the_toggle_silences_the_damage_sounds() -> void:
	service.set_enabled(false)
	var all: Array[Dictionary] = []
	for kind: StringName in DAMAGE_EVENTS:
		all.append(_event(kind))
	service.play_events(all)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)
	service.set_enabled(true)
	service.play_events(all)
	assert_eq(service.voice_count(), 3)
	service.set_enabled(false)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)


func test_the_music_switch_leaves_the_damage_sounds_alone() -> void:
	service.set_music_on(false)
	service.play_events(_events(&"knocked_out", 1))
	assert_eq(service.voice_count(&"knocked_out"), 1)


func test_the_sounds_are_short_and_soft() -> void:
	assert_true(SoundBank.render_effect(&"tower_hit").get_length() <= 0.3)
	assert_true(SoundBank.render_effect(&"knocked_out").get_length() <= 0.9)
	assert_true(SoundBank.render_effect(&"repaired").get_length() <= 0.9)
