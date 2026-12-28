extends GdUnitTestSuite
## The bathroom and the attic: the pipe, the toy box in the middle, their bugs and bosses
## (TdHabits, TdPush), and the run file with all of it (RunSave).

const BATHROOM: int = RoomCatalog.Room.BATHROOM
const ATTIC: int = RoomCatalog.Room.ATTIC

var _events: TdEvents
var _grid: TdGrid
var _enemies: TdEnemies


func before_test() -> void:
	_use(BATHROOM)


func _use(room: int) -> void:
	_events = TdEvents.new()
	_grid = TdGrid.new(room)
	_grid.set_pipe(RoomCatalog.pipe(room, 0))
	_enemies = TdEnemies.new(_grid, _events)


func _count(kind: TdEvents.Kind) -> int:
	var found: int = 0
	for index: int in _events.count():
		found += 1 if _events.kind_at(index) == kind else 0
	return found


func test_the_pipe_is_a_shortcut_both_ways() -> void:
	for floor_seed: int in 3:
		var ends: Array[Vector2i] = RoomCatalog.pipe(BATHROOM, floor_seed)
		assert_int(ends.size()).is_equal(2)
		var plain: TdGrid = TdGrid.new(BATHROOM)
		var piped: TdGrid = TdGrid.new(BATHROOM)
		piped.set_pipe(ends)
		assert_bool(piped.has_pipe).is_true()
		assert_int(piped.path_cells(0).size()).is_less(plain.path_cells(0).size())
		for end: Vector2i in ends:
			assert_int(piped.check([end])).is_equal(TdGrid.Check.PIPE)
			assert_bool(piped.is_reserved(end)).is_false()
		var gap: int = absi(
			piped.dist[TdGrid.index_of(ends[0])] - piped.dist[TdGrid.index_of(ends[1])]
		)
		assert_int(gap).is_equal(1)
	assert_bool(RoomCatalog.pipe(ATTIC, 0).is_empty()).is_true()


func test_a_bug_comes_out_at_the_other_end() -> void:
	var slot: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.ANT, 0)
	var longest: float = 0.0
	for tick: int in 900:
		var before: Vector2 = Vector2(_enemies.x[slot], _enemies.y[slot])
		_enemies.step()
		if _enemies.alive_count == 0:
			break
		longest = maxf(longest, before.distance_to(Vector2(_enemies.x[slot], _enemies.y[slot])))
	assert_int(_count(TdEvents.Kind.PIPE)).is_equal(1)
	assert_float(longest).is_greater(3.0)
	assert_int(_enemies.alive_count).is_equal(0)


func test_a_wall_around_the_pipe_makes_the_way_long_again() -> void:
	var before: int = _grid.shortest_path()
	var end: Vector2i = RoomCatalog.pipe(BATHROOM, 0)[0]
	for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var cells: Array[Vector2i] = [end + side]
		assert_int(_grid.check(cells)).is_equal(TdGrid.Check.OK)
		_grid.place(cells, 1, 0, 0)
	assert_int(_grid.shortest_path()).is_greater(before)


func test_the_attic_has_its_toy_box_in_the_middle_and_two_doors_at_once() -> void:
	_use(ATTIC)
	assert_object(_grid.goal).is_equal(Vector2i(5, 7))
	var tops: int = _grid.path_cells(0).size()
	assert_int(_grid.path_cells(1).size()).is_equal(tops)
	for entry: int in TdGrid.ENTRY_COUNT:
		var cell: Vector2i = RoomCatalog.entries(ATTIC)[entry]
		assert_bool(TdGrid.in_bounds(cell + RoomCatalog.outside(cell))).is_false()
		_enemies.spawn_at_entry(EnemyCatalog.Kind.SPIDER, entry)
	for tick: int in 400:
		_enemies.step()
	assert_int(_enemies.alive_count).is_equal(0)


func test_nothing_sticks_to_a_silverfish() -> void:
	var slot: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.SILVERFISH, 0)
	_enemies.slow(slot, 0.5, 60)
	assert_int(_enemies.slow_ticks[slot]).is_equal(0)
	assert_bool(_enemies.stun(slot, 1.0)).is_false()
	assert_bool(TdPush.start(_enemies, _grid, slot, 1.0)).is_false()
	var ant: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.ANT, 0)
	assert_bool(TdPush.start(_enemies, _grid, ant, 1.0)).is_true()


func test_a_woodlouse_rolls_up_once() -> void:
	var slot: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.WOODLOUSE, 0)
	_enemies.damage(slot, _enemies.max_hp[slot] * 0.5, true)
	assert_float(_enemies.guard[slot]).is_equal_approx(EnemyCatalog.CURL_DAMAGE, 0.001)
	assert_int(_count(TdEvents.Kind.CURL)).is_equal(1)
	var before: float = _enemies.hp[slot]
	_enemies.damage(slot, 10.0, true)
	assert_float(before - _enemies.hp[slot]).is_equal_approx(2.0, 0.01)
	for tick: int in int(EnemyCatalog.CURL_SECONDS * 30.0) + 2:
		_enemies.step()
	assert_float(_enemies.guard[slot]).is_equal_approx(1.0, 0.001)
	_enemies.damage(slot, 1.0, true)
	assert_float(_enemies.guard[slot]).is_equal_approx(1.0, 0.001)


