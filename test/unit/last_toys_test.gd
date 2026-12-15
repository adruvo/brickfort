extends GdUnitTestSuite
## The paint pot (TdPaint), the nesting doll and the hungry frog (TdTricks), what they do
## around them (TdAreas), what a hit is worth (TdHurt) and what a place gives (TdSpots).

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
	_enemies.mods = _mods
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


func _steps(seconds: float) -> void:
	for tick: int in int(seconds * 30.0):
		_enemies.tick += 1
		_combat.step()


func test_paint_makes_every_hit_count_more_until_it_dries() -> void:
	var paint: TdPaint = _enemies.paint
	var bug: int = _dummy(Vector2(5.5, 7.5))
	paint.cover(_enemies, bug, 0.5, 2.0, false, 0)
	assert_bool(paint.is_wet(_enemies, bug)).is_true()
	assert_float(TdHurt.dealt(_enemies, bug, 10.0, true)).is_equal_approx(15.0, 0.001)
	# A second, weaker coat does not wash off the better one.
	paint.cover(_enemies, bug, 0.2, 2.0, true, 2)
	assert_float(paint.more[bug]).is_equal_approx(0.5, 0.001)
	assert_bool(paint.eats_armor(_enemies, bug)).is_true()
	assert_int(paint.pay[bug]).is_equal(2)
	_enemies.tick += 61
	assert_bool(paint.is_wet(_enemies, bug)).is_false()
	assert_float(TdHurt.dealt(_enemies, bug, 10.0, true)).is_equal_approx(10.0, 0.001)


func test_thinner_opens_armor_and_the_golden_paint_pays() -> void:
	var beetle: int = _dummy(Vector2(5.5, 7.5), EnemyCatalog.Kind.BEETLE)
	var closed: float = TdHurt.dealt(_enemies, beetle, 8.0, false)
	_tower(ToyCatalog.Toy.PAINT, 2, A)
	_steps(3.0)
	assert_bool(_enemies.paint.eats_armor(_enemies, beetle)).is_true()
	var before: float = _enemies.hp[beetle]
	_enemies.damage(beetle, 8.0)
	assert_float(before - _enemies.hp[beetle]).is_greater(closed)
	assert_int(ToyCatalog.extra(ToyCatalog.Toy.PAINT, ToyCatalog.variant(2, B))).is_greater(0)


func test_a_nesting_doll_grows_and_its_sisters_join() -> void:
	var alone: TdTower = _tower(ToyCatalog.Toy.DOLL, 1, A)
	var young: float = _combat.damage_of(alone)
	for wave: int in 6:
		_combat.grow_up()
	assert_float(_combat.damage_of(alone)).is_greater(young * 1.4)
	assert_int(TdTricks.dolls_of(alone)).is_equal(1)
	var sisters: TdTower = _tower(ToyCatalog.Toy.DOLL, 1, B, Vector2i(6, 7))
	assert_int(TdTricks.dolls_of(sisters)).is_equal(ToyCatalog.SISTERS)
	sisters.age = 40
	assert_int(TdTricks.dolls_of(sisters)).is_equal(ToyCatalog.SISTERS_MAX)
	assert_int(TdTower.from_dict(sisters.to_dict()).age).is_equal(40)


func test_the_frog_eats_flyers_and_the_weak_but_no_boss() -> void:
	_tower(ToyCatalog.Toy.FROG)
	var healthy: int = _dummy(Vector2(5.5, 7.5))
	_steps(4.0)
	assert_bool(_enemies.is_alive(healthy)).is_true()
	_enemies.hp[healthy] = 200.0
	var boss: int = _dummy(Vector2(5.5, 8.5), EnemyCatalog.Kind.QUEEN)
	_enemies.hp[boss] = 10.0
	_steps(4.0)
	assert_bool(_enemies.is_alive(healthy)).is_false()
	assert_bool(_enemies.is_alive(boss)).is_true()
	var wasp: int = _enemies.spawn(EnemyCatalog.Kind.WASP, 5.5, 7.5, -1)
	_steps(4.0)
	assert_bool(_enemies.is_alive(wasp)).is_false()


