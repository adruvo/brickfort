extends GdUnitTestSuite
## LuggageCatalog, TdLuggage and TdFlick: what the bugs of the first waves carry, what it does when
## they pop, and the finger of the player that flicks them back.

const ANT: int = EnemyCatalog.Kind.ANT


func test_every_early_wave_of_every_room_has_a_carrier_for_all_its_luggage() -> void:
	for room: int in RoomCatalog.COUNT:
		for wave: int in range(1, LuggageCatalog.LAST_WAVE + 1):
			var sim: TdSim = _sim(room)
			var things: Array[Vector2i] = LuggageCatalog.of_plan(sim.plan, wave)
			assert_array(things).is_not_empty()
			var queue: SpawnQueue = SpawnQueue.new()
			queue.fill(sim.plan.groups(wave), TdSim.TICKS_PER_SECOND)
			var luggage: TdLuggage = sim.enemies.loads
			luggage.pack(things, queue.waiting())
			var given: int = 0
			while queue.waiting() > 0:
				var order: int = queue.next
				var bug: Vector2i = queue.take()
				var slot: int = sim.enemies.spawn_at_entry(bug.x, bug.y)
				luggage.give(sim.enemies, sim.grid, slot, order)
				given += int(sim.enemies.loads.carry[slot] != LuggageCatalog.Item.NONE)
			(
				assert_int(luggage.waiting())
				. override_failure_message(
					"room %d wave %d keeps luggage nobody can carry" % [room, wave]
				)
				. is_equal(0)
			)
			assert_int(given).is_greater(0)
		assert_array(LuggageCatalog.of(room, LuggageCatalog.LAST_WAVE + 1)).is_empty()


func test_puzzles_the_endless_run_and_the_upper_ladder_have_no_luggage() -> void:
	var endless: WavePlan = WavePlan.create(0, 0)
	endless.endless = true
	assert_array(LuggageCatalog.of_plan(endless, 1)).is_empty()
	var puzzle: WavePlan = WavePlan.create(0, 0)
	puzzle.puzzle_groups = [[ANT, 1, 1.0, 0.0, 0]]
	assert_array(LuggageCatalog.of_plan(puzzle, 1)).is_empty()
	var climber: WavePlan = WavePlan.create(0, LadderCatalog.Step.OPEN_DOORS)
	assert_array(LuggageCatalog.of_plan(climber, 1)).is_empty()
	assert_bool(TdFlick.allowed(puzzle)).is_false()
	assert_bool(TdFlick.allowed(endless)).is_true()


func test_a_biscuit_pays_and_a_brick_waits_for_the_next_building() -> void:
	var sim: TdSim = _sim()
	sim.start_wave()
	var before: int = sim.coins
	_pop(sim, LuggageCatalog.Item.BISCUIT)
	assert_int(sim.enemies.pending_bounty).is_equal(
		EnemyCatalog.BOUNTY[ANT] + LuggageCatalog.BISCUIT_COINS
	)
	_pop(sim, LuggageCatalog.Item.BRICK)
	assert_int(sim.coins).is_equal(before)
	while sim.phase == TdSim.Phase.WAVE:
		for slot: int in sim.enemies.count:
			sim.enemies.swallow(slot)
		sim.step()
	assert_int(sim.brick_picks).is_greater_equal(sim.plan.bricks_after(1) + 1)
	assert_int(sim.enemies.loads.bricks).is_equal(0)


func test_a_firecracker_takes_the_neighbours_along() -> void:
	var sim: TdSim = _sim()
	var near: int = sim.enemies.spawn(ANT, 5.6, 5.5, TdGrid.index_of(Vector2i(5, 6)))
	var far: int = sim.enemies.spawn(ANT, 5.5, 9.5, TdGrid.index_of(Vector2i(5, 10)))
	_pop(sim, LuggageCatalog.Item.FIRECRACKER)
	sim.enemies.step()
	assert_bool(sim.enemies.is_alive(near)).is_false()
	assert_bool(sim.enemies.is_alive(far)).is_true()
	assert_bool(sim.events.has_kind(TdEvents.Kind.BANG)).is_true()


func test_jam_stays_on_the_floor_and_the_music_box_makes_all_dance() -> void:
	var sim: TdSim = _sim()
	_pop(sim, LuggageCatalog.Item.JAM)
	assert_int(sim.enemies.puddles.count).is_equal(1)
	var dancer: int = sim.enemies.spawn(ANT, 2.5, 9.5, TdGrid.index_of(Vector2i(2, 10)))
	_pop(sim, LuggageCatalog.Item.MUSIC_BOX)
	assert_int(sim.enemies.stun_ticks[dancer]).is_greater(30)
	assert_int(sim.enemies.loads.dance_until).is_greater(sim.enemies.tick)


