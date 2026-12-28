extends GdUnitTestSuite
## TdSim: phases, economy, offers, stickers, save and determinism. Also RunRules,
## RunSetup, WaveTable and StickerCatalog.


func _sim(seed_value: int = 11) -> TdSim:
	return TdSim.new(seed_value, RunSetup.everything())


func _play_wave(sim: TdSim) -> void:
	sim.start_wave()
	for tick: int in 20000:
		sim.step()
		if sim.phase != TdSim.Phase.WAVE:
			return


func test_new_run_starts_in_build_with_an_offer() -> void:
	var sim: TdSim = _sim()
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)
	assert_int(sim.wave).is_equal(1)
	assert_int(sim.coins).is_equal(TdSim.START_COINS)
	assert_int(sim.lives).is_equal(TdSim.START_LIVES)
	assert_int(sim.brick_offer.size()).is_equal(TdSim.OFFER_SIZE)
	assert_int(sim.brick_picks).is_equal(TdSim.START_BRICK_PICKS)
	assert_bool(sim.can_place_bricks()).is_true()
	assert_bool(sim.needs_sticker()).is_false()
	assert_bool(sim.is_over()).is_false()
	assert_bool(sim.entry_active(0)).is_true()
	assert_bool(sim.entry_active(1)).is_false()


func test_placing_a_brick_uses_a_pick_and_rolls_a_new_offer() -> void:
	var sim: TdSim = _sim()
	assert_int(sim.check_brick(0, 0, Vector2i(1, 2))).is_equal(TdGrid.Check.OK)
	assert_int(sim.check_brick(7, 0, Vector2i(1, 2))).is_equal(TdGrid.Check.OUT_OF_BOUNDS)
	assert_int(sim.path_after(0, 0, Vector2i(1, 2))).is_greater_equal(14)
	assert_int(sim.path_after(0, 0, Vector2i(-3, 2))).is_equal(-1)
	assert_bool(sim.place_brick(0, 0, Vector2i(-3, 2))).is_false()
	assert_bool(sim.place_brick(0, 0, Vector2i(1, 2))).is_true()
	assert_int(sim.brick_picks).is_equal(1)
	assert_int(sim.brick_offer.size()).is_equal(TdSim.OFFER_SIZE)
	assert_int(sim.grid.brick_count()).is_greater_equal(3)
	var coins: int = sim.coins
	assert_bool(sim.skip_brick()).is_true()
	assert_int(sim.coins).is_equal(coins + TdSim.SKIP_COINS)
	assert_bool(sim.brick_offer.is_empty()).is_true()
	assert_bool(sim.skip_brick()).is_false()
	assert_bool(sim.place_brick(0, 0, Vector2i(6, 6))).is_false()


func test_buy_upgrade_and_sell_toys() -> void:
	var sim: TdSim = _sim()
	sim.place_brick(0, 0, Vector2i(1, 2))
	var cell: Vector2i = sim.brick_offer[0].cells_at(0, Vector2i(1, 2))[0]
	for index: int in TdGrid.SIZE:
		if sim.grid.brick[index] != 0:
			cell = TdGrid.cell_of(index)
			break
	assert_bool(sim.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(9, 12))).is_false()
	assert_bool(sim.buy_toy(99, cell)).is_false()
	assert_bool(sim.buy_toy(ToyCatalog.Toy.SOLDIER, cell)).is_true()
	assert_bool(sim.buy_toy(ToyCatalog.Toy.SOLDIER, cell)).is_false()
	assert_int(sim.coins).is_equal(TdSim.START_COINS - 50)
	var tower: TdTower = sim.combat.tower_at(cell)
	assert_int(sim.upgrade_price(tower)).is_equal(45)
	assert_bool(sim.upgrade_toy(cell, ToyCatalog.Branch.B)).is_true()
	assert_int(tower.branch).is_equal(ToyCatalog.Branch.B)
	assert_int(tower.level).is_equal(1)
	assert_int(sim.sell_value(tower)).is_equal(95)
	sim.coins = 0
	assert_bool(sim.upgrade_toy(cell)).is_false()
	tower.fresh = false
	assert_int(sim.sell_value(tower)).is_equal(57)
	assert_bool(sim.sell_toy(cell)).is_true()
	assert_int(sim.coins).is_equal(57)
	assert_bool(sim.sell_toy(cell)).is_false()
	assert_bool(sim.upgrade_toy(cell)).is_false()


