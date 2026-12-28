extends GdUnitTestSuite
## What bugs do by themselves (TdHabits) and the toys of TdTricks.

const DT: float = 1.0 / 30.0

var _grid: TdGrid
var _events: TdEvents
var _enemies: TdEnemies


func before_test() -> void:
	_grid = TdGrid.new()
	_events = TdEvents.new()
	_enemies = TdEnemies.new(_grid, _events)


func _at(kind: int, at: Vector2) -> int:
	return _enemies.spawn(kind, at.x, at.y, TdGrid.index_of(Vector2i(at)))


func _steps(seconds: float) -> void:
	for tick: int in int(seconds / DT):
		_enemies.step()


func test_only_bugs_with_a_habit_have_a_clock() -> void:
	assert_float(TdHabits.pause(EnemyCatalog.Kind.ANT)).is_equal(0.0)
	assert_float(TdHabits.pause(EnemyCatalog.Kind.QUEEN)).is_greater(0.0)
	assert_int(_enemies.busy[_at(EnemyCatalog.Kind.ANT, Vector2(5.5, 5.5))]).is_equal(0)
	assert_int(_enemies.busy[_at(EnemyCatalog.Kind.ROACH_KING, Vector2(5.5, 5.5))]).is_equal(1)


func test_the_queen_lays_ants() -> void:
	_at(EnemyCatalog.Kind.QUEEN, Vector2(5.5, 1.5))
	_steps(EnemyCatalog.QUEEN_BROOD_SECONDS + TdMoments.SECONDS + 0.2)
	assert_int(_enemies.alive_count).is_equal(1 + EnemyCatalog.QUEEN_BROOD_SIZE)


func test_the_strongest_boss_is_the_one_on_the_board() -> void:
	_at(EnemyCatalog.Kind.ANT, Vector2(4.5, 5.5))
	assert_int(TdAreas.boss_of(_enemies)).is_equal(-1)
	var weak: int = _at(EnemyCatalog.Kind.QUEEN, Vector2(5.5, 5.5))
	var strong: int = _at(EnemyCatalog.Kind.ROACH_KING, Vector2(6.5, 5.5))
	_enemies.hp[weak] = 10.0
	assert_int(TdAreas.boss_of(_enemies)).is_equal(strong)
	_enemies.hp[strong] = 5.0
	assert_int(TdAreas.boss_of(_enemies)).is_equal(weak)


## The clock of a boss that gathers itself first: once to begin, once to act.
func test_a_flick_in_the_moment_turns_every_boss_over() -> void:
	for boss: int in TdMoments.GATHERS:
		_enemies.clear()
		var slot: int = _at(boss, Vector2(5.5, 5.5))
		_enemies.hp[slot] = _enemies.max_hp[slot] * 0.6
		if boss == EnemyCatalog.Kind.BEDBUG:
			_enemies.kicks[slot] = 1
		var most: int = 400
		if boss == EnemyCatalog.Kind.CENTIPEDE:
			_enemies.guard[slot] = EnemyCatalog.HEAD_SHARE
		while not _enemies.moments.gathers(_enemies, slot) and most > 0:
			_enemies.step()
			most -= 1
		var who: String = EnemyCatalog.IDS[boss]
		assert_int(most).override_failure_message(who).is_greater(0)
		assert_int(_enemies.moments.who_asks(_enemies)).is_equal(slot)
		assert_float(_enemies.moments.left(_enemies, slot)).is_greater(0.5)
		var before: Vector2 = Vector2(_enemies.x[slot], _enemies.y[slot])
		assert_bool(_enemies.moments.flicked(_enemies, _events, slot)).is_true()
		assert_bool(_enemies.moments.is_open(_enemies, slot)).is_true()
		var counts: float = _enemies.moments.more(_enemies, slot) * _enemies.guard[slot]
		assert_float(counts).is_equal_approx(TdMoments.OPEN_DAMAGE, 0.001)
		_steps(TdMoments.OPEN_SECONDS - 0.2)
		assert_vector(Vector2(_enemies.x[slot], _enemies.y[slot])).is_equal(before)
		_steps(0.4)
		assert_bool(_enemies.moments.is_open(_enemies, slot)).is_false()
		assert_float(_enemies.pace[slot]).is_equal(EnemyCatalog.SPEED[boss])
		assert_int(_enemies.moments.used[boss]).is_greater(0)


func test_a_toy_that_holds_a_boss_only_makes_its_moment_longer() -> void:
	var king: int = _at(EnemyCatalog.Kind.ROACH_KING, Vector2(5.5, 5.5))
	_steps(EnemyCatalog.STOMP_SECONDS + 0.2)
	assert_bool(_enemies.moments.gathers(_enemies, king)).is_true()
	_enemies.stun(king, 4.0)
	_steps(TdMoments.SECONDS)
	assert_bool(_enemies.moments.gathers(_enemies, king)).is_true()
	assert_bool(_enemies.moments.is_open(_enemies, king)).is_false()
	assert_float(_enemies.moments.more(_enemies, king)).is_equal(1.0)


