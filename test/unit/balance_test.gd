extends GdUnitTestSuite
## Plays whole seeded runs with TdBot and checks that the bedroom stays winnable for a
## careful player, is not a walkover, and that the economy and run length stay in bounds.

const RUNS: int = 10


func test_careful_bot_usually_wins_but_not_always_flawlessly() -> void:
	var wins: int = 0
	var flawless: int = 0
	var total_minutes: float = 0.0
	var total_earned: int = 0
	for index: int in RUNS:
		var sim: TdSim = TdSim.new(1000 + index, RunSetup.everything())
		var bot: TdBot = TdBot.new(77 + index, true)
		assert_bool(bot.run(sim)).is_true()
		if sim.phase == TdSim.Phase.WON:
			wins += 1
			total_minutes += float(sim.ticks) / 1800.0
			total_earned += sim.coins_earned
			if sim.lives >= TdSim.START_LIVES:
				flawless += 1
		assert_int(sim.waves_cleared).is_greater_equal(12)
	assert_int(wins).is_greater_equal(6)
	assert_int(flawless).is_less(wins)
	# Fighting time of a won run (build time comes on top): 10 to 22 minutes.
	assert_float(total_minutes / float(wins)).is_between(10.0, 22.0)
	@warning_ignore("integer_division")
	assert_int(total_earned / wins).is_between(3500, 8000)


func test_starting_toy_set_gets_far_and_unlocks_make_it_easier() -> void:
	var free_waves: int = 0
	var demo_waves: int = 0
	var runs: int = 8
	var free_wins: int = 0
	for index: int in runs:
		var free: TdSim = TdSim.new(1000 + index, RunSetup.new())
		TdBot.new(77 + index, true).run(free)
		free_waves += free.waves_cleared
		free_wins += 1 if free.phase == TdSim.Phase.WON else 0
		var unlocked: RunSetup = MetaCatalog.setup_for(Array(MetaCatalog.ids()), false)
		var demo: TdSim = TdSim.new(1000 + index, unlocked)
		TdBot.new(77 + index, true).run(demo)
		demo_waves += demo.waves_cleared
	# A new profile sees more than half of the room, the free unlocks carry it further.
	@warning_ignore("integer_division")
	assert_int(free_waves / runs).is_between(10, 19)
	assert_int(demo_waves).is_greater(free_waves)
	# The free toys alone can win the room, but not every time.
	assert_int(free_wins).is_between(1, 4)


func test_careless_bot_never_wins_but_survives_the_first_waves() -> void:
	var reached: int = 0
	for index: int in RUNS:
		var sim: TdSim = TdSim.new(1000 + index, RunSetup.everything())
		var bot: TdBot = TdBot.new(77 + index, false)
		bot.run(sim)
		assert_int(sim.phase).is_equal(TdSim.Phase.LOST)
		assert_int(sim.waves_cleared).is_less(16)
		assert_int(bot.lives_after_wave.size()).is_greater(0)
		reached += sim.waves_cleared
	@warning_ignore("integer_division")
	assert_int(reached / RUNS).is_between(4, 12)


func test_tick_budget_stops_a_run() -> void:
	var sim: TdSim = TdSim.new(1, RunSetup.everything())
	assert_bool(TdBot.new(1, true).run(sim, 50)).is_false()
	assert_int(sim.ticks).is_between(50, 60)
