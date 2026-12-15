extends GdUnitTestSuite
## Modelling clay (TdLumps), the magnifying glass (TdFire), the toy train (TdTracks) and the
## stickers of the last sheets.

const A: int = ToyCatalog.Branch.A
const B: int = ToyCatalog.Branch.B
const ANT: int = EnemyCatalog.Kind.ANT

var _grid: TdGrid
var _events: TdEvents
var _enemies: TdEnemies
var _combat: TdCombat
var _mods: RunMods


func before_test() -> void:
	_grid = TdGrid.new()
	_events = TdEvents.new()
	_enemies = TdEnemies.new(_grid, _events)
	_combat = TdCombat.new(_enemies, _events, _grid)
	_mods = RunMods.new()
	_combat.adopt(_mods, RunStats.new())
	_combat.start_wave()


func _tower(toy: int, level: int = 0, branch: int = 0, cell: Vector2i = Vector2i(4, 7)) -> TdTower:
	var tower: TdTower = TdTower.new()
	tower.toy = toy
	tower.level = level
	tower.branch = branch
	tower.cell = cell
	_combat.add(tower)
	return tower


func _dummy(at: Vector2, kind: int = ANT, health: float = 1000.0) -> int:
	var slot: int = _enemies.spawn(kind, at.x, at.y, TdGrid.index_of(Vector2i(at)))
	_enemies.max_hp[slot] = health
	_enemies.hp[slot] = health
	return slot


func _lost(slot: int) -> float:
	return _enemies.max_hp[slot] - _enemies.hp[slot]


func _steps(seconds: float) -> void:
	for tick: int in int(seconds * 30.0):
		_combat.step()


func test_clay_lays_lumps_only_on_the_way_and_stops_at_its_number() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.CLAY)
	_steps(30.0)
	var most: int = ToyCatalog.extra(tower.toy, tower.variant())
	assert_int(_combat.lumps.count_of(tower.row)).is_equal(most)
	var way: PackedInt32Array = _grid.path_cells(0)
	for cell: int in _combat.lumps.cells:
		assert_bool(way.has(cell)).is_true()


func test_a_lump_holds_who_steps_in_and_is_used_up() -> void:
	var lumps: TdLumps = _combat.lumps
	var tower: TdTower = _tower(ToyCatalog.Toy.CLAY)
	lumps.lay(TdGrid.index_of(Vector2i(5, 3)), tower, 20.0, 1.0)
	var bug: int = _dummy(Vector2(5.5, 3.5))
	var flyer: int = _enemies.spawn(EnemyCatalog.Kind.WASP, 5.5, 3.5, -1)
	var healthy: float = _enemies.hp[flyer]
	lumps.step(_enemies, _events)
	assert_float(_lost(bug)).is_greater(0.0)
	assert_int(_enemies.stun_ticks[bug]).is_greater(0)
	assert_float(_enemies.hp[flyer]).is_equal(healthy)
	assert_int(lumps.cells.size()).is_equal(0)


func test_cracker_clay_hurts_the_group_and_holds_nobody() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.CLAY, 2, B)
	_combat.lumps.lay(TdGrid.index_of(Vector2i(5, 3)), tower, 50.0, 1.0)
	var bug: int = _dummy(Vector2(5.5, 3.5))
	var near: int = _dummy(Vector2(5.5, 4.4))
	_combat.lumps.step(_enemies, _events)
	assert_float(_lost(bug)).is_greater(0.0)
	assert_float(_lost(near)).is_greater(0.0)
	assert_int(_enemies.stun_ticks[bug]).is_equal(0)


func test_the_light_gets_hotter_on_the_same_bug() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.LENS)
	var bug: int = _dummy(Vector2(5.5, 7.5), ANT, 100000.0)
	_steps(0.5)
	var first: float = _lost(bug)
	_steps(4.0)
	var before: float = _lost(bug)
	_steps(0.5)
	assert_float(_lost(bug) - before).is_greater(first * 2.0)
	assert_float(tower.heat).is_equal(1.0)
	# A new bug starts cold.
	_enemies.damage(bug, 999999.0, true)
	_enemies.tick += 1
	_dummy(Vector2(5.5, 7.5))
	_steps(0.25)
	assert_float(tower.heat).is_less(0.3)


func test_the_prism_burns_two_bugs() -> void:
	_tower(ToyCatalog.Toy.LENS, 1, A)
	var one: int = _dummy(Vector2(5.5, 7.5))
	var two: int = _dummy(Vector2(5.5, 6.5))
	_steps(0.5)
	assert_float(_lost(one)).is_greater(0.0)
	assert_float(_lost(two)).is_greater(0.0)


func test_fire_jumps_when_a_burning_bug_pops() -> void:
	var fire: TdFire = _combat.fire
	var row: int = _tower(ToyCatalog.Toy.LENS, 1, B).row
	var weak: int = _dummy(Vector2(5.5, 3.5), ANT, 5.0)
	var friend: int = _dummy(Vector2(5.5, 4.2))
	var far: int = _dummy(Vector2(5.5, 9.5))
	fire.light(_enemies, weak, 10.0, row)
	assert_int(fire.count).is_equal(1)
	for tick: int in 60:
		fire.step(_enemies)
	assert_bool(_enemies.is_alive(weak)).is_false()
	assert_float(_lost(friend)).is_greater(0.0)
	assert_float(_lost(far)).is_equal(0.0)
	for tick: int in 120:
		fire.step(_enemies)
	assert_int(fire.count).is_equal(0)


