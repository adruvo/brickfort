extends GdUnitTestSuite
## The dares before a wave and the keepsakes of a run: TdDares, DareCatalog, KeepsakeCatalog.


func _sim(run_seed: int, dares: bool = true, keepsake: int = KeepsakeCatalog.NONE) -> TdSim:
	var setup: RunSetup = RunSetup.everything()
	setup.dares = dares
	setup.keepsake = keepsake
	return TdSim.new(run_seed, setup)


## A sim before a wave whose dare fits.
func _with(dare: int, gift: int, keepsake: int = KeepsakeCatalog.NONE) -> TdSim:
	for run_seed: int in range(1, 400):
		for wave: int in range(DareCatalog.FIRST_WAVE, 10):
			var plan: WavePlan = WavePlan.create(RoomCatalog.Room.BEDROOM, 0)
			if DareCatalog.of_wave(plan, run_seed, wave) == Vector2i(dare, gift):
				var sim: TdSim = _sim(run_seed, true, keepsake)
				sim.wave = wave
				sim.dares.deal(sim)
				return sim
	return null


func _clear(sim: TdSim, clean: bool) -> void:
	sim.brick_picks = 0
	assert_bool(sim.start_wave()).is_true()
	sim.queue.fill([], TdSim.TICKS_PER_SECOND)
	if not clean:
		sim.enemies.pending_lives = 1
	sim.step()
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)


func test_a_run_without_dares_is_offered_none() -> void:
	var sim: TdSim = _sim(5, false)
	sim.wave = 6
	sim.dares.deal(sim)
	assert_int(sim.dares.offer).is_equal(DareCatalog.NONE)
	assert_bool(sim.dares.take(sim, true)).is_false()


func test_the_same_run_has_the_same_dares_and_none_before_a_boss() -> void:
	var plan: WavePlan = WavePlan.create(RoomCatalog.Room.BEDROOM, 0)
	var seen: Dictionary[int, bool] = {}
	var gifts: Dictionary[int, bool] = {}
	for run_seed: int in range(1, 40):
		for wave: int in range(1, WaveTable.COUNT + 1):
			var dealt: Vector2i = DareCatalog.of_wave(plan, run_seed, wave)
			assert_that(DareCatalog.of_wave(plan, run_seed, wave)).is_equal(dealt)
			if wave < DareCatalog.FIRST_WAVE or wave == WaveTable.COUNT:
				assert_int(dealt.x).is_equal(DareCatalog.NONE)
			elif DareCatalog.is_valid(dealt.x):
				seen[dealt.x] = true
				gifts[dealt.y] = true
	assert_int(seen.size()).is_equal(DareCatalog.COUNT)
	assert_int(gifts.size()).is_equal(DareCatalog.GIFT_IDS.size())


func test_a_dare_changes_the_wave_only_while_it_is_taken() -> void:
	var sim: TdSim = _with(DareCatalog.Dare.CROWD, DareCatalog.Gift.COINS)
	var usual: int = sim.plan.enemy_count(sim.wave)
	assert_bool(sim.dares.take(sim, true)).is_true()
	assert_int(sim.plan.enemy_count(sim.wave)).is_greater(usual)
	assert_bool(sim.dares.take(sim, false)).is_true()
	assert_int(sim.plan.enemy_count(sim.wave)).is_equal(usual)
	sim = _with(DareCatalog.Dare.HURRY, DareCatalog.Gift.BRICK)
	sim.dares.take(sim, true)
	assert_float(sim.plan.speed_scale(sim.wave)).is_equal_approx(DareCatalog.HURRY_SPEED, 0.001)
	sim = _with(DareCatalog.Dare.SHELLS, DareCatalog.Gift.LIVES)
	var health: float = sim.plan.hp_scale(sim.wave)
	sim.dares.take(sim, true)
	assert_float(sim.plan.hp_scale(sim.wave)).is_equal_approx(health * DareCatalog.SHELLS_HP, 0.001)
	sim = _with(DareCatalog.Dare.CHAMPIONS, DareCatalog.Gift.COINS)
	sim.dares.take(sim, true)
	assert_int(sim.plan.champion_every()).is_equal(DareCatalog.CHAMPION_EVERY)
	sim = _with(DareCatalog.Dare.HANDS_OFF, DareCatalog.Gift.COINS)
	sim.dares.take(sim, true)
	assert_bool(TdFlick.allowed(sim.plan)).is_false()
	sim = _with(DareCatalog.Dare.SHORT_ARMS, DareCatalog.Gift.LIVES)
	sim.dares.take(sim, true)
	assert_float(sim.mods.dared_reach).is_less(0.0)
	_clear(sim, true)
	assert_float(sim.mods.dared_reach).is_equal(0.0)


