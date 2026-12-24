extends GdUnitTestSuite
## The rules of the special cards and the guests (src/sim/acts, TdAct), one wave each.

const WAVE: int = 9


## A sim whose next wave is this card. The bugs have so much health that nobody falls by itself.
func _sim(card: int, door: int = 0) -> TdSim:
	var sim: TdSim = TdSim.new(5, RunSetup.everything())
	sim.plan.evening = Evening.new()
	sim.plan.evening._dealt[WAVE] = WaveCard.special(card, WaveCard.new(), door)
	sim.wave = WAVE
	sim.lives = 999
	return sim


func _begin(sim: TdSim) -> void:
	sim.cards.lay(sim)
	sim.brick_picks = 0
	assert_bool(sim.start_wave()).is_true()


func _run(sim: TdSim, seconds: float) -> void:
	for tick: int in int(seconds * 30.0):
		sim.step()


func _brick(sim: TdSim, cell: Vector2i, stud: int = BrickCatalog.Stud.NONE) -> void:
	assert_int(sim.grid.check([cell])).is_equal(TdGrid.Check.OK)
	sim.grid.place([cell], 0, 0, stud)


func _toy(sim: TdSim, cell: Vector2i, spent: int = 50) -> TdTower:
	_brick(sim, cell)
	var tower: TdTower = TdTower.new()
	tower.cell = cell
	tower.spent = spent
	sim.combat.add(tower)
	return tower


func _slot_of(sim: TdSim, kind: int) -> int:
	for slot: int in sim.enemies.count:
		if sim.enemies.alive[slot] != 0 and sim.enemies.kind[slot] == kind:
			return slot
	return -1


## Waits until a bug of the kind is on the rug.
func _wait_for(sim: TdSim, kind: int, seconds: float = 20.0) -> int:
	for tick: int in int(seconds * 30.0):
		var slot: int = _slot_of(sim, kind)
		if slot >= 0:
			return slot
		sim.step()
	return -1


func _pop(sim: TdSim, slot: int) -> void:
	sim.enemies.guard[slot] = 1.0
	sim.enemies.damage(slot, 1000000.0)


func _heard(sim: TdSim, kind: int) -> int:
	var many: int = 0
	for index: int in sim.events.count():
		many += int(sim.events.kind_at(index) == kind)
	return many


func test_every_card_runs_to_its_end_in_every_room() -> void:
	for room: int in RoomCatalog.COUNT:
		for card: int in CardCatalog.COUNT:
			for door: int in 2:
				var sim: TdSim = TdSim.new(5, RunSetup.everything(), room)
				sim.plan.evening = Evening.new()
				sim.plan.evening._dealt[WAVE] = WaveCard.special(card, WaveCard.new(), door)
				sim.wave = WAVE
				sim.lives = 9999
				_begin(sim)
				for tick: int in 30 * 240:
					sim.step()
					sim.events.clear()
					if sim.phase != TdSim.Phase.WAVE:
						break
				(
					assert_int(sim.phase)
					. override_failure_message("%s, room %d" % [CardCatalog.IDS[card], room])
					. is_equal(TdSim.Phase.BUILD)
				)
				assert_bool(sim.combat.dark.is_empty()).is_true()
				assert_int(sim.grid.tunnel.x).is_equal(-1)


func test_the_drum_protects_the_ants_until_somebody_stops_it() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.PARADE)
	_begin(sim)
	var act: ParadeAct = sim.cards.act as ParadeAct
	var drummer: int = _wait_for(sim, EnemyCatalog.Kind.DRUMMER)
	sim.step()
	var ant: int = _slot_of(sim, EnemyCatalog.Kind.ANT)
	assert_bool(act.beats).is_true()
	assert_float(sim.enemies.guard[ant]).is_equal(ParadeAct.GUARD)
	sim.enemies.stun(drummer, 0.5)
	sim.step()
	assert_bool(act.beats).is_false()
	assert_float(sim.enemies.guard[ant]).is_equal(1.0)
	_run(sim, ParadeAct.SILENT_SECONDS + 1.0)
	assert_bool(act.beats).is_true()
	_pop(sim, drummer)
	sim.step()
	assert_bool(act.beats).is_false()
	ant = _slot_of(sim, EnemyCatalog.Kind.ANT)
	assert_int(sim.enemies.stun_ticks[ant]).is_greater(0)