func test_a_tail_is_torn_off_with_flicks_and_the_ball_and_the_fly_turn_over() -> void:
	var head: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.CENTIPEDE, 0)
	_steps(4.0)
	for piece: int in EnemyCatalog.TAIL_PARTS:
		assert_float(_enemies.guard[head]).is_less(1.0)
		var last: int = _enemies.moments.who_asks(_enemies)
		assert_int(_enemies.kind[last]).is_equal(EnemyCatalog.Kind.CENTI_PART)
		assert_bool(_enemies.moments.flicked(_enemies, _events, last)).is_true()
	assert_float(_enemies.guard[head]).is_equal(1.0)
	assert_bool(_enemies.moments.is_open(_enemies, head)).is_true()
	assert_int(_enemies.moments.who_asks(_enemies)).is_equal(-1)
	_enemies.clear()
	var ball: int = _at(EnemyCatalog.Kind.ISOPOD, Vector2(5.5, 5.5))
	_steps(LateCatalog.ROLL_PAUSE + 0.2)
	assert_bool(_enemies.moments.flicked(_enemies, _events, ball)).is_true()
	assert_float(_enemies.guard[ball]).is_equal(1.0)
	_enemies.clear()
	var fly: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.BLOWFLY, 0)
	assert_bool(_enemies.moments.asks(_enemies, fly)).is_false()
	_steps(LateCatalog.FLY_SECONDS + 0.2)
	assert_bool(_enemies.moments.flicked(_enemies, _events, fly)).is_true()
	_steps(TdMoments.OPEN_SECONDS + 0.2)
	assert_int(_enemies.air[fly]).override_failure_message("it does not fly on").is_equal(1)
	assert_bool(_enemies.moments.asks(_enemies, fly)).is_false()
	assert_int(_enemies.moments.missed[EnemyCatalog.Kind.BLOWFLY]).is_equal(0)


func test_the_answer_to_a_boss_needs_no_flick_in_the_hand() -> void:
	var sim: TdSim = TdSim.new(3)
	sim.start_wave()
	sim.flicks.charges = 0
	var queen: int = sim.enemies.spawn_at_entry(EnemyCatalog.Kind.QUEEN, 0)
	assert_bool(sim.flicks.use(sim, queen)).is_false()
	sim.enemies.brood_ticks[queen] = 1
	sim.step()
	assert_bool(sim.enemies.moments.gathers(sim.enemies, queen)).is_true()
	assert_bool(sim.flicks.use(sim, queen)).is_true()
	assert_int(sim.flicks.charges).is_equal(0)
	assert_bool(sim.enemies.moments.is_open(sim.enemies, queen)).is_true()


## A puzzle box has no hand: there everything is as it was.
func test_without_a_hand_nobody_gathers() -> void:
	_enemies.moments.enabled = false
	_at(EnemyCatalog.Kind.QUEEN, Vector2(5.5, 1.5))
	_steps(EnemyCatalog.QUEEN_BROOD_SECONDS + 0.1)
	assert_int(_enemies.alive_count).is_equal(1 + EnemyCatalog.QUEEN_BROOD_SIZE)
	assert_int(_enemies.moments.who_asks(_enemies)).is_equal(-1)


func test_every_boss_says_what_it_asks_and_why_it_won() -> void:
	for kind: int in EnemyCatalog.COUNT:
		if not EnemyCatalog.is_boss(kind):
			continue
		var id: String = EnemyCatalog.IDS[kind].to_upper()
		assert_str(tr("BOSS_ASKS_" + id)).is_not_equal("BOSS_ASKS_" + id)
		var sim: TdSim = TdSim.new(3)
		sim.enemies.leaked[kind] = 1
		sim.enemies.moments.missed[kind] = 4
		var review: RunReview = RunReview.of(sim)
		assert_str(review.text_key()).is_equal("REVIEW_BOSS_" + id)
		assert_str(review.advice(tr)).not_contains("{")


## The pennant in the shop: it hangs on an answer that is missing and goes when one is built.
func test_the_counsel_names_a_toy_the_floor_lacks() -> void:
	var sim: TdSim = TdSim.new(4, RunSetup.everything())
	assert_int(TdCounsel.missing(sim)).is_equal(-1)
	var tower: TdTower = TdTower.new()
	tower.toy = ToyCatalog.Toy.DOLL
	sim.combat.towers.append(tower)
	var heaviest: int = -1
	for turn: int in 3:
		var toy: int = TdCounsel.missing(sim)
		if toy < 0:
			break
		assert_int(toy).is_not_equal(tower.toy)
		heaviest = toy
		var bought: TdTower = TdTower.new()
		bought.toy = toy
		sim.combat.towers.append(bought)
		assert_int(TdCounsel.missing(sim)).is_not_equal(toy)
	assert_int(heaviest).is_greater_equal(0)
