extends GdUnitTestSuite
## Every sticker and its rule: RunMods, TdPopRules, TdPuddles and the sim around them.

const CELL: Vector2i = Vector2i(4, 5)
const BOX: int = StickerCatalog.Sticker.MOVING_BOX

var _sim: TdSim


func before_test() -> void:
	_sim = TdSim.new(11, RunSetup.everything())
	_sim.coins = 1000


func _take(sticker: int) -> void:
	_sim.sticker_offer = [sticker]
	assert_bool(_sim.choose_sticker(0)).is_true()


func _toy(cell: Vector2i = CELL, color: int = 4, toy: int = 0) -> TdTower:
	_sim.grid.place([cell], color, -1, 0)
	assert_bool(_sim.buy_toy(toy, cell)).is_true()
	return _sim.combat.tower_at(cell)


func _bug(kind: int = EnemyCatalog.Kind.ANT, at: Vector2 = Vector2(5.5, 5.5)) -> int:
	var target: int = -1 if EnemyCatalog.FLYING[kind] else TdGrid.index_of(Vector2i(at))
	return _sim.enemies.spawn(kind, at.x, at.y, target)


func _pop(times: int, at: Vector2 = Vector2(5.5, 5.5)) -> void:
	for index: int in times:
		_sim.enemies.damage(_bug(EnemyCatalog.Kind.ANT, at), 999.0)


func test_every_sticker_is_in_one_sheet_and_has_texts() -> void:
	var seen: Dictionary[int, bool] = {}
	for list: Array[int] in [
		StickerCatalog.BASE,
		StickerCatalog.SHEET_A,
		StickerCatalog.SHEET_B,
		StickerCatalog.SHEET_C,
		StickerCatalog.SHEET_D,
		StickerCatalog.SHEET_E
	]:
		for sticker: int in list:
			assert_bool(seen.has(sticker)).is_false()
			seen[sticker] = true
	assert_int(seen.size()).is_equal(StickerCatalog.COUNT)
	assert_int(StickerCatalog.IDS.size()).is_equal(StickerCatalog.COUNT)
	for sticker: int in StickerCatalog.COUNT:
		assert_str(StickerCatalog.name_key(sticker)).starts_with("STICKER_")
		assert_str(StickerCatalog.text_key(sticker)).ends_with("_TEXT")
		var mods: RunMods = RunMods.new()
		assert_bool(mods.has(sticker)).is_false()
		mods.apply(sticker)
		assert_bool(mods.has(sticker)).is_true()
	assert_str(StickerCatalog.name_key(99)).is_empty()
	assert_int(RunMods.new().price(1)).is_equal(1)


func test_gifts_are_handed_out_once() -> void:
	_take(StickerCatalog.Sticker.BAND_AID)
	assert_int(_sim.lives).is_equal(TdSim.START_LIVES + StickerCatalog.BAND_AID_LIVES)
	_take(StickerCatalog.Sticker.SPARE_BRICKS)
	assert_int(_sim.brick_picks).is_equal(
		TdSim.START_BRICK_PICKS + StickerCatalog.SPARE_BRICKS_PICKS
	)
	_take(StickerCatalog.Sticker.GLITTER)
	assert_int(_sim.lives).is_equal(TdSim.START_LIVES + StickerCatalog.BAND_AID_LIVES)
	var rebuilt: RunMods = RunMods.from_stickers(_sim.stickers)
	assert_int(rebuilt.gift_lives).is_equal(0)
	assert_int(rebuilt.gift_brick_picks).is_equal(0)
	assert_bool(rebuilt.has(StickerCatalog.Sticker.GLITTER)).is_true()


func test_band_aid_heals_after_a_clean_wave() -> void:
	_take(StickerCatalog.Sticker.BAND_AID)
	for cell: Vector2i in [Vector2i(4, 5), Vector2i(4, 6), Vector2i(6, 5)]:
		_toy(cell)
	var lives: int = _sim.lives
	_sim.start_wave()
	while _sim.phase == TdSim.Phase.WAVE:
		_sim.step()
	assert_int(_sim.lives).is_equal(lives + 1)


func test_price_tag_halves_the_first_toy_of_a_build_phase() -> void:
	_take(StickerCatalog.Sticker.PRICE_TAG)
	var full: int = ToyCatalog.cost(0)
	assert_bool(_sim.has_tag_discount()).is_true()
	@warning_ignore("integer_division")
	assert_int(_sim.toy_price(0)).is_equal(full / 2)
	_toy()
	assert_int(_sim.toy_price(0)).is_equal(full)
	var loaded: TdSim = TdSim.from_dict(_sim.to_dict())
	assert_bool(loaded.has_tag_discount()).is_false()


func test_moving_box_sells_for_the_full_price() -> void:
	var tower: TdTower = _toy()
	tower.fresh = false
	assert_int(_sim.sell_value(tower)).is_equal(30)
	_take(BOX)
	assert_int(_sim.sell_value(tower)).is_equal(50)