func test_a_thief_takes_the_stud_and_a_popped_one_loses_it() -> void:
	for popped: bool in [true, false]:
		var sim: TdSim = _sim(CardCatalog.Card.THIEF)
		var cell: Vector2i = Vector2i(4, 6)
		_brick(sim, cell, BrickCatalog.Stud.BOOST)
		var tower: TdTower = TdTower.new()
		tower.cell = cell
		tower.boosted = true
		# It must not shoot: the test pops the thief itself.
		tower.toy = ToyCatalog.Toy.DRUM
		sim.combat.add(tower)
		_begin(sim)
		var index: int = TdGrid.index_of(cell)
		for tick: int in 30 * 40:
			if sim.grid.stud[index] == BrickCatalog.Stud.NONE:
				break
			sim.step()
		assert_int(sim.grid.stud[index]).is_equal(BrickCatalog.Stud.NONE)
		assert_bool(tower.boosted).is_false()
		var act: ThiefAct = sim.cards.act as ThiefAct
		assert_int(act.stolen()).is_equal(1)
		if popped:
			for slot: int in sim.enemies.count:
				if sim.enemies.loads.carry[slot] == LuggageCatalog.Item.STUD:
					_pop(sim, slot)
			sim.step()
			assert_int(sim.grid.stud[index]).is_equal(BrickCatalog.Stud.BOOST)
			assert_bool(tower.boosted).is_true()
		else:
			_run(sim, 40.0)
			assert_int(act.stolen()).is_equal(0)
			assert_int(sim.grid.stud[index]).is_equal(BrickCatalog.Stud.NONE)
			assert_int(_heard(sim, TdEvents.Kind.STUD_GONE)).is_equal(1)


func test_a_brick_that_moves_house_counts_only_inside_a_ring() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.MOVING_DAY)
	sim.cards.lay(sim)
	var rings: PackedVector2Array = (sim.cards.act as MovingDayAct).rings
	assert_int(rings.size()).is_equal(MovingDayAct.RINGS)
	_begin(sim)
	for turn: int in MovingDayAct.MOST + 2:
		var slot: int = _wait_for(sim, EnemyCatalog.Kind.BEETLE)
		assert_int(sim.enemies.loads.carry[slot]).is_equal(LuggageCatalog.Item.MOVED_BRICK)
		var at: Vector2 = rings[0] if turn > 0 else rings[0] + Vector2(3.0, 0.0)
		sim.enemies.x[slot] = at.x
		sim.enemies.y[slot] = at.y
		_pop(sim, slot)
		assert_int(sim.enemies.loads.bricks).is_equal(mini(turn, MovingDayAct.MOST))


func test_a_moth_puts_the_best_toy_to_sleep_and_a_flick_wakes_it() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.MOTHS)
	var cheap: TdTower = _toy(sim, Vector2i(2, 5))
	var dear: TdTower = _toy(sim, Vector2i(6, 7), 300)
	cheap.toy = ToyCatalog.Toy.DRUM
	dear.toy = ToyCatalog.Toy.DRUM
	_begin(sim)
	assert_bool(sim.cards.act is MothsAct).is_true()
	for tick: int in 30 * 20:
		if dear.resting:
			break
		sim.step()
	assert_bool(dear.resting).is_true()
	assert_bool(cheap.resting).is_false()
	for slot: int in sim.enemies.count:
		if sim.enemies.alive[slot] != 0 and sim.enemies.kind[slot] == EnemyCatalog.Kind.MOTH:
			_pop(sim, slot)
	sim.step()
	assert_bool(dear.resting).is_false()


