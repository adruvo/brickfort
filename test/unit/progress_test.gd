extends GdUnitTestSuite
## Records, lists, achievements and the "what comes next" line: MetaProgress,
## AchievementCatalog, AchievementBook, NextStep, RunStart and RunBook.

const BEDROOM: int = RoomCatalog.Room.BEDROOM
const KITCHEN: int = RoomCatalog.Room.KITCHEN
## 2026-12-13 12:00 UTC, a Sunday.
const NOON: int = 1797163200


func after_test() -> void:
	RunRequest.reset()


func _data(best: int, wins: int, rung: int) -> Dictionary:
	var data: Dictionary = SaveMigrations.defaults()
	data["profile"]["best_wave"] = best
	data["profile"]["wins"] = wins
	data["rooms"] = {"bedroom": {"best_wave": best, "wins": wins, "rung": rung}}
	return data


func test_week_key_follows_the_iso_calendar() -> void:
	assert_str(RunStart.date_key(NOON)).is_equal("2026-12-13")
	assert_str(MetaProgress.week_key(NOON)).is_equal("2026-W50")
	assert_str(MetaProgress.week_key(NOON + 86400)).is_equal("2026-W51")
	# 2027-01-01 is a Friday and still belongs to the last week of 2026.
	assert_str(MetaProgress.week_key(1798761600)).is_equal("2026-W53")
	assert_str(MetaProgress.week_key(1798761600 + 3 * 86400)).is_equal("2027-W01")


func test_records_only_grow() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	MetaProgress.add_record(data, "pops", 30)
	MetaProgress.add_record(data, "pops", 12)
	MetaProgress.add_record(data, "pops", -5)
	assert_int(MetaProgress.record(data, "pops")).is_equal(42)
	MetaProgress.raise_record(data, "longest_walk", 33)
	MetaProgress.raise_record(data, "longest_walk", 20)
	assert_int(MetaProgress.record(data, "longest_walk")).is_equal(33)
	assert_int(MetaProgress.record({"records": "nope"}, "pops")).is_equal(0)


func test_endless_list_is_sorted_and_short() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(MetaProgress.record_endless(data, KITCHEN, 9, 900, "a")).is_equal(1)
	assert_int(MetaProgress.record_endless(data, KITCHEN, 12, 1300, "b")).is_equal(1)
	assert_int(MetaProgress.record_endless(data, KITCHEN, 10, 1000, "c")).is_equal(2)
	for index: int in 20:
		MetaProgress.record_endless(data, KITCHEN, 5, 500 + index, "d")
	var rows: Array[Dictionary] = MetaProgress.endless_list(data, KITCHEN)
	assert_int(rows.size()).is_equal(MetaProgress.ENDLESS_ROWS)
	assert_int(rows[0]["score"]).is_equal(1300)
	assert_int(MetaProgress.record_endless(data, KITCHEN, 1, 100, "e")).is_equal(0)
	assert_int(MetaProgress.endless_best_wave(data)).is_equal(12)
	assert_array(MetaProgress.endless_list(data, BEDROOM)).is_empty()


func test_puzzle_marks_pay_stars_once() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(MetaProgress.record_puzzle(data, "hairpin", true)).is_equal(1)
	assert_int(MetaProgress.record_puzzle(data, "hairpin", true)).is_equal(0)
	assert_int(MetaProgress.record_puzzle(data, "hairpin", false)).is_equal(1)
	assert_int(MetaProgress.record_puzzle(data, "long_way", false)).is_equal(2)
	assert_int(MetaProgress.stars(data)).is_equal(4)
	assert_int(MetaProgress.puzzles_clean(data)).is_equal(2)


