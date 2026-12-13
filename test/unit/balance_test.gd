extends GdUnitTestSuite
## Plays whole seeded runs with TdBot: both rooms are winnable for a careful player, the
## difficulty ladder really bites, and the economy and run length stay in bounds.

const RUNS: int = 8


## Plays careful runs with everything unlocked. x: wins, y: cleared waves, z: lives left.
func _play(room: int, rung: int) -> Vector3i:
	var sum: Vector3i = Vector3i.ZERO
	for index: int in RUNS:
		var sim: TdSim = TdSim.new(1000 + index, RunSetup.everything(), room, rung)
		assert_bool(TdBot.new(77 + index, TdBot.Style.MAZER).run(sim)).is_true()
		sum.x += 1 if sim.phase == TdSim.Phase.WON else 0
		sum.y += sim.waves_cleared
		sum.z += sim.lives
	return sum


func test_normal_run_length_and_economy() -> void:
	for room: int in RoomCatalog.COUNT:
		var sim: TdSim = null
		for index: int in 4:
			sim = TdSim.new(1000 + index, RunSetup.everything(), room)
			TdBot.new(77 + index, TdBot.Style.MAZER).run(sim)
			if sim.phase == TdSim.Phase.WON:
				break
		assert_int(sim.phase).is_equal(TdSim.Phase.WON)
		# Fighting time of a won run (build time comes on top): 10 to 22 minutes.
		assert_float(float(sim.ticks) / 1800.0).is_between(10.0, 22.0)
		assert_int(sim.coins_earned).is_between(3500, 9000)


func test_every_band_of_the_ladder_is_harder_than_the_one_before(
	room: int, _test_parameters: Array = [[0], [1]]
) -> void:
	var normal: Vector3i = _play(room, 0)
	var low: Vector3i = _play(room, 3)
	var middle: Vector3i = _play(room, 6)
	var top: Vector3i = _play(room, 10)
	# Steps 0 to 2 are for everyone, the top is for experts: the bot rarely gets there.
	assert_int(normal.x).is_greater_equal(6)
	assert_int(low.x).is_between(3, 7)
	assert_int(middle.x).is_between(1, 6)
	assert_int(top.x).is_less_equal(2)
	assert_int(low.z).is_less(normal.z)
	assert_int(middle.y).is_less(normal.y)
	assert_int(top.y).is_less(middle.y)


func test_starting_toy_set_gets_far_and_unlocks_make_it_easier() -> void:
	var free_waves: int = 0
	var free_lives: int = 0
	var full_lives: int = 0
	for index: int in RUNS:
		var free: TdSim = TdSim.new(1000 + index, RunSetup.new())
		TdBot.new(77 + index, TdBot.Style.MAZER).run(free)
		free_waves += free.waves_cleared
		free_lives += free.lives
		var full: TdSim = TdSim.new(1000 + index, RunSetup.everything())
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