func test_moths_that_are_left_alone_fly_away() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.MOTHS)
	_begin(sim)
	_wait_for(sim, EnemyCatalog.Kind.MOTH)
	_run(sim, 5.0)
	var lives: int = sim.lives
	sim.queue.fill([], 30)
	for slot: int in sim.enemies.count:
		if sim.enemies.alive[slot] != 0 and sim.enemies.kind[slot] != EnemyCatalog.Kind.MOTH:
			_pop(sim, slot)
	_run(sim, 1.0)
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)
	assert_int(sim.lives).is_equal(lives)


func test_nobody_overtakes_the_last_snail() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.QUEUE)
	_begin(sim)
	assert_bool(sim.cards.act is QueueAct).is_true()
	for second: int in 40:
		_run(sim, 1.0)
		var last: float = -1.0
		for slot: int in sim.enemies.count:
			if sim.enemies.alive[slot] != 0:
				if sim.enemies.kind[slot] == EnemyCatalog.Kind.SNAIL:
					last = maxf(last, sim.enemies.progress[slot])
		for slot: int in sim.enemies.count:
			if sim.enemies.alive[slot] != 0 and last >= 0.0:
				if sim.enemies.kind[slot] == EnemyCatalog.Kind.ROACH:
					assert_float(sim.enemies.progress[slot]).is_greater_equal(last)
	for slot: int in sim.enemies.count:
		if sim.enemies.alive[slot] != 0 and sim.enemies.kind[slot] == EnemyCatalog.Kind.SNAIL:
			_pop(sim, slot)
	sim.step()
	var roach: int = _slot_of(sim, EnemyCatalog.Kind.ROACH)
	assert_float(sim.enemies.pace[roach]).is_greater(0.0)


func test_the_tunnel_is_a_short_cut_as_long_as_the_mole_cricket_lives() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.TUNNEL)
	for x: int in range(0, 10):
		_brick(sim, Vector2i(x, 6))
	for x: int in range(1, 11):
		_brick(sim, Vector2i(x, 10))
	sim.cards.lay(sim)
	var act: TunnelAct = sim.cards.act as TunnelAct
	assert_bool(sim.grid.is_floor(act.from)).is_true()
	assert_bool(sim.grid.is_floor(act.to)).is_true()
	var before: int = sim.grid.path_cells(0).size()
	_begin(sim)
	for tick: int in 30 * 60:
		if sim.grid.tunnel.x >= 0:
			break
		sim.step()
	assert_int(sim.grid.path_cells(0).size()).is_less(before)
	_pop(sim, (sim.cards.act as TunnelAct).mole)
	sim.step()
	assert_int(sim.grid.path_cells(0).size()).is_equal(before)


func test_only_toys_in_the_light_of_a_torch_see_far() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.LIGHTS_OUT)
	sim.cards.lay(sim)
	var act: LightsOutAct = sim.cards.act as LightsOutAct
	assert_int(act.torches.size()).is_equal(LightsOutAct.TORCHES)
	var lit: int = 0
	for index: int in TdGrid.SIZE:
		lit += int(sim.combat.dark[index] == 0)
	assert_int(lit).is_between(24, 80)
	var tower: TdTower = TdTower.new()
	tower.toy = ToyCatalog.Toy.SOLDIER
	tower.cell = TdGrid.cell_of(sim.combat.dark.find(1))
	assert_float(sim.combat.reach_of(tower)).is_equal(TdCombat.DARK_REACH)
	tower.cell = Vector2i(act.torches[0])
	assert_float(sim.combat.reach_of(tower)).is_greater(TdCombat.DARK_REACH)


