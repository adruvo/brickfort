extends GdUnitTestSuite
## The first hour of a new player: HelpParcel (gifts after lost runs), RunReview (why a run
## was lost) and the way both travel through RunStart, TdSim and RunBook.

const BEDROOM: int = RoomCatalog.Room.BEDROOM


func after_test() -> void:
	RunRequest.reset()


func _lose(data: Dictionary, times: int) -> void:
	for index: int in times:
		MetaProgress.record_run(data, 8, false, 0, 100, BEDROOM, 0)


func _plain(key: String) -> String:
	return key


func test_every_lost_run_adds_a_gift_until_the_first_win() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(MetaProgress.parcel(data, BEDROOM)).is_equal(0)
	for gifts: int in range(1, HelpParcel.MAX + 2):
		_lose(data, 1)
		assert_int(MetaProgress.parcel(data, BEDROOM)).is_equal(mini(gifts, HelpParcel.MAX))
	assert_int(MetaProgress.parcel(data, RoomCatalog.Room.KITCHEN)).is_equal(0)
	for room: int in HelpParcel.PACKED:
		assert_int(MetaProgress.parcel(data, room)).is_equal(HelpParcel.PACKED[room])
	MetaProgress.set_help_off(data, true)
	assert_int(MetaProgress.parcel(data, BEDROOM)).is_equal(0)
	assert_int(MetaProgress.parcel_waiting(data, BEDROOM)).is_equal(HelpParcel.MAX)
	MetaProgress.set_help_off(data, false)
	MetaProgress.record_run(data, 20, true, 5, 2000, BEDROOM, 0)
	assert_int(MetaProgress.parcel(data, BEDROOM)).is_equal(0)
	# A lost run after the win brings nothing back.
	_lose(data, 2)
	assert_int(MetaProgress.parcel(data, BEDROOM)).is_equal(0)


func test_a_lost_daily_run_is_not_a_lost_try() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	MetaProgress.record_run(data, 8, false, 0, 100, BEDROOM, -1)
	assert_int(MetaProgress.room_losses(data, BEDROOM)).is_equal(0)


func test_gifts_arrive_in_the_run_and_survive_a_restart() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	var plain: TdSim = RunStart.create(data, true, 0, 5).sim
	assert_int(plain.plan.gifts).is_equal(0)
	_lose(data, HelpParcel.MAX)
	var start: RunStart = RunStart.create(data, true, 0, 5)
	assert_int(start.sim.coins).is_equal(plain.coins + HelpParcel.COINS)
	assert_int(start.sim.lives).is_equal(plain.lives + HelpParcel.LIVES)
	assert_int(start.sim.brick_picks).is_equal(plain.brick_picks + HelpParcel.BRICKS)
	assert_bool(start.sim.needs_sticker()).is_true()
	var loaded: TdSim = TdSim.from_dict(start.sim.to_dict())
	assert_int(loaded.plan.gifts).is_equal(HelpParcel.MAX)
	assert_int(loaded.coins).is_equal(start.sim.coins)
	assert_bool(loaded.needs_sticker()).is_true()


func test_the_parcel_has_a_line_for_every_size() -> void:
	assert_str(HelpParcel.line(0, _plain)).is_empty()
	assert_str(HelpParcel.line(2, _plain)).is_equal("GIFT_BRICK, GIFT_COINS")
	assert_str(HelpParcel.name_key(HelpParcel.MAX)).is_empty()
	for index: int in HelpParcel.MAX:
		var key: String = HelpParcel.name_key(index)
		assert_str(TranslationServer.translate(key)).is_not_equal(key)


func _lost_sim(wave: int) -> TdSim:
	var sim: TdSim = TdSim.new(3, RunSetup.everything())
	sim.wave = wave
	sim.coins = 0
	return sim


func test_review_names_the_culprit() -> void:
	var sim: TdSim = _lost_sim(3)
	sim.enemies.leaked[EnemyCatalog.Kind.ANT] = 20
	assert_int(RunReview.of(sim).reason).is_equal(RunReview.Reason.SHORT_PATH)
	sim.coins = RunReview.SPARE
	assert_int(RunReview.of(sim).reason).is_equal(RunReview.Reason.SPARE_COINS)
	sim.enemies.leaked[EnemyCatalog.Kind.WASP] = 15
	assert_int(RunReview.of(sim).reason).is_equal(RunReview.Reason.FLYERS)
	sim.enemies.leaked[EnemyCatalog.Kind.QUEEN] = 1
	assert_int(RunReview.of(sim).reason).is_equal(RunReview.Reason.BOSS)