func test_a_kept_dare_pays_and_a_leak_loses_it() -> void:
	var plain: TdSim = _with(DareCatalog.Dare.HURRY, DareCatalog.Gift.COINS)
	_clear(plain, true)
	assert_int(plain.dares.paid.x).is_equal(DareCatalog.NONE)
	var kept: TdSim = _with(DareCatalog.Dare.HURRY, DareCatalog.Gift.COINS)
	kept.dares.take(kept, true)
	var gift: int = kept.dares.amount(kept)
	_clear(kept, true)
	assert_int(kept.coins - plain.coins).is_equal(gift)
	assert_int(kept.dares.kept).is_equal(1)
	assert_int(kept.plan.dare).is_equal(DareCatalog.NONE)
	var lost: TdSim = _with(DareCatalog.Dare.HURRY, DareCatalog.Gift.COINS)
	lost.dares.take(lost, true)
	var stake: int = int(lost.plan.clear_bonus(lost.wave))
	_clear(lost, false)
	# Somebody who dares and fails gets nothing for the wave.
	assert_int(stake).is_greater(0)
	assert_int(lost.coins).is_equal(plain.coins - stake)
	assert_that(lost.dares.paid).is_equal(
		Vector3i(DareCatalog.Dare.HURRY, DareCatalog.Gift.COINS, 0)
	)
	var brick: TdSim = _with(DareCatalog.Dare.HURRY, DareCatalog.Gift.BRICK)
	brick.dares.take(brick, true)
	var bricks: int = brick.dares.amount(brick)
	_clear(brick, true)
	assert_int(brick.brick_picks).is_equal(1 + bricks)
	var sticker: TdSim = _with(DareCatalog.Dare.HURRY, DareCatalog.Gift.STICKER)
	sticker.dares.take(sticker, true)
	_clear(sticker, true)
	assert_bool(sticker.needs_sticker()).is_true()


func test_hands_off_sends_the_best_toys_to_rest_for_one_wave() -> void:
	var sim: TdSim = _with(DareCatalog.Dare.HANDS_OFF, DareCatalog.Gift.COINS)
	sim.brick_picks = 0
	for index: int in 6:
		var cell: Vector2i = Vector2i(index + 1, 3)
		sim.grid.place([cell], 0, 0, BrickCatalog.Stud.NONE)
		var tower: TdTower = TdTower.new()
		tower.cell = cell
		sim.combat.add(tower)
		sim.combat.stats.pops[tower.row] = index
	assert_int(_resting(sim)).is_equal(0)
	sim.dares.take(sim, true)
	assert_int(_resting(sim)).is_equal(DareCatalog.resting(6))
	assert_int(sim.dares.number(sim)).is_equal(DareCatalog.resting(6))
	assert_bool(sim.combat.towers[5].resting).is_true()
	assert_bool(sim.combat.towers[0].resting).is_false()
	sim.dares.take(sim, false)
	assert_int(_resting(sim)).is_equal(0)
	sim.dares.take(sim, true)
	_clear(sim, true)
	assert_int(_resting(sim)).is_equal(0)


func _resting(sim: TdSim) -> int:
	var count: int = 0
	for tower: TdTower in sim.combat.towers:
		count += int(tower.resting)
	return count


func test_a_taken_dare_and_a_keepsake_survive_saving() -> void:
	var sim: TdSim = _with(
		DareCatalog.Dare.CROWD, DareCatalog.Gift.COINS, KeepsakeCatalog.Keepsake.KEY
	)
	sim.dares.take(sim, true)
	sim.dares.kept = 3
	var text: String = JSON.stringify(sim.to_dict())
	var data: Dictionary = JSON.parse_string(text)
	var back: TdSim = TdSim.from_dict(data)
	assert_int(back.dares.offer).is_equal(sim.dares.offer)
	assert_bool(back.dares.taken).is_true()
	assert_int(back.dares.kept).is_equal(3)
	assert_int(back.setup.keepsake).is_equal(KeepsakeCatalog.Keepsake.KEY)
	assert_int(back.plan.enemy_count(back.wave)).is_equal(sim.plan.enemy_count(sim.wave))
	# A save from before the dares has none.
	var setup: Dictionary = data["setup"]
	setup.erase("dares")
	setup.erase("keepsake")
	data.erase("dares")
	back = TdSim.from_dict(data)
	assert_int(back.dares.offer).is_equal(DareCatalog.NONE)
	assert_int(back.setup.keepsake).is_equal(KeepsakeCatalog.NONE)


