# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
extends "res://tests/base_test.gd"
## The save fixtures never hand out a path outside user://tests/save, even when WORK was
## left empty or wrong (on 2026-12-03 an empty WORK let tests write into the repo folder).

const Fx: GDScript = preload("res://tests/save/fixtures/save_fixtures.gd")

## Through a plain variable: the parser refuses an assignment through the const.
var _fx: Variant = Fx
var _kept: String = ""


func before_each() -> void:
	_kept = Fx.work()


func after_each() -> void:
	_fx.WORK = _kept
	Fx.clean()


func test_an_empty_or_wrong_work_folder_is_set_again() -> void:
	var own: String = "%s/work_%d" % [Fx.TEST_ROOT, OS.get_process_id()]
	assert_eq(_kept, own)
	for wrong: String in ["", "data", "res://data", "user://", "user://tests/save", "user://tests/save/work_1/../.."]:
		_fx.WORK = wrong
		assert_eq(Fx.WORK, wrong, "the wrong value took hold")
		assert_eq(Fx.path("data"), own.path_join("data"), wrong)
		_fx.WORK = wrong
		Fx.fresh()
		assert_eq(Fx.WORK, own, wrong)
		assert_true(DirAccess.dir_exists_absolute(own), wrong)
