extends GdUnitTestSuite
## Toys that act together: TdPairs, TdPots, TdRolls and the PairCatalog (docs/together.md).

const LANE: int = 5

var _grid: TdGrid
var _events: TdEvents
var _enemies: TdEnemies
var _combat: TdCombat
var _pairs: TdPairs


func before_test() -> void:
	_grid = TdGrid.new()
	_events = TdEvents.new()
	_enemies = TdEnemies.new(_grid, _events)
	_combat = TdCombat.new(_enemies, _events, _grid)
	_combat.adopt(RunMods.new(), RunStats.new())
	_pairs = _combat.pairs


func _tower(toy: int, cell: Vector2i) -> TdTower:
	var tower: TdTower = TdTower.new()
	tower.toy = toy
	tower.cell = cell
	_combat.add(tower)
	return tower


func _bug(kind: int, x: float, y: float) -> int:
	var next: int = TdGrid.index_of(Vector2i(floori(x), floori(y) + 1))
	return _enemies.spawn(kind, x, y, next)


## Walls that leave one column open, so there is one way only.
func _one_lane() -> void:
	var wall: Array[Vector2i] = []
	for y: int in range(3, 11):
		for x: int in [LANE - 1, LANE + 1]:
			wall.append(Vector2i(x, y))
	for x: int in TdGrid.WIDTH:
		if x < LANE - 1 or x > LANE + 1:
			wall.append(Vector2i(x, 6))
	_grid.place(wall, 0, -1, 0)


func test_every_pair_has_two_toys_and_a_name() -> void:
	assert_int(PairCatalog.TOYS.size()).is_equal(PairCatalog.COUNT)
	assert_int(PairCatalog.IDS.size()).is_equal(PairCatalog.COUNT)
	for pair: int in PairCatalog.COUNT:
		var toys: Vector2i = PairCatalog.TOYS[pair]
		assert_int(PairCatalog.partner(toys.x)).is_equal(toys.y)
		assert_int(PairCatalog.partner(toys.y)).is_equal(toys.x)
		assert_int(PairCatalog.pair_of(PairCatalog.IDS[pair])).is_equal(pair)
		for key: String in [PairCatalog.name_key(pair), PairCatalog.text_key(pair)]:
			assert_str(tr(key)).is_not_equal(key)
	assert_int(PairCatalog.partner(ToyCatalog.Toy.SOLDIER)).is_equal(-1)
	assert_bool(PairCatalog.is_valid(PairCatalog.COUNT)).is_false()


func test_a_spark_jumps_along_wet_bugs_only() -> void:
	var first: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 4.5)
	var second: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 5.5)
	var dry: int = _bug(EnemyCatalog.Kind.BEETLE, 6.5, 5.5)
	var third: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 6.5)
	var full: float = _enemies.hp[first]
	for slot: int in [first, second, third]:
		_pairs.soak(_enemies, slot)
	assert_bool(_pairs.is_soaked(_enemies, second)).is_true()
	assert_bool(_pairs.is_soaked(_enemies, dry)).is_false()
	var hit: int = _pairs.wet_in_beam(_enemies, Vector2(1.5, 4.5), Vector2(9.5, 4.5))
	assert_int(hit).is_equal(first)
	_pairs.spark(_enemies, hit, Vector2(5.5, 4.5), 10.0)
	var keep: float = PairCatalog.SPARK_KEEP
	assert_float(_enemies.hp[first]).is_equal(full)
	assert_float(_enemies.hp[second]).is_equal_approx(full - 10.0 * keep, 0.01)
	assert_float(_enemies.hp[third]).is_equal_approx(full - 10.0 * keep * keep, 0.01)
	assert_float(_enemies.hp[dry]).is_equal(full)
	assert_int(_pairs.counts[PairCatalog.Pair.SPARK]).is_equal(1)
	assert_bool(_events.has_kind(TdEvents.Kind.SPARK)).is_true()


func test_one_jump_is_not_yet_a_spark_worth_a_word() -> void:
	var first: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 4.5)
	var second: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 5.5)
	_pairs.soak(_enemies, first)
	_pairs.soak(_enemies, second)
	_pairs.spark(_enemies, first, Vector2(5.5, 4.5), 10.0)
	assert_int(_pairs.counts[PairCatalog.Pair.SPARK]).is_equal(0)
	assert_bool(_events.has_kind(TdEvents.Kind.PAIR)).is_false()


func test_a_bug_dries_and_a_new_bug_in_its_place_is_dry() -> void:
	var slot: int = _bug(EnemyCatalog.Kind.ANT, 5.5, 4.5)
	_pairs.soak(_enemies, slot)
	_enemies.tick += int(PairCatalog.WET_SECONDS * 30.0) + 1
	assert_bool(_pairs.is_soaked(_enemies, slot)).is_false()
	_pairs.soak(_enemies, slot)
	_enemies.born_tick[slot] += 1
	assert_bool(_pairs.is_soaked(_enemies, slot)).is_false()