func test_free_brick_near_skips_cells_with_toys() -> void:
	var sim: TdSim = _sim()
	assert_that(sim.combat.free_brick_near(Vector2i(5, 5))).is_equal(Vector2i(5, 5))
	sim.place_brick(0, 0, Vector2i(1, 2))
	var cells: Array[Vector2i] = []
	for index: int in TdGrid.SIZE:
		if sim.grid.brick[index] != 0:
			cells.append(TdGrid.cell_of(index))
	var near: Vector2i = sim.combat.free_brick_near(Vector2i(10, 14))
	assert_bool(cells.has(near)).is_true()
	assert_bool(sim.buy_toy(ToyCatalog.Toy.SOLDIER, near)).is_true()
	assert_that(sim.combat.free_brick_near(Vector2i(10, 14))).is_not_equal(near)


func test_locked_toys_cannot_be_bought() -> void:
	var sim: TdSim = TdSim.new(3)
	sim.place_brick(0, 0, Vector2i(1, 2))
	var cell: Vector2i = Vector2i.ZERO
	for index: int in TdGrid.SIZE:
		if sim.grid.brick[index] != 0:
			cell = TdGrid.cell_of(index)
	sim.coins = 999
	assert_bool(sim.can_buy_toy(ToyCatalog.Toy.ROBOT, cell)).is_false()
	assert_bool(sim.can_buy_toy(ToyCatalog.Toy.MARBLE, cell)).is_true()


func test_wave_without_defence_costs_lives_and_returns_to_build() -> void:
	var sim: TdSim = _sim()
	assert_bool(sim.start_wave()).is_true()
	assert_bool(sim.start_wave()).is_false()
	assert_int(sim.phase).is_equal(TdSim.Phase.WAVE)
	assert_int(sim.brick_picks).is_equal(0)
	assert_int(sim.coins).is_equal(TdSim.START_COINS + 2 * TdSim.SKIP_COINS)
	assert_int(sim.enemies_waiting()).is_equal(WavePlan.create(0, 0).enemy_count(1))
	assert_bool(sim.events.has_kind(TdEvents.Kind.WAVE_STARTED)).is_true()
	for tick: int in 20000:
		sim.step()
		if sim.phase != TdSim.Phase.WAVE:
			break
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)
	assert_int(sim.lives).is_equal(TdSim.START_LIVES - WavePlan.create(0, 0).enemy_count(1))
	assert_int(sim.waves_cleared).is_equal(1)
	assert_int(sim.wave).is_equal(2)
	assert_int(sim.brick_picks).is_equal(1)
	assert_bool(sim.events.has_kind(TdEvents.Kind.WAVE_CLEARED)).is_true()
	assert_int(sim.score()).is_equal(100)


func test_losing_all_lives_ends_the_run() -> void:
	var sim: TdSim = _sim()
	sim.lives = 2
	_play_wave(sim)
	assert_int(sim.phase).is_equal(TdSim.Phase.LOST)
	assert_bool(sim.is_over()).is_true()
	assert_int(sim.lives).is_equal(0)
	assert_bool(sim.events.has_kind(TdEvents.Kind.LOST)).is_true()
	assert_bool(sim.start_wave()).is_false()
	assert_bool(sim.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(1, 1))).is_false()
	var ticks: int = sim.ticks
	sim.step()
	assert_int(sim.ticks).is_equal(ticks)


func test_kills_pay_coins_and_coin_studs_pay_per_wave() -> void:
	var sim: TdSim = _sim()
	sim.grid.place([Vector2i(4, 5), Vector2i(4, 6)], 0, 0, BrickCatalog.Stud.COIN)
	sim.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(4, 5))
	sim.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(4, 6))
	var before: int = sim.coins
	_play_wave(sim)
	assert_int(sim.lives).is_equal(TdSim.START_LIVES)
	assert_int(sim.enemies.kills).is_equal(WavePlan.create(0, 0).enemy_count(1))
	var expected: int = (
		before
		+ 2 * TdSim.SKIP_COINS
		+ WavePlan.create(0, 0).enemy_count(1) * EnemyCatalog.BOUNTY[0]
		+ WaveTable.clear_bonus(1)
		+ TdSim.COIN_STUD_PAYOUT
	)
	for thing: Vector2i in LuggageCatalog.of(0, 1):
		if thing.x == LuggageCatalog.Item.BISCUIT:
			expected += thing.y * LuggageCatalog.BISCUIT_COINS
	assert_int(sim.coins).is_equal(expected)
	assert_bool(sim.events.has_kind(TdEvents.Kind.STUD_COINS)).is_true()
	assert_bool(sim.combat.tower_at(Vector2i(4, 5)).fresh).is_false()


