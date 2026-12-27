extends GdUnitTestSuite
## The two upgrade branches of every toy and the three newer toys (top, drum, jack).

const A: int = ToyCatalog.Branch.A
const B: int = ToyCatalog.Branch.B
const ANT: int = EnemyCatalog.Kind.ANT
const BUNNY: int = EnemyCatalog.Kind.BUNNY

var _grid: TdGrid
var _events: TdEvents
var _enemies: TdEnemies
var _combat: TdCombat


func before_test() -> void:
	_grid = TdGrid.new()
	_events = TdEvents.new()
	_enemies = TdEnemies.new(_grid, _events)
	_combat = TdCombat.new(_enemies, _events, _grid)
	_combat.adopt(RunRules.new(), RunStats.new())


func _tower(toy: int, branch: int, cell: Vector2i = Vector2i(4, 5), level: int = 1) -> TdTower:
	var tower: TdTower = TdTower.new()
	tower.toy = toy
	tower.level = level
	tower.branch = branch
	tower.cell = cell
	_combat.add(tower)
	return tower


## A bug with a lot of health that stands on the spot.
func _dummy(at: Vector2, kind: int = ANT) -> int:
	var slot: int = _enemies.spawn(kind, at.x, at.y, TdGrid.index_of(Vector2i(at)))
	_enemies.max_hp[slot] = 1000.0
	_enemies.hp[slot] = 1000.0
	return slot


func _lost(slot: int) -> float:
	return 1000.0 - _enemies.hp[slot]


func test_soldier_marksman_shoots_through_a_line() -> void:
	_tower(ToyCatalog.Toy.SOLDIER, A)
	var near: int = _dummy(Vector2(5.5, 5.5))
	var far: int = _dummy(Vector2(7.5, 5.5))
	var aside: int = _dummy(Vector2(5.5, 3.5))
	_combat.step()
	assert_float(_lost(near)).is_greater(0.0)
	assert_float(_lost(far)).is_equal(_lost(near))
	assert_float(_lost(aside)).is_equal(0.0)


func test_soldier_rapid_fire_hits_three_bugs_at_once() -> void:
	_tower(ToyCatalog.Toy.SOLDIER, B)
	var slots: Array[int] = []
	for at: Vector2 in [Vector2(5.5, 5.5), Vector2(3.5, 5.5), Vector2(4.5, 7.5), Vector2(4.5, 3.5)]:
		slots.append(_dummy(at))
	_combat.step()
	var hit: int = 0
	for slot: int in slots:
		hit += 1 if _lost(slot) > 0.0 else 0
	assert_int(hit).is_equal(3)


func test_robot_cross_burns_in_four_directions() -> void:
	_tower(ToyCatalog.Toy.ROBOT, A)
	var slots: Array[int] = []
	for at: Vector2 in [Vector2(6.5, 5.5), Vector2(2.5, 5.5), Vector2(4.5, 7.5), Vector2(4.5, 3.5)]:
		slots.append(_dummy(at))
	var corner: int = _dummy(Vector2(6.5, 7.5))
	_combat.step()
	for slot: int in slots:
		assert_float(_lost(slot)).is_equal(ToyCatalog.damage(ToyCatalog.Toy.ROBOT, 1))
	assert_float(_lost(corner)).is_equal(0.0)


func test_robot_shock_holds_what_it_hits() -> void:
	_tower(ToyCatalog.Toy.ROBOT, B)
	var ant: int = _dummy(Vector2(5.5, 5.5))
	_combat.step()
	assert_int(_enemies.stun_ticks[ant]).is_equal(24)
	var before: float = _enemies.y[ant]
	_enemies.step()
	assert_float(_enemies.y[ant]).is_equal(before)


func test_water_ice_freezes_with_every_sixth_jet() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.WATER, A)
	var ant: int = _dummy(Vector2(5.5, 5.5))
	tower.shots = ToyCatalog.FREEZE_EVERY - 2
	_combat.step()
	assert_int(_enemies.stun_ticks[ant]).is_equal(0)
	assert_int(tower.shots).is_equal(ToyCatalog.FREEZE_EVERY - 1)
	tower.cooldown = 0
	_combat.step()
	assert_int(_enemies.stun_ticks[ant]).is_equal(30)


func test_water_sprinkler_wets_everything_in_reach() -> void:
	_tower(ToyCatalog.Toy.WATER, B)
	var slots: Array[int] = [_dummy(Vector2(5.5, 5.5)), _dummy(Vector2(3.5, 5.5))]
	slots.append(_enemies.spawn(EnemyCatalog.Kind.WASP, 4.5, 4.0, -1))
	_combat.step()
	for slot: int in slots:
		assert_int(_enemies.slow_ticks[slot]).is_greater(0)
		assert_float(_enemies.slow_factor[slot]).is_equal_approx(0.58, 0.001)