func test_the_locksmith_opens_the_second_hole_for_half_of_the_others() -> void:
	for room: int in RoomCatalog.COUNT:
		var sim: TdSim = TdSim.new(5, RunSetup.everything(), room)
		var way: PackedVector2Array = LocksmithAct.around(sim.grid, 0, 1)
		assert_that(way[0]).is_equal(TdAct.outside(sim.grid, 0))
		assert_that(way[-1]).is_equal(TdAct.outside(sim.grid, 1))
		for index: int in range(1, way.size()):
			var step: Vector2 = way[index] - way[index - 1]
			assert_bool(is_zero_approx(step.x) or is_zero_approx(step.y)).is_true()
	var sim: TdSim = _sim(CardCatalog.Card.LOCKSMITH)
	_begin(sim)
	assert_bool(sim.entry_active(1)).is_false()
	var smith: int = _wait_for(sim, EnemyCatalog.Kind.LOCKSMITH)
	_run(sim, 5.0)
	assert_int(sim.enemies.target_cell[smith]).is_equal(-1)
	var act: LocksmithAct = sim.cards.act as LocksmithAct
	for tick: int in 30 * 30:
		if act.is_open:
			break
		sim.step()
	assert_bool(sim.entry_active(1)).is_true()
	assert_int(_heard(sim, TdEvents.Kind.LOCK_OPEN)).is_equal(1)


func test_a_locksmith_who_falls_leaves_the_hole_locked() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.LOCKSMITH, 1)
	_begin(sim)
	_pop(sim, _wait_for(sim, EnemyCatalog.Kind.LOCKSMITH))
	_run(sim, 25.0)
	assert_bool(sim.entry_active(0)).is_false()


func test_the_thread_carries_the_others_over_the_bricks_until_it_tears() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.WEAVER)
	for x: int in range(0, 10):
		_brick(sim, Vector2i(x, 6))
	_begin(sim)
	var act: WeaverAct = sim.cards.act as WeaverAct
	_run(sim, 14.0)
	assert_int(act.followers().size()).is_greater(0)
	for slot: int in act.followers():
		assert_float(sim.enemies.progress[slot]).is_greater(sim.enemies.progress[act.weaver])
	_pop(sim, act.weaver)
	sim.step()
	assert_int(act.followers().size()).is_equal(0)
	for slot: int in sim.enemies.count:
		if sim.enemies.alive[slot] != 0 and sim.enemies.air[slot] == 0:
			var cell: int = sim.enemies.target_cell[slot]
			assert_bool(sim.grid.is_floor(TdGrid.cell_of(cell))).is_true()
	_run(sim, 90.0)
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)


func test_a_twin_brings_the_other_one_back_but_not_for_ever() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.TWINS)
	_begin(sim)
	_wait_for(sim, EnemyCatalog.Kind.TWIN)
	var act: TwinsAct = sim.cards.act as TwinsAct
	assert_int(act.twins.size()).is_equal(2)
	for back: int in TwinsAct.MOST:
		var health: float = sim.enemies.max_hp[act.twins[-1]]
		_pop(sim, act.twins[-1])
		_run(sim, TwinsAct.SECONDS + 0.2)
		assert_int(act.twins.size()).is_equal(2)
		assert_float(sim.enemies.max_hp[act.twins[-1]]).is_less(health)
		# Nobody may walk into the box in the middle of the test.
		for slot: int in act.twins:
			sim.enemies.pace[slot] = 0.0
	_pop(sim, act.twins[-1])
	_run(sim, TwinsAct.SECONDS + 0.2)
	assert_int(act.twins.size()).is_equal(1)


func test_the_lamp_moth_darkens_one_half_after_the_other() -> void:
	var sim: TdSim = _sim(CardCatalog.Card.LAMP_MOTH)
	_begin(sim)
	_wait_for(sim, EnemyCatalog.Kind.LAMP_MOTH)
	_run(sim, 4.0)
	assert_int(sim.combat.dark[0]).is_equal(1)
	assert_int(sim.combat.dark[TdGrid.SIZE - 1]).is_equal(0)
	_run(sim, LampMothAct.STAY_SECONDS + 1.0)
	assert_int(sim.combat.dark[0]).is_equal(0)
	assert_int(sim.combat.dark[TdGrid.SIZE - 1]).is_equal(1)
	_pop(sim, _slot_of(sim, EnemyCatalog.Kind.LAMP_MOTH))
	sim.step()
	assert_bool(sim.combat.dark.is_empty()).is_true()
