extends GdUnitTestSuite
## EndlessGoal: the wave to beat, the next endless achievement, a toy and a sticker to try.


func _endless_sim() -> TdSim:
	var plan: WavePlan = WavePlan.create(RoomCatalog.Room.BEDROOM, 0)
	plan.endless = true
	return TdSim.new(5, RunSetup.everything(), 0, 0, plan)


func test_goal_names_the_best_wave_and_the_next_achievement() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	MetaProgress.record_endless(data, RoomCatalog.Room.BEDROOM, 11, 1200, "2026-12-01")
	var goal: EndlessGoal = EndlessGoal.of(data, _endless_sim(), false)
	assert_int(goal.best_wave).is_equal(11)
	assert_bool(goal.new_best).is_false()
	# Wave 11 earns endless_8, so the next one is endless_14.
	assert_str(goal.achievement).is_equal("endless_14")
	assert_int(goal.progress).is_equal(11)
	assert_int(goal.goal).is_equal(14)


func test_goal_suggests_an_unused_toy_and_an_untaken_sticker() -> void:
	var sim: TdSim = _endless_sim()
	sim.combat.stats.add_row(ToyCatalog.Toy.SOLDIER)
	var goal: EndlessGoal = EndlessGoal.of(SaveMigrations.defaults(), sim, true)
	assert_int(goal.toy).is_not_equal(ToyCatalog.Toy.SOLDIER)
	assert_bool(sim.setup.allows_toy(goal.toy)).is_true()
	assert_bool(ToyCatalog.is_support(goal.toy)).is_false()
	assert_bool(sim.setup.stickers.has(goal.sticker)).is_true()
	assert_bool(sim.stickers.has(goal.sticker)).is_false()


func test_with_every_toy_used_the_weakest_one_is_suggested() -> void:
	var sim: TdSim = _endless_sim()
	var stats: RunStats = sim.combat.stats
	for kind: int in ToyCatalog.COUNT:
		var row: int = stats.add_row(kind)
		stats.damage[row] = 10.0 if kind == ToyCatalog.Toy.TOP else 500.0
	var goal: EndlessGoal = EndlessGoal.of(SaveMigrations.defaults(), sim, false)
	assert_int(goal.toy).is_equal(ToyCatalog.Toy.TOP)


func test_all_endless_achievements_earned_leaves_no_achievement() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	for room: int in RoomCatalog.COUNT:
		MetaProgress.record_endless(data, room, 25, 3000, "2026-12-01")
	var goal: EndlessGoal = EndlessGoal.of(data, _endless_sim(), false)
	assert_str(goal.achievement).is_empty()
