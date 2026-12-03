# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## E10.0 to E13.0: the sounds of Saltwind Heights, Heatherfold, Fairmeadow and
## Tenfords (architecture 15.23, 15.25). The shots of the Lighthouse, Woodpecker
## Post, Nettle Hut and Dovecote by path; the hits of a Lobber and Cragback; the
## crunch of a decoy; the burst, thorns, hold, climb, steal, coins and drum
## events: mapping, caps, the toggle and the mix.

## The attackers and their shots, plain then spec 0 then spec 1.
const SHOTS: Dictionary[StringName, Array] = {
	&"lighthouse": [&"shot_lighthouse", &"shot_storm_lamp", &"shot_sweeping_lamp"],
	&"woodpecker_post": [&"shot_woodpecker_post", &"shot_ironbeak", &"shot_twin_beaks"],
	&"nettle_hut": [&"shot_nettle_hut", &"shot_great_nettle", &"shot_nettle_patch"],
	&"dovecote": [&"shot_dovecote", &"shot_royal_dovecote", &"shot_dove_flock"],
}
## Towers of these regions that never fire, so they have no shot sound.
const SILENT_TOWERS: Array[StringName] = [
	&"gingerbread_house", &"wishing_well", &"cuckoo_clock", &"gatehouse",
]
const NEW_SOUNDS: Array[StringName] = [
	&"shot_lighthouse", &"shot_storm_lamp", &"shot_sweeping_lamp",
	&"shot_woodpecker_post", &"shot_ironbeak", &"shot_twin_beaks",
	&"shot_nettle_hut", &"shot_great_nettle", &"shot_nettle_patch",
	&"shot_dovecote", &"shot_royal_dovecote", &"shot_dove_flock",
	&"tower_pebbled", &"tower_boulder", &"tower_crumbled",
	&"thorns", &"burst", &"burst_big", &"held", &"climbed", &"stolen",
	&"defeated_coins", &"spawned_drum", &"spawned_boom",
]
## The new sounds that repeat all wave and so give way to every other sound.
const FREQUENT: Array[StringName] = [
	&"tower_pebbled", &"tower_crumbled", &"thorns", &"burst", &"held", &"climbed",
	&"defeated_coins", &"spawned_drum",
]
## The new sounds that carry a message and so always play.
const MESSAGES: Array[StringName] = [&"tower_boulder", &"burst_big", &"stolen", &"spawned_boom"]

var service: AudioService = null


func before_each() -> void:
	service = AudioService.new()
	service.wait_until_ready()


func after_each() -> void:
	service.free()
	service = null


func _shot(tower: StringName, spec: int, cell: Vector2i = Vector2i(1, 1)) -> Dictionary:
	var targets: Array[int] = [4]
	var at: Array[Vector2i] = [Vector2i(30000, 50000)]
	return {"kind": &"fired", "cell": cell, "tower": tower, "spec": spec, "targets": targets, "at": at}


func _hit(enemy: StringName, cell: Vector2i = Vector2i(2, 3), tower: StringName = &"") -> Dictionary:
	var event: Dictionary = {"kind": &"tower_hit", "cell": cell, "id": 4, "enemy": enemy, "damage": 8, "health": 92}
	if tower != &"":
		event["tower"] = tower
	return event


func _hits(enemy: StringName, count: int, tower: StringName = &"") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in count:
		out.append(_hit(enemy, Vector2i(i % 7, i / 7), tower))
	return out


func _event(kind: StringName, extra: Dictionary = {}, cell: Vector2i = Vector2i(2, 2), id: int = 7) -> Dictionary:
	var event: Dictionary = {"kind": kind, "id": id, "cell": cell, "enemy": &"popthorn", "pos": Vector2i(30000, 50000)}
	event.merge(extra, true)
	return event