func test_areas_reach_only_who_stands_in_them() -> void:
	var near: int = _dummy(Vector2(5.5, 7.5))
	var far: int = _dummy(Vector2(9.5, 7.5))
	var at: Vector2 = Vector2(5.5, 7.0)
	assert_bool(TdAreas.is_within(_enemies, near, at, 1.0, false)).is_true()
	assert_bool(TdAreas.is_within(_enemies, far, at, 1.0, false)).is_false()
	TdAreas.slow(_enemies, at, 1.0, 0.5, 30)
	TdAreas.stun(_enemies, at, 1.0, 1.0)
	TdAreas.paint(_enemies, at, 1.0, 0.3, false, 0)
	assert_int(_enemies.slow_ticks[near]).is_greater(0)
	assert_int(_enemies.stun_ticks[near]).is_greater(0)
	assert_bool(_enemies.paint.is_wet(_enemies, near)).is_true()
	assert_int(_enemies.slow_ticks[far] + _enemies.stun_ticks[far]).is_equal(0)
	assert_int(TdAreas.boss_of(_enemies)).is_equal(-1)
	var boss: int = _dummy(Vector2(2.5, 2.5), EnemyCatalog.Kind.STAG)
	assert_int(TdAreas.boss_of(_enemies)).is_equal(boss)


func test_stickers_that_look_at_the_place_of_a_toy() -> void:
	var tower: TdTower = _tower(ToyCatalog.Toy.SOLDIER, 0, 0, Vector2i(0, 7))
	TdSpots.refresh(_combat, _grid, _enemies, tower)
	assert_float(tower.damage_mult).is_equal(1.0)
	_mods.apply(StickerCatalog.Sticker.SKIRTING)
	TdSpots.refresh(_combat, _grid, _enemies, tower)
	assert_float(tower.damage_mult).is_equal_approx(StickerCatalog.SKIRTING_MULT, 0.001)
	_mods.apply(StickerCatalog.Sticker.FAVOURITE)
	TdSpots.refresh(_combat, _grid, _enemies, tower)
	assert_float(tower.rate_mult).is_equal_approx(StickerCatalog.FAVOURITE_RATE, 0.001)
	for color: int in 4:
		_grid.brick[TdGrid.index_of(Vector2i(color % 2, 6 + color / 2))] = color + 1
	_mods.apply(StickerCatalog.Sticker.RAINBOW)
	TdSpots.refresh(_combat, _grid, _enemies, tower)
	var both: float = StickerCatalog.SKIRTING_MULT * StickerCatalog.RAINBOW_MULT
	assert_float(tower.damage_mult).is_equal_approx(both, 0.001)


func test_stickers_of_the_last_sheet_that_look_at_the_bugs() -> void:
	var bug: int = _dummy(Vector2(5.5, 7.5))
	_mods.apply(StickerCatalog.Sticker.SORE_FEET)
	assert_float(TdHurt.dealt(_enemies, bug, 10.0, true)).is_equal_approx(10.0, 0.001)
	_enemies.tick += int(StickerCatalog.SORE_FEET_SECONDS * 30.0) + 1
	assert_float(TdHurt.dealt(_enemies, bug, 10.0, true)).is_equal_approx(14.0, 0.001)
	var boss: int = _dummy(Vector2(5.5, 8.5), EnemyCatalog.Kind.QUEEN)
	_mods.apply(StickerCatalog.Sticker.SLINGSHOT)
	assert_float(TdHurt.dealt(_enemies, boss, 10.0, true)).is_equal_approx(
		10.0 * StickerCatalog.SLINGSHOT_MULT, 0.001
	)
	# The big wide bugs take more, small ones nothing extra.
	var beetle: int = _dummy(Vector2(4.5, 8.5), EnemyCatalog.Kind.BEETLE)
	assert_float(TdHurt.dealt(_enemies, beetle, 10.0, true)).is_equal_approx(
		10.0 * StickerCatalog.SLINGSHOT_WIDE_MULT, 0.001
	)
	assert_int(_mods.skip_coins()).is_equal(TdSim.SKIP_COINS)
	_mods.apply(StickerCatalog.Sticker.SWAP_BOX)
	assert_int(_mods.skip_coins()).is_equal(StickerCatalog.SWAP_BOX_COINS)
