extends GdUnitTestSuite
## RoomCatalog, the conveyor belts of the kitchen, its bugs and its boss.

const KITCHEN: int = RoomCatalog.Room.KITCHEN

var _events: TdEvents
var _grid: TdGrid
var _enemies: TdEnemies


func before_test() -> void:
	_events = TdEvents.new()
	_grid = TdGrid.new(KITCHEN)
	_enemies = TdEnemies.new(_grid, _events)


func test_room_lookups() -> void:
	assert_int(RoomCatalog.room_of("kitchen")).is_equal(KITCHEN)
	assert_int(RoomCatalog.room_of("balcony")).is_equal(-1)
	assert_bool(RoomCatalog.is_valid(RoomCatalog.COUNT)).is_false()
	assert_bool(RoomCatalog.needs_full_game(RoomCatalog.Room.BEDROOM)).is_false()
	assert_bool(RoomCatalog.needs_full_game(KITCHEN)).is_true()
	assert_str(RoomCatalog.name_key(KITCHEN)).is_equal("ROOM_KITCHEN_NAME")
	assert_str(RoomCatalog.text_key(9)).is_empty()
	for way: int in [1, 2, 3, 4]:
		assert_int(RoomCatalog.belt_of(RoomCatalog.belt_way(way))).is_equal(way)


func test_kitchen_floor_is_not_the_bedroom_floor() -> void:
	var bedroom: TdGrid = TdGrid.new()
	assert_object(_grid.goal).is_not_equal(bedroom.goal)
	assert_array(_grid.entries).is_not_equal(bedroom.entries)
	assert_bool(_grid.is_reserved(_grid.goal)).is_true()
	assert_bool(_grid.is_reserved(bedroom.goal)).is_false()


func test_every_belt_layout_leaves_room_and_never_covers_doors() -> void:
	assert_bool(RoomCatalog.belts(RoomCatalog.Room.BEDROOM, 1, false).is_empty()).is_true()
	for layout: int in RoomCatalog.BELT_LAYOUTS:
		var tiles: Dictionary[Vector2i, int] = RoomCatalog.belts(KITCHEN, layout, false)
		var turned: Dictionary[Vector2i, int] = RoomCatalog.belts(KITCHEN, layout, true)
		assert_int(tiles.size()).is_between(12, 24)
		for cell: Vector2i in tiles:
			assert_bool(_grid.is_reserved(cell)).is_false()
			assert_bool(TdGrid.in_bounds(cell)).is_true()
			var way: Vector2i = RoomCatalog.belt_way(tiles[cell])
			assert_object(RoomCatalog.belt_way(turned[cell])).is_equal(-way)


func test_no_brick_on_a_belt_and_the_belts_turn() -> void:
	var sim: TdSim = TdSim.new(3, RunSetup.everything(), KITCHEN)
	assert_bool(sim.grid.has_belts).is_true()
	var on_belt: Vector2i = Vector2i(5, 4)
	assert_int(sim.grid.check([on_belt])).is_equal(TdGrid.Check.BELT)
	var before: int = sim.grid.belt[TdGrid.index_of(on_belt)]
	sim.lives = 9999
	while sim.wave < 5:
		sim.sticker_offer.clear()
		sim.start_wave()
		while sim.phase == TdSim.Phase.WAVE:
			sim.step()
	assert_bool(sim.belts_just_turned()).is_true()
	assert_int(sim.grid.belt[TdGrid.index_of(on_belt)]).is_not_equal(before)
	# A saved run lays the belts the same way.
	var loaded: TdSim = TdSim.from_dict(sim.to_dict())
	assert_int(loaded.room).is_equal(KITCHEN)
	assert_array(Array(loaded.grid.belt)).is_equal(Array(sim.grid.belt))


func test_belts_carry_bugs_along_or_hold_them_up() -> void:
	var moved: Array[float] = []
	for belt: int in [RoomCatalog.Belt.NONE, RoomCatalog.Belt.DOWN, RoomCatalog.Belt.UP]:
		var tiles: Dictionary[Vector2i, int] = {}
		if belt != RoomCatalog.Belt.NONE:
			tiles[Vector2i(7, 8)] = belt
		_grid.set_belts(tiles)
		var ant: int = _enemies.spawn(
			EnemyCatalog.Kind.ANT, 7.5, 8.2, TdGrid.index_of(Vector2i(7, 9))
		)
		for tick: int in 5:
			_enemies.step()
		moved.append(_enemies.y[ant] - 8.2)
	assert_float(moved[1]).is_equal_approx(moved[0] * RoomCatalog.BELT_WITH, 0.001)
	assert_float(moved[2]).is_equal_approx(moved[0] * RoomCatalog.BELT_AGAINST, 0.001)


func test_walk_cost_counts_belts() -> void:
	var plain: int = _grid.shortest_walk()
	assert_int(plain).is_equal(_grid.shortest_path())
	var against: Dictionary[Vector2i, int] = {}
	var along: Dictionary[Vector2i, int] = {}
	for y: int in range(1, 14):
		for x: int in TdGrid.WIDTH:
			against[Vector2i(x, y)] = RoomCatalog.Belt.UP
			along[Vector2i(x, y)] = RoomCatalog.Belt.DOWN
	_grid.set_belts(against)
	assert_int(_grid.shortest_walk()).is_greater(plain)
	_grid.set_belts(along)
	assert_int(_grid.shortest_walk()).is_less(plain)


