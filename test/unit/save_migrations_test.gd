extends GdUnitTestSuite


func test_defaults_are_current_version() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(SaveMigrations.version_of(data)).is_equal(SaveMigrations.CURRENT_VERSION)
	assert_bool(SaveMigrations.can_migrate(data)).is_true()
	assert_int(SaveProfile.best_score(data)).is_equal(0)


func test_version_of_handles_json_numbers_and_garbage() -> void:
	assert_int(SaveMigrations.version_of({"version": 2.0})).is_equal(2)
	assert_int(SaveMigrations.version_of({"version": 2})).is_equal(2)
	assert_int(SaveMigrations.version_of({"version": 2.5})).is_equal(0)
	assert_int(SaveMigrations.version_of({"version": "3"})).is_equal(0)
	assert_int(SaveMigrations.version_of({})).is_equal(0)


func test_v1_migrates_through_every_step() -> void:
	var data: Dictionary = SaveMigrations.migrate({"version": 1.0, "score": 42.0})
	assert_int(SaveMigrations.version_of(data)).is_equal(SaveMigrations.CURRENT_VERSION)
	assert_int(SaveProfile.best_score(data)).is_equal(42)
	assert_int(SaveProfile.runs(data)).is_equal(1)
	assert_int(SaveProfile.pickups(data)).is_equal(0)
	assert_bool(data.has("score")).is_false()
	assert_bool(data.has("unlocked")).is_true()


func test_v1_with_zero_score_has_no_runs() -> void:
	var data: Dictionary = SaveMigrations.migrate({"version": 1, "score": 0})
	assert_int(SaveProfile.runs(data)).is_equal(0)


func test_v2_migrates() -> void:
	var data: Dictionary = SaveMigrations.migrate({"version": 2, "best_score": 17, "runs": 5})
	assert_int(SaveMigrations.version_of(data)).is_equal(SaveMigrations.CURRENT_VERSION)
	assert_int(SaveProfile.best_score(data)).is_equal(17)
	assert_int(SaveProfile.runs(data)).is_equal(5)


func test_current_version_is_kept_and_missing_keys_filled() -> void:
	var source: Dictionary = {"version": 3, "profile": {"best_score": 9}, "extra": "kept"}
	var data: Dictionary = SaveMigrations.migrate(source)
	assert_int(SaveProfile.best_score(data)).is_equal(9)
	assert_int(SaveProfile.runs(data)).is_equal(0)
	assert_str(str(data["extra"])).is_equal("kept")
	assert_bool(data.has("daily")).is_true()
	assert_bool(source.has("daily")).is_false()


func test_unknown_versions_are_rejected() -> void:
	assert_dict(SaveMigrations.migrate({"version": 99})).is_empty()
	assert_dict(SaveMigrations.migrate({"version": 0})).is_empty()
	assert_dict(SaveMigrations.migrate({"score": 5})).is_empty()
	assert_bool(SaveMigrations.can_migrate({"version": 99})).is_false()


func test_wrong_value_types_do_not_crash() -> void:
	var data: Dictionary = SaveMigrations.migrate({"version": 1, "score": "many"})
	assert_int(SaveProfile.best_score(data)).is_equal(0)


func test_profile_record_run() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_bool(SaveProfile.record_run(data, 5, 5)).is_true()
	assert_bool(SaveProfile.record_run(data, 3, 3)).is_false()
	assert_bool(SaveProfile.record_run(data, 5, -2)).is_false()
	assert_int(SaveProfile.best_score(data)).is_equal(5)
	assert_int(SaveProfile.runs(data)).is_equal(3)
	assert_int(SaveProfile.pickups(data)).is_equal(8)