func test_review_with_a_long_path_looks_at_toys_and_bugs() -> void:
	var sim: TdSim = _lost_sim(9)
	# Walls with one gap on changing sides: a long way.
	for row: int in [2, 5, 7, 9, 11]:
		var cells: Array[Vector2i] = []
		for x: int in range(1, TdGrid.WIDTH):
			cells.append(Vector2i(x if row % 4 == 1 else x - 1, row))
		sim.grid.place(cells, 0, 0, 0)
	assert_int(sim.path_now()).is_greater(30)
	sim.enemies.leaked[EnemyCatalog.Kind.BEETLE] = 9
	assert_int(RunReview.of(sim).reason).is_equal(RunReview.Reason.ARMOR)
	sim.enemies.leaked[EnemyCatalog.Kind.SPIDER] = 18
	sim.enemies.leaked[EnemyCatalog.Kind.BEETLE] = 2
	assert_int(RunReview.of(sim).reason).is_equal(RunReview.Reason.FAST)
	sim.enemies.leaked[EnemyCatalog.Kind.ANT] = 60
	assert_int(RunReview.of(sim).reason).is_equal(RunReview.Reason.SWARM)
	for y: int in [2, 5]:
		sim.coins = 100
		sim.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(3, y))
	sim.coins = 0
	assert_int(RunReview.of(sim).reason).is_equal(RunReview.Reason.FEW_UPGRADES)


func test_review_texts_and_the_list_of_bugs() -> void:
	var sim: TdSim = _lost_sim(5)
	assert_str(RunReview.of(sim).leak_line(_plain)).is_empty()
	sim.enemies.leaked[EnemyCatalog.Kind.ANT] = 3
	sim.enemies.leaked[EnemyCatalog.Kind.BEETLE] = 4
	var review: RunReview = RunReview.of(sim)
	assert_int(review.leaks[0].x).is_equal(EnemyCatalog.Kind.BEETLE)
	assert_str(review.advice(_plain)).is_equal(review.text_key())
	for reason: int in RunReview.Reason.size():
		review.reason = reason as RunReview.Reason
		assert_str(TranslationServer.translate(review.text_key())).is_not_equal(review.text_key())


func test_bugs_that_got_through_are_counted_and_saved() -> void:
	var sim: TdSim = TdSim.new(3)
	sim.start_wave()
	while sim.phase == TdSim.Phase.WAVE:
		sim.step()
	var came: int = WaveTable.summary_of(sim.plan.groups(1))[0].y
	assert_int(sim.enemies.leaked[EnemyCatalog.Kind.ANT]).is_equal(came)
	var loaded: TdSim = TdSim.from_dict(sim.to_dict())
	assert_int(loaded.enemies.leaked[EnemyCatalog.Kind.ANT]).is_equal(came)


func test_book_of_a_lost_run_has_a_review_and_the_next_gifts() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	var start: RunStart = RunStart.create(data, true, 0, 5)
	start.sim.phase = TdSim.Phase.LOST
	var book: RunBook = RunBook.finish(data, start, true, 0)
	assert_object(book.review).is_not_null()
	assert_int(book.gifts).is_equal(1)
	start = RunStart.create(data, true, 0, 5)
	assert_int(start.sim.plan.gifts).is_equal(1)
	start.sim.phase = TdSim.Phase.WON
	book = RunBook.finish(data, start, true, 0)
	assert_object(book.review).is_null()
	assert_int(book.gifts).is_equal(0)


func test_next_unlock_is_the_cheapest_one_left() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_str(MetaProgress.next_unlock(data, false)).is_equal("stud_coin")
	data["unlocked"] = ["stud_coin", "toy_robot", "stud_slow", "stickers_a"]
	assert_str(MetaProgress.next_unlock(data, false)).is_empty()
	assert_str(MetaProgress.next_unlock(data, true)).is_equal("bricks_fancy")
