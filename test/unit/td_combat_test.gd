extends GdUnitTestSuite
## TdEnemies, TdCombat, TdTower, TdEvents and the catalogs they read.

var _grid: TdGrid
var _events: TdEvents
var _enemies: TdEnemies
var _combat: TdCombat


func before_test() -> void:
	_grid = TdGrid.new()
	_events = TdEvents.new()
	_enemies = TdEnemies.new(_grid, _events)
	_combat = TdCombat.new(_enemies, _events, _grid)
	_combat.adopt(RunMods.new(), RunStats.new())


func _tower(toy: int, cell: Vector2i, level: int = 0) -> TdTower:
	var tower: TdTower = TdTower.new()
	tower.toy = toy
	tower.level = level
	tower.branch = ToyCatalog.Branch.A if level > 0 else ToyCatalog.Branch.NONE
	tower.cell = cell
	_combat.add(tower)
	return tower


func test_ant_walks_from_the_bed_to_the_toy_box_and_takes_a_life() -> void:
	var slot: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.ANT, 0)
	assert_float(_enemies.y[slot]).is_equal(-0.5)
	assert_int(_enemies.alive_count).is_equal(1)
	var first_progress: float = _enemies.progress[slot]
	_enemies.step()
	assert_float(_enemies.progress[slot]).is_less(first_progress)
	assert_float(_enemies.prev_y[slot]).is_less(_enemies.y[slot])
	for tick: int in 600:
		_enemies.step()
	assert_int(_enemies.alive_count).is_equal(0)
	assert_int(_enemies.pending_lives).is_equal(1)
	assert_bool(_events.has_kind(TdEvents.Kind.LEAKED)).is_true()
	assert_bool(_enemies.is_alive(slot)).is_false()


func test_enemies_follow_the_maze_and_never_enter_bricks() -> void:
	var wall: Array[Vector2i] = []
	for x: int in range(1, TdGrid.WIDTH):
		wall.append(Vector2i(x, 6))
	_grid.place(wall, 0, -1, 0)
	var slot: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.SPIDER, 0)
	for tick: int in 2000:
		_enemies.step()
		if not _enemies.is_alive(slot):
			break
		var cell: Vector2i = Vector2i(floori(_enemies.x[slot]), floori(_enemies.y[slot]))
		assert_bool(_grid.is_brick(cell)).is_false()
	assert_int(_enemies.pending_lives).is_equal(1)


func test_wasp_flies_straight_over_walls() -> void:
	var wall: Array[Vector2i] = []
	for x: int in range(1, TdGrid.WIDTH):
		wall.append(Vector2i(x, 6))
	_grid.place(wall, 0, -1, 0)
	var slot: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.WASP, 0)
	assert_int(_enemies.target_cell[slot]).is_equal(-1)
	for tick: int in 150:
		_enemies.step()
	assert_float(_enemies.x[slot]).is_equal_approx(5.5, 0.01)
	assert_float(_enemies.y[slot]).is_greater(5.0)
	for tick: int in 400:
		_enemies.step()
	assert_int(_enemies.pending_lives).is_equal(EnemyCatalog.LIVES[EnemyCatalog.Kind.WASP])


func test_damage_armor_pierce_and_bounty() -> void:
	var beetle: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.BEETLE, 0)
	var full: float = _enemies.hp[beetle]
	_enemies.damage(beetle, 10.0)
	assert_float(_enemies.hp[beetle]).is_equal(full - 5.0)
	_enemies.damage(beetle, 4.0)
	assert_float(_enemies.hp[beetle]).is_equal(full - 6.0)
	_enemies.damage(beetle, 10.0, true)
	assert_float(_enemies.hp[beetle]).is_equal(full - 16.0)
	assert_bool(_enemies.damage(beetle, 1000.0)).is_true()
	assert_int(_enemies.pending_bounty).is_equal(EnemyCatalog.BOUNTY[EnemyCatalog.Kind.BEETLE])
	assert_int(_enemies.kills).is_equal(1)
	assert_bool(_enemies.damage(beetle, 5.0)).is_false()
	assert_bool(_enemies.damage(-1, 5.0)).is_false()
	assert_bool(_events.has_kind(TdEvents.Kind.DIED)).is_true()


func test_dust_bunny_splits_and_slots_are_reused() -> void:
	var bunny: int = _enemies.spawn_at_entry(EnemyCatalog.Kind.BUNNY, 0)
	_enemies.step()
	_enemies.damage(bunny, 9999.0)
	assert_int(_enemies.alive_count).is_equal(EnemyCatalog.SPLIT_COUNT)
	var dustlings: int = 0
	for slot: int in _enemies.count:
		if _enemies.alive[slot] != 0 and _enemies.kind[slot] == EnemyCatalog.Kind.DUSTLING:
			dustlings += 1
	assert_int(dustlings).is_equal(2)
	assert_int(_enemies.count).is_equal(2)
	_enemies.clear()
	assert_int(_enemies.count).is_equal(0)
	assert_int(_enemies.alive_count).is_equal(0)


