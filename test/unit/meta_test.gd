extends GdUnitTestSuite
## MetaCatalog, MetaProgress, RunRequest and ScreenFit.


func test_default_setup_is_the_free_toy_set() -> void:
	var setup: RunSetup = MetaCatalog.setup_for([], false)
	for toy: int in ToyCatalog.COUNT:
		var free: bool = MetaCatalog.unlock_of_toy(toy).is_empty()
		assert_bool(setup.allows_toy(toy)).is_equal(free)
	assert_int(setup.toys.count(true)).is_equal(3)
	assert_array(setup.studs).is_equal([BrickCatalog.Stud.BOOST])
	assert_int(setup.stickers.size()).is_equal(StickerCatalog.BASE.size())


func test_unlocks_widen_the_setup_and_full_items_need_the_full_game() -> void:
	var all: Array = Array(MetaCatalog.ids())
	var free: RunSetup = MetaCatalog.setup_for(all, false)
	assert_bool(free.allows_toy(ToyCatalog.Toy.ROBOT)).is_true()
	assert_bool(free.allows_toy(ToyCatalog.Toy.PLANE)).is_false()
	assert_int(free.shapes.size()).is_equal(BrickCatalog.BASE_SHAPES.size())
	assert_int(free.stickers.size()).is_equal(
		StickerCatalog.BASE.size() + StickerCatalog.SHEET_A.size()
	)
	var full: RunSetup = MetaCatalog.setup_for(all, true)
	assert_bool(full.toys.has(false)).is_false()
	assert_int(full.toys.size()).is_equal(ToyCatalog.COUNT)
	assert_int(full.shapes.size()).is_equal(BrickCatalog.SHAPE_COUNT)
	assert_int(full.stickers.size()).is_equal(StickerCatalog.all().size())
	assert_int(full.studs.size()).is_equal(3)


func test_catalog_lookups() -> void:
	assert_bool(MetaCatalog.has_item("toy_robot")).is_true()
	assert_bool(MetaCatalog.has_item("nothing")).is_false()
	assert_int(MetaCatalog.cost("stud_coin")).is_equal(3)
	assert_bool(MetaCatalog.is_gift("toy_robot")).is_true()
	assert_bool(MetaCatalog.is_gift("stud_coin")).is_false()
	assert_bool(MetaCatalog.is_gift("nothing")).is_false()
	assert_int(MetaCatalog.cost("nothing")).is_equal(0)
	assert_bool(MetaCatalog.needs_full_game("toy_plane")).is_true()
	assert_bool(MetaCatalog.needs_full_game("toy_robot")).is_false()
	assert_str(MetaCatalog.name_key("toy_robot")).is_equal("UNLOCK_TOY_ROBOT_NAME")
	assert_str(MetaCatalog.text_key("toy_robot")).is_equal("UNLOCK_TOY_ROBOT_TEXT")
	assert_str(MetaCatalog.unlock_of_toy(ToyCatalog.Toy.PLANE)).is_equal("toy_plane")
	assert_str(MetaCatalog.unlock_of_toy(ToyCatalog.Toy.ROBOT)).is_equal("toy_robot")
	assert_str(MetaCatalog.unlock_of_toy(ToyCatalog.Toy.SOLDIER)).is_empty()


func test_stars_for_run() -> void:
	assert_int(MetaProgress.stars_for_run(0, false, 0)).is_equal(0)
	assert_int(MetaProgress.stars_for_run(9, false, 3)).is_equal(4)
	assert_int(MetaProgress.stars_for_run(20, true, 20)).is_equal(19)
	assert_int(MetaProgress.stars_for_run(20, true, 4)).is_equal(15)
	assert_int(MetaProgress.stars_for_run(20, true, 4, 3)).is_equal(21)
	assert_int(MetaProgress.stars_for_run(9, false, 3, 3)).is_equal(4)