func test_the_centipede_is_covered_until_its_tail_is_gone() -> void:
	var head: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.CENTIPEDE, 0)
	assert_int(TdHabits.tail_parts(_enemies, head)).is_equal(EnemyCatalog.TAIL_PARTS)
	assert_float(_enemies.guard[head]).is_equal_approx(EnemyCatalog.HEAD_SHARE, 0.001)
	for tick: int in 240:
		_enemies.step()
	var last: float = 0.0
	for part: int in _enemies.count:
		if _enemies.leader[part] != head:
			continue
		var gap: float = Vector2(_enemies.x[part], _enemies.y[part]).distance_to(
			Vector2(_enemies.x[head], _enemies.y[head])
		)
		assert_float(gap).is_greater(last)
		last = gap
	for part: int in _enemies.count:
		if _enemies.alive[part] != 0 and _enemies.leader[part] == head:
			_enemies.damage(part, 99999.0, true)
	assert_float(_enemies.guard[head]).is_equal_approx(1.0, 0.001)


func test_the_parts_run_when_the_head_is_gone() -> void:
	var head: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.CENTIPEDE, 0)
	var pace: float = _enemies.pace[head + 1]
	_enemies.damage(head, 999999.0, true)
	assert_int(_enemies.leader[head + 1]).is_equal(-1)
	assert_float(_enemies.pace[head + 1]).is_greater(pace)


func test_a_firefly_heals_who_flies_by() -> void:
	_use(ATTIC)
	var fly: int = _enemies.spawn(EnemyCatalog.Kind.FIREFLY, 5.5, 2.5, -1)
	var ant: int = _enemies.spawn(EnemyCatalog.Kind.ANT, 5.5, 2.8, TdGrid.index_of(Vector2i(5, 3)))
	_enemies.damage(ant, 9.0, true)
	var hurt: float = _enemies.hp[ant]
	for tick: int in int(EnemyCatalog.GLOW_SECONDS * 30.0) + 1:
		_enemies.step()
	assert_float(_enemies.hp[ant]).is_greater(hurt)
	assert_int(_enemies.air[fly]).is_equal(1)
	assert_int(_count(TdEvents.Kind.GLOW)).is_greater(0)


func test_long_legs_step_over_bricks_but_are_on_the_ground() -> void:
	_use(ATTIC)
	for x: int in range(1, 10):
		var wall: Array[Vector2i] = [Vector2i(x, 3)]
		_grid.place(wall, 1, 0, 0)
	var slot: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.LONGLEGS, 0)
	assert_int(_enemies.air[slot]).is_equal(0)
	for tick: int in 600:
		_enemies.step()
		if _enemies.alive_count == 0:
			break
		assert_float(_enemies.x[slot]).is_equal_approx(5.5, 0.01)
	assert_int(_enemies.alive_count).is_equal(0)


func test_who_holds_the_stag_ends_its_charge() -> void:
	_use(ATTIC)
	var stag: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.STAG, 0)
	for tick: int in int((EnemyCatalog.CHARGE_PAUSE + TdMoments.SECONDS) * 30.0) + 5:
		_enemies.step()
	assert_int(_count(TdEvents.Kind.CHARGE)).is_equal(1)
	assert_int(_enemies.dash_ticks[stag]).is_greater(0)
	assert_bool(_enemies.stun(stag, 0.5)).is_true()
	assert_int(_enemies.dash_ticks[stag]).is_equal(0)


func test_every_room_has_its_own_boss_and_new_bugs() -> void:
	var bosses: Array[int] = []
	for room: int in RoomCatalog.COUNT:
		var boss: int = WaveTable.boss_of(room)
		assert_bool(EnemyCatalog.is_boss(boss)).is_true()
		assert_bool(bosses.has(boss)).is_false()
		bosses.append(boss)
		var last: Array[Vector2i] = WavePlan.create(room, 0).summary(WaveTable.COUNT)
		assert_int(last[0].x).is_equal(boss)


func test_a_run_in_the_new_rooms_survives_the_save() -> void:
	for room: int in [BATHROOM, ATTIC]:
		var sim: TdSim = TdSim.new(11, RunSetup.everything(), room)
		var bot: TdBot = TdBot.new(3, TdBot.Style.MAZER)
		for wave: int in 2:
			bot.play_build(sim)
			sim.start_wave()
			while sim.phase == TdSim.Phase.WAVE:
				sim.step()
		var text: String = JSON.stringify(RunSave.to_dict(sim))
		var parsed: Dictionary = JSON.parse_string(text)
		var loaded: TdSim = RunSave.load(parsed)
		assert_object(loaded).is_not_null()
		assert_int(loaded.room).is_equal(room)
		assert_int(loaded.wave).is_equal(sim.wave)
		assert_array(Array(loaded.grid.pipe)).is_equal(Array(sim.grid.pipe))
		assert_array(Array(loaded.grid.brick)).is_equal(Array(sim.grid.brick))
		assert_int(loaded.grid.shortest_path()).is_equal(sim.grid.shortest_path())
	assert_object(RunSave.load({"room": "cellar"})).is_null()