func test_queen_lays_ants_while_she_walks() -> void:
	_enemies.spawn_at_entry(EnemyCatalog.Kind.QUEEN, 0)
	for tick: int in int(EnemyCatalog.QUEEN_BROOD_SECONDS * 30.0) + 2:
		_enemies.step()
	assert_int(_enemies.alive_count).is_equal(1 + EnemyCatalog.QUEEN_BROOD_SIZE)
	assert_bool(EnemyCatalog.is_boss(EnemyCatalog.Kind.QUEEN)).is_true()
	assert_bool(EnemyCatalog.is_valid(99)).is_false()


func test_slow_and_slow_carpet_reduce_speed() -> void:
	var plain: int = _enemies.spawn(
		EnemyCatalog.Kind.ANT, 5.5, 2.5, TdGrid.index_of(Vector2i(5, 9))
	)
	var wet: int = _enemies.spawn(EnemyCatalog.Kind.ANT, 5.5, 2.5, TdGrid.index_of(Vector2i(5, 9)))
	_enemies.slow(wet, 0.5, 30)
	_enemies.slow(wet, 0.8, 10)
	assert_float(_enemies.slow_factor[wet]).is_equal(0.5)
	_enemies.slow(-1, 0.5, 10)
	for tick: int in 10:
		_enemies.step()
	var plain_moved: float = _enemies.y[plain] - 2.5
	assert_float(_enemies.y[wet] - 2.5).is_equal_approx(plain_moved * 0.5, 0.001)
	_grid.place([Vector2i(4, 4)], 0, 0, BrickCatalog.Stud.SLOW)
	var on_carpet: int = _enemies.spawn(
		EnemyCatalog.Kind.ANT, 5.5, 3.5, TdGrid.index_of(Vector2i(5, 9))
	)
	_enemies.step()
	assert_float(_enemies.y[on_carpet] - 3.5).is_equal_approx(
		EnemyCatalog.SPEED[0] / 30.0 * TdGrid.SLOW_ZONE_FACTOR, 0.0001
	)


func test_first_in_range_prefers_progress_and_filters() -> void:
	var back: int = _enemies.spawn(EnemyCatalog.Kind.ANT, 5.5, 2.5, TdGrid.index_of(Vector2i(5, 3)))
	var front: int = _enemies.spawn(
		EnemyCatalog.Kind.ANT, 5.5, 4.5, TdGrid.index_of(Vector2i(5, 5))
	)
	var wasp: int = _enemies.spawn(EnemyCatalog.Kind.WASP, 5.5, 1.5, -1)
	assert_int(_enemies.first_in_range(5.5, 3.5, 3.0, true, true)).is_equal(front)
	assert_int(_enemies.first_in_range(5.5, 3.5, 3.0, true, true, 2)).is_equal(wasp)
	assert_int(_enemies.first_in_range(5.5, 3.5, 3.0, false, true)).is_equal(wasp)
	_enemies.slow(front, 0.5, 30)
	assert_int(_enemies.first_in_range(5.5, 3.5, 3.0, true, false, 1)).is_equal(back)
	assert_int(_enemies.first_in_range(0.5, 14.5, 1.0, true, true)).is_equal(-1)


func test_soldier_shoots_the_first_enemy_and_reloads() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.SOLDIER, Vector2i(4, 3))
	var ant: int = _enemies.spawn(EnemyCatalog.Kind.ANT, 5.5, 3.5, TdGrid.index_of(Vector2i(5, 4)))
	_combat.step()
	assert_float(_enemies.hp[ant]).is_equal(EnemyCatalog.HP[0] - ToyCatalog.damage(0, 0))
	assert_int(tower.cooldown).is_equal(_combat.cooldown_ticks(tower))
	assert_int(tower.shots).is_equal(1)
	assert_bool(_events.has_kind(TdEvents.Kind.FIRE)).is_true()
	assert_object(tower.aim).is_equal(Vector2(5.5, 3.5))
	_combat.step()
	assert_int(tower.shots).is_equal(1)
	assert_object(_combat.tower_at(Vector2i(4, 3))).is_same(tower)
	_combat.remove(tower)
	assert_object(_combat.tower_at(Vector2i(4, 3))).is_null()