func test_plane_squadron_spreads_and_bomber_carries_one_big_load() -> void:
	_tower(ToyCatalog.Toy.PLANE, A)
	for at: Vector2 in [Vector2(5.5, 5.5), Vector2(3.5, 5.5), Vector2(4.5, 8.5)]:
		_dummy(at)
	_combat.step()
	assert_int(_combat.shot_count).is_equal(3)
	var targets: Dictionary[int, bool] = {}
	for shot: int in 3:
		targets[_combat.shot_target[shot]] = true
		assert_int(_combat.shot_kind[shot]).is_equal(TdCombat.Shot.PLANE)
	assert_int(targets.size()).is_equal(3)
	_combat.clear_shots()
	_combat.remove(_combat.towers[0])
	_tower(ToyCatalog.Toy.PLANE, B)
	_combat.step()
	assert_int(_combat.shot_count).is_equal(1)
	assert_int(_combat.shot_kind[0]).is_equal(TdCombat.Shot.BOMBER)


func test_marble_hops_on_to_the_next_bug() -> void:
	_tower(ToyCatalog.Toy.MARBLE, A)
	# The bug closer to the toy box is the first target, the hop goes to the other one.
	var second: int = _dummy(Vector2(5.5, 5.5))
	var first: int = _dummy(Vector2(5.5, 7.4))
	for tick: int in 50:
		_combat.step()
		if _lost(second) > 0.0:
			break
	var keep: float = _lost(first) * ToyCatalog.BOUNCE_KEEP
	assert_float(keep).is_greater(0.0)
	assert_float(_lost(second)).is_equal_approx(keep, 0.01)


func test_marble_jam_leaves_a_puddle_that_slows_and_hurts() -> void:
	_tower(ToyCatalog.Toy.MARBLE, B)
	var ant: int = _dummy(Vector2(5.5, 5.5))
	for tick: int in 25:
		_combat.step()
	assert_int(_combat.puddles.count).is_equal(1)
	var after_hit: float = _lost(ant)
	for tick: int in 20:
		_combat.step()
	assert_float(_lost(ant)).is_greater(after_hit)
	assert_int(_enemies.slow_ticks[ant]).is_greater(0)
	assert_float(_enemies.slow_factor[ant]).is_equal(ToyCatalog.JAM_KEEP_SPEED)


func test_top_hits_everything_around_it_and_low_flyers_at_half() -> void:
	_tower(ToyCatalog.Toy.TOP, A)
	var left: int = _dummy(Vector2(3.5, 5.5))
	var right: int = _dummy(Vector2(5.5, 5.5))
	var wasp: int = _dummy(Vector2(4.5, 4.5), EnemyCatalog.Kind.WASP)
	_combat.step()
	assert_float(_lost(left)).is_greater(0.0)
	assert_float(_lost(right)).is_greater(0.0)
	assert_float(_lost(wasp)).is_equal_approx(_lost(left) * ToyCatalog.TOP_FLYER_SHARE, 0.01)
	assert_int(_enemies.slow_ticks[wasp]).is_equal(0)


func test_top_grinds_through_armor_and_wobbles_bugs() -> void:
	_tower(ToyCatalog.Toy.TOP, A)
	var beetle: int = _dummy(Vector2(5.5, 5.5), EnemyCatalog.Kind.BEETLE)
	assert_float(EnemyCatalog.ARMOR[EnemyCatalog.Kind.BEETLE]).is_greater(0.0)
	_combat.step()
	var column: int = ToyCatalog.variant(1, A)
	assert_float(_lost(beetle)).is_equal_approx(ToyCatalog.damage(ToyCatalog.Toy.TOP, column), 0.01)
	assert_int(_enemies.slow_ticks[beetle]).is_greater(0)
	assert_float(_enemies.slow_factor[beetle]).is_equal(ToyCatalog.TOP_WOBBLE_KEEP)


func test_top_frenzy_speeds_up_with_every_pop_until_the_wave_ends() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.TOP, B)
	for index: int in 3:
		var slot: int = _dummy(Vector2(5.5, 5.5))
		_enemies.hp[slot] = 1.0
	var calm: int = _combat.cooldown_ticks(tower)
	_combat.step()
	assert_float(tower.frenzy).is_equal_approx(3.0 * ToyCatalog.FRENZY_STEP, 0.0001)
	assert_int(_combat.cooldown_ticks(tower)).is_less(calm)
	tower.frenzy = 1.0
	_combat.start_wave()
	assert_float(tower.frenzy).is_equal(0.0)


func test_drum_hurries_its_neighbours_and_never_shoots() -> void:
	var soldier: TdTower = _tower(ToyCatalog.Toy.SOLDIER, A, Vector2i(5, 5), 0)
	var far: TdTower = _tower(ToyCatalog.Toy.SOLDIER, A, Vector2i(9, 12), 0)
	var alone: int = _combat.cooldown_ticks(soldier)
	var drum: TdTower = _tower(ToyCatalog.Toy.DRUM, A, Vector2i(4, 5), 0)
	assert_int(_combat.cooldown_ticks(soldier)).is_less(alone)
	assert_int(_combat.cooldown_ticks(far)).is_equal(alone)
	_dummy(Vector2(4.5, 6.5))
	_combat.step()
	assert_int(drum.shots).is_equal(0)
	# The drum gets the credit for the hurried shot.
	assert_int(_combat.stats.helps[drum.row]).is_equal(1)
	_combat.remove(drum)
	assert_int(_combat.cooldown_ticks(soldier)).is_equal(alone)