func _events(kind: StringName, count: int, extra: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in count:
		out.append(_event(kind, extra, Vector2i(i % 7, i / 7), i))
	return out


func _playing_players() -> int:
	var count: int = 0
	for child: Node in service.get_children():
		if child is AudioStreamPlayer and (child as AudioStreamPlayer).playing:
			count += 1
	return count


func _fill_with_frequent() -> void:
	var frequent: Array[StringName] = [&"defeated", &"spawned", &"popped", &"healed"]
	for i: int in AudioService.VOICES:
		service._voice_sound[i] = frequent[i % frequent.size()]
		service._voice_end[i] = Time.get_ticks_msec() + 5000


func _fresh() -> void:
	service.set_enabled(false)
	service.set_enabled(true)
	service._last_start.clear()


# Shots.

func test_each_attacker_picks_its_shot_by_path() -> void:
	for tower: StringName in SHOTS:
		var row: Array = SHOTS[tower]
		assert_eq(AudioService.SHOT_SOUNDS[tower], row, tower)
		assert_eq(AudioService.sound_for(_shot(tower, -1)), row[0], tower)
		assert_eq(AudioService.sound_for(_shot(tower, 0)), row[1], tower)
		assert_eq(AudioService.sound_for(_shot(tower, 1)), row[2], tower)
		assert_eq(AudioService.sound_for(_shot(tower, 7)), row[0], tower)
		for sound: StringName in row:
			assert_not_null(service._bank.stream(sound), "%s has no stream" % sound)
			assert_true(AudioService.SHOT_IDS.has(sound), "%s is not capped as a shot" % sound)


func test_towers_that_never_fire_have_no_shot_sound() -> void:
	for tower: StringName in SILENT_TOWERS:
		assert_false(AudioService.SHOT_SOUNDS.has(tower), "%s has a shot row" % tower)
		assert_eq(AudioService.sound_for(_shot(tower, -1)), &"fired")


func test_new_shots_are_soft_spaced_and_short() -> void:
	for tower: StringName in SHOTS:
		for sound: StringName in SHOTS[tower]:
			assert_true(float(AudioService.GAIN_DB[sound]) <= -12.0, "%s is too loud for a shot" % sound)
			assert_true(int(AudioService.GAP_MS[sound]) >= 80, "%s repeats too fast" % sound)
			assert_true(SoundBank.render_effect(sound).get_length() <= 0.45, "%s is too long for a shot" % sound)
	# The quick shooters (twice a second) are no louder than the plain pip.
	for sound: StringName in [&"shot_lighthouse", &"shot_sweeping_lamp", &"shot_woodpecker_post", &"shot_twin_beaks", &"shot_nettle_hut"]:
		assert_true(float(AudioService.GAIN_DB[sound]) <= float(AudioService.GAIN_DB[&"fired"]), sound)


func test_a_busy_round_of_every_new_shot_stays_under_the_shot_cap() -> void:
	var all: Array[Dictionary] = []
	for tower: StringName in SHOTS:
		for spec: int in [-1, 0, 1]:
			for i: int in 3:
				all.append(_shot(tower, spec, Vector2i(i + spec + 1, 2)))
	var most: int = 0
	for round_index: int in 8:
		service.play_events(all)
		var shots: int = 0
		for sound: StringName in AudioService.SHOT_IDS:
			shots += service.voice_count(sound)
			assert_true(service.voice_count(sound) <= AudioService.MAX_SAME)
		most = maxi(most, shots)
		assert_true(shots <= AudioService.MAX_SHOTS, "%d shots at once" % shots)
		assert_true(service.voice_count() <= AudioService.VOICES)
		OS.delay_msec(100)
	assert_eq(most, AudioService.MAX_SHOTS)


# Tower hits.

func test_a_hit_picks_its_sound_by_the_attacker() -> void:
	assert_eq(AudioService.sound_for(_hit(&"lobber")), &"tower_pebbled")
	assert_eq(AudioService.sound_for(_hit(&"cragback")), &"tower_boulder")
	# Regions 9 and 15: the Goldnose has its own sound now (test_regions_14_15_audio.gd).
	assert_eq(AudioService.sound_for(_hit(&"gnawler")), &"tower_bitten")
	assert_eq(AudioService.sound_for(_hit(&"rumblefoot")), &"tower_stomped")
	assert_eq(AudioService.sound_for(_hit(&"scamp")), &"tower_hit")
	assert_eq(AudioService.sound_for({"kind": &"tower_hit", "enemy": "lobber"}), &"tower_pebbled")
	for enemy: StringName in AudioService.HIT_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(AudioService.HIT_SOUNDS[enemy]))


