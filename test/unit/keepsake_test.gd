extends GdUnitTestSuite
## The keepsakes a run is started with: KeepsakeCatalog.


func _sim(run_seed: int, keepsake: int = KeepsakeCatalog.NONE) -> TdSim:
	var setup: RunSetup = RunSetup.everything()
	setup.keepsake = keepsake
	return TdSim.new(run_seed, setup)


func _clear(sim: TdSim) -> void:
	sim.brick_picks = 0
	assert_bool(sim.start_wave()).is_true()
	sim.queue.fill([], TdSim.TICKS_PER_SECOND)
	sim.step()
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)


func test_list_bucket_and_marble_bend_the_run() -> void:
	var usual: TdSim = _sim(7)
	var list: TdSim = _sim(7, KeepsakeCatalog.Keepsake.LIST)
	assert_int(list.toy_price(ToyCatalog.Toy.SOLDIER)).is_less(
		usual.toy_price(ToyCatalog.Toy.SOLDIER)
	)
	var bucket: TdSim = _sim(7, KeepsakeCatalog.Keepsake.BUCKET)
	_clear(bucket)
	_clear(usual)
	assert_int(bucket.brick_picks).is_equal(usual.brick_picks + 1)
	assert_int(bucket.coins).is_less(usual.coins)
	var marble: TdSim = _sim(7, KeepsakeCatalog.Keepsake.MARBLE)
	marble.coins = 9999
	for x: int in 3:
		marble.grid.place([Vector2i(x + 1, 3)], 0, 0, BrickCatalog.Stud.NONE)
	assert_bool(marble.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(1, 3))).is_true()
	assert_bool(marble.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(2, 3))).is_true()
	assert_bool(marble.can_afford(ToyCatalog.Toy.SOLDIER)).is_false()
	assert_bool(marble.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(3, 3))).is_false()
	assert_bool(marble.buy_toy(ToyCatalog.Toy.WATER, Vector2i(3, 3))).is_true()


func test_the_photograph_gives_two_stickers_and_few_lives() -> void:
	var sim: TdSim = _sim(7, KeepsakeCatalog.Keepsake.PHOTO)
	assert_int(sim.lives).is_equal(KeepsakeCatalog.PHOTO_LIVES)
	sim.sticker_offer = [0, 1, 2]
	assert_bool(sim.choose_sticker(1)).is_true()
	assert_bool(sim.needs_sticker()).is_true()
	assert_array(sim.sticker_offer).is_equal([0, 2])
	assert_bool(sim.choose_sticker(0)).is_true()
	assert_bool(sim.needs_sticker()).is_false()


func test_the_second_win_gives_the_keepsakes_and_a_win_with_it_a_star() -> void:
	var data: Dictionary = {}
	assert_bool(KeepsakeCatalog.is_open(data, KeepsakeCatalog.Keepsake.LIST)).is_false()
	MetaProgress.record_run(data, WaveTable.COUNT, true, 9, 100, RoomCatalog.Room.KITCHEN)
	assert_bool(KeepsakeCatalog.is_open(data, KeepsakeCatalog.Keepsake.LIST)).is_false()
	MetaProgress.record_run(data, WaveTable.COUNT, true, 9, 100, RoomCatalog.Room.BEDROOM)
	assert_bool(KeepsakeCatalog.is_open(data, KeepsakeCatalog.Keepsake.LIST)).is_true()
	var room: int = RoomCatalog.Room.KITCHEN
	MetaProgress.mark_keepsake(data, room, KeepsakeCatalog.Keepsake.LIST)
	# Later runs keep the mark.
	MetaProgress.record_run(data, 3, false, 0, 10, room)
	assert_bool(MetaProgress.keepsake_mark(data, room, KeepsakeCatalog.Keepsake.LIST)).is_true()
	assert_bool(MetaProgress.keepsake_mark(data, room, KeepsakeCatalog.Keepsake.KEY)).is_false()


func test_every_keepsake_has_words() -> void:
	for keepsake: int in range(KeepsakeCatalog.NONE, KeepsakeCatalog.COUNT):
		for key: String in [KeepsakeCatalog.name_key(keepsake), KeepsakeCatalog.text_key(keepsake)]:
			assert_str(tr(key)).is_not_equal(key)