func test_drum_beat_stuns_and_treasurer_pays_for_pops_nearby() -> void:
	var beat: TdTower = _tower(ToyCatalog.Toy.DRUM, A)
	var ant: int = _dummy(Vector2(5.5, 5.5))
	_combat.step()
	assert_float(_lost(ant)).is_equal(ToyCatalog.damage(ToyCatalog.Toy.DRUM, 1))
	assert_int(_enemies.stun_ticks[ant]).is_equal(15)
	_combat.remove(beat)
	_tower(ToyCatalog.Toy.DRUM, B)
	_enemies.damage(ant, 5000.0)
	assert_int(_enemies.pending_bounty).is_equal(EnemyCatalog.BOUNTY[ANT] + 1)
	_enemies.damage(_dummy(Vector2(5.5, 13.5)), 5000.0)
	assert_int(_enemies.pending_bounty).is_equal(2 * EnemyCatalog.BOUNTY[ANT] + 1)


func test_jack_waits_for_a_bug_at_the_lid_and_throws_everybody_back() -> void:
	var box: TdTower = _tower(ToyCatalog.Toy.JACK, 0)
	box.level = 0
	var reach: float = ToyCatalog.reach(ToyCatalog.Toy.JACK, 0)
	var ant: int = _enemies.spawn(ANT, 4.5, 5.5 + reach * 0.9, TdGrid.index_of(Vector2i(5, 7)))
	_enemies.hp[ant] = 500.0
	_combat.step()
	assert_int(box.shots).is_equal(0)
	var beetle: int = _enemies.spawn(
		EnemyCatalog.Kind.BEETLE, 5.5, 5.9, TdGrid.index_of(Vector2i(5, 7))
	)
	_enemies.hp[beetle] = 500.0
	box.cooldown = 0
	_combat.step()
	assert_bool(_events.has_kind(TdEvents.Kind.BOING)).is_true()
	var hit: float = ToyCatalog.damage(ToyCatalog.Toy.JACK, 0)
	for slot: int in [ant, beetle]:
		# The shell of a beetle does not help against the lid.
		assert_float(_enemies.hp[slot]).is_equal_approx(500.0 - hit, 0.1)
		assert_float(_enemies.push_left[slot]).is_greater(3.0)


func test_jack_throws_the_same_bug_less_far_every_time() -> void:
	var slot: int = _enemies.spawn(ANT, 5.5, 5.5, TdGrid.index_of(Vector2i(5, 6)))
	assert_bool(_enemies.push_back(slot, 4.0, true)).is_true()
	var first: float = _enemies.push_left[slot]
	_enemies.push_left[slot] = 0.0
	assert_bool(_enemies.push_back(slot, 4.0, true)).is_true()
	assert_float(_enemies.push_left[slot]).is_equal_approx(first * ToyCatalog.BRACED, 0.001)


func test_jack_makes_a_boss_stumble_and_nothing_else_can() -> void:
	_tower(ToyCatalog.Toy.JACK, A)
	var queen: int = _enemies.spawn(
		EnemyCatalog.Kind.QUEEN, 5.5, 6.0, TdGrid.index_of(Vector2i(5, 6))
	)
	assert_bool(_enemies.push_back(queen, 3.0)).is_false()
	_combat.step()
	assert_float(_enemies.push_left[queen]).is_equal_approx(ToyCatalog.BOSS_STUMBLE, 0.01)


func test_jack_glove_throws_farther_and_confetti_leaves_them_dizzy() -> void:
	var glove: TdTower = _tower(ToyCatalog.Toy.JACK, A)
	var ant: int = _enemies.spawn(ANT, 5.5, 6.2, TdGrid.index_of(Vector2i(5, 7)))
	_enemies.hp[ant] = 5000.0
	_combat.step()
	var far: float = _enemies.push_left[ant]
	assert_int(_enemies.stun_ticks[ant]).is_equal(0)
	_combat.remove(glove)
	_tower(ToyCatalog.Toy.JACK, B)
	var other: int = _enemies.spawn(ANT, 5.5, 6.2, TdGrid.index_of(Vector2i(5, 7)))
	_enemies.hp[other] = 5000.0
	_combat.step()
	assert_float(_enemies.push_left[other]).is_less(far)
	assert_int(_enemies.stun_ticks[other]).is_greater(0)


func test_upgrade_keeps_the_branch() -> void:
	var sim: TdSim = TdSim.new(5, RunSetup.everything())
	sim.coins = 9999
	sim.grid.place([Vector2i(4, 5)], 0, -1, 0)
	sim.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(4, 5))
	assert_bool(sim.upgrade_toy(Vector2i(4, 5), B)).is_true()
	assert_bool(sim.upgrade_toy(Vector2i(4, 5), A)).is_true()
	var tower: TdTower = sim.combat.tower_at(Vector2i(4, 5))
	assert_int(tower.variant()).is_equal(4)
	assert_bool(sim.upgrade_toy(Vector2i(4, 5), A)).is_false()