func test_the_hits_of_a_burst_are_silent_because_the_burst_speaks() -> void:
	for enemy: StringName in [&"popthorn", &"boomtum"]:
		assert_eq(AudioService.sound_for(_hit(enemy)), &"", enemy)
		assert_eq(AudioService.sound_for(_hit(enemy, Vector2i(1, 1), &"gingerbread_house")), &"", enemy)
	service.play_events(_hits(&"popthorn", 6))
	service.play_events(_hits(&"boomtum", 6))
	assert_eq(service.voice_count(), 0)


func test_a_hit_on_a_decoy_is_a_crunch_unless_a_stomp_hit_everything() -> void:
	for attacker: StringName in [&"gnawler", &"lobber", &"cragback", &"goldnose", &"no_such_enemy"]:
		assert_eq(AudioService.sound_for(_hit(attacker, Vector2i(1, 1), &"gingerbread_house")), &"tower_crumbled", attacker)
		assert_ne(AudioService.sound_for(_hit(attacker, Vector2i(1, 1), &"sling_post")), &"tower_crumbled", attacker)
	assert_eq(AudioService.sound_for(_hit(&"rumblefoot", Vector2i(1, 1), &"gingerbread_house")), &"tower_stomped")
	# A hit with no tower field, as the sim sends it today, keeps the attacker's sound.
	assert_eq(AudioService.sound_for(_hit(&"gnawler")), &"tower_bitten")
	assert_eq(AudioService.sound_for({"kind": &"tower_hit", "tower": &"gingerbread_house"}), &"tower_crumbled")
	for bad: Variant in [null, 5, Vector2i(1, 1), [1]]:
		assert_eq(AudioService.sound_for({"kind": &"tower_hit", "enemy": &"lobber", "tower": bad}), &"tower_pebbled")
		assert_eq(AudioService.sound_for({"kind": &"tower_hit", "enemy": bad}), &"tower_hit")


func test_pebbles_and_crunches_are_quiet_limited_and_give_way() -> void:
	for sound: StringName in [&"tower_pebbled", &"tower_crumbled"]:
		assert_true(AudioService.OTHER_COMMON.has(sound), sound)
		assert_true(float(AudioService.GAIN_DB[sound]) <= -15.0, sound)
		assert_true(int(AudioService.GAP_MS[sound]) >= 130, sound)
	service.play_events(_hits(&"lobber", 40))
	assert_eq(service.voice_count(&"tower_pebbled"), 1)
	service.play_events(_hits(&"gnawler", 40, &"gingerbread_house"))
	assert_eq(service.voice_count(&"tower_crumbled"), 1)
	assert_eq(service.voice_count(&"tower_bitten"), 0)
	var gap: int = int(AudioService.GAP_MS[&"tower_pebbled"]) + 15
	for i: int in 10:
		service.play_events(_hits(&"lobber", 20))
		service.play_events(_hits(&"lobber", 20, &"gingerbread_house"))
		assert_true(service.voice_count(&"tower_pebbled") <= AudioService.MAX_SAME)
		assert_true(service.voice_count(&"tower_crumbled") <= AudioService.MAX_SAME)
		assert_true(service.voice_count() <= AudioService.VOICES)
		OS.delay_msec(gap)


func test_the_boulder_is_one_gentle_sound_that_always_plays() -> void:
	assert_false(AudioService.OTHER_COMMON.has(&"tower_boulder"))
	var gain: float = float(AudioService.GAIN_DB[&"tower_boulder"])
	assert_true(gain >= -12.0 and gain <= -8.0, "the boulder's gain is %f" % gain)
	service.play_events(_hits(&"cragback", 30))
	assert_eq(service.voice_count(&"tower_boulder"), 1)
	assert_eq(service.voice_count(), 1)
	_fresh()
	_fill_with_frequent()
	service.play_events(_hits(&"cragback", 1))
	assert_eq(service.voice_count(&"tower_boulder"), 1)


