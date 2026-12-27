extends GdUnitTestSuite
## Goals that were lost come back softer: Falls, SoftCatalog and what NextStep makes of them.

const BEDROOM: int = RoomCatalog.Room.BEDROOM


func after_test() -> void:
	RunRequest.reset()


## A profile behind the ending with nothing to unpack.
func _late() -> Dictionary:
	var data: Dictionary = SaveMigrations.defaults()
	for room: int in RoomCatalog.COUNT:
		MetaProgress.record_run(data, WaveTable.COUNT, true, 5, 10, room, 0)
	MetaProgress.record_puzzle(data, "long_way", true)
	MetaProgress.record_night(data, 1, 1, 0)
	MetaProgress.record_endless(data, BEDROOM, 11, 1200, "x")
	MetaProgress.add_record(data, "runs", 1)
	return data


func test_two_losses_of_a_kind_make_the_next_one_softer() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	Falls.book(data, Falls.STEP, false)
	assert_int(Falls.soft(data, Falls.STEP)).is_equal(0)
	assert_bool(Falls.is_worn(data, Falls.STEP)).is_false()
	Falls.book(data, Falls.STEP, false)
	assert_int(Falls.soft(data, Falls.STEP)).is_equal(1)
	assert_int(Falls.soft(data, Falls.NIGHT)).is_equal(0)
	assert_bool(Falls.is_worn(data, Falls.STEP)).is_true()
	for loss: int in 20:
		Falls.book(data, Falls.STEP, false)
	assert_int(Falls.soft(data, Falls.STEP)).is_equal(SoftCatalog.MOST)
	Falls.book(data, Falls.PROMISE, false)
	assert_bool(Falls.is_worn(data, Falls.STEP)).is_false()
	for win: int in 4:
		Falls.book(data, Falls.STEP, true)
	assert_int(Falls.count(data, Falls.STEP)).is_equal(0)
	Falls.book(data, "", false)
	MetaProgress.set_help_off(data, true)
	Falls.book(data, Falls.NIGHT, false)
	Falls.book(data, Falls.NIGHT, false)
	assert_int(Falls.soft(data, Falls.NIGHT)).is_equal(0)


func test_a_soft_goal_has_more_hearts_and_weaker_bugs() -> void:
	for rung: int in [0, 4]:
		var usual: WavePlan = WavePlan.create(BEDROOM, rung)
		var soft: WavePlan = WavePlan.create(BEDROOM, rung)
		soft.soft = 1
		assert_int(soft.start_lives()).is_equal(usual.start_lives() + SoftCatalog.HEARTS)
		assert_float(soft.hp_scale(12)).is_less(usual.hp_scale(12))
	for level: int in SoftCatalog.MOST:
		assert_float(SoftCatalog.HEALTH[level + 1]).is_less(SoftCatalog.HEALTH[level])


func test_a_soft_night_has_two_rooms_and_counts_as_held() -> void:
	for night: int in [NightCatalog.SHORT_NIGHT, 1]:
		var data: Dictionary = _late()
		var sim: TdSim = NightRun.start(11, night, RunSetup.everything(), 1)
		var parsed: Dictionary = JSON.parse_string(JSON.stringify(sim.to_dict()))
		sim = TdSim.from_dict(parsed)
		var plan: NightPlan = NightRun.plan_of(sim)
		assert_int(plan.rooms()).is_equal(SoftCatalog.NIGHT_ROOMS)
		assert_int(plan.route.size()).is_equal(SoftCatalog.NIGHT_ROOMS)
		sim.phase = TdSim.Phase.WON
		assert_bool(NightRun.goes_on(sim)).is_true()
		var start: RunStart = RunStart.new()
		start.sim = NightRun.next(sim, NightRun.by_worth(sim))
		plan = NightRun.plan_of(start.sim)
		assert_bool(plan.is_last_room()).is_true()
		# It ends with the boss like every night.
		var last: int = plan.table_wave(NightCatalog.WAVES)
		assert_int(last).is_equal(WaveTable.COUNT)
		assert_str(RunWords.night_line(plan.to_dict(), tr)).contains("2/2")
		start.sim.phase = TdSim.Phase.WON
		start.sim.waves_cleared = NightCatalog.WAVES
		var book: RunBook = RunBook.finish(data, start, true, 1000)
		assert_int(book.rooms).is_equal(book.rooms_all)
		if night > 0:
			assert_int(NightBook.held(data)).is_equal(1)
		else:
			assert_int(MetaProgress.record(data, NightCatalog.SHORT_RECORD)).is_equal(
				NightCatalog.SHORT
			)