func test_sticker_offer_blocks_the_next_wave_until_chosen() -> void:
	var sim: TdSim = _sim()
	sim.lives = 9999
	_play_wave(sim)
	_play_wave(sim)
	assert_bool(sim.needs_sticker()).is_true()
	assert_int(sim.sticker_offer.size()).is_equal(3)
	assert_bool(sim.can_place_bricks()).is_false()
	assert_bool(sim.start_wave()).is_false()
	assert_bool(sim.choose_sticker(5)).is_false()
	var chosen: int = sim.sticker_offer[1]
	assert_bool(sim.choose_sticker(1)).is_true()
	assert_array(Array(sim.stickers)).contains_exactly([chosen])
	assert_bool(sim.needs_sticker()).is_false()
	assert_bool(sim.choose_sticker(0)).is_false()
	assert_bool(sim.can_place_bricks()).is_true()


func test_same_seed_gives_the_same_run() -> void:
	var results: Array[String] = []
	for attempt: int in 2:
		var sim: TdSim = _sim(4242)
		var bot: TdBot = TdBot.new(9, TdBot.Style.MAZER)
		for wave: int in 4:
			if sim.is_over():
				break
			bot.play_build(sim)
			_play_wave(sim)
		results.append(JSON.stringify([sim.coins, sim.lives, sim.ticks, sim.enemies.kills]))
		results.append(JSON.stringify(TdRug.to_dict(sim.grid)))
	assert_str(results[0]).is_equal(results[2])
	assert_str(results[1]).is_equal(results[3])
	var other: TdSim = _sim(4243)
	var same: TdSim = _sim(4242)
	(
		assert_bool(
			(
				other.brick_offer[0].shape != same.brick_offer[0].shape
				or other.brick_offer[1].shape != same.brick_offer[1].shape
				or other.brick_offer[2].shape != same.brick_offer[2].shape
				or other.brick_offer[0].color != same.brick_offer[0].color
				or other.brick_offer[1].color != same.brick_offer[1].color
			)
		)
		. is_true()
	)


func test_save_round_trip_continues_the_same_run() -> void:
	var sim: TdSim = _sim(77)
	var bot: TdBot = TdBot.new(3, TdBot.Style.MAZER)
	for wave: int in 3:
		bot.play_build(sim)
		_play_wave(sim)
	bot.play_build(sim)
	var text: String = JSON.stringify(sim.to_dict())
	var loaded: TdSim = TdSim.from_dict(SimJson.dict_of(JSON.parse_string(text)))
	assert_object(loaded).is_not_null()
	assert_int(loaded.wave).is_equal(sim.wave)
	assert_int(loaded.coins).is_equal(sim.coins)
	assert_int(loaded.lives).is_equal(sim.lives)
	assert_int(loaded.combat.towers.size()).is_equal(sim.combat.towers.size())
	assert_array(Array(loaded.stickers)).is_equal(Array(sim.stickers))
	assert_array(Array(loaded.grid.brick)).is_equal(Array(sim.grid.brick))
	assert_int(loaded.brick_offer.size()).is_equal(sim.brick_offer.size())
	assert_int(loaded.rng.get_state()).is_equal(sim.rng.get_state())
	assert_str(JSON.stringify(loaded.to_dict())).is_equal(text)
	_play_wave(sim)
	_play_wave(loaded)
	assert_int(loaded.coins).is_equal(sim.coins)
	assert_int(loaded.lives).is_equal(sim.lives)
	assert_int(loaded.enemies.kills).is_equal(sim.enemies.kills)
	assert_int(loaded.brick_offer[0].shape).is_equal(sim.brick_offer[0].shape)