func test_every_achievement_has_a_source_texts_and_a_reachable_goal() -> void:
	var ids: PackedStringArray = AchievementCatalog.ids()
	assert_int(ids.size()).is_equal(AchievementCatalog.ITEMS.size())
	var seen: Dictionary[String, bool] = {}
	var empty: Dictionary = SaveMigrations.defaults()
	for id: String in ids:
		seen[id] = true
		assert_int(AchievementCatalog.goal(id)).is_greater(0)
		assert_int(AchievementCatalog.progress(empty, id)).is_equal(0)
		for key: String in [AchievementCatalog.name_key(id), AchievementCatalog.text_key(id)]:
			assert_str(TranslationServer.translate(key)).is_not_equal(key)
	assert_int(seen.size()).is_equal(AchievementCatalog.ITEMS.size())
	assert_int(AchievementCatalog.goal("shelf_all")).is_equal(MetaCatalog.ids().size())
	assert_int(AchievementCatalog.goal("puzzle_40")).is_equal(PuzzleCatalog.count())
	assert_int(AchievementCatalog.goal("golden_all")).is_equal(RoomCatalog.HOUSE)
	assert_int(AchievementCatalog.progress(empty, "nothing")).is_equal(0)
	# The endless run in every room counts the room that got the least far.
	MetaProgress.record_endless(empty, BEDROOM, 25, 3000, "x")
	assert_int(AchievementCatalog.progress(empty, "endless_rooms")).is_equal(0)
	for room: int in RoomCatalog.COUNT:
		MetaProgress.record_endless(empty, room, 7 + room, 900, "x")
	assert_int(AchievementCatalog.progress(empty, "endless_rooms")).is_equal(7 + 1)


func test_a_finished_profile_has_all_achievements() -> void:
	var data: Dictionary = _data(20, 9, 10)
	for room: String in RoomCatalog.IDS:
		data["rooms"][room] = {"best_wave": 20, "wins": 9, "rung": 10}
	data["unlocked"] = Array(MetaCatalog.ids())
	for id: String in PuzzleCatalog.ids():
		MetaProgress.record_puzzle(data, id, false)
	for room: int in RoomCatalog.COUNT:
		MetaProgress.record_endless(data, room, 10, 1500, "x")
	MetaProgress.record_endless(data, BEDROOM, 20, 2000, "x")
	for id: String in [
		"waves",
		"pops",
		"bosses",
		"dailies",
		"weeklies",
		"clean_wins",
		"jack_pops",
		"train_pops",
		"daily_wins",
	]:
		MetaProgress.add_record(data, id, 10000)
	MetaProgress.add_record(data, "few_toys_wins", 1)
	MetaProgress.raise_record(data, "longest_walk", 70)
	for deed: int in DeedCatalog.COUNT:
		MetaProgress.mark_deed(data, deed)
	MetaProgress.raise_record(data, NightCatalog.RECORD, 7 * NightCatalog.ROOMS)
	assert_int(AchievementBook.collect(data).size()).is_equal(AchievementCatalog.ITEMS.size())
	assert_int(AchievementBook.count(data)).is_equal(AchievementCatalog.ITEMS.size())
	# They are new only once.
	assert_int(AchievementBook.collect(data).size()).is_equal(0)


func test_sync_tells_the_platform_what_it_does_not_know() -> void:
	var backend: NullBackend = NullBackend.new(create_temp_dir("ach").path_join("platform.json"))
	backend.initialize()
	var data: Dictionary = _data(20, 1, 0)
	AchievementBook.collect(data)
	AchievementSync.send(data, backend)
	assert_bool(backend.is_achievement_unlocked("ACH_FIRST_WIN")).is_true()
	assert_bool(backend.is_achievement_unlocked("ACH_LADDER_5")).is_false()
	assert_bool(backend.has_online_boards()).is_false()


