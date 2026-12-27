extends GdUnitTestSuite
## The promises about the maze: DeedCatalog, TdDeed, TdBotDeed, and how a run books them.

const BEDROOM: int = RoomCatalog.Room.BEDROOM
const DEED = DeedCatalog.Deed


func after_test() -> void:
	RunRequest.reset()


func _sim(deed: int, wave: int = 1) -> TdSim:
	var plan: WavePlan = WavePlan.create(DeedCatalog.room_of(deed), 0)
	plan.deed = deed
	var sim: TdSim = TdSim.new(5, RunSetup.everything(), 0, 0, plan)
	sim.wave = wave
	return sim


func _brick(sim: TdSim, cells: Array[Vector2i]) -> void:
	sim.grid.place(cells, 0, -1, 0)


func test_every_room_has_three_deeds_with_texts() -> void:
	assert_int(DeedCatalog.IDS.size()).is_equal(DeedCatalog.COUNT)
	assert_int(DeedCatalog.LIMIT.size()).is_equal(DeedCatalog.COUNT)
	assert_int(DeedCatalog.FROM_WAVE.size()).is_equal(DeedCatalog.COUNT)
	for room: int in RoomCatalog.COUNT:
		var deeds: Array[int] = DeedCatalog.of_room(room)
		assert_int(deeds.size()).is_equal(DeedCatalog.PER_ROOM)
		for deed: int in deeds:
			assert_int(DeedCatalog.room_of(deed)).is_equal(room)
			assert_int(DeedCatalog.deed_of(DeedCatalog.IDS[deed])).is_equal(deed)
			for key: String in [DeedCatalog.name_key(deed), DeedCatalog.text_key(deed)]:
				assert_str(tr(key)).is_not_equal(key)
	assert_bool(DeedCatalog.is_valid(DeedCatalog.NONE)).is_false()
	assert_str(DeedCatalog.name_key(DeedCatalog.NONE)).is_equal("DEED_NONE")
	assert_array(DeedCatalog.marks(DeedCatalog.NONE, [])).is_empty()


## The numbers in the texts are those of the table.
func test_the_texts_say_the_numbers_of_the_table() -> void:
	for deed: int in DeedCatalog.COUNT:
		var text: String = tr(DeedCatalog.text_key(deed))
		if DeedCatalog.LIMIT[deed] > 2:
			assert_str(text).contains(str(DeedCatalog.LIMIT[deed]))
		if DeedCatalog.FROM_WAVE[deed] > 1:
			assert_str(text).contains(str(DeedCatalog.FROM_WAVE[deed]))


func test_an_empty_rug_counts_nothing_of_what_the_player_builds() -> void:
	for deed: int in [
		DEED.HANDFUL,
		DEED.HALF_WOUND,
		DEED.ISLANDS,
		DEED.TWO_EACH,
		DEED.PANTRY,
		DEED.THREE_KINDS,
		DEED.PARKING,
		DEED.TERRACE
	]:
		var sim: TdSim = _sim(deed)
		assert_int(TdDeed.count(sim)).is_equal(0)
		assert_bool(TdDeed.would_break(sim)).is_false()


func test_bricks_in_a_barred_place_break_the_promise() -> void:
	for deed: int in [DEED.PANTRY, DEED.TUB, DEED.HALF, DEED.TERRACE]:
		var sim: TdSim = _sim(deed)
		var marks: Array[Vector2i] = DeedCatalog.marks(deed, sim.grid.stops)
		assert_int(marks.size()).is_greater(5)
		_brick(sim, [marks[2]])
		assert_int(TdDeed.count(sim)).is_equal(1)
		assert_bool(TdDeed.would_break(sim)).is_true()


func test_two_bricks_side_by_side_are_no_islands() -> void:
	var sim: TdSim = _sim(DEED.ISLANDS)
	_brick(sim, [Vector2i(2, 5), Vector2i(3, 5)])
	_brick(sim, [Vector2i(4, 6)])
	assert_int(TdDeed.count(sim)).is_equal(0)
	_brick(sim, [Vector2i(4, 5)])
	assert_int(TdDeed.count(sim)).is_equal(2)


func test_the_wagon_keeps_its_places_free() -> void:
	var garden: TdSim = _sim(DEED.PARKING)
	assert_array(garden.grid.stops).is_not_empty()
	var beside: Vector2i = garden.grid.stops[0] + Vector2i(0, 1)
	assert_int(garden.grid.piece[TdGrid.index_of(beside)]).is_equal(0)
	_brick(garden, [beside])
	assert_int(TdDeed.count(garden)).is_equal(1)
	assert_bool(TdDeed.would_break(garden)).is_true()


## The number of every promise about the way, against the way itself.
func test_the_ways_are_read_from_the_rug() -> void:
	var bedroom: TdSim = _sim(DEED.SHORT_WAY)
	var ways: Array[int] = [bedroom.grid.path_length(0), bedroom.grid.path_length(1)]
	assert_int(TdDeed.count(bedroom)).is_equal(ways.max())
	var attic: TdSim = _sim(DEED.SCALES, 8)
	var apart: int = absi(attic.grid.path_length(0) - attic.grid.path_length(1))
	assert_int(TdDeed.count(attic)).is_equal(apart)
	var kitchen: TdSim = _sim(DEED.DRY_FEET, 8)
	kitchen.grid.belt.fill(RoomCatalog.Belt.NONE + 1)
	ways = [kitchen.grid.path_length(0), kitchen.grid.path_length(1)]
	assert_int(TdDeed.count(kitchen)).is_equal(ways.max() + 1)


