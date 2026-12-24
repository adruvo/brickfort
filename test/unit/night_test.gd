extends GdUnitTestSuite
## The long night: NightCatalog, NightPlan, NightRun and TdSuitcase, and what the profile keeps.

const SEED: int = 4711


func _night(night: int = 1) -> TdSim:
	return NightRun.start(SEED, night, RunSetup.everything())


## The room as if the bot had held it.
func _hold(sim: TdSim) -> void:
	var bot: TdBot = TdBot.new(3, TdBot.Style.FOCUS)
	bot.play_build(sim)
	sim.phase = TdSim.Phase.WON
	sim.waves_cleared = NightCatalog.WAVES


func _winner() -> Dictionary:
	var data: Dictionary = {}
	MetaProgress.record_run(data, 20, true, 20, 100, RoomCatalog.Room.GARDEN, 0)
	return data


func test_a_night_visits_every_room_once() -> void:
	for night_seed: int in 20:
		var route: Array[int] = NightCatalog.route(night_seed)
		route.sort()
		assert_array(route).is_equal([0, 1, 2, 3, 4])


func test_every_night_bends_one_room_more() -> void:
	for night: int in range(1, 9):
		var bent: Array[int] = NightCatalog.twists(SEED, night).filter(
			func(twist: int) -> bool: return twist >= 0
		)
		assert_int(bent.size()).is_equal(mini(night - 1, NightCatalog.ROOMS))
		var once: Dictionary[int, bool] = {}
		for twist: int in bent:
			once[twist] = true
			assert_bool(TwistCatalog.helps(twist)).is_false()
		assert_int(once.size()).is_equal(bent.size())


func test_the_next_night_is_harder_and_there_is_always_one() -> void:
	for leg: int in NightCatalog.ROOMS:
		assert_float(NightCatalog.health(2, leg)).is_greater(NightCatalog.health(1, leg))
		assert_float(NightCatalog.health(40, leg)).is_greater(NightCatalog.health(39, leg))


func test_only_the_last_room_ends_with_its_boss() -> void:
	for leg: int in NightCatalog.ROOMS:
		var plan: NightPlan = NightPlan.of(SEED, 1, leg)
		var bosses: int = 0
		for wave: int in range(1, plan.last_wave() + 1):
			for kind: Vector2i in plan.summary(wave):
				bosses += int(EnemyCatalog.is_boss(kind.x))
		assert_int(bosses).is_equal(1 if leg == NightCatalog.ROOMS - 1 else 0)


func test_hearts_and_stickers_go_along_and_coins_stay() -> void:
	var sim: TdSim = _night()
	_hold(sim)
	sim.lives = 11
	sim.coins = 5000
	assert_bool(NightRun.goes_on(sim)).is_true()
	var next: TdSim = NightRun.next(sim, NightRun.by_worth(sim))
	assert_int(next.lives).is_equal(11 + NightCatalog.LIVES)
	assert_int(next.coins).is_equal(NightCatalog.START_COINS[1])
	assert_array(Array(next.stickers)).is_equal(Array(sim.stickers))
	assert_int(next.room).is_equal(NightCatalog.route(SEED)[1])
	assert_int(next.combat.towers.size()).is_equal(0)
	assert_int(next.suitcase.toys.size()).is_less_equal(NightCatalog.PACK)
	assert_bool(next.needs_sticker()).is_true()


func test_a_packed_toy_costs_nothing_and_keeps_its_upgrades() -> void:
	var sim: TdSim = _night()
	sim.choose_sticker(0)
	var bricks: TdBot = TdBot.new(3)
	bricks.play_build(sim)
	var free: Vector2i = _free_brick(sim)
	var old: TdTower = TdTower.new()
	old.toy = ToyCatalog.Toy.ROBOT
	old.level = 1
	old.branch = ToyCatalog.Branch.B
	sim.suitcase.pack(old)
	sim.coins = 1000
	assert_int(sim.toys_left(ToyCatalog.Toy.ROBOT)).is_equal(1)
	assert_int(sim.toy_price(ToyCatalog.Toy.ROBOT)).is_equal(0)
	assert_bool(sim.buy_toy(ToyCatalog.Toy.ROBOT, free)).is_true()
	assert_int(sim.coins).is_equal(1000)
	assert_int(sim.combat.tower_at(free).level).is_equal(1)
	assert_int(sim.combat.tower_at(free).branch).is_equal(ToyCatalog.Branch.B)
	assert_int(sim.toys_left(ToyCatalog.Toy.ROBOT)).is_equal(-1)
	# An upgrade is paid back in coins when the toy is put away again, never kept for nothing.
	assert_bool(sim.upgrade_toy(free)).is_true()
	assert_bool(sim.sell_toy(free)).is_true()
	assert_int(sim.coins).is_equal(1000)
	assert_int(sim.suitcase.toys[0].level).is_equal(1)


