# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## E16.0: the sounds of Dawnreach (architecture 15.23, 15.25). The Rooster Coop's crow
## (the sent_home event, in three voices), the Treehouse's acorns by path, a Fluffle's
## puff (fluffed), and Old Midnight's cloak, lift, call for Fluffles and stomp: mapping,
## caps, the toggle and the mix. Event shapes are the contract's: sent_home carries
## `cell`, `id`, `enemy` and `pos`, fluffed `id`, `enemy` and `pos`.

const SHOTS: Array[StringName] = [&"shot_treehouse", &"shot_mighty_oak", &"shot_acorn_storm"]
const CROWS: Array[StringName] = [&"sent_home", &"sent_home_loud", &"sent_home_chorus"]
const NEW_SOUNDS: Array[StringName] = [
	&"sent_home", &"sent_home_loud", &"sent_home_chorus",
	&"shot_treehouse", &"shot_mighty_oak", &"shot_acorn_storm",
	&"fluffed", &"midnight_cloak", &"midnight_lift", &"midnight_call", &"tower_midnight",
]
## The new sounds that repeat in a big wave and so give way to every other sound.
const FREQUENT: Array[StringName] = [&"sent_home", &"sent_home_loud", &"sent_home_chorus", &"fluffed"]
## The finale's sounds carry a message and so always play.
const MESSAGES: Array[StringName] = [&"midnight_cloak", &"midnight_lift", &"midnight_call", &"tower_midnight"]

var service: AudioService = null


func before_each() -> void:
	service = AudioService.new()
	service.wait_until_ready()


func after_each() -> void:
	service.free()
	service = null


func _shot(spec: int, cell: Vector2i = Vector2i(1, 1)) -> Dictionary:
	var targets: Array[int] = [4]
	var at: Array[Vector2i] = [Vector2i(30000, 50000)]
	return {"kind": &"fired", "cell": cell, "tower": &"treehouse", "spec": spec, "targets": targets, "at": at}


## A sent_home event in the contract's shape. `spec` is optional and left out at -2.
func _home(id: int = 7, cell: Vector2i = Vector2i(2, 3), spec: int = -2) -> Dictionary:
	var event: Dictionary = {"kind": &"sent_home", "cell": cell, "id": id, "enemy": &"wobbler", "pos": Vector2i(30000, 50000)}
	if spec != -2:
		event["spec"] = spec
	return event