func test_broken_saves_are_refused() -> void:
	assert_object(TdSim.from_dict({})).is_null()
	var sim: TdSim = _sim(5)
	var data: Dictionary = sim.to_dict()
	data["wave"] = 99
	assert_object(TdSim.from_dict(data)).is_null()
	data = sim.to_dict()
	data["grid"] = {"brick": [1, 2]}
	assert_object(TdSim.from_dict(data)).is_null()
	data = sim.to_dict()
	data["towers"] = [{"toy": 0, "level": 0, "x": 3, "y": 3}]
	assert_object(TdSim.from_dict(data)).is_null()
	data = sim.to_dict()
	data["brick_offer"] = []
	data["setup"] = "nope"
	var repaired: TdSim = TdSim.from_dict(data)
	assert_int(repaired.brick_offer.size()).is_equal(3)
	assert_bool(repaired.setup.allows_toy(ToyCatalog.Toy.ROBOT)).is_false()


func test_winning_the_last_wave() -> void:
	var sim: TdSim = _sim()
	sim.wave = WaveTable.COUNT
	sim.waves_cleared = WaveTable.COUNT - 1
	sim.lives = 100000
	_play_wave(sim)
	assert_int(sim.phase).is_equal(TdSim.Phase.WON)
	assert_bool(sim.events.has_kind(TdEvents.Kind.WON)).is_true()
	assert_int(sim.score()).is_greater(2500)


func test_wave_table_is_complete() -> void:
	assert_array(WaveTable.row(0)).is_empty()
	assert_array(WaveTable.row(21)).is_empty()
	var previous: float = 0.0
	for wave: int in range(1, WaveTable.COUNT + 1):
		assert_int(WavePlan.create(0, 0).enemy_count(wave)).is_greater(0)
		assert_float(WaveTable.hp_scale(wave)).is_greater(previous)
		previous = WaveTable.hp_scale(wave)
		for group: Array in WaveTable.row(wave):
			assert_int(group.size()).is_equal(5)
			var kind: int = group[0]
			var entry: int = group[4]
			assert_bool(EnemyCatalog.is_valid(kind)).is_true()
			assert_bool(entry == 0 or entry == 1).is_true()
	assert_bool(WavePlan.create(0, 0).uses_entry(8, 1)).is_true()
	assert_bool(WavePlan.create(0, 0).uses_entry(1, 1)).is_false()
	assert_bool(WaveTable.gives_sticker(2)).is_true()
	assert_bool(WaveTable.gives_sticker(3)).is_false()
	var last: Array = WaveTable.row(WaveTable.COUNT)
	var boss: Array = last[0]
	assert_int(boss[0]).is_equal(EnemyCatalog.Kind.QUEEN)


func test_run_setup_defaults_everything_and_save() -> void:
	var basic: RunSetup = RunSetup.new()
	assert_bool(basic.allows_toy(ToyCatalog.Toy.SOLDIER)).is_true()
	assert_bool(basic.allows_toy(ToyCatalog.Toy.PLANE)).is_false()
	assert_bool(basic.allows_toy(-1)).is_false()
	var all: RunSetup = RunSetup.everything()
	assert_int(all.shapes.size()).is_equal(BrickCatalog.SHAPE_COUNT)
	assert_int(all.stickers.size()).is_equal(StickerCatalog.all().size())
	var json: Variant = JSON.parse_string(JSON.stringify(all.to_dict()))
	var loaded: RunSetup = RunSetup.from_dict(SimJson.dict_of(json))
	assert_array(loaded.toys).is_equal(all.toys)
	assert_array(loaded.shapes).is_equal(all.shapes)
	assert_array(loaded.studs).is_equal(all.studs)
	assert_array(loaded.stickers).is_equal(all.stickers)


func test_sim_json_helpers() -> void:
	assert_int(SimJson.int_of(3.0)).is_equal(3)
	assert_int(SimJson.int_of("-12")).is_equal(-12)
	assert_int(SimJson.int_of("x", 4)).is_equal(4)
	assert_int(SimJson.int_of(null, 7)).is_equal(7)
	assert_float(SimJson.float_of(2)).is_equal(2.0)
	assert_float(SimJson.float_of("a", 1.5)).is_equal(1.5)
	assert_array(SimJson.array_of("no")).is_empty()
	assert_dict(SimJson.dict_of(4)).is_empty()
	assert_array(SimJson.int_list([1.0, "x", 9, 2], 0, 5)).is_equal([1, 2])
	assert_array(Array(SimJson.packed_ints([1.0, 2]))).is_equal([1, 2])