func test_a_night_survives_the_save_file() -> void:
	var sim: TdSim = _night(3)
	_hold(sim)
	var next: TdSim = NightRun.next(sim, NightRun.by_worth(sim))
	var text: String = JSON.stringify(next.to_dict())
	var data: Dictionary = JSON.parse_string(text)
	var loaded: TdSim = TdSim.from_dict(data)
	assert_object(loaded).is_not_null()
	var plan: NightPlan = NightRun.plan_of(loaded)
	assert_object(plan).is_not_null()
	assert_int(plan.night).is_equal(3)
	assert_int(plan.leg).is_equal(1)
	assert_int(loaded.room).is_equal(next.room)
	assert_int(loaded.suitcase.toys.size()).is_equal(next.suitcase.toys.size())
	assert_array(loaded.plan.twists).is_equal(next.plan.twists)
	assert_float(loaded.plan.hp_scale(4)).is_equal_approx(next.plan.hp_scale(4), 0.0001)


func test_the_garden_opens_the_night() -> void:
	assert_bool(NightCatalog.is_open({}, true)).is_false()
	assert_bool(NightCatalog.is_open(_winner(), false)).is_false()
	assert_bool(NightCatalog.is_open(_winner(), true)).is_true()
	RunRequest.mode = RunRequest.Mode.NIGHT
	assert_object(NightRun.plan_of(RunStart.create({}, true, 1000, 5).sim)).is_null()
	RunRequest.mode = RunRequest.Mode.NIGHT
	assert_object(NightRun.plan_of(RunStart.create(_winner(), true, 1000, 5).sim)).is_not_null()


func test_the_first_win_in_the_garden_tells_of_the_night() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	var keys: Array[String] = []
	for times: int in 2:
		var start: RunStart = RunStart.create(data, true, 1000, 5)
		start.sim = TdSim.new(5, RunSetup.everything(), RoomCatalog.Room.GARDEN, 0)
		start.sim.phase = TdSim.Phase.WON
		start.sim.waves_cleared = WaveTable.COUNT
		for told: Dictionary in RunBook.finish(data, start, true, 1000).news:
			keys.append(str(told["key"]))
	assert_int(keys.count("RESULT_NIGHT_OPEN")).is_equal(1)


func test_the_record_counts_rooms_through_the_nights() -> void:
	var data: Dictionary = _winner()
	assert_int(NightCatalog.next(data)).is_equal(1)
	MetaProgress.record_night(data, 1, 3, 10)
	assert_int(NightCatalog.next(data)).is_equal(1)
	assert_int(NightCatalog.rooms_in_next(data)).is_equal(3)
	var whole: int = MetaProgress.record_night(data, 1, 5, 10)
	assert_int(whole).is_equal(5 * NightCatalog.STARS_ROOM + NightCatalog.STARS_NIGHT)
	assert_int(NightCatalog.next(data)).is_equal(2)
	assert_bool(AchievementCatalog.is_earned(data, "night_1")).is_true()
	assert_bool(AchievementCatalog.is_earned(data, "night_3")).is_false()


func test_a_night_is_not_a_win_of_its_last_room() -> void:
	var data: Dictionary = _winner()
	RunRequest.mode = RunRequest.Mode.NIGHT
	var start: RunStart = RunStart.create(data, true, 1000, 5)
	start.sim.phase = TdSim.Phase.LOST
	start.sim.waves_cleared = 2
	var wins: int = MetaProgress.wins(data)
	var book: RunBook = RunBook.finish(data, start, true, 1000)
	assert_int(book.night).is_equal(1)
	assert_int(book.rooms).is_equal(0)
	assert_int(book.gifts).is_equal(0)
	assert_int(MetaProgress.wins(data)).is_equal(wins)
	assert_int(MetaProgress.room_losses(data, start.sim.room)).is_equal(0)


func _free_brick(sim: TdSim) -> Vector2i:
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		if sim.grid.is_brick(cell) and sim.combat.tower_at(cell) == null:
			return cell
	return Vector2i(-1, -1)