func _homes(count: int, spec: int = -2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in count:
		out.append(_home(i, Vector2i(i % 7, i / 7), spec))
	return out


func _fluffed(id: int = 7) -> Dictionary:
	return {"kind": &"fluffed", "id": id, "enemy": &"fluffle", "pos": Vector2i(30000, 50000)}


func _fluffs(count: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in count:
		out.append(_fluffed(i))
	return out


func _dig(kind: StringName, enemy: StringName) -> Dictionary:
	return {"kind": kind, "id": 3, "enemy": enemy, "pos": Vector2i(30000, 50000)}


func _call(source: StringName) -> Dictionary:
	return {"kind": &"released", "id": 3, "source": source, "enemy": &"fluffle", "count": 2, "pos": Vector2i(30000, 50000)}


func _stomp(cell: Vector2i = Vector2i(2, 3), tower: StringName = &"sling_post") -> Dictionary:
	return {"kind": &"tower_hit", "cell": cell, "tower": tower, "id": 3, "enemy": &"old_midnight", "damage": 25, "health": 75}


func _stomps(count: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in count:
		out.append(_stomp(Vector2i(i % 7, i / 7)))
	return out


func _fill_with_frequent() -> void:
	var frequent: Array[StringName] = [&"defeated", &"spawned", &"popped", &"healed"]
	for i: int in AudioService.VOICES:
		service._voice_sound[i] = frequent[i % frequent.size()]
		service._voice_end[i] = Time.get_ticks_msec() + 5000


func _fresh() -> void:
	service.set_enabled(false)
	service.set_enabled(true)
	service._last_start.clear()


func _playing_players() -> int:
	var count: int = 0
	for child: Node in service.get_children():
		if child is AudioStreamPlayer and (child as AudioStreamPlayer).playing:
			count += 1
	return count


# The crow.

func test_a_sent_home_event_is_a_crow() -> void:
	assert_eq(AudioService.EVENT_SOUNDS[&"sent_home"], &"sent_home")
	assert_eq(AudioService.sound_for(_home()), &"sent_home")
	assert_eq(AudioService.sound_for({"kind": &"sent_home"}), &"sent_home")
	# The sim's generic extras, a tower and a spec of -1, keep the plain crow.
	var generic: Dictionary = _home(1, Vector2i(1, 1), -1)
	generic["tower"] = &"rooster_coop"
	assert_eq(AudioService.sound_for(generic), &"sent_home")
	assert_false(AudioService.SHOT_IDS.has(&"sent_home"))
	assert_false(AudioService.SHOT_SOUNDS.has(&"rooster_coop"), "the coop never fires")


func test_the_crow_picks_its_voice_by_spec_when_the_event_has_one() -> void:
	assert_eq(AudioService.CROW_SOUNDS, CROWS)
	assert_eq(AudioService.sound_for(_home(1, Vector2i(1, 1), 0)), &"sent_home_loud")
	assert_eq(AudioService.sound_for(_home(1, Vector2i(1, 1), 1)), &"sent_home_chorus")
	assert_eq(AudioService.sound_for(_home(1, Vector2i(1, 1), 9)), &"sent_home")
	assert_eq(AudioService.sound_for(_home(1, Vector2i(1, 1), -1)), &"sent_home")
	assert_eq(AudioService.sound_for({"kind": &"sent_home", "spec": "x"}), &"sent_home")
	assert_eq(AudioService.sound_for({"kind": &"sent_home", "spec": 1.0}), &"sent_home")
	assert_eq(AudioService.sound_for({"kind": &"sent_home", "spec": null}), &"sent_home")
	for sound: StringName in CROWS:
		assert_not_null(service._bank.stream(sound), sound)


func test_a_crow_is_soft_rare_and_gives_way() -> void:
	for sound: StringName in CROWS:
		assert_true(AudioService.OTHER_COMMON.has(sound), "%s should give way" % sound)
		assert_true(float(AudioService.GAIN_DB[sound]) <= -16.0, "%s is too loud for a crow" % sound)
		assert_true(int(AudioService.GAP_MS[sound]) >= 1000, "%s can crow too often" % sound)
		assert_true(AudioService.CELL_PITCHED.has(sound), sound)
		assert_true(SoundBank.render_effect(sound).get_length() <= 0.65, "%s is too long" % sound)
	# The bigger voices are fuller, never quieter than the plain crow by much.
	assert_true(float(AudioService.GAIN_DB[&"sent_home_loud"]) >= float(AudioService.GAIN_DB[&"sent_home"]))
	assert_true(float(AudioService.GAIN_DB[&"sent_home_chorus"]) >= float(AudioService.GAIN_DB[&"sent_home"]))


func test_many_coops_crow_once_a_second_and_a_quarter() -> void:
	for spec: int in [-2, 0, 1]:
		_fresh()
		var sound: StringName = AudioService.sound_for(_home(1, Vector2i(1, 1), spec))
		service.play_events(_homes(40, spec))
		assert_eq(service.voice_count(sound), 1, "%s: not one crow" % sound)
		assert_eq(service.voice_count(), 1, sound)
		# A second round inside the gap adds nothing, even a moment later.
		OS.delay_msec(120)
		service.play_events(_homes(40, spec))
		assert_eq(service.voice_count(sound), 1, "%s crowed again too soon" % sound)
	# A chorus that sends two creatures home at once is one crow.
	_fresh()
	service.play_events([_home(1, Vector2i(2, 2), 1), _home(2, Vector2i(2, 2), 1)] as Array[Dictionary])
	assert_eq(service.voice_count(&"sent_home_chorus"), 1)


func test_a_crow_gives_way_when_every_voice_is_busy() -> void:
	_fresh()
	_fill_with_frequent()
	service.play_events([_home(), _home(2, Vector2i(1, 1), 0), _home(3, Vector2i(1, 1), 1)] as Array[Dictionary])
	for sound: StringName in CROWS:
		assert_eq(service.voice_count(sound), 0, "%s did not give way" % sound)


func test_the_crow_pitch_varies_by_the_coops_cell() -> void:
	for sound: StringName in CROWS:
		var seen: Dictionary[float, bool] = {}
		for x: int in 6:
			seen[service._pitch_for(sound, {"cell": Vector2i(x, 1)})] = true
		assert_eq(seen.size(), AudioService.PUFF_PITCHES.size(), sound)
		assert_eq(service._pitch_for(sound, {}), 1.0, sound)
		assert_eq(service._pitch_for(sound, {"cell": 5}), 1.0, sound)


# The Treehouse's acorns.

func test_the_treehouse_picks_its_acorn_by_path() -> void:
	var row: Array = AudioService.SHOT_SOUNDS[&"treehouse"]
	assert_eq(row, SHOTS)
	assert_eq(AudioService.sound_for(_shot(-1)), &"shot_treehouse")
	assert_eq(AudioService.sound_for(_shot(0)), &"shot_mighty_oak")
	assert_eq(AudioService.sound_for(_shot(1)), &"shot_acorn_storm")
	assert_eq(AudioService.sound_for(_shot(9)), &"shot_treehouse")
	assert_eq(AudioService.sound_for({"kind": &"fired", "tower": &"treehouse", "spec": "x"}), &"shot_treehouse")
	for sound: StringName in SHOTS:
		assert_not_null(service._bank.stream(sound), sound)
		assert_true(AudioService.SHOT_IDS.has(sound), "%s is not capped as a shot" % sound)


func test_acorns_are_soft_spaced_and_short() -> void:
	for sound: StringName in SHOTS:
		assert_true(float(AudioService.GAIN_DB[sound]) <= -14.0, "%s is too loud for a shot" % sound)
		assert_true(int(AudioService.GAP_MS[sound]) >= 80, "%s repeats too fast" % sound)
		assert_true(SoundBank.render_effect(sound).get_length() <= 0.45, "%s is too long for a shot" % sound)
	# The Acorn Storm throws three times as often, so it is the softest of the three.
	assert_true(float(AudioService.GAIN_DB[&"shot_acorn_storm"]) <= float(AudioService.GAIN_DB[&"shot_treehouse"]))
	assert_true(float(AudioService.GAIN_DB[&"shot_acorn_storm"]) <= float(AudioService.GAIN_DB[&"shot_mighty_oak"]))
	# The Mighty Oak's pop is the roundest and lowest: more length than the storm's.
	assert_true(SoundBank.render_effect(&"shot_mighty_oak").get_length() > SoundBank.render_effect(&"shot_acorn_storm").get_length())


func test_a_wood_of_treehouses_stays_under_the_shot_cap() -> void:
	var all: Array[Dictionary] = []
	for spec: int in [-1, 0, 1]:
		for i: int in 6:
			all.append(_shot(spec, Vector2i(i, spec + 1)))
	var most: int = 0
	for round_index: int in 8:
		service.play_events(all)
		var shots: int = 0
		for sound: StringName in AudioService.SHOT_IDS:
			shots += service.voice_count(sound)
		for sound: StringName in SHOTS:
			assert_true(service.voice_count(sound) <= AudioService.MAX_SAME, sound)
		most = maxi(most, shots)
		assert_true(shots <= AudioService.MAX_SHOTS, "%d shots at once" % shots)
		OS.delay_msec(100)
	assert_eq(most, AudioService.MAX_SHOTS)


# A Fluffle's puff.

func test_fluffed_is_a_faint_spaced_puff_that_gives_way() -> void:
	assert_eq(AudioService.EVENT_SOUNDS[&"fluffed"], &"fluffed")
	assert_eq(AudioService.sound_for(_fluffed()), &"fluffed")
	assert_eq(AudioService.sound_for({"kind": &"fluffed"}), &"fluffed")
	assert_false(AudioService.SHOT_IDS.has(&"fluffed"))
	assert_true(AudioService.OTHER_COMMON.has(&"fluffed"))
	assert_true(AudioService.ID_PITCHED.has(&"fluffed"))
	assert_true(float(AudioService.GAIN_DB[&"fluffed"]) <= -18.0)
	assert_true(int(AudioService.GAP_MS[&"fluffed"]) >= 300)
	assert_true(SoundBank.render_effect(&"fluffed").get_length() <= 0.45)


func test_a_meadow_of_fluffles_is_one_puff_at_a_time() -> void:
	service.play_events(_fluffs(40))
	assert_eq(service.voice_count(&"fluffed"), 1)
	assert_eq(service.voice_count(), 1)
	var gap: int = int(AudioService.GAP_MS[&"fluffed"]) + 15
	for i: int in 4:
		OS.delay_msec(gap)
		service.play_events(_fluffs(20))
		assert_true(service.voice_count(&"fluffed") <= AudioService.MAX_SAME)
	_fresh()
	_fill_with_frequent()
	service.play_events(_fluffs(3))
	assert_eq(service.voice_count(&"fluffed"), 0, "the puff did not give way")
	var seen: Dictionary[float, bool] = {}
	for id: int in 6:
		seen[service._pitch_for(&"fluffed", {"id": id})] = true
	assert_eq(seen.size(), AudioService.PUFF_PITCHES.size())
	assert_eq(service._pitch_for(&"fluffed", {"id": "x"}), 1.0)


func test_the_puff_is_a_breath_that_swells_and_fades() -> void:
	var data: PackedByteArray = SoundBank.render_effect(&"fluffed").data
	var count: int = data.size() / 2
	assert_true(absi(data.decode_s16(0)) < 800, "the puff starts with a click")
	assert_true(absi(data.decode_s16((count - 1) * 2)) < 800, "the puff ends with a click")
	var edge: int = 0
	var middle: int = 0
	for i: int in range(0, count / 12):
		edge = maxi(edge, absi(data.decode_s16(i * 2)))
	for i: int in range(count * 2 / 10, count * 5 / 10):
		middle = maxi(middle, absi(data.decode_s16(i * 2)))
	assert_true(middle > edge * 2, "the puff has no swell")


# Old Midnight.

func test_old_midnights_cloak_and_lift_are_its_own_sounds() -> void:
	assert_eq(AudioService.sound_for(_dig(&"burrowed", &"old_midnight")), &"midnight_cloak")
	assert_eq(AudioService.sound_for(_dig(&"surfaced", &"old_midnight")), &"midnight_lift")
	# Burrowbelly's dig is unchanged.
	assert_eq(AudioService.sound_for(_dig(&"burrowed", &"burrowbelly")), &"burrowed")
	assert_eq(AudioService.sound_for(_dig(&"surfaced", &"burrowbelly")), &"surfaced")
	assert_eq(AudioService.sound_for({"kind": &"burrowed"}), &"burrowed")
	assert_eq(AudioService.sound_for({"kind": &"surfaced", "enemy": 5}), &"surfaced")
	assert_eq(AudioService.sound_for({"kind": &"burrowed", "enemy": "old_midnight"}), &"midnight_cloak")


func test_old_midnights_call_is_its_own_sound_by_source() -> void:
	assert_eq(AudioService.sound_for(_call(&"old_midnight")), &"midnight_call")
	assert_eq(AudioService.sound_for(_call(&"grumblesack")), &"released")
	assert_eq(AudioService.sound_for({"kind": &"released"}), &"released")
	assert_eq(AudioService.sound_for({"kind": &"released", "source": [], "enemy": &"fluffle"}), &"released")


func test_old_midnights_stomp_is_one_sound_for_every_tower() -> void:
	assert_eq(AudioService.HIT_SOUNDS[&"old_midnight"], &"tower_midnight")
	assert_true(AudioService.AREA_HITS.has(&"tower_midnight"))
	assert_eq(AudioService.sound_for(_stomp()), &"tower_midnight")
	# A decoy among the towers adds no crunch of its own.
	assert_eq(AudioService.sound_for(_stomp(Vector2i(1, 1), &"gingerbread_house")), &"tower_midnight")
	var blow: Array[Dictionary] = _stomps(20)
	blow.append(_stomp(Vector2i(6, 6), &"gingerbread_house"))
	service.play_events(blow)
	assert_eq(service.voice_count(&"tower_midnight"), 1)
	assert_eq(service.voice_count(&"tower_crumbled"), 0)
	assert_eq(service.voice_count(), 1)
	assert_false(AudioService.OTHER_COMMON.has(&"tower_midnight"))


func test_the_finale_is_heard_but_never_loud() -> void:
	for sound: StringName in MESSAGES:
		assert_false(AudioService.OTHER_COMMON.has(sound), "%s carries a message and should play" % sound)
		var gain: float = float(AudioService.GAIN_DB[sound])
		assert_true(gain >= -13.0 and gain <= -9.0, "%s gain is %f" % [sound, gain])
		assert_true(int(AudioService.GAP_MS[sound]) >= 500, sound)
		assert_true(SoundBank.render_effect(sound).get_length() <= 0.95, "%s is too long" % sound)
	_fresh()
	_fill_with_frequent()
	var all: Array[Dictionary] = [
		_dig(&"burrowed", &"old_midnight"), _dig(&"surfaced", &"old_midnight"),
		_call(&"old_midnight"), _stomp(),
	]
	service.play_events(all)
	for sound: StringName in MESSAGES:
		assert_eq(service.voice_count(sound), 1, "%s was swallowed" % sound)
	assert_true(service.voice_count() <= AudioService.VOICES)


func test_two_old_midnights_are_one_sound_each() -> void:
	# Double Trouble brings two bosses: their cloaks, calls and stomps share one sound.
	_fresh()
	var both: Array[Dictionary] = []
	for i: int in 2:
		both.append(_dig(&"burrowed", &"old_midnight"))
		both.append(_call(&"old_midnight"))
		both.append_array(_stomps(10))
	service.play_events(both)
	for sound: StringName in [&"midnight_cloak", &"midnight_call", &"tower_midnight"]:
		assert_eq(service.voice_count(sound), 1, sound)


# The mix.

func test_the_frequent_sounds_give_way_and_the_messages_do_not() -> void:
	for sound: StringName in FREQUENT:
		assert_true(AudioService.OTHER_COMMON.has(sound), "%s should give way" % sound)
	_fresh()
	_fill_with_frequent()
	service.play_events([_home(), _fluffed()] as Array[Dictionary])
	for sound: StringName in FREQUENT:
		assert_eq(service.voice_count(sound), 0, "%s did not give way" % sound)


func test_a_big_late_wave_with_every_new_sound_stays_inside_every_cap() -> void:
	var round_events: Array[Dictionary] = []
	# Earlier regions' busiest sounds, so the new ones are tried among the old.
	for tower: StringName in [&"firefly_jar", &"lighthouse", &"woodpecker_post", &"nettle_hut", &"dovecote", &"kite_post", &"fox_den"]:
		for spec: int in [-1, 0, 1]:
			var targets: Array[int] = [4]
			var at: Array[Vector2i] = [Vector2i(30000, 50000)]
			round_events.append({"kind": &"fired", "cell": Vector2i(spec + 1, 3), "tower": tower, "spec": spec, "targets": targets, "at": at})
	for spec: int in [-1, 0, 1]:
		for i: int in 5:
			round_events.append(_shot(spec, Vector2i(spec + 1 + i, 3)))
	for spec: int in [-2, 0, 1]:
		round_events.append_array(_homes(8, spec))
	round_events.append_array(_fluffs(20))
	for enemy: StringName in [&"old_midnight", &"squallwing", &"rumblefoot", &"dropper", &"goldnose", &"gnawler"]:
		for i: int in 8:
			round_events.append({"kind": &"tower_hit", "cell": Vector2i(i, 2), "tower": &"gingerbread_house" if i == 0 else &"sling_post", "id": 3, "enemy": enemy, "damage": 25, "health": 75})
	round_events.append(_dig(&"burrowed", &"old_midnight"))
	round_events.append(_dig(&"surfaced", &"old_midnight"))
	round_events.append(_dig(&"burrowed", &"burrowbelly"))
	round_events.append(_call(&"old_midnight"))
	round_events.append_array(_stomps(12))
	for kind: StringName in [&"thorns", &"held", &"burst", &"climbed", &"mended", &"hushed", &"spawned", &"popped", &"defeated"]:
		for i: int in 5:
			round_events.append({"kind": kind, "id": i, "cell": Vector2i(i, 1), "enemy": &"fluffle", "pos": Vector2i(1, 1)})
	for round_index: int in 14:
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
		_shot(-1), _shot(0), _home(), _home(2, Vector2i(1, 1), 1), _fluffed(),
		_dig(&"burrowed", &"old_midnight"), _call(&"old_midnight"), _stomp(),
	]
	service.play_events(all)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)
	service.set_enabled(true)
	service.play_events(all)
	assert_true(service.voice_count() >= 7)
	service.set_enabled(false)
	assert_eq(service.voice_count(), 0)
	assert_eq(_playing_players(), 0)
	# The Music setting does not touch sound effects.
	service.set_enabled(true)
	service.set_music_on(false)
	service._last_start.clear()
	service.play_events([_fluffed()] as Array[Dictionary])
	assert_eq(service.voice_count(&"fluffed"), 1)


func test_malformed_new_events_never_crash() -> void:
	var hostile: Array[Dictionary] = [
		{"kind": &"sent_home", "id": "x", "cell": "x", "spec": []}, {"kind": &"sent_home", "cell": null},
		{"kind": &"fluffed", "id": 1.5, "enemy": [], "pos": null}, {"kind": &"fluffed", "id": "x"},
		{"kind": &"burrowed", "enemy": {}}, {"kind": &"surfaced", "enemy": null},
		{"kind": &"released", "source": 4, "enemy": &"fluffle"}, {"kind": &"released", "source": null},
		{"kind": &"tower_hit", "enemy": &"old_midnight", "tower": 5, "cell": "x"},
		{"kind": &"fired", "tower": &"treehouse", "spec": "x", "cell": null},
		{"kind": &"fired", "tower": &"treehouse", "spec": 99},
	]
	service.play_events(hostile)
	assert_true(service.voice_count() <= AudioService.VOICES)
	assert_eq(AudioService.sound_for({"kind": &"fired", "tower": &"treehouse", "spec": 99}), &"shot_treehouse")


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
		assert_true(wav.get_length() > 0.1, "%s is too short to hear" % sound)
		assert_true(wav.get_length() <= 0.95, "%s is too long" % sound)
		assert_true(float(AudioService.GAIN_DB[sound]) <= -9.0, "%s is too loud" % sound)
		assert_false(seen.has(wav.data), "%s sounds the same as %s" % [sound, seen.get(wav.data, &"")])
		seen[wav.data] = sound
		var data: PackedByteArray = wav.data
		var peak: int = 0
		for i: int in range(0, data.size() - 1, 2):
			peak = maxi(peak, absi(data.decode_s16(i)))
		assert_true(peak < 32767, "%s clips" % sound)
		assert_true(peak > 2500, "%s is silent" % sound)


func test_the_three_crows_differ_in_length_and_pitch() -> void:
	var plain: AudioStreamWAV = SoundBank.render_effect(&"sent_home")
	var loud: AudioStreamWAV = SoundBank.render_effect(&"sent_home_loud")
	var chorus: AudioStreamWAV = SoundBank.render_effect(&"sent_home_chorus")
	# The Loud Rooster holds its note longer than the plain crow.
	assert_true(loud.get_length() > plain.get_length())
	assert_true(chorus.get_length() > plain.get_length())
	assert_ne(plain.data, loud.data)
	assert_ne(loud.data, chorus.data)


func test_the_cloak_and_the_lift_are_not_the_same_sound() -> void:
	assert_ne(SoundBank.render_effect(&"midnight_cloak").data, SoundBank.render_effect(&"midnight_lift").data)
	assert_ne(SoundBank.render_effect(&"midnight_cloak").data, SoundBank.render_effect(&"burrowed").data)


func test_the_event_table_only_names_built_sounds() -> void:
	for kind: StringName in AudioService.EVENT_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(AudioService.EVENT_SOUNDS[kind]), kind)
	for table: Dictionary in [AudioService.CLOAK_SOUNDS, AudioService.LIFT_SOUNDS, AudioService.CALL_SOUNDS, AudioService.HIT_SOUNDS]:
		for key: StringName in table:
			assert_true(SoundBank.EFFECTS.has(table[key]), key)
	for sound: StringName in AudioService.CROW_SOUNDS:
		assert_true(SoundBank.EFFECTS.has(sound), sound)
	for tower: StringName in AudioService.SHOT_SOUNDS:
		for sound: StringName in AudioService.SHOT_SOUNDS[tower]:
			assert_true(SoundBank.EFFECTS.has(sound), sound)