func test_undo_takes_the_last_brick_back_without_a_reroll() -> void:
	var sim: TdSim = TdSim.new(5)
	assert_bool(sim.can_undo_brick()).is_false()
	assert_bool(sim.undo_brick()).is_false()
	var before: String = JSON.stringify(sim.to_dict())
	assert_bool(sim.place_brick(0, 0, Vector2i(2, 5))).is_true()
	var after: String = JSON.stringify(sim.to_dict())
	assert_bool(sim.undo_brick()).is_true()
	assert_str(JSON.stringify(sim.to_dict())).is_equal(before)
	assert_bool(sim.can_undo_brick()).is_false()
	# The same placement gives the same next offer: no reroll.
	sim.place_brick(0, 0, Vector2i(2, 5))
	assert_str(JSON.stringify(sim.to_dict())).is_equal(after)


func test_undo_waits_for_toys_and_ends_with_the_build_phase() -> void:
	var sim: TdSim = TdSim.new(5)
	var cell: Vector2i = sim.brick_offer[0].cells_at(0, Vector2i(2, 5))[0]
	sim.place_brick(0, 0, Vector2i(2, 5))
	sim.buy_toy(ToyCatalog.Toy.SOLDIER, cell)
	assert_bool(sim.undo_brick()).is_false()
	sim.sell_toy(cell)
	assert_bool(sim.can_undo_brick()).is_true()
	sim.skip_brick()
	assert_bool(sim.can_undo_brick()).is_false()
	sim.start_wave()
	assert_bool(sim.undo_brick()).is_false()


func test_wave_summary_merges_groups_of_one_kind() -> void:
	assert_array(WavePlan.create(0, 0).summary(0)).is_empty()
	var ants: Vector2i = Vector2i(EnemyCatalog.Kind.ANT, 28)
	assert_that(WavePlan.create(0, 0).summary(8)[0]).is_equal(ants)
	for wave: int in range(1, WaveTable.COUNT + 1):
		var total: int = 0
		for entry: Vector2i in WavePlan.create(0, 0).summary(wave):
			total += entry.y
		assert_int(total).is_equal(WavePlan.create(0, 0).enemy_count(wave))
	assert_int(WavePlan.create(0, 0).summary(20)[0].x).is_equal(EnemyCatalog.Kind.QUEEN)


func test_new_kinds_are_introduced_one_by_one() -> void:
	assert_int(WavePlan.create(0, 0).new_kind(1)).is_equal(EnemyCatalog.Kind.ANT)
	assert_int(WavePlan.create(0, 0).new_kind(2)).is_equal(-1)
	assert_int(WavePlan.create(0, 0).new_kind(3)).is_equal(EnemyCatalog.Kind.SPIDER)
	assert_int(WavePlan.create(0, 0).new_kind(9)).is_equal(EnemyCatalog.Kind.WASP)
	assert_int(WavePlan.create(0, 0).new_kind(20)).is_equal(EnemyCatalog.Kind.QUEEN)


func test_remaining_by_kind_counts_waiting_and_walking_bugs() -> void:
	var sim: TdSim = TdSim.new(5)
	sim.start_wave()
	var ants: int = sim.plan.enemy_count(1)
	assert_int(sim.queue.left_by_kind(sim.enemies)[EnemyCatalog.Kind.ANT]).is_equal(ants)
	for tick: int in 40:
		sim.step()
	assert_int(sim.enemies.alive_count).is_greater(0)
	assert_int(sim.queue.left_by_kind(sim.enemies)[EnemyCatalog.Kind.ANT]).is_equal(ants)


func test_the_last_bugs_lose_their_patience() -> void:
	var sim: TdSim = TdSim.new(5)
	sim.start_wave()
	sim.queue.fill([], TdSim.TICKS_PER_SECOND)
	var slot: int = sim.enemies.spawn_at_entry(EnemyCatalog.Kind.QUEEN, 0)
	var calm: float = sim.enemies.speed_mult
	sim.lives = 9999
	var told: int = 0
	for tick: int in 400 * TdSim.TICKS_PER_SECOND:
		sim.enemies.pace[slot] = 0.0
		sim.step()
		told += int(sim.events.has_kind(TdEvents.Kind.HURRY))
		sim.events.clear()
		if tick == (TdSim.PATIENCE - 1) * TdSim.TICKS_PER_SECOND:
			assert_float(sim.enemies.speed_mult).is_equal(calm)
	assert_int(told).is_equal(1)
	assert_float(sim.enemies.speed_mult).is_equal_approx(calm * TdSim.MOST_HURRY, 0.001)