func test_tower_without_target_naps_until_a_bug_could_be_there() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.SOLDIER, Vector2i(4, 3))
	_combat.step()
	assert_int(tower.cooldown).is_equal(TdCombat.NAP_TICKS)
	var reach: float = _combat.reach_of(tower)
	_enemies.spawn(EnemyCatalog.Kind.ANT, 4.5, 3.5 + reach + 0.3, TdGrid.index_of(Vector2i(4, 13)))
	tower.cooldown = 0
	_combat.step()
	assert_int(tower.cooldown).is_equal(TdCombat.RETRY_TICKS)
	assert_int(tower.shots).is_equal(0)


func test_robot_beam_pierces_a_line_and_ignores_armor() -> void:
	_tower(ToyCatalog.Toy.ROBOT, Vector2i(5, 2))
	var near: int = _enemies.spawn(
		EnemyCatalog.Kind.BEETLE, 5.5, 4.0, TdGrid.index_of(Vector2i(5, 9))
	)
	var far: int = _enemies.spawn(
		EnemyCatalog.Kind.BEETLE, 5.5, 5.0, TdGrid.index_of(Vector2i(5, 9))
	)
	var aside: int = _enemies.spawn(
		EnemyCatalog.Kind.ANT, 7.5, 3.0, TdGrid.index_of(Vector2i(7, 9))
	)
	_combat.step()
	var dealt: float = ToyCatalog.damage(ToyCatalog.Toy.ROBOT, 0)
	assert_float(_enemies.hp[near]).is_equal(EnemyCatalog.HP[EnemyCatalog.Kind.BEETLE] - dealt)
	assert_float(_enemies.hp[far]).is_equal(EnemyCatalog.HP[EnemyCatalog.Kind.BEETLE] - dealt)
	assert_float(_enemies.hp[aside]).is_equal(EnemyCatalog.HP[EnemyCatalog.Kind.ANT])


func test_water_pistol_slows() -> void:
	_tower(ToyCatalog.Toy.WATER, Vector2i(4, 3))
	var ant: int = _enemies.spawn(EnemyCatalog.Kind.ANT, 5.5, 3.5, TdGrid.index_of(Vector2i(5, 9)))
	_combat.step()
	assert_int(_enemies.slow_ticks[ant]).is_equal(int(ToyCatalog.SLOW_SECONDS * 30.0))
	assert_float(_enemies.slow_factor[ant]).is_equal_approx(0.65, 0.0001)


func test_marble_lands_with_splash_and_cannot_hit_flyers() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.MARBLE, Vector2i(4, 3))
	var wasp: int = _enemies.spawn(EnemyCatalog.Kind.WASP, 5.5, 3.5, -1)
	_combat.step()
	assert_int(tower.shots).is_equal(0)
	_enemies.damage(wasp, 9999.0)
	var a: int = _enemies.spawn(EnemyCatalog.Kind.BUNNY, 5.5, 3.5, TdGrid.index_of(Vector2i(5, 3)))
	var b: int = _enemies.spawn(EnemyCatalog.Kind.BUNNY, 5.9, 3.9, TdGrid.index_of(Vector2i(5, 3)))
	for tick: int in 40:
		_combat.step()
		if _events.has_kind(TdEvents.Kind.IMPACT):
			break
	assert_int(_combat.shot_count).is_equal(0)
	assert_float(_enemies.hp[a]).is_less(EnemyCatalog.HP[EnemyCatalog.Kind.BUNNY])
	assert_float(_enemies.hp[b]).is_less(EnemyCatalog.HP[EnemyCatalog.Kind.BUNNY])


func test_plane_homes_in_on_a_flyer_and_several_shots_fly_at_once() -> void:
	_tower(ToyCatalog.Toy.PLANE, Vector2i(1, 1))
	_tower(ToyCatalog.Toy.PLANE, Vector2i(2, 1))
	var wasp: int = _enemies.spawn(EnemyCatalog.Kind.WASP, 5.5, 3.5, -1)
	_enemies.max_hp[wasp] = 500.0
	_enemies.hp[wasp] = 500.0
	_combat.step()
	assert_int(_combat.shot_count).is_equal(2)
	for tick: int in 60:
		_enemies.step()
		_combat.step()
	assert_float(_enemies.hp[wasp]).is_less(500.0)
	assert_bool(_events.has_kind(TdEvents.Kind.IMPACT)).is_true()
	_combat.clear_shots()
	assert_int(_combat.shot_count).is_equal(0)


