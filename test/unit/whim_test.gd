extends GdUnitTestSuite
## The whims of the house: what each does to a run, how they are met, booked and offered, and how
## they bend a long night (docs/late-game.md).

const WHIM: Dictionary = WhimCatalog.Whim
const BEDROOM: int = RoomCatalog.Room.BEDROOM
const GARDEN: int = RoomCatalog.Room.GARDEN


func after_test() -> void:
	RunRequest.reset()


func _sim(whims: Array[int], room: int = BEDROOM, run_seed: int = 5) -> TdSim:
	var plan: WavePlan = WavePlan.create(room, 0)
	plan.whims = whims
	return TdSim.new(run_seed, RunSetup.everything(), 0, 0, plan)


## A profile that has seen the ending.
func _home() -> Dictionary:
	var data: Dictionary = SaveMigrations.defaults()
	for room: int in RoomCatalog.COUNT:
		MetaProgress.record_run(data, WaveTable.COUNT, true, 5, 10, room, 0)
	return data


func test_every_whim_has_words_and_a_rule() -> void:
	for language: String in ["en", "sk"]:
		TranslationServer.set_locale(language)
		for whim: int in WhimCatalog.COUNT:
			for key: String in [WhimCatalog.name_key(whim), WhimCatalog.text_key(whim)]:
				assert_str(tr(key)).is_not_equal(key)
	TranslationServer.set_locale("en")
	assert_array(WhimCatalog.rules([WHIM.SCENT])).is_not_empty()
	assert_array(WhimCatalog.pairs()).has_size(6)
	for pair: Vector2i in WhimCatalog.pairs():
		var both: Array[int] = [pair.x, pair.y]
		assert_array(WhimCatalog.of_mask(WhimCatalog.mask(both))).is_equal(both)


func test_the_biscuit_lies_free_in_every_room_that_has_it() -> void:
	for room: int in RoomCatalog.COUNT:
		if not WhimCatalog.fits(room, WHIM.BISCUIT):
			assert_int(room).is_equal(GARDEN)
			continue
		for run_seed: int in 30:
			var sim: TdSim = _sim([WHIM.BISCUIT], room, run_seed)
			assert_int(sim.grid.plate).is_greater_equal(0)
			assert_int(sim.grid.brick[sim.grid.plate]).is_equal(0)
			for entry: int in sim.grid.open_entries:
				var way: PackedInt32Array = sim.grid.path_cells(entry)
				assert_bool(way.has(sim.grid.plate)).is_true()
				assert_int(way[-1]).is_equal(TdGrid.index_of(sim.grid.goal))
				assert_int(way.size() - 1).is_equal(sim.grid.path_length(entry))


func test_a_bug_fetches_its_crumb_and_then_goes_to_the_box() -> void:
	var sim: TdSim = _sim([WHIM.BISCUIT])
	sim.start_wave()
	var crumbs: int = 0
	var leaks: int = 0
	for tick: int in 6000:
		sim.step()
		for index: int in sim.events.count():
			crumbs += int(sim.events.kind_at(index) == TdEvents.Kind.CRUMB)
			if sim.events.kind_at(index) == TdEvents.Kind.LEAKED:
				leaks += 1
				assert_int(crumbs).is_greater_equal(leaks)
		sim.events.clear()
		if sim.phase != TdSim.Phase.WAVE:
			break
	assert_int(leaks).is_greater(0)


func test_nobody_may_wall_the_biscuit_in_or_build_on_it() -> void:
	var sim: TdSim = _sim([WHIM.BISCUIT])
	var plate: Vector2i = TdGrid.cell_of(sim.grid.plate)
	assert_int(sim.grid.check([plate])).is_equal(TdGrid.Check.RESERVED)
	var around: Array[Vector2i] = []
	for way: Vector2i in TdGrid.NEIGHBOURS:
		around.append(plate + way)
	assert_int(sim.grid.check(around)).is_not_equal(TdGrid.Check.OK)