func test_pebble_and_crunch_pitch_varies_by_tower_cell() -> void:
	for sound: StringName in [&"tower_pebbled", &"tower_crumbled", &"held"]:
		var seen: Dictionary[float, bool] = {}
		for x: int in 6:
			seen[service._pitch_for(sound, {"cell": Vector2i(x, 1)})] = true
		assert_eq(seen.size(), AudioService.PUFF_PITCHES.size(), sound)
		assert_eq(service._pitch_for(sound, {}), 1.0, sound)
		assert_eq(service._pitch_for(sound, {"cell": "x"}), 1.0, sound)


# The new events.

func test_new_event_kinds_map_to_their_sounds() -> void:
	for kind: StringName in [&"thorns", &"held", &"burst", &"climbed"]:
		assert_eq(AudioService.EVENT_SOUNDS[kind], kind)
		assert_false(AudioService.SHOT_IDS.has(kind), "%s should not count as a shot" % kind)
		assert_eq(AudioService.sound_for(_event(kind)), kind)
		_fresh()
		service.play_events([_event(kind)] as Array[Dictionary])
		assert_eq(service.voice_count(kind), 1, "%s made no sound" % kind)
		assert_eq(service.voice_count(), 1)


func test_a_burst_is_one_sound_by_creature() -> void:
	assert_eq(AudioService.sound_for(_event(&"burst", {"enemy": &"popthorn"})), &"burst")
	assert_eq(AudioService.sound_for(_event(&"burst", {"enemy": &"boomtum"})), &"burst_big")
	assert_eq(AudioService.sound_for(_event(&"burst", {"enemy": "boomtum"})), &"burst_big")
	for bad: Variant in [null, 5, [1]]:
		assert_eq(AudioService.sound_for(_event(&"burst", {"enemy": bad})), &"burst")
	assert_eq(AudioService.sound_for({"kind": &"burst"}), &"burst")
	service.play_events(_events(&"burst", 20, {"enemy": &"popthorn"}))
	assert_eq(service.voice_count(&"burst"), 1)
	_fresh()
	service.play_events(_events(&"burst", 20, {"enemy": &"boomtum"}))
	assert_eq(service.voice_count(&"burst_big"), 1)
	assert_eq(service.voice_count(), 1)


func test_thorns_holds_and_climbs_are_quiet_spaced_and_limited() -> void:
	for kind: StringName in [&"thorns", &"held", &"climbed", &"burst"]:
		assert_true(AudioService.OTHER_COMMON.has(kind), "%s should give way" % kind)
		assert_true(float(AudioService.GAIN_DB[kind]) <= -13.0, "%s is too loud" % kind)
		assert_true(int(AudioService.GAP_MS[kind]) >= 150 or kind == &"held", kind)
	assert_true(int(AudioService.GAP_MS[&"held"]) >= 300)
	for kind: StringName in [&"thorns", &"held", &"climbed", &"burst"]:
		_fresh()
		service.play_events(_events(kind, 50))
		assert_eq(service.voice_count(kind), 1, "%s stacked in one frame" % kind)
		var gap: int = int(AudioService.GAP_MS[kind]) + 15
		for i: int in 6:
			service.play_events(_events(kind, 10))
			assert_true(service.voice_count(kind) <= AudioService.MAX_SAME)
			assert_true(service.voice_count() <= AudioService.VOICES)
			OS.delay_msec(gap)


func test_the_cuckoo_call_is_not_a_bell() -> void:
	# A hold must not be mistaken for the Lullaby Bell's chime or the repair chime.
	assert_ne(SoundBank.render_effect(&"held").data, SoundBank.render_effect(&"repaired").data)
	assert_true(SoundBank.render_effect(&"held").get_length() <= 0.6)
	assert_true(float(AudioService.GAIN_DB[&"held"]) <= -12.0)