## The way of a player who wins everything at once, as docs/road.md draws it.
func test_next_step_leads_from_the_first_start_to_the_ending() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.FIRST_RUN)
	var way: PackedStringArray = PackedStringArray()
	for run: int in 9:
		var step: NextStep = NextStep.of(data, true)
		assert_bool(step.request()).is_true()
		_play(data)
		way.append(str(NextStep.Kind.keys()[step.kind]) + " " + RoomCatalog.IDS[step.room])
	(
		assert_array(way)
		. is_equal(
			PackedStringArray(
				[
					"FIRST_RUN bedroom",
					"WIN_ROOM kitchen",
					"DEED bedroom",
					"WIN_ROOM bathroom",
					"SHORT_NIGHT bedroom",
					"WIN_ROOM attic",
					"DEED kitchen",
					"CLIMB bedroom",
					"WIN_ROOM garden",
				]
			)
		)
	)
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.FIRST_PUZZLE)
	MetaProgress.record_puzzle(data, "long_way", false)
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.TRY_NIGHT)
	MetaProgress.record_night(data, 1, 2, 0)
	data["profile"]["stars"] = 0
	MetaProgress.add_record(data, "runs", 1 - MetaProgress.record(data, "runs") % 2)
	# The first step was won on the way: now the endless run is worth a look.
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.TRY_ENDLESS)
	MetaProgress.record_endless(data, BEDROOM, 11, 1200, "x")
	var climb: NextStep = NextStep.of(data, true)
	assert_int(climb.kind).is_equal(NextStep.Kind.CLIMB)
	assert_int(climb.rung).is_equal(2)
	# Every other time a box, and after the box the climb goes on.
	MetaProgress.add_record(data, "runs", 1)
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.PUZZLE)
	Road.rest(data)
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.CLIMB)


## Books the requested run as won, takes the toy and leaves the stars.
func _play(data: Dictionary) -> void:
	var start: RunStart = RunStart.create(data, true, NOON, 5)
	start.sim.phase = TdSim.Phase.WON
	start.sim.waves_cleared = WaveTable.COUNT
	if NightRun.plan_of(start.sim) != null:
		# The booking of a night has its own tests.
		MetaProgress.record_night(data, NightCatalog.SHORT_NIGHT, NightCatalog.SHORT, 0)
		Road.walk(data, Road.NIGHT_PLACE, 6, 0)
	else:
		RunBook.finish(data, start, true, NOON)
	while ToyGifts.waiting(data, true) > 0:
		ToyGifts.take(data, ToyGifts.offer(data, true)[0], true)
	data["profile"]["stars"] = 0
	RunRequest.reset()


func test_nobody_is_sent_into_one_room_three_times_in_a_row() -> void:
	var data: Dictionary = _data(9, 0, -1)
	data["trail"] = ["bedroom"]
	var step: NextStep = NextStep.of(data, true)
	assert_int(step.kind).is_equal(NextStep.Kind.WIN_ROOM)
	assert_bool(step.is_run_in(BEDROOM, 0)).is_true()
	assert_str(step.sentence(tr)).contains("9")
	data["trail"] = ["bedroom", "bedroom"]
	# Only one room is open: a box in between.
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.FIRST_PUZZLE)
	# Two evenings past wave 8 opened the kitchen.
	data["halves"] = 2
	step = NextStep.of(data, true)
	assert_int(step.kind).is_equal(NextStep.Kind.WIN_ROOM)
	assert_int(step.room).is_equal(KITCHEN)
	# Stars to spend are a dot on the shelf, never the goal of the evening.
	data["profile"]["stars"] = 99
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.WIN_ROOM)
	data["gifts"] = {"waiting": 1}
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.GIFT)