func test_profile_reads_from_broken_data() -> void:
	assert_int(SaveProfile.best_score({})).is_equal(0)
	assert_int(SaveProfile.best_score({"profile": "nope"})).is_equal(0)
	assert_int(SaveProfile.runs({"profile": {"runs": "x"}})).is_equal(0)
	var data: Dictionary = {}
	SaveProfile.record_run(data, 2, 2)
	assert_int(SaveProfile.best_score(data)).is_equal(2)


func test_v3_migrates_and_keeps_profile_and_unlocks() -> void:
	var source: Dictionary = {
		"version": 3,
		"profile": {"best_score": 9, "runs": 3, "pickups": 21},
		"unlocked": ["hat"],
		"daily": {"2026-12-01": 4},
	}
	var data: Dictionary = SaveMigrations.migrate(source)
	assert_int(SaveMigrations.version_of(data)).is_equal(SaveMigrations.CURRENT_VERSION)
	assert_int(SaveProfile.best_score(data)).is_equal(9)
	assert_int(MetaProgress.stars(data)).is_equal(0)
	assert_bool(MetaProgress.has_saved_run(data)).is_false()
	assert_array(MetaProgress.unlocked(data)).contains_exactly(["hat"])
	assert_bool(data.has("hints")).is_true()


func test_v3_with_broken_profile_still_migrates() -> void:
	var data: Dictionary = SaveMigrations.migrate({"version": 3, "profile": "nope"})
	assert_int(MetaProgress.stars(data)).is_equal(0)
	assert_int(SaveProfile.runs(data)).is_equal(0)


func test_v4_progress_moves_into_the_bedroom() -> void:
	var source: Dictionary = {
		"version": 4, "profile": {"best_wave": 20, "wins": 2, "stars": 5}, "run": {}, "hints": ["a"]
	}
	var data: Dictionary = SaveMigrations.migrate(source)
	assert_int(SaveMigrations.version_of(data)).is_equal(SaveMigrations.CURRENT_VERSION)
	assert_int(MetaProgress.room_best_wave(data, RoomCatalog.Room.BEDROOM)).is_equal(20)
	assert_int(MetaProgress.room_wins(data, RoomCatalog.Room.BEDROOM)).is_equal(2)
	assert_int(MetaProgress.room_rung(data, RoomCatalog.Room.BEDROOM)).is_equal(0)
	assert_int(MetaProgress.room_best_wave(data, RoomCatalog.Room.KITCHEN)).is_equal(0)
	assert_int(MetaProgress.stars(data)).is_equal(5)
	# A winner of the first version may play the kitchen right away.
	assert_bool(MetaCatalog.room_open(data, RoomCatalog.Room.KITCHEN, true)).is_true()


func test_v4_without_a_win_or_with_a_broken_profile() -> void:
	var data: Dictionary = SaveMigrations.migrate({"version": 4, "profile": {"best_wave": 6}})
	assert_int(MetaProgress.room_rung(data, RoomCatalog.Room.BEDROOM)).is_equal(-1)
	assert_int(MetaProgress.room_best_wave(data, RoomCatalog.Room.BEDROOM)).is_equal(6)
	data = SaveMigrations.migrate({"version": 4, "profile": "nope"})
	assert_int(MetaProgress.room_wins(data, RoomCatalog.Room.BEDROOM)).is_equal(0)


func test_v5_gets_empty_lists_and_keeps_the_rest() -> void:
	var source: Dictionary = {
		"version": 5,
		"profile": {"best_wave": 12, "runs": 4, "stars": 3},
		"daily": {"2026-12-01": 4, "2026-12-02": 5},
		"run": {"sim": {"seed": 1, "wave": 3}, "daily": ""},
	}
	var data: Dictionary = SaveMigrations.migrate(source)
	assert_int(MetaProgress.stars(data)).is_equal(3)
	assert_int(MetaProgress.record(data, "waves")).is_equal(12)
	assert_int(MetaProgress.record(data, "dailies")).is_equal(2)
	assert_bool(MetaProgress.has_saved_run(data)).is_true()
	for key: String in ["endless", "weekly", "puzzles"]:
		assert_dict(data[key]).is_empty()
	data = SaveMigrations.migrate({"version": 5, "profile": "nope", "daily": 3})
	assert_int(MetaProgress.record(data, "runs")).is_equal(0)


