extends GdUnitTestSuite
## The waves of every kind of run: WavePlan, EndlessTable, TwistCatalog, and the two lanes
## of the wide bugs (TdQueue).

const BEDROOM: int = RoomCatalog.Room.BEDROOM


func _weekly(twists: Array[int]) -> TdSim:
	var plan: WavePlan = WavePlan.create(BEDROOM, 0)
	plan.twists = twists
	return TdSim.new(7, RunSetup.everything(), 0, 0, plan)


func _endless(seed_value: int = 7) -> TdSim:
	var plan: WavePlan = WavePlan.create(BEDROOM, 0)
	plan.endless = true
	return TdSim.new(seed_value, RunSetup.everything(), 0, 0, plan)


func test_normal_plan_is_the_wave_table() -> void:
	var plan: WavePlan = WavePlan.create(BEDROOM, 0)
	for wave: int in range(1, WaveTable.COUNT + 1):
		assert_int(plan.enemy_count(wave)).is_equal(WavePlan.create(0, 0).enemy_count(wave))
		assert_float(plan.hp_scale(wave)).is_equal(WaveTable.hp_scale(wave))
		assert_int(plan.new_kind(wave)).is_equal(WavePlan.create(0, 0).new_kind(wave))
	assert_int(plan.last_wave()).is_equal(WaveTable.COUNT)
	assert_bool(plan.is_puzzle()).is_false()


func test_endless_grows_without_an_end() -> void:
	var plan: WavePlan = _endless().plan
	assert_int(plan.last_wave()).is_equal(0)
	for wave: int in range(2, 40):
		assert_float(plan.hp_scale(wave)).is_greater(plan.hp_scale(wave - 1))
		assert_int(plan.enemy_count(wave)).is_greater(0)
		assert_float(plan.speed_scale(wave)).is_between(1.0, EndlessTable.FASTEST)
	assert_int(plan.enemy_count(28)).is_greater(plan.enemy_count(16))
	assert_int(EndlessTable.groups(0, BEDROOM).size()).is_equal(0)
	var bosses: int = 0
	for entry: Vector2i in plan.summary(EndlessTable.FIRST_BOSS + EndlessTable.MORE_BOSSES_EVERY):
		bosses += entry.y if EnemyCatalog.is_boss(entry.x) else 0
	assert_int(bosses).is_equal(2)


func test_endless_starts_with_a_head_start_and_survives_a_restart() -> void:
	var sim: TdSim = _endless()
	assert_int(sim.coins).is_equal(EndlessTable.START_COINS)
	assert_int(sim.brick_picks).is_equal(EndlessTable.START_BRICK_PICKS)
	assert_bool(sim.needs_sticker()).is_true()
	sim.choose_sticker(0)
	sim.wave = 27
	var loaded: TdSim = TdSim.from_dict(sim.to_dict())
	assert_object(loaded).is_not_null()
	assert_bool(loaded.plan.endless).is_true()
	assert_int(loaded.wave).is_equal(27)


func test_a_late_endless_wave_grows_in_health_and_not_in_number() -> void:
	var most: float = EndlessTable.MOST_BUGS
	for wave: int in [22, 28, 34, 40]:
		var source: int = _count(WaveTable.plain(EndlessTable.source_wave(wave), BEDROOM))
		assert_int(_count(EndlessTable.groups(wave, BEDROOM))).is_between(
			source, ceili(source * most) + 4
		)


func test_a_finished_toy_is_wound_tighter_in_an_endless_run_only() -> void:
	var sim: TdSim = _endless()
	sim.choose_sticker(0)
	var tower: TdTower = TdTower.new()
	tower.toy = ToyCatalog.Toy.SOLDIER
	tower.level = ToyCatalog.MAX_LEVEL
	tower.branch = ToyCatalog.Branch.A
	tower.cell = Vector2i(4, 5)
	sim.combat.add(tower)
	var before: float = sim.combat.damage_of(tower)
	assert_int(sim.upgrade_price(tower)).is_equal(EndlessTable.TURN_COST)
	sim.coins = 100000
	for turn: int in EndlessTable.MAX_TURNS:
		assert_bool(sim.upgrade_toy(tower.cell)).is_true()
		assert_int(tower.level).is_equal(ToyCatalog.MAX_LEVEL)
	assert_float(sim.combat.damage_of(tower)).is_equal_approx(
		before * (1.0 + EndlessTable.TURN_POWER * EndlessTable.MAX_TURNS), 0.01
	)
	assert_int(sim.upgrade_price(tower)).is_equal(0)
	assert_bool(sim.upgrade_toy(tower.cell)).is_false()
	assert_int(TdTower.from_dict(tower.to_dict()).turns).is_equal(EndlessTable.MAX_TURNS)
	sim.plan.endless = false
	tower.turns = 0
	assert_int(sim.upgrade_price(tower)).is_equal(0)