func test_a_steal_is_heard_and_a_plain_leak_is_unchanged() -> void:
	assert_eq(AudioService.sound_for({"kind": &"leaked", "id": 3, "enemy": &"pickpocket", "lives": 0, "gold": 20}), &"stolen")
	assert_eq(AudioService.sound_for({"kind": &"leaked", "id": 3, "enemy": &"scamp", "lives": 1, "gold": 0}), &"leaked")
	assert_eq(AudioService.sound_for({"kind": &"leaked", "id": 3, "enemy": &"scamp", "lives": 1}), &"leaked")
	for bad: Variant in [null, -5, 1.5, "20", [1], true]:
		assert_eq(AudioService.sound_for({"kind": &"leaked", "gold": bad}), &"leaked", str(bad))
	assert_eq(AudioService.EVENT_SOUNDS[&"leaked"], &"leaked")
	var gain: float = float(AudioService.GAIN_DB[&"stolen"])
	assert_true(gain >= -10.0 and gain <= -6.0, "the steal's gain is %f" % gain)
	assert_false(AudioService.OTHER_COMMON.has(&"stolen"))
	assert_true(int(AudioService.GAP_MS[&"stolen"]) >= 200)
	var steals: Array[Dictionary] = []
	for i: int in 12:
		steals.append({"kind": &"leaked", "id": i, "enemy": &"pickpocket", "lives": 0, "gold": 20})
	service.play_events(steals)
	assert_eq(service.voice_count(&"stolen"), 1)
	assert_eq(service.voice_count(&"leaked"), 0)
	_fresh()
	_fill_with_frequent()
	service.play_events([steals[0]] as Array[Dictionary])
	assert_eq(service.voice_count(&"stolen"), 1)


func test_coins_from_a_well_replace_the_puff() -> void:
	var rich: Dictionary = {"kind": &"defeated", "id": 5, "enemy": &"scamp", "pos": Vector2i(1, 1), "gold": 12, "extra": 2}
	var plain: Dictionary = {"kind": &"defeated", "id": 5, "enemy": &"scamp", "pos": Vector2i(1, 1), "gold": 12, "extra": 0}
	assert_eq(AudioService.sound_for(rich), &"defeated_coins")
	assert_eq(AudioService.sound_for(plain), &"defeated")
	var old: Dictionary = plain.duplicate()
	old.erase("extra")
	assert_eq(AudioService.sound_for(old), &"defeated")
	for bad: Variant in [null, -1, 2.5, "2", [2]]:
		rich["extra"] = bad
		assert_eq(AudioService.sound_for(rich), &"defeated", str(bad))
	assert_true(AudioService.OTHER_COMMON.has(&"defeated_coins"))
	assert_true(float(AudioService.GAIN_DB[&"defeated_coins"]) <= -11.0)
	# The coin puff is as quiet as the plain one, and spaced no less.
	assert_true(float(AudioService.GAIN_DB[&"defeated_coins"]) <= float(AudioService.GAIN_DB[&"defeated"]))
	assert_true(int(AudioService.GAP_MS[&"defeated_coins"]) >= int(AudioService.GAP_MS[&"defeated"]))
	var seen: Dictionary[float, bool] = {}
	for id: int in 6:
		seen[service._pitch_for(&"defeated_coins", {"id": id})] = true
	assert_eq(seen.size(), AudioService.PUFF_PITCHES.size())
	service.play_events(_events(&"defeated", 40, {"extra": 3}))
	assert_eq(service.voice_count(&"defeated_coins"), 1)
	assert_eq(service.voice_count(&"defeated"), 0)
	_fresh()
	_fill_with_frequent()
	service.play_events([_event(&"defeated", {"extra": 3})] as Array[Dictionary])
	assert_eq(service.voice_count(&"defeated_coins"), 0)