func test_the_menu_offers_something_else_and_then_the_softer_goal() -> void:
	var data: Dictionary = _late()
	var step: NextStep = NextStep.of(data, true)
	assert_int(step.kind).is_equal(NextStep.Kind.CLIMB)
	assert_int(step.soft).is_equal(0)
	for loss: int in 2:
		Falls.book(data, Falls.STEP, false)
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.DEED)
	Falls.book(data, Falls.PROMISE, false)
	step = NextStep.of(data, true)
	assert_int(step.kind).is_equal(NextStep.Kind.CLIMB)
	assert_int(step.soft).is_equal(1)
	assert_str(step.sentence(tr)).contains("+%d" % SoftCatalog.HEARTS)
	assert_bool(step.request()).is_true()
	var start: RunStart = RunStart.create(data, true, 1000, 7)
	assert_int(start.sim.plan.soft).is_equal(1)
	assert_int(start.sim.lives).is_equal(TdSim.START_LIVES + SoftCatalog.HEARTS)
	assert_int(RunRequest.soft).is_equal(0)


func test_what_kind_of_goal_a_run_is() -> void:
	var sim: TdSim = TdSim.new(5)
	assert_str(Falls.kind_of(sim)).is_equal(Falls.ROOM)
	sim.plan.deed = DeedCatalog.Deed.HANDFUL
	assert_str(Falls.kind_of(sim)).is_equal(Falls.PROMISE)
	assert_str(Falls.kind_of(TdSim.new(5, null, BEDROOM, 2))).is_equal(Falls.STEP)
	assert_str(Falls.kind_of(NightRun.start(5, 1, RunSetup.new()))).is_equal(Falls.NIGHT)
	assert_str(Falls.kind_of(NightRun.start(5, 0, RunSetup.new()))).is_equal(Falls.SHORT_NIGHT)
	sim.plan.endless = true
	assert_str(Falls.kind_of(sim)).is_empty()


func test_a_window_turns_golden_by_steady_play_too() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	MetaProgress.record_run(data, WaveTable.COUNT, true, 5, 10, BEDROOM, 0)
	for run: int in 4:
		MetaProgress.record_run(data, 14, false, 0, 10, BEDROOM, 0)
	assert_int(MetaProgress.room_waves(data, BEDROOM)).is_equal(76)
	assert_bool(MetaProgress.is_golden(data, BEDROOM)).is_false()
	MetaProgress.add_waves(data, BEDROOM, 4)
	assert_bool(MetaProgress.is_golden(data, BEDROOM)).is_true()
	# A save from before counts its wins.
	data["rooms"] = {"kitchen": {"wins": 3, "best_wave": 20}}
	assert_int(MetaProgress.room_waves(data, RoomCatalog.Room.KITCHEN)).is_equal(60)


func test_a_promise_is_paid_in_advance() -> void:
	var usual: WavePlan = WavePlan.create(BEDROOM, 0)
	var bound: WavePlan = WavePlan.create(BEDROOM, 0)
	bound.deed = DeedCatalog.Deed.HANDFUL
	assert_int(bound.start_bricks()).is_equal(usual.start_bricks() + HelpParcel.BRICKS)
	assert_int(bound.start_coins()).is_equal(usual.start_coins() + HelpParcel.COINS)
	assert_bool(bound.starts_with_sticker()).is_true()


func test_the_second_start_in_a_room_has_other_waves() -> void:
	var setup: RunSetup = RunSetup.new()
	setup.cards = true
	var first: Evening = TdSim.new(9, setup).plan.evening
	setup.saw_room = true
	var second: Evening = TdSim.new(9, setup).plan.evening
	var other: int = 0
	for wave: int in range(2, Evening.FIRST_WAVE):
		assert_object(first.card(wave)).is_null()
		other += int(second.card(wave) != null)
	assert_int(other).is_equal(Evening.SECOND_START)