func test_next_step_at_the_end_of_everything() -> void:
	var data: Dictionary = _data(20, 5, 10)
	for room: String in RoomCatalog.IDS:
		data["rooms"][room] = {"best_wave": 20, "wins": 5, "rung": 10}
	data["unlocked"] = Array(MetaCatalog.ids())
	MetaProgress.record_puzzle(data, "long_way", false)
	MetaProgress.record_endless(data, BEDROOM, 11, 1200, "x")
	MetaProgress.record_night(data, 1, NightCatalog.ROOMS, 0)
	MetaProgress.add_record(data, "runs", NextStep.NIGHT_EVERY)
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.BEAT_NIGHT)
	MetaProgress.add_record(data, "runs", 1)
	Road.rest(data)
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.DEED)
	for deed: int in DeedCatalog.COUNT:
		MetaProgress.mark_deed(data, deed)
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.PUZZLE)
	for id: String in PuzzleCatalog.ids():
		MetaProgress.record_puzzle(data, id, false)
	var step: NextStep = NextStep.of(data, true)
	assert_int(step.kind).is_equal(NextStep.Kind.BEAT_NIGHT)
	assert_int(step.need).is_equal(2)
	MetaProgress.add_record(data, "runs", 1)
	step = NextStep.of(data, true)
	assert_int(step.kind).is_equal(NextStep.Kind.BEAT_ENDLESS)
	assert_int(step.need).is_equal(12)


func test_next_step_of_the_free_version_ends_at_the_full_game() -> void:
	var data: Dictionary = _data(20, 3, LadderCatalog.FREE_MAX)
	data["unlocked"] = Array(MetaCatalog.ids())
	assert_int(NextStep.of(data, false).kind).is_equal(NextStep.Kind.FIRST_PUZZLE)
	for index: int in PuzzleCatalog.FREE:
		MetaProgress.record_puzzle(data, PuzzleCatalog.ids()[index], false)
	assert_int(NextStep.of(data, false).kind).is_equal(NextStep.Kind.DEED)
	for deed: int in DeedCatalog.of_room(BEDROOM):
		MetaProgress.mark_deed(data, deed)
	var step: NextStep = NextStep.of(data, false)
	assert_int(step.kind).is_equal(NextStep.Kind.FULL_GAME)
	assert_bool(step.request()).is_false()


func test_every_next_step_has_texts_and_requests_its_run() -> void:
	for id: String in NextStep.Kind.keys():
		var whims: Array[int] = [WhimCatalog.Whim.BISCUIT]
		var step: NextStep = NextStep.new()
		step.kind = NextStep.Kind[id]
		step.puzzle = 1 if id.contains("PUZZLE") else -1
		step.deed = DeedCatalog.Deed.SHORT_WAY if id == "DEED" else DeedCatalog.NONE
		step.whims = whims if id == "WHIM" else step.whims
		assert_str(step.sentence(tr)).is_not_equal(step.text_key())
		assert_str(step.sentence(tr)).not_contains("{")
		assert_str(tr(step.button_key())).is_not_equal(step.button_key())
		RunRequest.reset()
		var runs: bool = step.request()
		assert_bool(runs).is_equal(not id in ["FULL_GAME", "GIFT"])
		if id.contains("PUZZLE"):
			assert_int(RunRequest.mode).is_equal(RunRequest.Mode.PUZZLE)
		elif id.contains("ENDLESS"):
			assert_int(RunRequest.mode).is_equal(RunRequest.Mode.ENDLESS)


func _start(data: Dictionary, mode: RunRequest.Mode, full_game: bool = true) -> RunStart:
	RunRequest.mode = mode
	return RunStart.create(data, full_game, NOON, 5)


func test_run_start_obeys_the_profile_and_the_free_version() -> void:
	var fresh: Dictionary = SaveMigrations.defaults()
	assert_bool(_start(fresh, RunRequest.Mode.ENDLESS).sim.plan.endless).is_false()
	var won: Dictionary = _data(20, 3, 0)
	assert_bool(_start(won, RunRequest.Mode.ENDLESS).sim.plan.endless).is_true()
	assert_bool(_start(won, RunRequest.Mode.ENDLESS, false).sim.plan.endless).is_false()
	assert_str(_start(won, RunRequest.Mode.WEEKLY).week).is_equal("2026-W50")
	assert_str(_start(won, RunRequest.Mode.WEEKLY, false).week).is_empty()
	RunRequest.puzzle = 9
	assert_bool(_start(won, RunRequest.Mode.PUZZLE).is_puzzle()).is_false()
	RunRequest.puzzle = 1
	assert_bool(_start(won, RunRequest.Mode.PUZZLE, false).is_puzzle()).is_true()


