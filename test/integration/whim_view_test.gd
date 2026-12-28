extends GdUnitTestSuite
## What the player sees of a whim: the thing on the rug, the sign over a toy, the badge, the words
## and the row on the page of a room.

const GAME: String = "res://src/game/game.tscn"
const WHIM: Dictionary = WhimCatalog.Whim


func before_test() -> void:
	DevTools.force_automated = true
	RunRequest.reset()
	RunRequest.all_toys = true
	Save.data = SaveMigrations.defaults()
	for room: int in RoomCatalog.COUNT:
		MetaProgress.record_run(Save.data, WaveTable.COUNT, true, 5, 10, room, 0)


func after_test() -> void:
	RunRequest.all_toys = false
	RunRequest.reset()
	DevTools.force_automated = false
	Save.data = SaveMigrations.defaults()


func _game(whims: Array[int]) -> Game:
	# They were met before: awake from the start.
	Save.data[WhimBook.MET] = [1, 2, 4, 8]
	RunRequest.whims = whims
	RunRequest.forced_seed = 12
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	return runner.scene()


func test_a_biscuit_lies_on_the_rug_and_the_badge_says_so() -> void:
	var game: Game = await _game([WHIM.BISCUIT])
	assert_bool(game.room.whims.visible).is_true()
	assert_bool(game.deed.badge.visible).is_true()
	assert_str(RunWords.twists(game.sim, tr)).contains(tr("WHIM_BISCUIT"))
	assert_bool(game.deed.warns()).is_false()
	game.start_wave()
	game.fast_forward(900)
	assert_int(game.sim.grid.plate).is_greater_equal(0)


func test_a_toy_that_drowses_has_a_moon() -> void:
	var game: Game = await _game([WHIM.MOONLIGHT, WHIM.QUARREL])
	var tower: TdTower = TdTower.new()
	tower.toy = ToyCatalog.Toy.SOLDIER
	tower.cell = Vector2i(4, 4)
	tower.off = true
	game.sim.combat.towers.append(tower)
	game.sim.grid.brick[TdGrid.index_of(tower.cell)] = WhimCatalog.PALE_BRICKS[0] + 1
	game.room.whims.sync(game.sim)
	assert_int(game.room.whims.signs.visible_instance_count).is_equal(1)
	assert_str(game.hud.tower.stats_text(game.sim, tower)).is_equal(tr("HUD_DROWSY"))
	game.sim.combat.towers.clear()


func test_the_scent_is_drawn_where_it_is() -> void:
	var game: Game = await _game([WHIM.SCENT])
	TdWhims.put_scent(game.sim.grid, [40, 41, 52])
	game.room.whims.sync(game.sim)
	assert_int(game.room.whims.stains.visible_instance_count).is_equal(3)


func test_a_run_without_a_whim_shows_nothing_of_it() -> void:
	var game: Game = await _game([])
	assert_bool(game.room.whims.visible).is_false()
	assert_bool(game.deed.badge.visible).is_false()


func test_the_house_stirs_and_then_the_whim_wakes() -> void:
	var game: Game = await _game([WHIM.QUARREL, WHIM.MOONLIGHT])
	var wakes: int = game.sim.plan.wakes
	assert_int(wakes).is_equal(WhimCatalog.WAKES)
	assert_str(RunWords.twists(game.sim, tr)).not_contains(tr("WHIM_MOONLIGHT"))
	game.sim.wave = wakes - WhimCatalog.NOTICE
	WhimPlay.after_wave(game)
	assert_str(game.hud.board.news()).contains(tr("WHIM_MOONLIGHT_TEXT"))
	assert_str(RunWords.twists(game.sim, tr)).contains(tr("WHIM_MOONLIGHT"))
	game.sim.wave = wakes
	WhimPlay.after_wave(game)
	assert_object(game.hud.get_node_or_null(^"MomentCard")).is_not_null()


func test_the_row_takes_a_promise_or_up_to_two_whims() -> void:
	var row: DeedRow = auto_free(DeedRow.new())
	add_child(row)
	var bedroom: int = RoomCatalog.Room.BEDROOM
	Save.data.erase(WhimBook.MET)
	row.refresh(Save.data, bedroom, true, true)
	assert_bool(row.whim_place(WHIM.SCENT).visible).is_false()
	Save.data[WhimBook.MET] = [1, 2, 4, 8]
	row.refresh(Save.data, bedroom, true, true)
	row.place_of(0).pressed.emit()
	for whim: int in [WHIM.BISCUIT, WHIM.MOONLIGHT, WHIM.SCENT]:
		assert_bool(row.whim_place(whim).visible).is_true()
		row.whim_place(whim).pressed.emit()
	assert_int(row.deed).is_equal(DeedCatalog.NONE)
	assert_array(row.whims).is_equal([WHIM.MOONLIGHT, WHIM.SCENT])
	row.place_of(0).pressed.emit()
	assert_array(row.whims).is_empty()
	row.whim_place(WHIM.BISCUIT).pressed.emit()
	row.refresh(Save.data, RoomCatalog.Room.GARDEN, true, true)
	assert_array(row.whims).is_empty()


func test_every_whim_has_its_own_drawing_and_model() -> void:
	var page: Control = auto_free(Control.new())
	page.draw.connect(
		func() -> void:
			for whim: int in WhimCatalog.COUNT:
				WhimGlyph.paint(page, whim, Vector2(50.0, 50.0), 30.0, Color.WHITE)
	)
	add_child(page)
	await get_tree().process_frame
	assert_int(WhimLayer.biscuit().get_surface_count()).is_equal(1)
