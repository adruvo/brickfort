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
	_steps(EnemyCatalog.QUEEN_BROOD_SECONDS + 0.1)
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