func test_boost_stud_and_stickers_change_damage_reach_and_rate() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.SOLDIER, Vector2i(4, 3))
	var base: float = _combat.damage_of(tower)
	var ticks: int = _combat.cooldown_ticks(tower)
	tower.boosted = true
	_combat.refresh()
	assert_float(_combat.damage_of(tower)).is_equal_approx(base * ToyCatalog.BOOST_DAMAGE, 0.001)
	_combat.mods.apply(StickerCatalog.Sticker.RUBBER_BAND)
	_combat.mods.apply(StickerCatalog.Sticker.WIND_UP_KEY)
	_combat.refresh()
	assert_float(_combat.reach_of(tower)).is_equal_approx(
		ToyCatalog.reach(0, 0) + StickerCatalog.RUBBER_BAND_CELLS, 0.001
	)
	assert_int(_combat.cooldown_ticks(tower)).is_equal(roundi(float(ticks) / 2.0))
	# The key runs down after its seconds.
	_combat.wave_ticks = int(StickerCatalog.WIND_UP_SECONDS * 30.0)
	assert_int(_combat.cooldown_ticks(tower)).is_equal(ticks)


func test_tower_save_round_trip() -> void:
	var tower: TdTower = TdTower.new()
	tower.toy = ToyCatalog.Toy.ROBOT
	tower.level = 2
	tower.branch = ToyCatalog.Branch.B
	tower.cell = Vector2i(3, 9)
	tower.spent = 380
	tower.fresh = false
	var json: Variant = JSON.parse_string(JSON.stringify(tower.to_dict()))
	var loaded: TdTower = TdTower.from_dict(SimJson.dict_of(json))
	assert_int(loaded.toy).is_equal(ToyCatalog.Toy.ROBOT)
	assert_int(loaded.level).is_equal(2)
	assert_int(loaded.branch).is_equal(ToyCatalog.Branch.B)
	assert_object(loaded.cell).is_equal(Vector2i(3, 9))
	assert_int(loaded.spent).is_equal(380)
	assert_bool(loaded.fresh).is_false()
	assert_int(TdTower.from_dict({}).toy).is_equal(-1)
	# Runs saved before the branches existed keep their upgrades on branch A.
	assert_int(TdTower.from_dict({"toy": 0, "level": 1}).branch).is_equal(ToyCatalog.Branch.A)


func test_events_buffer() -> void:
	var events: TdEvents = TdEvents.new()
	events.push(TdEvents.Kind.DIED, 2.0, 3.5, 4.5, 7.0)
	events.push(TdEvents.Kind.WON)
	assert_int(events.count()).is_equal(2)
	assert_int(events.kind_at(0)).is_equal(TdEvents.Kind.DIED)
	assert_float(events.value(0, 3)).is_equal(7.0)
	assert_bool(events.has_kind(TdEvents.Kind.WON)).is_true()
	events.clear()
	assert_int(events.count()).is_equal(0)


func test_toy_catalog_tables() -> void:
	for toy: int in ToyCatalog.COUNT:
		assert_int(ToyCatalog.cost(toy)).is_greater(0)
		assert_int(ToyCatalog.upgrade_cost(toy, 0)).is_greater(0)
		assert_int(ToyCatalog.upgrade_cost(toy, ToyCatalog.MAX_LEVEL)).is_equal(0)
		for first: int in [1, 3]:
			# The second upgrade of a branch is better than the first in every number.
			assert_float(ToyCatalog.damage(toy, first + 1)).is_greater_equal(
				ToyCatalog.damage(toy, first)
			)
			assert_float(ToyCatalog.cooldown(toy, first + 1)).is_less_equal(
				ToyCatalog.cooldown(toy, first)
			)
			assert_float(ToyCatalog.reach(toy, first + 1)).is_greater(ToyCatalog.reach(toy, first))
	for column: int in ToyCatalog.VARIANTS:
		var level: int = ToyCatalog.level_of(column)
		assert_int(ToyCatalog.variant(level, ToyCatalog.branch_of(column))).is_equal(column)
	assert_bool(ToyCatalog.is_support(ToyCatalog.Toy.DRUM)).is_true()
	assert_bool(ToyCatalog.is_support(ToyCatalog.Toy.SOLDIER)).is_false()
	assert_int(ToyCatalog.cost(-1)).is_equal(0)
	assert_float(ToyCatalog.damage(99, 0)).is_equal(0.0)
	assert_bool(ToyCatalog.hits_flying(ToyCatalog.Toy.MARBLE)).is_false()
	assert_bool(ToyCatalog.hits_flying(ToyCatalog.Toy.TOP)).is_false()
	assert_bool(ToyCatalog.hits_flying(ToyCatalog.Toy.DRUM)).is_true()
	assert_int(ToyCatalog.IDS.size()).is_equal(ToyCatalog.COUNT)
	assert_int(EnemyCatalog.IDS.size()).is_equal(EnemyCatalog.COUNT)