func test_the_train_waits_for_bugs_and_rams_each_once() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.TRAIN)
	var tracks: TdTracks = _combat.tracks
	_steps(1.0)
	assert_int(tracks.count).is_equal(0)
	var bug: int = _dummy(Vector2(5.5, 4.5))
	assert_int(tracks.send(_enemies, tower, 1.7, 40.0)).is_greater(0)
	assert_int(tracks.count).is_equal(1)
	var lowest: float = tracks.y[0]
	for tick: int in 90:
		tracks.step(_enemies, _events)
		if tracks.count > 0:
			lowest = minf(lowest, tracks.y[0])
	# Upstream, towards the hole at the top, then gone.
	assert_float(lowest).is_less(5.0)
	assert_int(tracks.count).is_equal(0)
	assert_float(_lost(bug)).is_equal_approx(40.0, 0.01)
	assert_float(_enemies.push_left[bug]).is_greater(0.0)


func test_the_blanket_saves_the_box_once() -> void:
	var setup: RunSetup = RunSetup.everything()
	var sim: TdSim = TdSim.new(4, setup)
	sim.stickers.append(StickerCatalog.Sticker.BLANKET)
	var loaded: TdSim = TdSim.from_dict(sim.to_dict())
	loaded.lives = 1
	var rescues: int = 0
	loaded.start_wave()
	while loaded.phase == TdSim.Phase.WAVE:
		loaded.step()
		for index: int in loaded.events.count():
			rescues += 1 if loaded.events.kind_at(index) == TdEvents.Kind.RESCUE else 0
		loaded.events.clear()
	assert_int(rescues).is_equal(1)


func test_coupon_makes_upgrades_cheaper() -> void:
	var plain: TdSim = TdSim.new(4, RunSetup.everything())
	var tower: TdTower = TdTower.new()
	tower.toy = ToyCatalog.Toy.SOLDIER
	var full: int = plain.upgrade_price(tower)
	plain.mods.apply(StickerCatalog.Sticker.COUPON)
	assert_int(plain.upgrade_price(tower)).is_less(full)


func test_rate_and_damage_stickers_change_the_toys() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.SOLDIER, 2, A)
	var twin: TdTower = _tower(ToyCatalog.Toy.SOLDIER, 0, 0, Vector2i(3, 7))
	tower.boosted = true
	_combat.refresh()
	var rate: float = tower.rate_mult
	var damage: float = tower.damage_mult
	for sticker: int in [StickerCatalog.Sticker.PARTY_HAT, StickerCatalog.Sticker.TWINS]:
		_mods.apply(sticker)
	_combat.refresh()
	assert_float(tower.rate_mult / rate).is_equal_approx(
		StickerCatalog.PARTY_HAT_RATE * StickerCatalog.TWINS_RATE, 0.01
	)
	assert_float(twin.rate_mult).is_equal_approx(StickerCatalog.TWINS_RATE, 0.01)
	_mods.apply(StickerCatalog.Sticker.SHINY_STUD)
	_combat.refresh()
	assert_float(tower.damage_mult).is_greater(damage)


func test_snowball_hourglass_and_yarn() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.SOLDIER)
	var before: float = _combat.damage_of(tower)
	_mods.apply(StickerCatalog.Sticker.SNOWBALL)
	for index: int in 10:
		_enemies.damage(_dummy(Vector2(1.5, 1.5), ANT, 1.0), 10.0, true)
	assert_float(_combat.damage_of(tower)).is_equal_approx(
		before * (1.0 + 10.0 * StickerCatalog.SNOWBALL_STEP), 0.01
	)
	_mods.apply(StickerCatalog.Sticker.HOURGLASS)
	var far: int = _dummy(Vector2(0.5, 13.5))
	_combat.wave_ticks = int(StickerCatalog.HOURGLASS_EVERY * 30.0) - 1
	_combat.step()
	assert_int(_enemies.stun_ticks[far]).is_greater(0)
	_mods.apply(StickerCatalog.Sticker.YARN)
	_enemies.mods = _mods
	_enemies.damage(far, 10.0, true)
	assert_float(_lost(far)).is_equal_approx(10.0 * StickerCatalog.YARN_MULT, 0.01)


func test_late_puzzles_continue_the_catalog() -> void:
	var last: int = PuzzleCatalog.count() - GardenPuzzles.ROWS.size()
	assert_int(GardenPuzzles.ROWS.size()).is_equal(15)
	assert_str(PuzzleCatalog.id_of(last)).is_equal("wolf_spiders")
	var first: int = last - LatePuzzles.ROWS.size()
	assert_int(LatePuzzles.ROWS.size()).is_equal(10)
	assert_int(PuzzleCatalog.puzzle(first).room).is_equal(RoomCatalog.Room.BATHROOM)