func test_toys_side_by_side_quarrel() -> void:
	var sim: TdSim = _sim([WHIM.QUARREL])
	for cell: Vector2i in [Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 5)]:
		var tower: TdTower = TdTower.new()
		tower.cell = cell
		sim.combat.add(tower)
	sim.combat.refresh()
	var quarrel: Array = sim.combat.towers.map(func(toy: TdTower) -> bool: return toy.off)
	assert_array(quarrel).is_equal([true, true, false])


func test_in_the_moonlight_toys_are_awake_on_dark_bricks_only() -> void:
	var sim: TdSim = _sim([WHIM.MOONLIGHT])
	var cell: Vector2i = Vector2i(2, 4)
	assert_bool(sim.combat.moonlight).is_true()
	for color: int in GameColors.BRICKS.size():
		sim.grid.brick[TdGrid.index_of(cell)] = color + 1
		var pale: bool = WhimCatalog.PALE_BRICKS.has(color)
		assert_bool(TdWhims.drowses(sim.grid, cell)).is_equal(pale)
	var tower: TdTower = TdTower.new()
	var awake: float = sim.combat.rate_of(tower)
	tower.off = true
	assert_float(sim.combat.rate_of(tower)).is_equal_approx(awake * WhimCatalog.SLOW_PACE, 0.001)


func test_a_crumb_makes_a_bug_well_and_fast() -> void:
	var sim: TdSim = _sim([WHIM.BISCUIT])
	var slot: int = sim.enemies.spawn(EnemyCatalog.Kind.ANT, 4.0, 4.0, 40)
	sim.enemies.hp[slot] = 0.5
	sim.enemies.ahead[slot] = 1
	assert_float(TdWhims.share(sim.enemies, slot)).is_equal(1.0)
	TdWhims.feed(sim.enemies, slot)
	assert_float(sim.enemies.hp[slot]).is_equal(sim.enemies.max_hp[slot])
	assert_float(sim.enemies.pace[slot]).is_greater(1.0)
	assert_bool(TdWhims.has_crumb(sim.enemies, slot)).is_true()
	assert_float(TdWhims.share(sim.enemies, slot)).is_equal(WhimCatalog.FED_SHARE)


func test_the_scent_stays_where_most_bugs_fell() -> void:
	var sim: TdSim = _sim([WHIM.SCENT])
	sim.enemies.whims.fell[40] = 5
	sim.enemies.whims.fell[41] = WhimCatalog.SCENT_LEAST
	sim.enemies.whims.fell[42] = WhimCatalog.SCENT_LEAST - 1
	TdWhims.remember(sim)
	assert_int(sim.grid.scent[40]).is_equal(1)
	assert_int(sim.grid.scent[41]).is_equal(1)
	assert_int(sim.grid.scent[42]).is_equal(0)
	# The next wave moves it on.
	TdWhims.remember(sim)
	assert_bool(sim.grid.scent.has(1)).is_false()


func test_a_saved_run_keeps_its_whims() -> void:
	for whims: Array in [[0, 3], [1], [2, 3]]:
		var some: Array[int] = []
		some.assign(whims)
		var sim: TdSim = _sim(some)
		sim.enemies.whims.fell[40] = 5
		TdWhims.remember(sim)
		var text: String = JSON.stringify(sim.to_dict())
		var back: TdSim = TdSim.from_dict(SimJson.dict_of(JSON.parse_string(text)))
		assert_array(back.plan.whims).is_equal(some)
		assert_int(back.grid.plate).is_equal(sim.grid.plate)
		assert_array(Array(back.grid.scent)).is_equal(Array(sim.grid.scent))
		assert_int(int(back.combat.moonlight)).is_equal(int(sim.combat.moonlight))
		assert_str(JSON.stringify(back.to_dict())).is_equal(text)