func test_v6_finds_the_parcel_for_runs_already_lost() -> void:
	var source: Dictionary = {
		"version": 6, "records": {"runs": 3}, "rooms": {"bedroom": {"best_wave": 9, "rung": -1}}
	}
	var data: Dictionary = SaveMigrations.migrate(source)
	assert_int(MetaProgress.room_losses(data, RoomCatalog.Room.BEDROOM)).is_equal(3)
	assert_bool(MetaProgress.help_off(data)).is_false()
	source["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
	data = SaveMigrations.migrate(source)
	assert_int(MetaProgress.room_losses(data, RoomCatalog.Room.BEDROOM)).is_equal(0)
	data = SaveMigrations.migrate({"version": 6, "records": 4, "rooms": {"bedroom": "nope"}})
	assert_int(MetaProgress.room_losses(data, RoomCatalog.Room.BEDROOM)).is_equal(0)


func test_v7_keeps_everything_that_was_open() -> void:
	var rooms: Dictionary = {
		"bedroom": {"best_wave": 20, "wins": 2, "rung": 5},
		"kitchen": {"best_wave": 20, "wins": 1, "rung": 0},
		"bathroom": {"best_wave": 13, "wins": 0, "rung": -1},
	}
	var unlocked: Array = ["toy_robot", "toy_top", "stickers_a"]
	var source: Dictionary = {
		"version": 7, "profile": {"stars": 31, "wins": 3}, "rooms": rooms, "unlocked": unlocked
	}
	var data: Dictionary = SaveMigrations.migrate(source)
	assert_int(SaveMigrations.version_of(data)).is_equal(SaveMigrations.CURRENT_VERSION)
	for room: int in 4:
		assert_bool(MetaCatalog.room_open(data, room, true)).is_true()
	assert_bool(MetaCatalog.room_open(data, RoomCatalog.Room.GARDEN, true)).is_false()
	assert_bool(KeepsakeCatalog.is_open(data, RoomCatalog.Room.KITCHEN)).is_true()
	assert_bool(MetaCatalog.endless_open(data, RoomCatalog.Room.BEDROOM, true)).is_true()
	assert_int(MetaCatalog.open_rung(data, RoomCatalog.Room.BEDROOM, true)).is_equal(6)
	assert_bool(MetaProgress.is_golden(data, RoomCatalog.Room.BEDROOM)).is_true()
	assert_int(MetaProgress.stars(data)).is_equal(31)
	assert_array(MetaProgress.unlocked(data)).contains_exactly(unlocked)
	# The garden is no farther away than for others who have the attic open.
	assert_int(Road.missing(data, RoomCatalog.Room.GARDEN)).is_equal(3)


func test_v7_with_broken_rooms_and_a_fresh_profile() -> void:
	var data: Dictionary = SaveMigrations.migrate({"version": 7, "rooms": "nope"})
	assert_array(data["opened"]).is_empty()
	assert_int(Road.keys(data)).is_equal(0)
	data = SaveMigrations.migrate({"version": 7, "rooms": {"bedroom": 3}})
	assert_bool(MetaCatalog.room_open(data, RoomCatalog.Room.KITCHEN, true)).is_false()
	# Got far without a win: the kitchen was open and stays it, the rest waits for its wins.
	data = SaveMigrations.migrate(
		{"version": 7, "rooms": {"bedroom": {"best_wave": 12, "wins": 0, "rung": -1}}}
	)
	assert_bool(MetaCatalog.room_open(data, RoomCatalog.Room.KITCHEN, true)).is_true()
	assert_bool(Road.keepsakes_open(data)).is_false()
	assert_bool(Road.ladder_open(data)).is_false()