func test_a_drumkin_or_boomtum_arrives_with_a_drum() -> void:
	assert_eq(AudioService.sound_for(_event(&"spawned", {"enemy": &"drumkin"})), &"spawned_drum")
	assert_eq(AudioService.sound_for(_event(&"spawned", {"enemy": &"boomtum"})), &"spawned_boom")
	assert_eq(AudioService.sound_for(_event(&"spawned", {"enemy": &"scamp"})), &"spawned")
	assert_eq(AudioService.sound_for({"kind": &"spawned"}), &"spawned")
	assert_eq(AudioService.sound_for(_event(&"spawned", {"enemy": 5})), &"spawned")
	service.play_events(_events(&"spawned", 30, {"enemy": &"drumkin"}))
	assert_eq(service.voice_count(&"spawned_drum"), 1)
	assert_eq(service.voice_count(&"spawned"), 0)
	_fresh()
	service.play_events(_events(&"spawned", 5, {"enemy": &"boomtum"}))
	assert_eq(service.voice_count(&"spawned_boom"), 1)
	assert_true(AudioService.OTHER_COMMON.has(&"spawned_drum"))
	assert_false(AudioService.OTHER_COMMON.has(&"spawned_boom"))


# The mix.

func test_the_frequent_sounds_give_way_and_the_messages_do_not() -> void:
	for sound: StringName in FREQUENT:
		assert_true(AudioService.OTHER_COMMON.has(sound), "%s should give way" % sound)
	for sound: StringName in MESSAGES:
		assert_false(AudioService.OTHER_COMMON.has(sound), "%s carries a message and should play" % sound)
		assert_false(AudioService.SHOT_IDS.has(sound))
	var frequent_events: Array[Dictionary] = [
		_event(&"thorns"), _event(&"held"), _event(&"burst"), _event(&"climbed"),
		_event(&"defeated", {"extra": 2}), _event(&"spawned", {"enemy": &"drumkin"}),
		_hit(&"lobber"), _hit(&"gnawler", Vector2i(1, 1), &"gingerbread_house"),
	]
	var message_events: Array[Dictionary] = [
		_event(&"leaked", {"gold": 20, "lives": 0}), _event(&"burst", {"enemy": &"boomtum"}),
		_event(&"spawned", {"enemy": &"boomtum"}), _hit(&"cragback"),
	]
	_fresh()
	_fill_with_frequent()
	service.play_events(frequent_events)
	for sound: StringName in FREQUENT:
		assert_eq(service.voice_count(sound), 0, "%s did not give way" % sound)
	service.play_events(message_events)
	for sound: StringName in MESSAGES:
		assert_eq(service.voice_count(sound), 1, "%s was swallowed" % sound)
	assert_true(service.voice_count() <= AudioService.VOICES)


func test_a_big_late_wave_of_every_new_sound_stays_inside_every_cap() -> void:
	var round_events: Array[Dictionary] = []
	for tower: StringName in SHOTS:
		for spec: int in [-1, 0, 1]:
			round_events.append(_shot(tower, spec, Vector2i(spec + 1, 3)))
	for kind: StringName in [&"thorns", &"held", &"burst", &"climbed"]:
		round_events.append_array(_events(kind, 6))
	round_events.append_array(_events(&"burst", 3, {"enemy": &"boomtum"}))
	round_events.append_array(_events(&"defeated", 10, {"extra": 2}))
	round_events.append_array(_events(&"spawned", 6, {"enemy": &"drumkin"}))
	round_events.append_array(_events(&"leaked", 4, {"gold": 20, "lives": 0}))
	for enemy: StringName in [&"lobber", &"cragback", &"gnawler", &"rumblefoot", &"popthorn"]:
		round_events.append_array(_hits(enemy, 8, &"gingerbread_house"))
	for round_index: int in 12:
		service.play_events(round_events)
		var shots: int = 0
		for sound: StringName in AudioService.SHOT_IDS:
			shots += service.voice_count(sound)
		assert_true(shots <= AudioService.MAX_SHOTS, "%d shots at once" % shots)
		assert_true(service.voice_count() <= AudioService.VOICES, "%d voices" % service.voice_count())
		for sound: StringName in NEW_SOUNDS:
			assert_true(service.voice_count(sound) <= AudioService.MAX_SAME, sound)
		OS.delay_msec(70)


