extends GdUnitTestSuite
## A save file edited by hand, cut by a crash or synced half by a cloud must not stop the
## game: every value of every key is replaced with garbage, then the menu, the shelf, the
## next goal, the achievements, the continue button and a new run read it.

const GARBAGE: Array = ["x", 7, -3.5, [1, "a", null], {"a": "b"}, null, true]
const NOW: int = 1_797_854_400


func _read_everything(data: Dictionary) -> void:
	MetaProgress.stars(data)
	MetaProgress.wins(data)
	MetaProgress.best_wave(data)
	MetaProgress.unlocked(data)
	MetaProgress.golden_rooms(data)
	MetaProgress.last_choice(data)
	MetaProgress.puzzles_solved(data)
	MetaProgress.puzzles_clean(data)
	MetaProgress.endless_best_wave(data)
	MetaProgress.help_off(data)
	MetaProgress.daily_best(data, "2026-12-15")
	MetaProgress.weekly_best(data, "2026-W51")
	for room: int in RoomCatalog.COUNT:
		MetaProgress.room_best_wave(data, room)
		MetaProgress.room_wins(data, room)
		MetaProgress.room_rung(data, room)
		MetaProgress.endless_list(data, room)
		for full_game: bool in [true, false]:
			MetaCatalog.room_open(data, room, full_game)
			MetaCatalog.open_rung(data, room, full_game)
			MetaCatalog.endless_open(data, room, full_game)
	for full_game: bool in [true, false]:
		NextStep.of(data, full_game)
		NextStep.affordable(data, full_game)
		MetaCatalog.can_continue(data, full_game)
		MetaProgress.next_unlock(data, full_game)
	AchievementBook.collect(data)
	AchievementBook.count(data)
	for mode: RunRequest.Mode in [RunRequest.Mode.CONTINUE, RunRequest.Mode.NEW]:
		RunRequest.mode = mode
		var start: RunStart = RunStart.create(data, true, NOW, 3)
		assert_object(start.sim).is_not_null()


func test_garbage_in_any_top_level_key() -> void:
	var keys: Array = SaveMigrations.defaults().keys()
	for key: Variant in keys:
		for junk: Variant in GARBAGE:
			var data: Dictionary = SaveMigrations.defaults()
			data[key] = junk
			data["version"] = SaveMigrations.CURRENT_VERSION
			_read_everything(SaveMigrations.migrate(data))


func test_garbage_one_level_down() -> void:
	var template: Dictionary = SaveMigrations.defaults()
	MetaProgress.record_run(template, 20, true, 12, 3000)
	for key: Variant in template.keys():
		var inner: Variant = template[key]
		if not inner is Dictionary:
			continue
		var section: Dictionary = inner
		for inner_key: Variant in section.keys():
			for junk: Variant in GARBAGE:
				var data: Dictionary = template.duplicate(true)
				var target: Dictionary = data[key]
				target[inner_key] = junk
				_read_everything(SaveMigrations.migrate(data))


func test_a_saved_run_cut_in_half_starts_a_new_run() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	RunRequest.mode = RunRequest.Mode.NEW
	var start: RunStart = RunStart.create(data, true, NOW, 5)
	var whole: Dictionary = start.sim.to_dict()
	var keys: Array = whole.keys()
	for drop: int in keys.size():
		var cut: Dictionary = whole.duplicate(true)
		cut.erase(keys[drop])
		MetaProgress.save_run(data, cut, "", "")
		_read_everything(data)
	var text: String = JSON.stringify(whole)
	@warning_ignore("integer_division")
	var half: Variant = JSON.parse_string(text.substr(0, text.length() / 2))
	var cut_text: Dictionary = {}
	if half is Dictionary:
		cut_text = half
	MetaProgress.save_run(data, cut_text, "", "")
	_read_everything(data)