func test_a_balloon_flies_over_the_bricks_until_the_first_hit() -> void:
	var sim: TdSim = _sim()
	var enemies: TdEnemies = sim.enemies
	var luggage: TdLuggage = enemies.loads
	var things: Array[Vector2i] = [Vector2i(LuggageCatalog.Item.BALLOON, 1)]
	luggage.pack(things, 1)
	var slot: int = enemies.spawn_at_entry(EnemyCatalog.Kind.BUNNY, 0)
	luggage.give(enemies, sim.grid, slot, 0)
	assert_int(luggage.waiting()).is_equal(1)
	slot = enemies.spawn_at_entry(ANT, 0)
	luggage.give(enemies, sim.grid, slot, 0)
	assert_int(luggage.waiting()).is_equal(0)
	assert_int(enemies.air[slot]).is_equal(1)
	assert_int(enemies.target_cell[slot]).is_equal(-1)
	for tick: int in 90:
		enemies.step()
	assert_bool(enemies.damage(slot, 999.0)).is_false()
	assert_bool(enemies.is_alive(slot)).is_true()
	assert_int(enemies.air[slot]).is_equal(0)
	var landing: int = enemies.target_cell[slot]
	assert_bool(sim.grid.is_brick(TdGrid.cell_of(landing))).is_false()
	for tick: int in 12:
		enemies.step()
	assert_float(enemies.push_left[slot]).is_equal(0.0)
	assert_int(enemies.stun_ticks[slot]).is_greater(0)
	for tick: int in 900:
		enemies.step()
	assert_bool(enemies.is_alive(slot)).is_false()


func test_a_flick_throws_a_bug_back_and_flicks_run_out() -> void:
	var sim: TdSim = _sim()
	assert_bool(sim.flicks.use(sim, 0)).is_false()
	sim.start_wave()
	for tick: int in 120:
		sim.step()
	var enemies: TdEnemies = sim.enemies
	enemies.max_hp[0] = 500.0
	enemies.hp[0] = 500.0
	var before: float = enemies.progress[0]
	assert_bool(sim.flicks.use(sim, 0)).is_true()
	assert_int(sim.flicks.charges).is_equal(TdFlick.MOST - 1)
	assert_float(enemies.hp[0]).is_equal(500.0 - TdFlick.DAMAGE)
	for tick: int in 12:
		sim.step()
	assert_float(enemies.progress[0]).is_greater(before + 1.0)
	sim.flicks.use(sim, 0)
	sim.flicks.use(sim, 0)
	assert_bool(sim.flicks.use(sim, 0)).is_false()
	var share: float = sim.flicks.share()
	sim.step()
	assert_float(sim.flicks.share()).is_greater(share)
	for tick: int in int(TdFlick.SECONDS * 30.0):
		sim.flicks.step()
	assert_int(sim.flicks.charges).is_equal(1)


func test_a_flick_pops_an_ant_of_the_first_wave() -> void:
	var sim: TdSim = _sim()
	sim.start_wave()
	sim.step()
	assert_bool(sim.flicks.use(sim, 0)).is_true()
	assert_bool(sim.enemies.is_alive(0)).is_false()
	assert_bool(sim.events.has_kind(TdEvents.Kind.FLICKED)).is_true()


func test_a_run_with_flicks_is_the_same_twice() -> void:
	var sums: Array[Vector3i] = []
	for run: int in 2:
		var sim: TdSim = _sim()
		var bot: TdBot = TdBot.new(5, TdBot.Style.NOVICE)
		bot.flicks = true
		bot.run(sim, 9000)
		sums.append(Vector3i(sim.ticks, sim.coins_earned, sim.enemies.kills))
	assert_that(sums[0]).is_equal(sums[1])


func _sim(room: int = 0) -> TdSim:
	return TdSim.new(11, null, room)


## Puts an ant with this thing on the middle of the rug and pops it.
func _pop(sim: TdSim, item: int) -> void:
	var slot: int = sim.enemies.spawn(ANT, 5.5, 5.5, TdGrid.index_of(Vector2i(5, 6)))
	sim.enemies.loads.carry[slot] = item
	sim.enemies.damage(slot, 9999.0)