func test_the_toggle_silences_the_new_sounds() -> void:
	service.set_enabled(false)
	var all: Array[Dictionary] = [
		_shot(&"lighthouse", -1), _shot(&"woodpecker_post", 0), _shot(&"nettle_hut", 1), _shot(&"dovecote", -1),
		_event(&"thorns"), _event(&"held"), _event(&"burst"), _event(&"climbed"),
		_event(&"defeated", {"extra": 2}), _event(&"leaked", {"gold": 20, "lives": 0}),
		_event(&"spawned", {"enemy": &"drumkin"}), _hit(&"lobber"), _hit(&"cragback"),
		_hit(&"gnawler", Vector2i(1, 1), &"gingerbread_house"),
	]
	service.play_events(all)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)
	service.set_enabled(true)
	service.play_events(all)
	assert_true(service.voice_count() >= 8)
	service.set_enabled(false)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)
	# The Music setting does not touch sound effects.
	service.set_enabled(true)
	service.set_music_on(false)
	service._last_start.clear()
	service.play_events([_event(&"thorns")] as Array[Dictionary])
	assert_eq(service.voice_count(&"thorns"), 1)


func test_malformed_new_events_never_crash() -> void:
	var hostile: Array[Dictionary] = [
		{"kind": &"thorns"}, {"kind": &"held", "cell": "x", "ids": 5}, {"kind": &"burst", "enemy": []},
		{"kind": &"climbed", "id": "x", "cell": null}, {"kind": &"leaked", "gold": {}},
		{"kind": &"defeated", "extra": Vector2i(1, 1), "id": 1.5}, {"kind": &"spawned", "enemy": {}},
		{"kind": &"tower_hit", "enemy": &"popthorn", "tower": 5},
		{"kind": &"tower_hit", "tower": &"gingerbread_house", "cell": "x"},
		{"kind": &"sent_home"}, {"kind": &"fluffed"}, {"kind": &"hushed"},
	]
	service.play_events(hostile)
	assert_true(service.voice_count() <= AudioService.VOICES)
	assert_eq(service._pitch_for(&"climbed", {"id": "x"}), 1.0)
	assert_eq(service._pitch_for(&"thorns", {}), 1.0)


# The sounds themselves.

func test_every_new_sound_is_built_short_soft_and_not_silent() -> void:
	var seen: Dictionary[PackedByteArray, StringName] = {}
	for sound: StringName in NEW_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(sound), sound)
		assert_true(AudioService.GAIN_DB.has(sound), sound)
		assert_true(AudioService.GAP_MS.has(sound), sound)
		assert_not_null(service._bank.stream(sound), sound)
		var wav: AudioStreamWAV = SoundBank.render_effect(sound)
		assert_not_null(wav, sound)
		assert_true(wav.get_length() > 0.05, "%s is too short to hear" % sound)
		assert_true(wav.get_length() <= 0.6, "%s is too long" % sound)
		assert_true(float(AudioService.GAIN_DB[sound]) <= -8.0, "%s is too loud" % sound)
		assert_false(seen.has(wav.data), "%s sounds the same as %s" % [sound, seen.get(wav.data, &"")])
		seen[wav.data] = sound
		var data: PackedByteArray = wav.data
		var peak: int = 0
		for i: int in range(0, data.size() - 1, 2):
			peak = maxi(peak, absi(data.decode_s16(i)))
		assert_true(peak < 32767, "%s clips" % sound)
		assert_true(peak > 3000, "%s is silent" % sound)


func test_the_event_table_only_names_built_sounds() -> void:
	for kind: StringName in AudioService.EVENT_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(AudioService.EVENT_SOUNDS[kind]), kind)
	for table: Dictionary in [AudioService.HIT_SOUNDS, AudioService.BURST_SOUNDS, AudioService.SPAWN_SOUNDS]:
		for enemy: StringName in table:
			assert_true(SoundBank.EFFECTS.has(table[enemy]), enemy)