func test_a_new_whim_wakes_half_way_and_gives_time_to_turn_the_floor_over() -> void:
	for whims: Array in [
		[WHIM.BISCUIT], [WHIM.QUARREL, WHIM.BISCUIT], [WHIM.QUARREL, WHIM.MOONLIGHT]
	]:
		var some: Array[int] = []
		some.assign(whims)
		var plan: WavePlan = WavePlan.create(BEDROOM, 0)
		plan.whims = some
		plan.wakes = 3
		var sim: TdSim = TdSim.new(8, RunSetup.everything(), 0, 0, plan)
		assert_array(TdWhims.awake(sim.plan)).has_size(some.size() - 1)
		assert_int(sim.grid.plate).is_equal(-1)
		var bot: TdBot = TdBot.new(4)
		while sim.wave < 3 and not sim.is_over():
			bot.play_build(sim)
			sim.start_wave()
			while sim.phase == TdSim.Phase.WAVE:
				sim.step()
			sim.events.clear()
		assert_array(TdWhims.awake(sim.plan)).is_equal(some)
		assert_bool(sim.rules.on(Rule.Kind.QUARREL)).is_equal(some.has(WHIM.QUARREL))
		assert_bool(sim.grid.plate >= 0).is_equal(some.has(WHIM.BISCUIT))
		assert_bool(sim.combat.moonlight).is_equal(some.has(WHIM.MOONLIGHT))
		assert_int(TdLift.gifts(sim)).is_equal(MoveCatalog.FREE_AFTER_MOVE)
		var text: String = JSON.stringify(sim.to_dict())
		var back: TdSim = TdSim.from_dict(SimJson.dict_of(JSON.parse_string(text)))
		assert_str(JSON.stringify(back.to_dict())).is_equal(text)
		assert_int(back.grid.plate).is_equal(sim.grid.plate)
		assert_array(TdWhims.awake(back.plan)).is_equal(some)


func test_whims_wait_for_the_ending() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	MetaProgress.record_run(data, WaveTable.COUNT, true, 5, 10, BEDROOM, 0)
	assert_array(WhimBook.next(data)).is_empty()
	assert_bool(WhimBook.is_open(data, BEDROOM, true)).is_false()
	RunRequest.whims = [WHIM.SCENT]
	assert_array(RunStart.create(data, true, 1000, 5).sim.plan.whims).is_empty()


func test_they_are_met_one_after_the_other_and_then_in_pairs() -> void:
	var data: Dictionary = _home()
	for round_of: int in WhimCatalog.COUNT + WhimCatalog.pairs().size():
		var whims: Array[int] = WhimBook.next(data)
		assert_int(whims.size()).is_equal(1 if round_of < WhimCatalog.COUNT else 2)
		var room: int = WhimBook.room_for(data, whims, true)
		RunRequest.room = room
		RunRequest.whims = whims
		var start: RunStart = RunStart.create(data, true, 1000, 5)
		assert_array(start.sim.plan.whims).is_equal(whims)
		assert_str(Falls.kind_of(start.sim)).is_equal(Falls.WHIM)
		assert_int(start.sim.plan.wakes).is_equal(WhimCatalog.WAKES)
		start.sim.phase = TdSim.Phase.WON
		assert_bool(WhimBook.book(data, start.sim)).is_false()
		start.sim.waves_cleared = WaveTable.COUNT
		var book: RunBook = RunBook.finish(data, start, true, 1000)
		assert_array(book.whims).is_equal(whims)
	assert_array(WhimBook.fresh(data)).is_empty()
	assert_array(WhimBook.known(data)).has_size(WhimCatalog.COUNT)
	assert_array(WhimBook.next(data)).has_size(2)


