extends GdUnitTestSuite
## Plays whole seeded runs with TdBot: every room is winnable for a careful player, the
## difficulty ladder really bites, and the economy and run length stay in bounds.

const RUNS: int = 8
const LENGTH_RUNS: int = 4
## Wins of few runs jump around; the ladder gets more of them, on several threads, and the steps
## that few win twice as many.
const LADDER_RUNS: int = 16
const HIGH_RUNS: int = 32
const THREADS: int = 4

var _sums: Array[Vector3i] = []


## Plays careful runs with everything unlocked. x: wins, y: cleared waves, z: lives left.
func _play(room: int, rung: int, runs: int) -> Vector3i:
	_sums.clear()
	_sums.resize(runs)
	var group: int = WorkerThreadPool.add_group_task(_run.bind(room, rung), runs, THREADS)
	WorkerThreadPool.wait_for_group_task_completion(group)
	var sum: Vector3i = Vector3i.ZERO
	for one: Vector3i in _sums:
		sum += one
	return sum


func _run(index: int, room: int, rung: int) -> void:
	var sim: TdSim = TdSim.new(1000 + index, RunSetup.everything(), room, rung)
	TdBot.new(77 + index, TdBot.Style.MAZER).run(sim)
	var won: int = 1 if sim.phase == TdSim.Phase.WON else 0
	_sums[index] = Vector3i(won, sim.waves_cleared, sim.lives)


func test_normal_run_length_and_economy() -> void:
	for room: int in RoomCatalog.COUNT:
		var won: int = 0
		var minutes: float = 0.0
		for index: int in LENGTH_RUNS:
			var sim: TdSim = TdSim.new(1000 + index, RunSetup.everything(), room)
			TdBot.new(77 + index, TdBot.Style.MAZER).run(sim)
			if sim.phase == TdSim.Phase.WON:
				won += 1
				minutes += float(sim.ticks) / 1800.0
				assert_int(sim.coins_earned).is_between(3500, 9000)
		assert_int(won).is_greater(0)
		# Fighting time of the won runs (build time comes on top), on average: 10 to 22 minutes.
		# One run alone may take 8: its cards decide.
		assert_float(minutes / float(maxi(won, 1))).is_between(10.0, 22.0)


func test_every_band_of_the_ladder_is_harder_than_the_one_before(
	room: int, _test_parameters: Array = [[0], [1], [2], [3], [4]]
) -> void:
	var normal: Vector3i = _play(room, 0, LADDER_RUNS)
	var low: Vector3i = _play(room, 3, LADDER_RUNS)
	var middle: Vector3i = _play(room, 6, HIGH_RUNS)
	var top: Vector3i = _play(room, 10, HIGH_RUNS)
	# Steps 0 to 2 are for everyone, the top is for experts: the bot rarely gets there.
	assert_int(normal.x).is_greater_equal(10)
	assert_int(low.x).is_between(5, 15)
	assert_int(middle.x).is_between(2, 22)
	assert_int(top.x).is_less_equal(6)
	assert_int(low.z).is_less(normal.z)
	@warning_ignore("integer_division")
	assert_int(middle.y).is_less(normal.y * HIGH_RUNS / LADDER_RUNS)
	assert_int(top.y).is_less(middle.y)


func test_starting_toy_set_gets_far_and_unlocks_make_it_easier() -> void:
	# On the normal step both sets win nearly always here, so a harder one tells them apart.
	var rung: int = LadderCatalog.Step.OPEN_DOORS
	var room: int = RoomCatalog.Room.BEDROOM
	var free_waves: int = 0
	var free_lives: int = 0
	var full_lives: int = 0
	for index: int in RUNS:
		var free: TdSim = TdSim.new(1000 + index, RunSetup.new(), room, rung)
		TdBot.new(77 + index, TdBot.Style.MAZER).run(free)
		free_waves += free.waves_cleared
		free_lives += free.lives
		var full: TdSim = TdSim.new(1000 + index, RunSetup.everything(), room, rung)
		TdBot.new(77 + index, TdBot.Style.MAZER).run(full)
		full_lives += full.lives
	@warning_ignore("integer_division")
	assert_int(free_waves / RUNS).is_between(14, 20)
	assert_int(full_lives).is_greater(free_lives)


func test_careless_bot_never_wins_but_survives_the_first_waves() -> void:
	var reached: int = 0
	for index: int in RUNS:
		var sim: TdSim = TdSim.new(1000 + index, RunSetup.everything())
		var bot: TdBot = TdBot.new(77 + index, TdBot.Style.CARELESS)
		bot.run(sim)
		assert_int(sim.phase).is_equal(TdSim.Phase.LOST)
		assert_int(sim.waves_cleared).is_less(16)
		assert_int(bot.lives_after_wave.size()).is_greater(0)
		reached += sim.waves_cleared
	@warning_ignore("integer_division")
	assert_int(reached / RUNS).is_between(4, 12)


func test_tick_budget_stops_a_run() -> void:
	var sim: TdSim = TdSim.new(1, RunSetup.everything())
	assert_bool(TdBot.new(1, TdBot.Style.MAZER).run(sim, 50)).is_false()
	assert_int(sim.ticks).is_between(50, 60)