func test_it_is_judged_when_a_wave_starts_and_only_from_its_wave_on() -> void:
	var sim: TdSim = _sim(DEED.TUB)
	sim.start_wave()
	assert_int(sim.plan.deed_lost).is_equal(0)
	var late: TdSim = _sim(DEED.SCALES, 3)
	assert_bool(TdDeed.counts_now(late)).is_false()
	assert_bool(TdDeed.would_break(late)).is_false()
	var broken: TdSim = _sim(DEED.TUB)
	_brick(broken, [Vector2i(2, 6)])
	assert_bool(TdDeed.is_kept(broken)).is_true()
	broken.start_wave()
	assert_int(broken.plan.deed_lost).is_equal(1)
	assert_bool(TdDeed.is_kept(broken)).is_false()
	broken.phase = TdSim.Phase.WON
	assert_bool(TdDeed.is_done(broken)).is_false()


func test_a_deed_survives_the_save_file_and_a_foreign_one_does_not() -> void:
	var sim: TdSim = _sim(DEED.ISLANDS)
	sim.plan.deed_lost = 4
	var parsed: Dictionary = JSON.parse_string(JSON.stringify(sim.to_dict()))
	var back: TdSim = TdSim.from_dict(parsed)
	assert_int(back.plan.deed).is_equal(DEED.ISLANDS)
	assert_int(back.plan.deed_lost).is_equal(4)
	var plan: WavePlan = WavePlan.create(BEDROOM, 0)
	plan.load_dict({"deed": "tub"})
	assert_int(plan.deed).is_equal(DeedCatalog.NONE)


func test_a_bot_with_a_promise_keeps_it_for_the_first_waves() -> void:
	for deed: int in [
		DEED.SHORT_WAY, DEED.TUB, DEED.HANDFUL, DEED.HALF_WOUND, DEED.TWO_EACH, DEED.THREE_KINDS
	]:
		var sim: TdSim = _sim(deed)
		var bot: TdBot = TdBot.new(3, TdBot.Style.MAZER)
		for wave: int in 5:
			bot.play_build(sim)
			assert_bool(TdDeed.would_break(sim)).is_false()
			sim.start_wave()
			while sim.phase == TdSim.Phase.WAVE:
				sim.step()
				sim.events.clear()
		assert_bool(TdDeed.is_kept(sim)).is_true()


func test_a_won_run_books_its_deed_once_and_three_make_the_window_golden() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	MetaProgress.record_run(data, 20, true, 5, 10, BEDROOM, 0)
	for deed: int in DeedCatalog.of_room(BEDROOM):
		RunRequest.room = BEDROOM
		RunRequest.deed = deed
		var start: RunStart = RunStart.create(data, true, 1000, 5)
		assert_int(start.sim.plan.deed).is_equal(deed)
		start.sim.phase = TdSim.Phase.WON
		start.sim.waves_cleared = 20
		var book: RunBook = RunBook.finish(data, start, true, 1000)
		assert_int(book.deed).is_equal(deed)
		assert_int(book.golden).is_equal(BEDROOM if deed == DEED.ISLANDS else -1)
	assert_int(MetaProgress.deeds_done(data, BEDROOM).size()).is_equal(DeedCatalog.PER_ROOM)
	assert_bool(MetaProgress.is_golden(data, BEDROOM)).is_true()


func test_a_room_without_a_win_has_no_deeds() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_bool(Road.deeds_open(data, BEDROOM, true)).is_false()
	assert_int(Road.next_deed(data, true)).is_equal(DeedCatalog.NONE)
	RunRequest.deed = DEED.SHORT_WAY
	assert_int(RunStart.create(data, true, 1000, 5).sim.plan.deed).is_equal(DeedCatalog.NONE)
	MetaProgress.record_run(data, 20, true, 5, 10, BEDROOM, 0)
	assert_int(Road.next_deed(data, true)).is_equal(DEED.SHORT_WAY)
	# A deed of another room does not fit.
	RunRequest.deed = DEED.TUB
	assert_int(RunStart.create(data, true, 1000, 5).sim.plan.deed).is_equal(DeedCatalog.NONE)


func test_the_promises_about_toys_count_toys() -> void:
	var towers: Array[TdTower] = []
	for index: int in 13:
		var tower: TdTower = TdTower.new()
		@warning_ignore("integer_division")
		tower.toy = index / 4
		tower.level = 1
		towers.append(tower)
	assert_int(TdDeed.count_toys(DEED.HANDFUL, towers)).is_equal(13)
	assert_bool(DeedCatalog.holds(DEED.HANDFUL, 13)).is_false()
	assert_int(TdDeed.count_toys(DEED.THREE_KINDS, towers)).is_equal(4)
	assert_int(TdDeed.count_toys(DEED.TWO_EACH, towers)).is_equal(4)
	assert_int(TdDeed.count_toys(DEED.HALF_WOUND, towers)).is_equal(0)
	towers[0].level = ToyCatalog.MAX_LEVEL
	assert_int(TdDeed.count_toys(DEED.HALF_WOUND, towers)).is_equal(1)
	assert_int(TdDeed.count_toys(DEED.TWO_EACH, [])).is_equal(0)


func test_who_did_a_deed_that_is_gone_has_done_its_successor() -> void:
	var data: Dictionary = {"rooms": {"bedroom": {"deeds": ["open_middle", "islands"]}}}
	assert_array(MetaProgress.deeds_done(data, BEDROOM)).is_equal([DEED.HANDFUL, DEED.ISLANDS])
	var plan: WavePlan = WavePlan.create(BEDROOM, 0)
	plan.load_dict({"deed": "open_middle"})
	assert_int(plan.deed).is_equal(DeedCatalog.NONE)
