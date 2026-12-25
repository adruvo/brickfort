extends GdUnitTestSuite
## The garden: the toy box on the wagon, who walks ahead of it, what comes out of a
## caterpillar and how the dung beetle kicks the wagon.

const GARDEN: int = RoomCatalog.Room.GARDEN
const EARWIG: int = EnemyCatalog.Kind.EARWIG

var _events: TdEvents
var _grid: TdGrid
var _enemies: TdEnemies


func before_test() -> void:
	_events = TdEvents.new()
	_grid = TdGrid.new(GARDEN)
	_grid.set_stops(RoomCatalog.stops(GARDEN, 0), 0)
	_enemies = TdEnemies.new(_grid, _events)


func _count(events: TdEvents, kind: TdEvents.Kind) -> int:
	var found: int = 0
	for index: int in events.count():
		found += 1 if events.kind_at(index) == kind else 0
	return found


func test_the_wagon_rolls_on_after_every_third_wave() -> void:
	var plan: WavePlan = WavePlan.create(GARDEN, 0)
	var moved: Array[int] = []
	for wave: int in range(1, WaveTable.COUNT + 1):
		if TdMoves.wagon_rolled(plan, wave):
			moved.append(wave)
	assert_array(moved).is_equal([4, 7, 10, 13, 16, 19])
	assert_int(TdMoves.wagon_stays(plan, 1)).is_equal(3)
	assert_int(TdMoves.wagon_stays(plan, 3)).is_equal(1)
	assert_int(TdMoves.wagon_stays(WavePlan.create(RoomCatalog.Room.ATTIC, 0), 3)).is_equal(0)
	assert_bool(TdMoves.wagon_rolled(WavePlan.create(RoomCatalog.Room.ATTIC, 0), 4)).is_false()


func test_every_floor_has_three_stops_that_no_wall_may_cut_off() -> void:
	for floor_seed: int in 3:
		var grid: TdGrid = TdGrid.new(GARDEN)
		var stops: Array[Vector2i] = RoomCatalog.stops(GARDEN, floor_seed)
		grid.set_stops(stops, 0)
		assert_int(stops.size()).is_equal(3)
		assert_int(grid.walk_ahead()).is_greater(0)
		for stop: Vector2i in stops:
			assert_bool(grid.is_reserved(stop)).is_true()
			var ring: Array[Vector2i] = []
			for way: Vector2i in TdGrid.NEIGHBOURS:
				if TdGrid.in_bounds(stop + way):
					ring.append(stop + way)
			assert_int(grid.check(ring)).is_equal(TdGrid.Check.BLOCKS_PATH)
	assert_bool(RoomCatalog.stops(RoomCatalog.Room.BEDROOM, 0).is_empty()).is_true()
	assert_int(TdGrid.new(RoomCatalog.Room.BEDROOM).walk_ahead()).is_equal(-1)


func test_an_earwig_walks_to_the_next_stop_and_an_ant_to_this_one() -> void:
	var ends: Array[Vector2] = []
	for kind: int in [EnemyCatalog.Kind.ANT, EARWIG]:
		var slot: int = _enemies.spawn_at_entry(kind, 0)
		var last: Vector2 = Vector2.ZERO
		while _enemies.is_alive(slot):
			last = Vector2(_enemies.x[slot], _enemies.y[slot])
			_enemies.step()
		ends.append(last)
	assert_int(_count(_events, TdEvents.Kind.LEAKED)).is_equal(2)
	assert_float(ends[0].distance_to(Vector2(_grid.goal) + Vector2(0.5, 0.5))).is_less(1.0)
	assert_float(ends[1].distance_to(Vector2(_grid.next_stop()) + Vector2(0.5, 0.5))).is_less(1.0)


func test_a_popped_caterpillar_flies_on_as_a_butterfly() -> void:
	var slot: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.CATERPILLAR, 0)
	_enemies.damage(slot, 100000.0, true)
	assert_int(_enemies.alive_count).is_equal(1)
	var butterfly: int = -1
	for index: int in _enemies.count:
		if _enemies.is_alive(index):
			butterfly = index
	assert_int(_enemies.kind[butterfly]).is_equal(EnemyCatalog.Kind.BUTTERFLY)
	assert_int(_enemies.air[butterfly]).is_equal(1)


func test_the_dung_beetle_kicks_twice_and_the_wagon_rolls_in_the_wave() -> void:
	var sim: TdSim = TdSim.new(3, RunSetup.everything(), GARDEN)
	sim.start_wave()
	var beetle: int = sim.enemies.spawn_at_entry(EnemyCatalog.Kind.DUNG_BEETLE, 0)
	var from: int = sim.grid.stop
	for share: float in [0.6, 0.3, 0.1]:
		sim.enemies.hp[beetle] = sim.enemies.max_hp[beetle] * share
		for tick: int in 75:
			sim.step()
	assert_int(_count(sim.events, TdEvents.Kind.KICK)).is_equal(2)
	assert_int(_count(sim.events, TdEvents.Kind.ROLLED)).is_equal(2)
	assert_int(sim.grid.stop).is_equal((from + 2) % 3)
	assert_object(sim.grid.goal).is_equal(sim.grid.stops[sim.grid.stop])


func test_a_saved_run_has_the_wagon_where_it_was() -> void:
	var sim: TdSim = TdSim.new(5, RunSetup.everything(), GARDEN)
	TdBot.new(1, TdBot.Style.MAZER).run(sim, 9000)
	while sim.phase == TdSim.Phase.WAVE:
		sim.step()
	var loaded: TdSim = TdSim.from_dict(sim.to_dict())
	assert_int(sim.wave).is_greater(3)
	assert_int(loaded.grid.stop).is_equal(sim.grid.stop)
	assert_object(loaded.grid.goal).is_equal(sim.grid.goal)
	assert_array(loaded.grid.ahead_dist).is_equal(sim.grid.ahead_dist)


func test_the_first_win_of_the_garden_is_the_ending_and_step_five_is_gold() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(MetaProgress.golden_rooms(data)).is_equal(0)
	assert_bool(MetaProgress.house_is_golden(data)).is_false()
	for room: String in RoomCatalog.IDS:
		data["rooms"][room] = {"best_wave": 20, "wins": 3, "rung": LadderCatalog.GOLD}
	assert_int(MetaProgress.golden_rooms(data)).is_equal(RoomCatalog.COUNT)
	assert_bool(MetaProgress.house_is_golden(data)).is_true()
	data["rooms"]["attic"]["rung"] = LadderCatalog.GOLD - 1
	assert_bool(MetaProgress.house_is_golden(data)).is_false()