func test_a_lost_whim_comes_back_until_it_is_won() -> void:
	var data: Dictionary = _home()
	data[WhimBook.MET] = range(1, 16)
	data[WhimBook.WON] = [1, 2, 3, 5]
	assert_array(WhimBook.next(data)).is_equal([WHIM.MOONLIGHT])
	var sim: TdSim = _sim([WHIM.MOONLIGHT])
	sim.phase = TdSim.Phase.LOST
	assert_bool(WhimBook.book(data, sim)).is_false()
	assert_array(WhimBook.next(data)).is_equal(WhimCatalog.of_mask(6))
	sim.phase = TdSim.Phase.WON
	assert_bool(WhimBook.book(data, sim)).is_true()
	assert_bool(WhimBook.book(data, sim)).is_false()


func test_the_card_offers_one_in_every_second_run() -> void:
	var data: Dictionary = _home()
	data["records"] = {NightCatalog.RECORD: 3, LateBook.RUNS: 1, "runs": 1}
	MetaProgress.record_endless(data, BEDROOM, 5, 10, "2026-12-01")
	Road.rest(data)
	for index: int in PuzzleCatalog.count():
		MetaProgress.record_puzzle(data, PuzzleCatalog.id_of(index), true)
	var step: NextStep = NextStep.of(data, true)
	assert_int(step.kind).is_equal(NextStep.Kind.WHIM)
	assert_array(step.whims).is_equal([WHIM.BISCUIT])
	assert_str(step.sentence(tr)).not_contains(tr("WHIM_BISCUIT"))
	step.stirs = false
	assert_str(step.sentence(tr)).contains(tr("WHIM_BISCUIT"))
	assert_bool(step.request()).is_true()
	assert_array(RunRequest.whims).is_equal([WHIM.BISCUIT])


func test_the_nights_bend_with_whims_that_were_met() -> void:
	var known: Array[int] = [WHIM.BISCUIT, WHIM.SCENT]
	for night: int in [1, 2, 3]:
		var bent: Array[int] = NightCatalog.twists(11, night)
		var found: Array[int] = WhimCatalog.of_night(11, night, known, bent)
		assert_int(found.filter(WhimCatalog.is_valid).size()).is_equal(night - 1)
		for room: int in found.size():
			assert_bool(found[room] >= 0 and bent[room] >= 0).is_false()
			assert_bool(found[room] < 0 or WhimCatalog.fits(room, found[room])).is_true()
	assert_array(WhimCatalog.of_night(11, 3, [], [-1, -1, -1, -1, -1])).is_equal(
		[-1, -1, -1, -1, -1]
	)


func test_a_bot_that_does_not_know_them_plays_on() -> void:
	for knows: bool in [false, true]:
		var sim: TdSim = _sim([WHIM.BISCUIT, WHIM.SCENT])
		var bot: TdBot = TdBot.new(3)
		bot.knows_whims = knows
		bot.run(sim, 9000)
		assert_int(sim.waves_cleared).is_greater(1)
	assert_float(TdBotWhims.share(TdBot.new(3), _sim([]), Vector2i(3, 3), 0)).is_equal(1.0)


func test_a_walker_turns_at_the_biscuit() -> void:
	var sim: TdSim = _sim([WHIM.BISCUIT])
	var hole: Vector2i = sim.grid.entries[0]
	var slot: int = sim.enemies.spawn_at_entry(EnemyCatalog.Kind.ANT, 0)
	assert_int(sim.enemies.ahead[slot]).is_equal(1)
	assert_int(sim.enemies.target_cell[slot]).is_equal(TdGrid.index_of(hole))
	for step: int in 400:
		TdWalk.walk(sim.enemies, sim.grid, sim.events, slot, 0.25)
		if sim.enemies.ahead[slot] == 0:
			break
	var plate: Vector2 = Vector2(TdGrid.cell_of(sim.grid.plate)) + Vector2.ONE * 0.5
	var at: Vector2 = Vector2(sim.enemies.x[slot], sim.enemies.y[slot])
	assert_int(sim.enemies.ahead[slot]).is_equal(0)
	assert_float(at.distance_to(plate)).is_less(0.3)