func test_crayons_reward_toys_on_their_color() -> void:
	var red: TdTower = _toy(Vector2i(2, 5), StickerCatalog.RED_BRICK)
	var yellow: TdTower = _toy(Vector2i(4, 5), StickerCatalog.YELLOW_BRICK)
	var blue: TdTower = _toy(Vector2i(6, 5), StickerCatalog.BLUE_BRICK)
	var green: TdTower = _toy(Vector2i(8, 5), 3)
	for sticker: int in [
		StickerCatalog.Sticker.RED_CRAYON,
		StickerCatalog.Sticker.YELLOW_CRAYON,
		StickerCatalog.Sticker.BLUE_CRAYON
	]:
		_take(sticker)
	assert_float(red.damage_mult).is_equal(StickerCatalog.RED_CRAYON_MULT)
	assert_float(yellow.rate_mult).is_equal(StickerCatalog.YELLOW_CRAYON_RATE)
	assert_float(blue.reach_bonus).is_equal(StickerCatalog.BLUE_CRAYON_CELLS)
	assert_float(green.damage_mult * green.rate_mult).is_equal(1.0)
	assert_float(green.reach_bonus).is_equal(0.0)


func test_domino_lone_knight_and_night_light_look_at_the_place() -> void:
	var middle: TdTower = _toy(Vector2i(4, 5))
	_toy(Vector2i(3, 5))
	_toy(Vector2i(5, 5))
	var alone: TdTower = _toy(Vector2i(8, 8))
	var guard: TdTower = _toy(Vector2i(4, 12))
	_take(StickerCatalog.Sticker.DOMINO)
	_take(StickerCatalog.Sticker.LONE_KNIGHT)
	_take(StickerCatalog.Sticker.NIGHT_LIGHT)
	assert_float(middle.damage_mult).is_equal(StickerCatalog.DOMINO_MULT)
	assert_float(alone.damage_mult).is_equal(StickerCatalog.LONE_KNIGHT_MULT)
	assert_float(alone.rate_mult).is_equal(1.0)
	assert_float(guard.rate_mult).is_equal(StickerCatalog.NIGHT_LIGHT_RATE)


func test_sharp_pencil_and_wet_paint_change_hits() -> void:
	_take(StickerCatalog.Sticker.SHARP_PENCIL)
	_take(StickerCatalog.Sticker.WET_PAINT)
	var bunny: int = _bug(EnemyCatalog.Kind.BUNNY)
	_sim.enemies.damage(bunny, 10.0)
	assert_float(_sim.enemies.hp[bunny]).is_equal(65.0)
	_sim.enemies.damage(bunny, 10.0)
	assert_float(_sim.enemies.hp[bunny]).is_equal(55.0)
	_sim.enemies.slow(bunny, 0.5, 30)
	_sim.enemies.damage(bunny, 10.0)
	assert_float(_sim.enemies.hp[bunny]).is_equal_approx(42.0, 0.001)


func test_glitter_makes_every_sixth_shot_special() -> void:
	_take(StickerCatalog.Sticker.GLITTER)
	var tower: TdTower = _toy()
	tower.shots = StickerCatalog.GLITTER_EVERY - 1
	var bunny: int = _bug(EnemyCatalog.Kind.BUNNY)
	tower.cooldown = 0
	_sim.combat.step()
	assert_float(_sim.enemies.hp[bunny]).is_equal(85.0 - 8.0 * StickerCatalog.GLITTER_MULT)


func test_can_opener_ignores_armor_and_shells() -> void:
	_take(StickerCatalog.Sticker.CAN_OPENER)
	var beetle: int = _bug(EnemyCatalog.Kind.BEETLE)
	_sim.enemies.damage(beetle, 10.0)
	assert_float(_sim.enemies.hp[beetle]).is_equal(60.0)
	var snail: int = _bug(EnemyCatalog.Kind.SNAIL)
	_sim.enemies.damage(snail, 10.0)
	assert_float(_sim.enemies.hp[snail]).is_equal(85.0)


func test_bubble_gum_slows_every_fifth_bug_for_good() -> void:
	_take(StickerCatalog.Sticker.BUBBLE_GUM)
	var sticky: int = 0
	for index: int in 10:
		var slot: int = _bug()
		if _sim.enemies.slow_ticks[slot] > 1000:
			sticky += 1
	assert_int(sticky).is_equal(2)


func test_gold_star_jam_jar_and_firecracker_follow_the_pops() -> void:
	_take(StickerCatalog.Sticker.GOLD_STAR)
	_pop(StickerCatalog.GOLD_STAR_EVERY)
	assert_int(_sim.enemies.pending_bounty).is_equal(
		StickerCatalog.GOLD_STAR_EVERY * 2 + StickerCatalog.GOLD_STAR_COINS
	)
	_take(StickerCatalog.Sticker.JAM_JAR)
	_take(StickerCatalog.Sticker.FIRECRACKER)
	var close: int = _bug(EnemyCatalog.Kind.BUNNY, Vector2(5.9, 5.5))
	_pop(6)
	assert_int(_sim.combat.puddles.count).is_equal(2)
	assert_bool(_sim.events.has_kind(TdEvents.Kind.BANG)).is_false()
	# The bang of pop 16 hurts the neighbour with the next tick, not inside the same hit.
	assert_float(_sim.enemies.hp[close]).is_equal(85.0)
	_sim.enemies.step()
	assert_bool(_sim.events.has_kind(TdEvents.Kind.BANG)).is_true()
	assert_float(_sim.enemies.hp[close]).is_less(85.0)