func test_a_water_pistol_and_a_robot_make_a_spark() -> void:
	_tower(ToyCatalog.Toy.WATER, Vector2i(4, 5))
	_tower(ToyCatalog.Toy.ROBOT, Vector2i(4, 6))
	for index: int in 6:
		_bug(EnemyCatalog.Kind.BEETLE, 5.5, 3.2 + 0.4 * float(index))
	for tick: int in 150:
		_combat.step()
		_enemies.step()
	assert_int(_pairs.counts[PairCatalog.Pair.SPARK]).is_greater(0)


func test_a_train_takes_the_paint_along_and_leaves_a_track() -> void:
	var painted: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 4.5)
	var next: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 2.5)
	_enemies.paint.cover(_enemies, painted, 0.3, 4.0, true, 0)
	_pairs.ram(_enemies, 7, next)
	assert_bool(_enemies.paint.is_wet(_enemies, next)).is_false()
	_pairs.ram(_enemies, 7, painted)
	assert_int(_pairs.counts[PairCatalog.Pair.TRACK]).is_equal(1)
	_pairs.ram(_enemies, 7, next)
	assert_bool(_enemies.paint.is_wet(_enemies, next)).is_true()
	assert_int(_pairs.counts[PairCatalog.Pair.TRACK]).is_equal(1)
	assert_float(_enemies.paint.more[next]).is_equal_approx(0.3, 0.01)


func test_a_real_train_paints_the_way_behind_it() -> void:
	_tower(ToyCatalog.Toy.TRAIN, Vector2i(4, 9))
	_combat.start_wave([0] as Array[int])
	var painted: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 7.5)
	_enemies.paint.cover(_enemies, painted, 0.3, 20.0, false, 0)
	for tick: int in 200:
		_combat.step()
		_enemies.step()
		if _pairs.counts[PairCatalog.Pair.TRACK] > 0:
			break
	assert_int(_pairs.counts[PairCatalog.Pair.TRACK]).is_equal(1)
	for tick: int in 10:
		_combat.step()
	var wet: int = 0
	for until: int in _pairs.track_until:
		wet += int(until > _enemies.tick)
	assert_int(wet).is_greater(0)


func _lump(cell: Vector2i) -> int:
	var clay: TdTower = _tower(ToyCatalog.Toy.CLAY, cell + Vector2i(-1, 0))
	_combat.lumps.lay(TdGrid.index_of(cell), clay, 20.0, 0.5)
	return TdGrid.index_of(cell)


func test_a_pot_closes_a_cell_when_there_is_another_way() -> void:
	var cell: int = _lump(Vector2i(LANE, 5))
	assert_int(_pairs.pots.shine(_enemies, _combat.lumps, cell, 1.0)).is_equal(-1)
	assert_int(_pairs.pots.shine(_enemies, _combat.lumps, cell, 1.0)).is_equal(cell)
	assert_bool(_pairs.pots.floor_moved).is_true()
	assert_int(_grid.shut).is_equal(cell)
	assert_bool(_grid.is_floor(Vector2i(LANE, 5))).is_false()
	assert_bool(_combat.lumps.cells.has(cell)).is_false()
	for entry: int in _grid.open_entries:
		assert_int(_grid.dist[TdGrid.index_of(_grid.entries[entry])]).is_greater(0)
	for tick: int in int(PairCatalog.POT_SECONDS * 30.0) + 1:
		_pairs.pots.step(_enemies, _events)
	assert_int(_grid.shut).is_equal(-1)
	assert_bool(_grid.is_floor(Vector2i(LANE, 5))).is_true()
	assert_bool(_events.has_kind(TdEvents.Kind.POT)).is_true()


func test_only_one_pot_closes_a_cell_and_the_next_one_waits() -> void:
	var first: int = _lump(Vector2i(LANE, 5))
	var second: int = _lump(Vector2i(LANE, 8))
	_pairs.pots.shine(_enemies, _combat.lumps, first, 2.0)
	_pairs.pots.shine(_enemies, _combat.lumps, second, 2.0)
	assert_int(_grid.shut).is_equal(first)
	assert_int(_pairs.pots.cells.size()).is_equal(2)


func test_a_pot_never_closes_the_last_way_and_bursts_under_a_bug() -> void:
	_one_lane()
	var cell: int = _lump(Vector2i(LANE, 6))
	_pairs.pots.shine(_enemies, _combat.lumps, cell, 2.0)
	assert_int(_pairs.pots.cells.size()).is_equal(1)
	assert_int(_grid.shut).is_equal(-1)
	for tick: int in 400:
		_pairs.pots.step(_enemies, _events)
	assert_int(_pairs.pots.cells.size()).is_equal(1)
	var bug: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 6.4)
	var full: float = _enemies.hp[bug]
	_pairs.pots.step(_enemies, _events)
	assert_int(_pairs.pots.cells.size()).is_equal(0)
	# Two and a half times the 20 of the lump, 5 of it stopped by the armor.
	assert_float(_enemies.hp[bug]).is_equal_approx(full - 45.0, 0.1)


