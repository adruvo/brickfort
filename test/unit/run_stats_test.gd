extends GdUnitTestSuite
## RunStats: who dealt the damage, kept across sales and saves.


func test_rows_are_summed_by_toy_and_sorted() -> void:
	var stats: RunStats = RunStats.new()
	stats.count_damage(50.0)
	stats.count_pop()
	stats.count_help(-1)
	assert_int(stats.total_damage()).is_equal(0)
	assert_array(stats.by_toy()).is_empty()
	for toy: int in [0, 4, 0]:
		stats.source = stats.add_row(toy)
		stats.count_damage(30.0 if toy == 4 else 10.0)
		stats.count_pop()
	stats.count_help(1)
	var rows: Array[Dictionary] = stats.by_toy()
	assert_int(rows.size()).is_equal(2)
	assert_dict(rows[0]).is_equal(
		{"toy": 4, "bought": 1, "damage": 30.0, "pops": 1, "helps": 1, "share": 0.6}
	)
	assert_dict(rows[1]).is_equal(
		{"toy": 0, "bought": 2, "damage": 20.0, "pops": 2, "helps": 0, "share": 0.4}
	)
	assert_int(stats.row_damage(1)).is_equal(30)
	assert_int(stats.row_damage(9)).is_equal(0)


func test_save_round_trip_and_rows_that_do_not_fit() -> void:
	var stats: RunStats = RunStats.new()
	stats.source = stats.add_row(2)
	stats.count_damage(12.4)
	var json: Variant = JSON.parse_string(JSON.stringify(stats.to_dict()))
	var loaded: RunStats = RunStats.from_dict(SimJson.dict_of(json))
	assert_int(loaded.toy[0]).is_equal(2)
	assert_int(loaded.row_damage(0)).is_equal(12)
	assert_int(RunStats.from_dict({"toy": [1, 2], "damage": [4]}).toy.size()).is_equal(0)
	assert_int(RunStats.from_dict({}).total_damage()).is_equal(0)


func test_damage_in_a_run_lands_on_the_right_toy_even_after_a_sale() -> void:
	var sim: TdSim = TdSim.new(5, RunSetup.everything())
	sim.coins = 999
	sim.grid.place([Vector2i(4, 4), Vector2i(4, 5)], 0, -1, 0)
	sim.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(4, 4))
	sim.buy_toy(ToyCatalog.Toy.PLANE, Vector2i(4, 5))
	sim.start_wave()
	while sim.phase == TdSim.Phase.WAVE:
		sim.step()
	var total: int = sim.combat.stats.total_damage()
	assert_int(total).is_greater(0)
	# Every point of health that was shot off is booked exactly once.
	assert_int(total).is_less_equal(int(EnemyCatalog.HP[0]) * WavePlan.create(0, 0).enemy_count(1))
	sim.sell_toy(Vector2i(4, 5))
	assert_int(sim.combat.stats.total_damage()).is_equal(total)
	var loaded: TdSim = TdSim.from_dict(sim.to_dict())
	assert_int(absi(loaded.combat.stats.total_damage() - total)).is_less_equal(1)
	assert_int(loaded.combat.towers[0].row).is_equal(0)