func test_roach_runs_when_hit_and_needs_a_rest() -> void:
	var roach: int = _enemies.spawn(
		EnemyCatalog.Kind.ROACH, 7.5, 2.5, TdGrid.index_of(Vector2i(7, 3))
	)
	_enemies.step()
	var calm: float = _enemies.y[roach] - _enemies.prev_y[roach]
	_enemies.damage(roach, 1.0)
	_enemies.step()
	var running: float = _enemies.y[roach] - _enemies.prev_y[roach]
	assert_float(running).is_equal_approx(calm * EnemyCatalog.ROACH_DASH_SPEED, 0.0001)
	for tick: int in int(EnemyCatalog.ROACH_DASH_SECONDS * 30.0) + 2:
		_enemies.step()
	assert_int(_enemies.dash_ticks[roach]).is_less(0)
	_enemies.damage(roach, 1.0)
	assert_int(_enemies.dash_ticks[roach]).is_less(0)


func test_snail_shell_swallows_hits_however_strong() -> void:
	var snail: int = _enemies.spawn(
		EnemyCatalog.Kind.SNAIL, 7.5, 2.5, TdGrid.index_of(Vector2i(7, 3))
	)
	for hit: int in EnemyCatalog.SHELL[EnemyCatalog.Kind.SNAIL]:
		assert_bool(_enemies.damage(snail, 5000.0)).is_false()
	assert_float(_enemies.hp[snail]).is_equal(_enemies.max_hp[snail])
	assert_bool(_events.has_kind(TdEvents.Kind.SHELL_BROKE)).is_true()
	assert_bool(_enemies.damage(snail, 5000.0)).is_true()


func test_fruit_flies_come_in_swarms_and_fly() -> void:
	assert_bool(EnemyCatalog.FLYING[EnemyCatalog.Kind.FRUIT_FLY]).is_true()
	var swarm: int = 0
	for entry: Vector2i in WavePlan.create(KITCHEN, 0).summary(13):
		if entry.x == EnemyCatalog.Kind.FRUIT_FLY:
			swarm = entry.y
	assert_int(swarm).is_greater(30)


func test_roach_king_knocks_toys_over_for_a_while() -> void:
	var combat: TdCombat = TdCombat.new(_enemies, _events, _grid)
	combat.adopt(RunRules.new(), RunStats.new())
	var towers: Array[TdTower] = []
	for cell: Vector2i in [Vector2i(6, 3), Vector2i(1, 12)]:
		var tower: TdTower = TdTower.new()
		tower.cell = cell
		combat.add(tower)
		towers.append(tower)
	var king: int = _enemies.spawn(
		EnemyCatalog.Kind.ROACH_KING, 7.5, 3.5, TdGrid.index_of(Vector2i(7, 4))
	)
	_enemies.brood_ticks[king] = 1
	for tick: int in int(TdMoments.SECONDS * 30.0) + 2:
		_enemies.step()
	assert_bool(_events.has_kind(TdEvents.Kind.STOMP)).is_true()
	combat.step()
	assert_int(towers[0].stunned).is_greater(80)
	assert_int(towers[1].stunned).is_equal(0)
	assert_int(towers[0].shots).is_equal(0)
	for tick: int in 95:
		combat.step()
	assert_int(towers[0].shots).is_greater(0)


func test_stun_needs_a_rest_and_bosses_shrug_it_off() -> void:
	var ant: int = _enemies.spawn(EnemyCatalog.Kind.ANT, 7.5, 2.5, 40)
	assert_bool(_enemies.stun(ant, 1.0)).is_true()
	assert_bool(_enemies.stun(ant, 1.0)).is_false()
	for tick: int in 35:
		_enemies.step()
	assert_int(_enemies.stun_ticks[ant]).is_equal(0)
	assert_bool(_enemies.stun(ant, 1.0)).is_false()
	var king: int = _enemies.spawn(EnemyCatalog.Kind.ROACH_KING, 7.5, 2.5, 40)
	_enemies.stun(king, 1.0)
	assert_int(_enemies.stun_ticks[king]).is_equal(10)


func test_kitchen_waves_use_their_own_bugs() -> void:
	var kinds: Dictionary[int, bool] = {}
	for wave: int in range(1, WaveTable.COUNT + 1):
		assert_int(WavePlan.create(KITCHEN, 0).enemy_count(wave)).is_greater(0)
		for entry: Vector2i in WavePlan.create(KITCHEN, 0).summary(wave):
			kinds[entry.x] = true
	for kind: int in [
		EnemyCatalog.Kind.ROACH,
		EnemyCatalog.Kind.FRUIT_FLY,
		EnemyCatalog.Kind.SNAIL,
		EnemyCatalog.Kind.ROACH_KING
	]:
		assert_bool(kinds.has(kind)).is_true()
	assert_bool(kinds.has(EnemyCatalog.Kind.QUEEN)).is_false()
	assert_int(WaveTable.boss_of(KITCHEN)).is_equal(EnemyCatalog.Kind.ROACH_KING)
	assert_int(WavePlan.create(KITCHEN, 0).new_kind(1)).is_equal(EnemyCatalog.Kind.ROACH)