func test_the_key_doubles_dares_and_asks_for_coins() -> void:
	var usual: TdSim = _with(DareCatalog.Dare.HURRY, DareCatalog.Gift.COINS)
	var keyed: TdSim = _with(
		DareCatalog.Dare.HURRY, DareCatalog.Gift.COINS, KeepsakeCatalog.Keepsake.KEY
	)
	assert_int(keyed.dares.amount(keyed)).is_equal(usual.dares.amount(usual) * 2)
	assert_int(usual.dares.fee(usual)).is_equal(0)
	assert_int(keyed.dares.fee(keyed)).is_equal(KeepsakeCatalog.KEY_FEE)
	keyed.dares.take(keyed, true)
	assert_int(keyed.dares.fee(keyed)).is_equal(0)


func test_list_bucket_and_marble_bend_the_run() -> void:
	var usual: TdSim = _sim(7, false)
	var list: TdSim = _sim(7, false, KeepsakeCatalog.Keepsake.LIST)
	assert_int(list.toy_price(ToyCatalog.Toy.SOLDIER)).is_less(
		usual.toy_price(ToyCatalog.Toy.SOLDIER)
	)
	var bucket: TdSim = _sim(7, false, KeepsakeCatalog.Keepsake.BUCKET)
	_clear(bucket, true)
	_clear(usual, true)
	assert_int(bucket.brick_picks).is_equal(usual.brick_picks + 1)
	assert_int(bucket.coins).is_less(usual.coins)
	var marble: TdSim = _sim(7, false, KeepsakeCatalog.Keepsake.MARBLE)
	marble.coins = 9999
	for x: int in 3:
		marble.grid.place([Vector2i(x + 1, 3)], 0, 0, BrickCatalog.Stud.NONE)
	assert_bool(marble.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(1, 3))).is_true()
	assert_bool(marble.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(2, 3))).is_true()
	assert_bool(marble.can_afford(ToyCatalog.Toy.SOLDIER)).is_false()
	assert_bool(marble.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(3, 3))).is_false()
	assert_bool(marble.buy_toy(ToyCatalog.Toy.WATER, Vector2i(3, 3))).is_true()


func test_the_photograph_gives_two_stickers_and_few_lives() -> void:
	var sim: TdSim = _sim(7, false, KeepsakeCatalog.Keepsake.PHOTO)
	assert_int(sim.lives).is_equal(KeepsakeCatalog.PHOTO_LIVES)
	sim.sticker_offer = [0, 1, 2]
	assert_bool(sim.choose_sticker(1)).is_true()
	assert_bool(sim.needs_sticker()).is_true()
	assert_array(sim.sticker_offer).is_equal([0, 2])
	assert_bool(sim.choose_sticker(0)).is_true()
	assert_bool(sim.needs_sticker()).is_false()


func test_the_first_win_in_a_room_gives_its_keepsake_and_a_win_with_it_a_star() -> void:
	var data: Dictionary = {}
	assert_bool(KeepsakeCatalog.is_open(data, KeepsakeCatalog.Keepsake.LIST)).is_false()
	MetaProgress.record_run(data, WaveTable.COUNT, true, 9, 100, RoomCatalog.Room.KITCHEN)
	assert_bool(KeepsakeCatalog.is_open(data, KeepsakeCatalog.Keepsake.LIST)).is_true()
	var room: int = RoomCatalog.Room.KITCHEN
	MetaProgress.mark_keepsake(data, room, KeepsakeCatalog.Keepsake.LIST)
	# Later runs keep the mark.
	MetaProgress.record_run(data, 3, false, 0, 10, room)
	assert_bool(MetaProgress.keepsake_mark(data, room, KeepsakeCatalog.Keepsake.LIST)).is_true()
	assert_bool(MetaProgress.keepsake_mark(data, room, KeepsakeCatalog.Keepsake.KEY)).is_false()


func test_every_dare_gift_and_keepsake_has_words() -> void:
	var keys: PackedStringArray = PackedStringArray()
	for dare: int in DareCatalog.COUNT:
		keys.append(DareCatalog.text_key(dare))
	for gift: int in DareCatalog.GIFT_IDS.size():
		keys.append(DareCatalog.gift_key(gift))
	for keepsake: int in range(KeepsakeCatalog.NONE, KeepsakeCatalog.COUNT):
		keys.append(KeepsakeCatalog.name_key(keepsake))
		keys.append(KeepsakeCatalog.text_key(keepsake))
	for key: String in keys:
		assert_str(tr(key)).is_not_equal(key)
