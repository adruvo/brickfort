extends GdUnitTestSuite
## "Next wave now" (TdCall): no stretch of a wave may be empty.

const TPS: int = TdSim.TICKS_PER_SECOND
const LONGEST: float = 12.0


func test_the_rest_comes_at_once_for_a_few_coins() -> void:
	var sim: TdSim = _started(3)
	assert_int(sim.phase).is_equal(TdSim.Phase.WAVE)
	_steps(sim, int(TdCall.FROM_SECONDS) * TPS + 1)
	assert_int(sim.calls.offer(sim)).is_equal(TdCall.Offer.REST)
	var waiting: int = sim.enemies_waiting()
	var saved: float = sim.queue.seconds_to_save(sim.wave_seconds())
	var coins: int = sim.coins
	var paid: int = sim.call_now()
	assert_int(paid).is_between(1, TdCall.MOST_COINS)
	assert_int(sim.coins).is_equal(coins + paid)
	assert_int(sim.enemies_waiting()).is_equal(waiting)
	assert_float(saved).is_greater_equal(TdCall.LEAST_SECONDS)
	_steps(sim, 2)
	assert_int(sim.enemies_waiting()).is_less(waiting)


func test_the_last_ones_come_back_first_in_the_next_wave() -> void:
	var sim: TdSim = _started(3)
	_only_ants_left(sim, 3)
	assert_int(sim.calls.offer(sim)).is_equal(TdCall.Offer.NEXT)
	var kills: int = sim.enemies.kills
	var wave: int = sim.wave
	assert_int(sim.call_now()).is_equal(TdCall.COINS_BASE + 3)
	sim.step()
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)
	assert_int(sim.wave).is_equal(wave + 1)
	assert_int(sim.enemies.kills).is_equal(kills)
	assert_int(sim.calls.late.size()).is_equal(3)
	var kept: TdSim = TdSim.from_dict(sim.to_dict())
	assert_int(kept.calls.late.size()).is_equal(3)
	var planned: int = 0
	for group: Array in kept.plan.groups(kept.wave):
		var count: int = group[1]
		planned += count
	kept.sticker_offer.clear()
	assert_bool(kept.start_wave()).is_true()
	assert_int(kept.enemies_waiting()).is_equal(planned + 3)
	assert_int(kept.calls.late.size()).is_equal(0)
	# All three are in before the second of the common ones.
	_steps(kept, int(TdCall.APART * 2.0 * TPS) + 1)
	var ants: int = 0
	for slot: int in kept.enemies.count:
		ants += int(kept.enemies.kind[slot] == EnemyCatalog.Kind.ANT)
	assert_int(ants).is_greater_equal(3)


func test_nobody_turns_around_at_the_toy_box() -> void:
	var sim: TdSim = _started(3)
	_only_ants_left(sim, 2)
	for slot: int in sim.enemies.count:
		sim.enemies.progress[slot] = TdCall.NEAR - 1.0
	assert_int(sim.calls.offer(sim)).is_equal(TdCall.Offer.DRIVE)


func test_a_boss_can_be_driven_on_three_times_with_a_rest_between() -> void:
	var sim: TdSim = _started(3)
	_only_ants_left(sim, 0)
	var home: int = TdGrid.index_of(Vector2i(5, 6))
	sim.enemies.spawn(EnemyCatalog.Kind.QUEEN, 5.5, 6.5, home)
	assert_int(sim.calls.offer(sim)).is_equal(TdCall.Offer.DRIVE)
	var before: float = sim.enemies.speed_mult
	assert_int(sim.call_now()).is_greater(0)
	assert_float(sim.enemies.speed_mult).is_equal_approx(before * TdCall.DRIVEN, 0.001)
	assert_int(sim.calls.offer(sim)).is_equal(TdCall.Offer.NONE)
	assert_int(sim.call_now()).is_equal(0)
	var again: int = 0
	for second: int in int(TdCall.DRIVE_REST) * 6:
		sim.enemies.hp[sim.enemies.count - 1] = 9999.0
		sim.enemies.progress[sim.enemies.count - 1] = 1.0
		_steps(sim, TPS)
		if sim.phase != TdSim.Phase.WAVE:
			break
		again += int(sim.call_now() > 0)
	assert_int(again).is_between(1, TdCall.MOST_DRIVES - 1)


func test_nothing_is_on_offer_while_building_or_at_the_very_start() -> void:
	var sim: TdSim = TdSim.new(3, RunSetup.everything())
	assert_int(sim.calls.offer(sim)).is_equal(TdCall.Offer.NONE)
	sim.start_wave()
	assert_int(sim.calls.offer(sim)).is_equal(TdCall.Offer.NONE)
	assert_int(sim.call_now()).is_equal(0)


## Whole runs with a kit of six in every room: a bug falls or something can be called at least every
## twelve seconds.
func test_no_wave_has_an_empty_stretch() -> void:
	for room: int in RoomCatalog.COUNT:
		var setup: RunSetup = MetaCatalog.setup_for(Array(MetaCatalog.ids()), true)
		setup.picks_kit = true
		var sim: TdSim = TdSim.new(4100 + room, setup, 0, 0, WavePlan.create(room, 0))
		TdKit.choose(sim, KitCatalog.suggest(room % KitCatalog.COUNT, TdKit.owned(sim)))
		var bot: TdBot = TdBot.new(77, TdBot.Style.MAZER)
		while not sim.is_over():
			bot.play_build(sim)
			assert_bool(sim.start_wave()).is_true()
			var worst: float = _longest_idle(sim)
			(
				assert_float(worst)
				. override_failure_message(
					"%s wave %d is empty for %.1f s" % [RoomCatalog.IDS[room], sim.wave, worst]
				)
				. is_less(LONGEST)
			)


func _longest_idle(sim: TdSim) -> float:
	var last: int = sim.ticks
	var kills: int = sim.enemies.kills
	var worst: int = 0
	while sim.phase == TdSim.Phase.WAVE:
		sim.step()
		sim.events.clear()
		worst = maxi(worst, sim.ticks - last)
		if sim.enemies.kills != kills or sim.calls.offer(sim) != TdCall.Offer.NONE:
			kills = sim.enemies.kills
			last = sim.ticks
	return float(worst) / float(TPS)


func _started(run_seed: int) -> TdSim:
	var sim: TdSim = TdSim.new(run_seed, RunSetup.everything())
	sim.lives = 99
	sim.wave = 6
	sim.start_wave()
	return sim


func _steps(sim: TdSim, count: int) -> void:
	for tick: int in count:
		sim.step()


## Everybody came in, and only so many ants are left at the far end of the way.
func _only_ants_left(sim: TdSim, count: int) -> void:
	_steps(sim, int(TdCall.FROM_SECONDS) * TPS + 1)
	while sim.enemies_waiting() > 0:
		sim.queue.take()
	for slot: int in sim.enemies.count:
		if sim.enemies.alive[slot] != 0:
			TdAct.leave(sim.enemies, slot)
	for index: int in count:
		var slot: int = sim.enemies.spawn_at_entry(EnemyCatalog.Kind.ANT, 0)
		sim.enemies.progress[slot] = 30.0