func test_daily_and_weekly_are_the_same_for_everybody() -> void:
	var one: RunStart = _start(SaveMigrations.defaults(), RunRequest.Mode.DAILY)
	var two: RunStart = _start(_data(20, 3, 4), RunRequest.Mode.DAILY)
	assert_str(one.daily_key).is_equal("2026-12-13")
	assert_int(one.sim.run_seed).is_equal(SimRng.daily_seed(2026, 12, 13))
	assert_int(one.sim.run_seed).is_equal(two.sim.run_seed)
	assert_int(one.sim.room).is_equal(two.sim.room)
	var weekly: RunStart = _start(SaveMigrations.defaults(), RunRequest.Mode.WEEKLY)
	assert_array(weekly.sim.plan.twists).is_equal(TwistCatalog.for_week("2026-W50"))
	assert_int(weekly.sim.room).is_equal(RunStart.weekly_room("2026-W50"))


func _finish(data: Dictionary, start: RunStart, waves: int, won: bool) -> RunBook:
	start.sim.waves_cleared = waves
	start.sim.phase = TdSim.Phase.WON if won else TdSim.Phase.LOST
	return RunBook.finish(data, start, true, NOON)


func test_the_books_of_the_first_three_wins_open_one_thing_after_the_other() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	var book: RunBook = _finish(data, _start(data, RunRequest.Mode.NEW), 20, true)
	assert_bool(book.toy).is_true()
	assert_array(_news(book)).contains(["RESULT_ROOM", "RESULT_KEYS"])
	assert_array(_news(book)).not_contains(["RESULT_KEEPSAKE", "RESULT_ENDLESS"])
	var second: RunBook = _finish(data, _start(data, RunRequest.Mode.NEW), 20, true)
	assert_array(_news(second)).contains(["RESULT_KEEPSAKE", "RESULT_KEYS", "RESULT_NEXT_STEP"])
	assert_array(_news(second)).not_contains(["RESULT_ENDLESS"])
	var third: RunBook = _finish(data, _start(data, RunRequest.Mode.NEW), 20, true)
	assert_array(_news(third)).contains(["RESULT_KEYS", "RESULT_ENDLESS"])
	assert_array(Array(book.achievements)).contains(["first_win", "kitchen_open", "clean_win"])
	assert_int(MetaProgress.record(data, "runs")).is_equal(3)
	assert_str(book.board).is_empty()


func _news(book: RunBook) -> Array[String]:
	var keys: Array[String] = []
	for news: Dictionary in book.news:
		keys.append(str(news["key"]))
	return keys


func test_book_of_an_endless_a_daily_and_a_weekly_run() -> void:
	var data: Dictionary = _data(20, 3, 0)
	var book: RunBook = _finish(data, _start(data, RunRequest.Mode.ENDLESS), 9, false)
	assert_int(book.place).is_equal(1)
	assert_int(book.stars).is_equal(9)
	assert_str(book.board).is_equal("endless_bedroom")
	assert_array(Array(book.achievements)).contains(["endless_8"])
	for attempt: int in 2:
		book = _finish(data, _start(data, RunRequest.Mode.DAILY), 5, false)
		assert_str(book.board).is_equal(GameConfig.daily_board("2026-12-13"))
	assert_int(MetaProgress.record(data, "dailies")).is_equal(1)
	book = _finish(data, _start(data, RunRequest.Mode.WEEKLY), 7, false)
	assert_str(book.board).is_equal("weekly_2026-W50")
	assert_int(MetaProgress.weekly_best(data, "2026-W50")).is_equal(book.score)
	assert_array(Array(book.achievements)).contains(["weekly_1"])
	# Neither of them opens anything on the ladder.
	assert_int(MetaProgress.room_rung(data, BEDROOM)).is_equal(0)