func test_record_run_and_buy() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(MetaProgress.record_run(data, 12, false, 0, 1300)).is_equal(6)
	assert_int(MetaProgress.stars(data)).is_equal(6)
	assert_int(MetaProgress.best_wave(data)).is_equal(12)
	assert_int(MetaProgress.wins(data)).is_equal(0)
	assert_int(SaveProfile.best_score(data)).is_equal(1300)
	assert_int(SaveProfile.runs(data)).is_equal(1)
	assert_bool(MetaProgress.can_buy(data, "bricks_fancy", true)).is_false()
	assert_bool(MetaProgress.can_buy(data, "nothing", true)).is_false()
	assert_bool(MetaProgress.buy(data, "stud_coin", false)).is_true()
	assert_int(MetaProgress.stars(data)).is_equal(3)
	assert_bool(MetaProgress.is_unlocked(data, "stud_coin")).is_true()
	assert_bool(MetaProgress.buy(data, "stud_coin", false)).is_false()
	MetaProgress.record_run(data, 20, true, 20, 3000)
	assert_int(MetaProgress.wins(data)).is_equal(1)
	assert_bool(MetaProgress.can_buy(data, "bricks_fancy", false)).is_false()
	assert_bool(MetaProgress.buy(data, "bricks_fancy", true)).is_true()
	assert_int(MetaProgress.stars(data)).is_equal(2)
	# Toys are gifts: no stars buy one.
	data["profile"]["stars"] = 500
	assert_bool(MetaProgress.can_buy(data, "toy_robot", true)).is_false()
	MetaProgress.record_run(data, 3, false, 0, 10)
	assert_int(MetaProgress.best_wave(data)).is_equal(20)


func test_saved_run_daily_and_hints() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_bool(MetaProgress.has_saved_run(data)).is_false()
	MetaProgress.save_run(data, TdSim.new(5).to_dict(), "")
	assert_bool(MetaProgress.has_saved_run(data)).is_true()
	assert_bool(MetaProgress.saved_run_is_daily(data)).is_false()
	MetaProgress.save_run(data, TdSim.new(5).to_dict(), "2026-12-12")
	assert_bool(MetaProgress.saved_run_is_daily(data)).is_true()
	MetaProgress.clear_run(data)
	assert_bool(MetaProgress.has_saved_run(data)).is_false()
	assert_str(MetaProgress.date_key(2026, 3, 9)).is_equal("2026-03-09")
	assert_bool(MetaProgress.record_daily(data, "2026-03-09", 500)).is_true()
	assert_bool(MetaProgress.record_daily(data, "2026-03-09", 400)).is_false()
	assert_int(MetaProgress.daily_best(data, "2026-03-09")).is_equal(500)
	assert_int(MetaProgress.daily_best(data, "2026-03-10")).is_equal(0)
	assert_bool(MetaProgress.hint_seen(data, "a")).is_false()
	MetaProgress.mark_hint(data, "a")
	MetaProgress.mark_hint(data, "a")
	assert_bool(MetaProgress.hint_seen(data, "a")).is_true()
	assert_int(SimJson.array_of(data["hints"]).size()).is_equal(1)
	assert_int(MetaProgress.stars({})).is_equal(0)


func test_run_request_reset() -> void:
	RunRequest.mode = RunRequest.Mode.DAILY
	RunRequest.forced_seed = 9
	RunRequest.room = RoomCatalog.Room.KITCHEN
	RunRequest.rung = 4
	RunRequest.reset()
	assert_int(RunRequest.mode).is_equal(RunRequest.Mode.NEW)
	assert_int(RunRequest.forced_seed).is_equal(0)
	assert_int(RunRequest.room).is_equal(RoomCatalog.Room.BEDROOM)
	assert_int(RunRequest.rung).is_equal(0)


func test_rooms_and_ladder_steps_open_by_playing_and_by_the_full_game() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	var bedroom: int = RoomCatalog.Room.BEDROOM
	var kitchen: int = RoomCatalog.Room.KITCHEN
	assert_bool(MetaCatalog.room_open(data, bedroom, false)).is_true()
	assert_bool(MetaCatalog.room_open(data, kitchen, true)).is_false()
	assert_bool(MetaCatalog.room_open(data, 7, true)).is_false()
	assert_int(MetaCatalog.open_rung(data, bedroom, true)).is_equal(0)
	MetaProgress.record_run(data, 20, true, 0, 10, bedroom, -1)
	assert_bool(MetaCatalog.room_open(data, kitchen, true)).is_true()
	# The free version never opens the kitchen.
	assert_bool(MetaCatalog.room_open(data, kitchen, false)).is_false()
	assert_int(MetaProgress.room_rung(data, bedroom)).is_equal(-1)
	# The ladder opens with the third win.
	MetaProgress.record_run(data, 20, true, 5, 10, bedroom, 0)
	assert_int(MetaCatalog.open_rung(data, bedroom, true)).is_equal(0)
	MetaProgress.record_run(data, 20, true, 5, 10, bedroom, 0)
	assert_int(MetaCatalog.open_rung(data, bedroom, true)).is_equal(1)
	assert_int(MetaCatalog.open_rung(data, kitchen, true)).is_equal(0)
	# A step is won once for the whole house: the kitchen starts there after its own first win.
	MetaProgress.record_run(data, 20, true, 5, 10, bedroom, 4)
	assert_int(MetaCatalog.open_rung(data, bedroom, true)).is_equal(5)
	assert_int(MetaCatalog.open_rung(data, bedroom, false)).is_equal(LadderCatalog.FREE_MAX)
	# A daily win counts as a win, but not on the ladder.
	MetaProgress.record_run(data, 20, true, 5, 10, kitchen, -1)
	assert_int(MetaProgress.room_wins(data, kitchen)).is_equal(1)
	assert_int(MetaProgress.room_rung(data, kitchen)).is_equal(-1)
	assert_int(MetaProgress.room_best_wave(data, kitchen)).is_equal(20)
	assert_int(MetaProgress.room_wins(data, 9)).is_equal(0)