func test_endless_ends_by_pressure() -> void:
	for style: TdBot.Style in [TdBot.Style.MAZER, TdBot.Style.FOCUS]:
		var sim: TdSim = _endless(1001)
		assert_bool(TdBot.new(77, style).run(sim)).is_true()
		assert_int(sim.phase).is_equal(TdSim.Phase.LOST)
		assert_int(sim.waves_cleared).is_between(5, 32)


func test_week_gives_one_help_and_one_or_two_handicaps() -> void:
	var seen: Dictionary[int, bool] = {}
	for week: int in range(1, 53):
		var twists: Array[int] = TwistCatalog.for_week("2027-W%02d" % week)
		assert_array(twists).is_equal(TwistCatalog.for_week("2027-W%02d" % week))
		assert_int(twists.size()).is_between(2, 3)
		assert_bool(TwistCatalog.helps(twists[0])).is_true()
		for index: int in range(1, twists.size()):
			assert_bool(TwistCatalog.helps(twists[index])).is_false()
		var both: bool = (
			twists.has(TwistCatalog.Twist.SWARM) and twists.has(TwistCatalog.Twist.GIANTS)
		)
		assert_bool(both).is_false()
		for twist: int in twists:
			seen[twist] = true
	assert_int(seen.size()).is_equal(TwistCatalog.COUNT)
	assert_str(TwistCatalog.name_key(-1)).is_empty()


func test_every_twist_changes_its_number() -> void:
	var normal: TdSim = _weekly([])
	assert_int(TwistCatalog.Twist.size()).is_equal(TwistCatalog.COUNT)
	assert_int(_weekly([TwistCatalog.Twist.SWARM]).plan.enemy_count(4)).is_greater(
		normal.plan.enemy_count(4)
	)
	var giants: WavePlan = _weekly([TwistCatalog.Twist.GIANTS]).plan
	assert_int(giants.enemy_count(4)).is_less(normal.plan.enemy_count(4))
	assert_int(giants.bounty_mult()).is_equal(2)
	assert_float(_weekly([TwistCatalog.Twist.RUSH]).plan.speed_scale(1)).is_equal(1.2)
	assert_int(_weekly([TwistCatalog.Twist.GLASS]).lives).is_equal(TwistCatalog.GLASS_LIVES)
	assert_float(_weekly([TwistCatalog.Twist.THRIFT]).plan.clear_bonus(5)).is_equal(
		normal.plan.clear_bonus(5) * TwistCatalog.THRIFT_BONUS
	)
	var dry: TdSim = _weekly([TwistCatalog.Twist.DRY])
	assert_bool(dry.setup.allows_toy(ToyCatalog.Toy.WATER)).is_false()
	assert_int(_weekly([TwistCatalog.Twist.CHAMPIONS]).plan.champion_every()).is_equal(8)
	assert_int(_weekly([TwistCatalog.Twist.BRICK_RAIN]).plan.bricks_after(3)).is_equal(2)
	assert_int(_weekly([TwistCatalog.Twist.RICH]).coins).is_equal(TwistCatalog.RICH_COINS)
	assert_bool(_weekly([TwistCatalog.Twist.STICKERS]).plan.gives_sticker(4)).is_true()
	assert_int(_weekly([TwistCatalog.Twist.SALE]).toy_price(0)).is_less(normal.toy_price(0))
	var far: TdSim = _weekly([TwistCatalog.Twist.LONG_ARMS])
	assert_float(far.mods.extra_reach).is_equal(TwistCatalog.LONG_ARMS_CELLS)
	assert_float(normal.mods.extra_reach).is_equal(0.0)


func test_weekly_rules_survive_a_restart() -> void:
	var sim: TdSim = _weekly([TwistCatalog.Twist.SALE, TwistCatalog.Twist.DRY])
	var loaded: TdSim = TdSim.from_dict(sim.to_dict())
	assert_array(loaded.plan.twists).is_equal(sim.plan.twists)
	assert_int(loaded.toy_price(0)).is_equal(sim.toy_price(0))


func test_wide_bugs_of_one_lane_keep_their_distance() -> void:
	var sim: TdSim = TdSim.new(3)
	var queue: TdQueue = TdQueue.new()
	queue.line_up(sim.enemies)
	var entry: Vector2i = sim.grid.entries[0]
	for index: int in 6:
		sim.enemies.spawn_at_entry(EnemyCatalog.Kind.BUNNY, 0)
		# The first two are held back: the others must not walk into them.
		if index < 2:
			sim.enemies.slow_ticks[index] = 4000
			sim.enemies.slow_factor[index] = 0.3
		for tick: int in 12:
			sim.enemies.step()
	for tick: int in 150:
		sim.enemies.step()
	assert_bool(sim.grid.is_reserved(entry)).is_true()
	for one: int in 6:
		for other: int in range(one + 1, 6):
			if sim.enemies.lane[one] == sim.enemies.lane[other]:
				var gap: float = absf(sim.enemies.progress[one] - sim.enemies.progress[other])
				assert_float(gap).is_greater(0.35)


func _count(groups: Array) -> int:
	var sum: int = 0
	for one: Vector2i in WaveTable.summary_of(groups):
		sum += one.y
	return sum