func test_a_pot_breaks_when_the_other_way_is_gone() -> void:
	var cell: int = _lump(Vector2i(LANE, 6))
	_pairs.pots.shine(_enemies, _combat.lumps, cell, 2.0)
	assert_int(_grid.shut).is_equal(cell)
	for x: int in TdGrid.WIDTH:
		if x != LANE:
			_grid.brick[TdGrid.index_of(Vector2i(x, 6))] = 1
	_grid.rebuild()
	_pairs.pots.ask_again(_enemies)
	assert_int(_grid.shut).is_equal(-1)
	assert_int(_grid.dist[TdGrid.index_of(_grid.entries[0])]).is_greater(0)


func test_no_pot_closes_over_a_bug() -> void:
	var cell: int = _lump(Vector2i(LANE, 5))
	_bug(EnemyCatalog.Kind.ANT, 5.5, 5.2)
	_pairs.pots.shine(_enemies, _combat.lumps, cell, 2.0)
	assert_int(_grid.shut).is_equal(-1)


func test_a_magnifier_fires_the_clay_beside_the_bug() -> void:
	_tower(ToyCatalog.Toy.LENS, Vector2i(4, 5))
	_lump(Vector2i(LANE, 6))
	for tick: int in 120:
		if tick % 30 == 0:
			_bug(EnemyCatalog.Kind.BEETLE, 5.5, 4.5)
		_combat.step()
	assert_int(_pairs.counts[PairCatalog.Pair.POT]).is_equal(1)


func test_a_top_whips_a_marble_around_the_corner() -> void:
	_tower(ToyCatalog.Toy.TOP, Vector2i(4, 5))
	_combat.start_wave([0] as Array[int])
	var far: int = _bug(EnemyCatalog.Kind.BEETLE, 5.5, 2.5)
	var full: float = _enemies.hp[far]
	assert_bool(_pairs.whip(_combat, _enemies, Vector2(5.5, 5.5), 20.0, 0)).is_true()
	assert_int(_pairs.rolls.count).is_equal(1)
	for tick: int in 60:
		_pairs.rolls.step(_enemies, _events)
	assert_int(_pairs.rolls.count).is_equal(0)
	assert_bool(_events.has_kind(TdEvents.Kind.ROLL)).is_true()
	assert_float(_enemies.hp[far]).is_less(full)
	# The top rests before it whips the next one.
	assert_bool(_pairs.whip(_combat, _enemies, Vector2(5.5, 5.5), 20.0, 0)).is_false()


func test_a_marble_far_from_a_top_just_bursts() -> void:
	_tower(ToyCatalog.Toy.TOP, Vector2i(1, 1))
	_combat.start_wave([0] as Array[int])
	_bug(EnemyCatalog.Kind.BEETLE, 5.5, 9.5)
	assert_bool(_pairs.whip(_combat, _enemies, Vector2(5.5, 9.5), 20.0, 0)).is_false()


func _throw(slot: int, cells: float) -> void:
	_pairs.new_throw()
	_enemies.push_back(slot, cells, true)
	_pairs.throw(_enemies, slot)


func test_a_frog_takes_a_thrown_bug_with_full_health() -> void:
	_one_lane()
	_tower(ToyCatalog.Toy.FROG, Vector2i(4, 5))
	var bug: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.BEETLE, 0)
	while _enemies.y[bug] < 8.5:
		_enemies.step()
	_throw(bug, 5.0)
	for tick: int in 60:
		_enemies.step()
		_pairs.step(_combat, _enemies)
	assert_bool(_enemies.is_alive(bug)).is_false()
	assert_int(_pairs.counts[PairCatalog.Pair.CATCH]).is_equal(1)
	assert_int(_enemies.pending_lives).is_equal(0)


func test_a_frog_right_beside_the_box_catches_nobody() -> void:
	_one_lane()
	_tower(ToyCatalog.Toy.FROG, Vector2i(4, 9))
	var bug: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.BEETLE, 0)
	while _enemies.y[bug] < 9.5:
		_enemies.step()
	_throw(bug, 2.0)
	for tick: int in 20:
		_enemies.step()
		_pairs.step(_combat, _enemies)
	assert_bool(_enemies.is_alive(bug)).is_true()