func test_pop_rules_forget_their_bangs_with_the_wave() -> void:
	var rules: TdPopRules = _sim.enemies.pops
	_take(StickerCatalog.Sticker.FIRECRACKER)
	_pop(StickerCatalog.FIRECRACKER_EVERY)
	rules.clear()
	rules.explode(_sim.enemies, _sim.events)
	assert_bool(_sim.events.has_kind(TdEvents.Kind.BANG)).is_false()


func test_guard_dog_throws_out_one_bug_per_wave_but_no_boss() -> void:
	_take(StickerCatalog.Sticker.GUARD_DOG)
	_sim.start_wave()
	assert_int(_sim.enemies.guard_left).is_equal(1)
	var goal: Vector2 = Vector2(_sim.grid.goal) + Vector2(0.5, 0.49)
	_bug(EnemyCatalog.Kind.QUEEN, goal)
	_sim.enemies.step()
	assert_int(_sim.enemies.pending_lives).is_equal(8)
	_bug(EnemyCatalog.Kind.ANT, goal)
	_bug(EnemyCatalog.Kind.ANT, goal)
	_sim.enemies.step()
	assert_int(_sim.enemies.pending_lives).is_equal(9)
	assert_bool(_sim.events.has_kind(TdEvents.Kind.GUARDED)).is_true()


func test_fly_paper_slows_flyers_and_lets_marbles_reach_them() -> void:
	assert_bool(_sim.combat.hits_flying(ToyCatalog.Toy.MARBLE)).is_false()
	_take(StickerCatalog.Sticker.FLY_PAPER)
	assert_bool(_sim.combat.hits_flying(ToyCatalog.Toy.MARBLE)).is_true()
	var wasp: int = _bug(EnemyCatalog.Kind.WASP, Vector2(5.5, 2.5))
	_sim.enemies.step()
	var moved: float = EnemyCatalog.SPEED[EnemyCatalog.Kind.WASP] * StickerCatalog.FLY_PAPER_KEEP
	assert_float(_sim.enemies.y[wasp] - 2.5).is_equal_approx(moved / 30.0, 0.0001)


func test_tape_and_marbles_widen_the_numbers() -> void:
	var mods: RunMods = RunMods.new()
	assert_float(mods.splash_mult()).is_equal(1.0)
	assert_float(mods.slow_time_mult()).is_equal(1.0)
	mods.apply(StickerCatalog.Sticker.BIG_MARBLES)
	mods.apply(StickerCatalog.Sticker.STICKY_TAPE)
	assert_float(mods.splash_mult()).is_equal(StickerCatalog.BIG_MARBLES_MULT)
	assert_float(mods.slow_time_mult()).is_equal(StickerCatalog.STICKY_TAPE_MULT)


func test_piggy_bank_and_treasure_map_pay_after_the_wave() -> void:
	_sim.lives = 9999
	_take(StickerCatalog.Sticker.PIGGY_BANK)
	_take(StickerCatalog.Sticker.TREASURE_MAP)
	_sim.start_wave()
	while _sim.phase == TdSim.Phase.WAVE:
		_sim.events.clear()
		_sim.step()
	var paid: int = 0
	for index: int in _sim.events.count():
		if _sim.events.kind_at(index) == TdEvents.Kind.WAVE_CLEARED:
			paid = int(_sim.events.value(index, 3))
	var path: int = _sim.grid.shortest_path()
	assert_int(paid).is_equal(WaveTable.clear_bonus(1) + StickerCatalog.PIGGY_BANK_MAX + path)


func test_puddles_slow_hurt_dry_up_and_make_room() -> void:
	var puddles: TdPuddles = TdPuddles.new()
	_sim.combat.stats.add_row(ToyCatalog.Toy.MARBLE)
	var ant: int = _bug(EnemyCatalog.Kind.BUNNY)
	puddles.add(5.5, 5.5, 1.0, 1.0, 5.0, 0)
	for tick: int in 29:
		puddles.step(_sim.enemies)
	assert_float(_sim.enemies.hp[ant]).is_equal(80.0)
	assert_int(_sim.enemies.slow_ticks[ant]).is_greater(0)
	assert_int(_sim.combat.stats.row_damage(0)).is_equal(5)
	puddles.step(_sim.enemies)
	assert_int(puddles.count).is_equal(0)
	for index: int in TdPuddles.CAPACITY + 3:
		puddles.add(float(index), 1.0, 1.0, 1.0 + float(index), 0.0, -1)
	assert_int(puddles.count).is_equal(TdPuddles.CAPACITY)
	assert_float(puddles.x[0]).is_equal(float(TdPuddles.CAPACITY))
	puddles.clear()
	assert_int(puddles.count).is_equal(0)