func test_rooms_won_counts_rooms_not_runs_and_only_rooms_of_the_version() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_that(MetaProgress.rooms_won(data, true)).is_equal(Vector2i(0, RoomCatalog.COUNT))
	MetaProgress.record_run(data, 20, true, 5, 10, RoomCatalog.Room.BEDROOM, 0)
	MetaProgress.record_run(data, 20, true, 5, 10, RoomCatalog.Room.BEDROOM, 1)
	MetaProgress.record_run(data, 20, true, 5, 10, RoomCatalog.Room.KITCHEN, 0)
	assert_that(MetaProgress.rooms_won(data, true)).is_equal(Vector2i(2, RoomCatalog.COUNT))
	# The free version has the bedroom only.
	assert_that(MetaProgress.rooms_won(data, false)).is_equal(Vector2i(1, 1))


func test_last_choice_is_remembered_and_repaired() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_object(MetaProgress.last_choice(data)).is_equal(Vector2i.ZERO)
	MetaProgress.set_last_choice(data, RoomCatalog.Room.KITCHEN, 3)
	assert_object(MetaProgress.last_choice(data)).is_equal(Vector2i(1, 3))
	data["last"] = {"room": "cellar", "rung": 99}
	assert_object(MetaProgress.last_choice(data)).is_equal(Vector2i(0, LadderCatalog.MAX))


func test_the_free_version_cannot_continue_a_run_of_the_full_game() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_bool(MetaCatalog.can_continue(data, true)).is_false()
	MetaProgress.save_run(data, TdSim.new(5).to_dict(), "")
	assert_bool(MetaCatalog.can_continue(data, false)).is_true()
	MetaProgress.save_run(data, TdSim.new(5, null, RoomCatalog.Room.KITCHEN).to_dict(), "")
	assert_bool(MetaCatalog.can_continue(data, false)).is_false()
	assert_bool(MetaCatalog.can_continue(data, true)).is_true()
	var steep: int = LadderCatalog.FREE_MAX + 1
	MetaProgress.save_run(data, TdSim.new(5, null, 0, steep).to_dict(), "")
	assert_bool(MetaCatalog.can_continue(data, false)).is_false()
	assert_bool(MetaCatalog.can_continue(data, true)).is_true()


func test_screen_fit_picks_portrait_or_landscape() -> void:
	assert_bool(ScreenFit.is_portrait(Vector2(1080, 1920))).is_true()
	assert_bool(ScreenFit.is_portrait(Vector2(1280, 800))).is_false()
	assert_bool(ScreenFit.is_portrait(Vector2(1000, 1000))).is_false()
	assert_object(ScreenFit.base_size(Vector2(720, 1280))).is_equal(ScreenFit.PORTRAIT)
	assert_object(ScreenFit.base_size(Vector2(2560, 1080))).is_equal(ScreenFit.LANDSCAPE)
	var window: Window = Window.new()
	window.size = Vector2i(540, 960)
	assert_bool(ScreenFit.apply(window)).is_true()
	assert_object(window.content_scale_size).is_equal(ScreenFit.PORTRAIT)
	assert_bool(ScreenFit.apply(window)).is_false()
	window.free()


func test_every_unlock_is_exactly_one_kind_of_thing() -> void:
	for id: String in MetaCatalog.ids():
		var kinds: int = 0
		kinds += 1 if MetaCatalog.toy_of(id) >= 0 else 0
		kinds += 1 if MetaCatalog.stud_of(id) != BrickCatalog.Stud.NONE else 0
		kinds += 1 if not MetaCatalog.stickers_of(id).is_empty() else 0
		kinds += 1 if id == "bricks_fancy" else 0
		assert_int(kinds).override_failure_message(id).is_equal(1)
	assert_str(MetaCatalog.unlock_of_toy(MetaCatalog.toy_of("toy_jack"))).is_equal("toy_jack")