func test_a_gnawed_toy_takes_no_part() -> void:
	var top: TdTower = _tower(ToyCatalog.Toy.TOP, Vector2i(4, 5))
	_combat.start_wave([0] as Array[int])
	_bug(EnemyCatalog.Kind.BEETLE, 5.5, 4.5)
	top.resting = true
	assert_bool(_pairs.whip(_combat, _enemies, Vector2(5.5, 5.5), 20.0, 0)).is_false()


func test_a_new_wave_starts_without_leftovers() -> void:
	var cell: int = _lump(Vector2i(LANE, 5))
	_pairs.pots.shine(_enemies, _combat.lumps, cell, 2.0)
	_combat.start_wave([0] as Array[int])
	assert_int(_grid.shut).is_equal(-1)
	assert_int(_pairs.pots.cells.size()).is_equal(0)


## A run before wave 4 with a top on the last cell of a brick, beside the straight way.
func _run_with_a_top(top: TdTower) -> TdSim:
	var sim: TdSim = TdSim.new(1, RunSetup.everything())
	sim.wave = 4
	var piece: BrickPiece = _piece(BrickCatalog.Shape.I4)
	var cells: Array[Vector2i] = piece.cells_at(0, Vector2i(1, 5))
	sim.grid.place(cells, piece.color, 0, BrickCatalog.Stud.NONE)
	top.toy = ToyCatalog.Toy.TOP
	top.cell = cells[-1]
	sim.combat.add(top)
	return sim


func _piece(shape: int) -> BrickPiece:
	return BrickPiece.create(shape, 1, BrickCatalog.Stud.NONE, 0)


func _whips(sim: TdSim, at: Vector2i) -> bool:
	var place: Vector2 = Vector2(at) + Vector2(1.5, 0.5)
	sim.enemies.clear()
	sim.combat.start_wave([0] as Array[int])
	# A bug one cell farther on the way.
	var on: int = sim.grid.flow[TdGrid.index_of(Vector2i(place))]
	var kind: int = EnemyCatalog.Kind.BEETLE
	sim.enemies.spawn(kind, sim.grid.middle_x[on], sim.grid.middle_y[on], sim.grid.flow[on])
	return sim.combat.pairs.whip(sim.combat, sim.enemies, place, 20.0, 0)


func test_a_pair_goes_along_with_a_lifted_brick() -> void:
	var top: TdTower = TdTower.new()
	var sim: TdSim = _run_with_a_top(top)
	var before: Vector2i = top.cell
	assert_bool(_whips(sim, before)).is_true()
	var brick: LyingBrick = LyingBrick.at(sim.grid, before)
	TdLift.carry(sim, brick.id, brick.cells, brick.piece.cells_at(0, Vector2i(1, 9)))
	assert_that(top.cell).is_not_equal(before)
	assert_bool(_whips(sim, before)).is_false()
	assert_bool(_whips(sim, top.cell)).is_true()


func test_a_pair_ends_when_its_brick_is_gnawed_out() -> void:
	var top: TdTower = TdTower.new()
	var sim: TdSim = _run_with_a_top(top)
	LooseBrick.take(sim, LyingBrick.at(sim.grid, top.cell).id, TdSim.Gone.GNAWED)
	sim.floor_changed()
	assert_bool(_whips(sim, top.cell)).is_false()


func test_a_worm_keeps_to_its_brick_while_a_pot_stands() -> void:
	var sim: TdSim = TdSim.new(3, RunSetup.everything())
	sim.wave = 15
	sim.grid.set_room(sim.grid.entries, [])
	for corner: Vector2i in [Vector2i(0, 5), Vector2i(1, 11)]:
		for part: int in 3:
			var shape: int = BrickCatalog.Shape.I4 if part == 2 else BrickCatalog.Shape.I3
			var cells: Array[Vector2i] = _piece(shape).cells_at(0, corner + Vector2i(part * 3, 0))
			sim.grid.place(cells, 1, 0, BrickCatalog.Stud.NONE)
	var mark: Vector3i = TdWorm.marks_of(sim)[0]
	assert_int(mark.x).is_greater(0)
	sim.brick_picks = 0
	sim.brick_offer.clear()
	assert_bool(sim.start_wave()).is_true()
	sim.queue.fill([[EnemyCatalog.Kind.WOODWORM, 1, 1.0, 0.1, 0]], TdSim.TICKS_PER_SECOND)
	sim.enemies.hp_mult = 100.0
	for tick: int in 4000:
		sim.step()
		if tick == 60 or tick == 210:
			# A cell behind the marked brick: for a while every way is another one.
			sim.grid.shut = TdGrid.index_of(Vector2i(5, 8)) if tick == 60 else -1
			sim.grid.rebuild()
			sim.floor_changed()
		if not sim.loose.is_empty():
			break
	assert_int(sim.loose.size()).is_equal(1)
	assert_bool(sim.grid.piece.has(mark.x)).is_false()
