extends GdUnitTestSuite
## Runs the real game scene: building with keyboard and pointer actions, toys, waves,
## stickers, pause, the end of a run, saving and continuing, the daily run.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("game_flow")
	DevTools.force_automated = true


func before_test() -> void:
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	Settings.set_reduced_motion(true)
	var save_path: String = _dir.path_join("save.json")
	for path: String in [save_path, save_path + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	Save.use_path(save_path)
	Save.data = SaveMigrations.defaults()
	RunRequest.reset()
	RunRequest.forced_seed = 1003
	Game.chosen_speed = 1


func after_test() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	RunRequest.reset()


func after() -> void:
	DevTools.force_automated = false
	Settings.set_reduced_motion(false)
	Save.data = SaveMigrations.defaults()


func _key(runner: GdUnitSceneRunner, key: Key) -> void:
	runner.simulate_key_pressed(key)
	await runner.await_input_processed()
	await runner.simulate_frames(2)


func _start(mode: RunRequest.Mode = RunRequest.Mode.NEW) -> GdUnitSceneRunner:
	RunRequest.mode = mode
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	return runner


func _game(runner: GdUnitSceneRunner) -> Game:
	var game: Game = runner.scene()
	return game


## Places the first offered piece somewhere valid through the build controller.
func _place_any(game: Game) -> bool:
	game.build.pick_piece(0)
	for y: int in range(3, 12):
		for x: int in range(1, 10):
			game.build.move_piece_to(Vector2i(x, y))
			if game.build.confirm_piece():
				return true
	game.build.cancel()
	return false


func _first_free_brick(game: Game) -> Vector2i:
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		if game.sim.grid.brick[index] != 0 and game.sim.combat.tower_at(cell) == null:
			return cell
	return Vector2i(-1, -1)


func test_new_run_starts_building_with_offers_and_a_tip() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.BUILD)
	assert_int(game.sim.run_seed).is_equal(1003)
	assert_bool(game.hud.cards[0].is_visible_in_tree()).is_true()
	assert_str(game.hud.tip_key()).is_equal("TIP_BRICK")
	assert_object(get_viewport().gui_get_focus_owner()).is_same(game.hud.cards[0])
	assert_bool(MetaProgress.has_saved_run(Save.data)).is_true()


func test_keyboard_picks_moves_turns_and_places_a_brick() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	await _key(runner, KEY_ENTER)
	assert_int(game.build.mode).is_equal(BuildInput.Mode.PIECE)
	assert_str(game.hud.tip_key()).is_equal("TIP_PLACE")
	var before: Vector2i = game.build.origin
	await _key(runner, KEY_DOWN)
	await _key(runner, KEY_RIGHT)
	assert_that(game.build.origin).is_not_equal(before)
	await _key(runner, KEY_SHIFT)
	assert_int(game.build.rotation).is_equal(1)
	await _key(runner, KEY_ENTER)
	assert_int(game.build.mode).is_equal(BuildInput.Mode.IDLE)
	assert_int(game.sim.grid.brick_count()).is_greater(0)
	assert_int(game.sim.brick_picks).is_equal(TdSim.START_BRICK_PICKS - 1)
	assert_bool(MetaProgress.hint_seen(Save.data, "brick")).is_true()
	assert_str(game.hud.tip_key()).is_equal("TIP_TOY")


func test_escape_puts_the_held_piece_back() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	await _key(runner, KEY_ENTER)
	await _key(runner, KEY_ESCAPE)
	assert_int(game.build.mode).is_equal(BuildInput.Mode.IDLE)
	assert_bool(game.is_pause_open()).is_false()
	assert_int(game.sim.grid.brick_count()).is_equal(0)
	assert_int(game.sim.brick_picks).is_equal(TdSim.START_BRICK_PICKS)


func test_a_piece_on_the_toy_box_is_refused_with_a_reason() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.build.pick_piece(0)
	game.build.move_piece_to(TdGrid.GOAL)
	assert_bool(game.hud.confirm_button.disabled).is_true()
	assert_bool(game.hud.status_bad).is_true()
	assert_bool(game.build.confirm_piece()).is_false()
	assert_int(game.sim.grid.brick_count()).is_equal(0)
	game.build.move_piece_to(Vector2i(5, 6))
	assert_bool(game.hud.status_bad).is_false()
	assert_str(game.hud.status_text).contains("->")


func test_skip_gives_coins_and_uses_the_pick() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.skip_button.pressed.emit()
	await runner.simulate_frames(2)
	assert_int(game.sim.coins).is_equal(TdSim.START_COINS + TdSim.SKIP_COINS)
	assert_int(game.sim.brick_picks).is_equal(TdSim.START_BRICK_PICKS - 1)


func test_undo_button_takes_the_last_brick_back() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_bool(game.hud.undo_button.visible).is_false()
	assert_bool(_place_any(game)).is_true()
	assert_bool(game.hud.undo_button.visible).is_true()
	game.hud.undo_button.pressed.emit()
	assert_int(game.sim.grid.brick_count()).is_equal(0)
	assert_int(game.sim.brick_picks).is_equal(TdSim.START_BRICK_PICKS)
	assert_bool(game.hud.undo_button.visible).is_false()


func test_wave_strip_shows_bugs_and_stickers() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_int(game.hud.strip.kind_count()).is_equal(1)
	assert_int(game.hud.strip.sticker_count()).is_equal(0)
	game.sim.wave = 10
	game.sim.stickers.append(StickerCatalog.Sticker.GLITTER)
	game.build.update_view()
	assert_int(game.hud.strip.kind_count()).is_equal(3)
	assert_int(game.hud.strip.sticker_count()).is_equal(1)
	# Wave 9 brings the first wasps: they are introduced in the bubble.
	game.sim.wave = 9
	game.start_wave()
	assert_str(game.hud.tip_key()).contains("Wasps")


func test_toy_is_bought_on_a_brick_upgraded_and_sold() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_bool(_place_any(game)).is_true()
	game.hud.toy_buttons[ToyCatalog.Toy.SOLDIER].pressed.emit()
	assert_int(game.build.mode).is_equal(BuildInput.Mode.TOY)
	game.build.tap_cell(Vector2i(0, 0))
	assert_int(game.sim.combat.towers.size()).is_equal(0)
	assert_bool(game.hud.status_bad).is_true()
	var cell: Vector2i = _first_free_brick(game)
	game.build.tap_cell(cell)
	assert_int(game.sim.combat.towers.size()).is_equal(1)
	assert_int(game.sim.coins).is_equal(TdSim.START_COINS - ToyCatalog.cost(ToyCatalog.Toy.SOLDIER))
	await runner.simulate_frames(2)
	assert_int(game.room.toys.toy_count()).is_equal(1)
	game.build.cancel()
	game.build.tap_cell(cell)
	assert_object(game.build.selected).is_not_null()
	assert_bool(game.hud.upgrade_button.is_visible_in_tree()).is_true()
	game.hud.upgrade_button.pressed.emit()
	assert_int(game.sim.combat.towers[0].level).is_equal(1)
	game.hud.sell_button.pressed.emit()
	assert_int(game.sim.combat.towers.size()).is_equal(0)
	assert_object(game.build.selected).is_null()
	assert_int(game.sim.coins).is_equal(TdSim.START_COINS)


func test_locked_toy_cannot_be_armed() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_bool(game.hud.toy_buttons[ToyCatalog.Toy.PLANE].disabled).is_true()
	game.build.arm_toy(ToyCatalog.Toy.PLANE)
	assert_int(game.build.mode).is_equal(BuildInput.Mode.IDLE)


func test_gamepad_cursor_selects_a_toy_on_the_rug() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_bool(_place_any(game)).is_true()
	var cell: Vector2i = _first_free_brick(game)
	assert_bool(game.sim.buy_toy(ToyCatalog.Toy.SOLDIER, cell)).is_true()
	game.build.changed.emit()
	game.hud.layout(true)
	await _key(runner, KEY_SHIFT)
	assert_int(game.build.mode).is_equal(BuildInput.Mode.CURSOR)
	game.build.cursor = cell + Vector2i(0, 1)
	await _key(runner, KEY_UP)
	assert_that(game.build.cursor).is_equal(cell)
	await _key(runner, KEY_ENTER)
	assert_object(game.build.selected).is_not_null()
	assert_int(game.build.mode).is_equal(BuildInput.Mode.IDLE)


func test_start_button_runs_a_wave_and_pays_for_clearing_it() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.bot = TdBot.new(80, true)
	await runner.simulate_frames(2)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.WAVE)
	assert_bool(game.hud.start_button.disabled).is_true()
	game.bot = null
	var ticks: int = game.sim.ticks
	await runner.simulate_frames(10)
	assert_int(game.sim.ticks).is_greater(ticks)
	game.fast_forward(4000)
	await runner.simulate_frames(3)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.BUILD)
	assert_int(game.sim.wave).is_equal(2)
	assert_bool(MetaProgress.hint_seen(Save.data, "start")).is_true()
	var saved: TdSim = TdSim.from_dict(
		SimJson.dict_of(MetaProgress.saved_run(Save.data).get("sim"))
	)
	assert_int(saved.wave).is_equal(2)
	assert_int(saved.grid.brick_count()).is_equal(game.sim.grid.brick_count())


func test_speed_button_toggles_between_one_and_two() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.speed_button.pressed.emit()
	assert_int(Game.chosen_speed).is_equal(2)
	assert_str(game.hud.speed_button.text).is_equal("2x")
	game.hud.speed_button.pressed.emit()
	assert_int(Game.chosen_speed).is_equal(1)


func test_sticker_choice_comes_after_wave_two_and_applies() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.bot = TdBot.new(80, true)
	await runner.simulate_frames(2)
	game.fast_forward(4000)
	await runner.simulate_frames(3)
	game.bot = null
	assert_int(game.sim.wave).is_equal(2)
	game.start_wave()
	game.fast_forward(4000)
	await runner.simulate_frames(4)
	var picker: StickerPicker = game.sticker_picker()
	assert_object(picker).is_not_null()
	assert_bool(game.hud.start_button.disabled).is_true()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(picker.button(0))
	await _key(runner, KEY_DOWN)
	await _key(runner, KEY_ENTER)
	await runner.simulate_frames(3)
	assert_object(game.sticker_picker()).is_null()
	assert_int(game.sim.stickers.size()).is_equal(1)
	assert_bool(game.sim.needs_sticker()).is_false()


func test_pause_key_opens_menu_pauses_tree_and_escape_resumes() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	await _key(runner, KEY_ESCAPE)
	var menu: PauseMenu = runner.find_child("PauseMenu")
	assert_object(menu).is_not_null()
	assert_bool(get_tree().paused).is_true()
	assert_bool(game.build.blocked).is_true()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(menu.resume_button())
	await _key(runner, KEY_ESCAPE)
	await runner.simulate_frames(3)
	assert_bool(get_tree().paused).is_false()
	assert_bool(game.build.blocked).is_false()
	assert_object(runner.find_child("PauseMenu", true, false)).is_null()


func test_leaving_the_app_opens_a_visible_pause_menu_and_back_closes_it() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	DevTools.force_automated = false
	# The way the engine sends it: to the whole tree, which is locked meanwhile.
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_PAUSED)
	await runner.simulate_frames(4)
	DevTools.force_automated = true
	assert_bool(game.is_pause_open()).is_true()
	assert_bool(game.get_node("PauseMenu").is_inside_tree()).is_true()
	Mobile.press_back()
	await runner.simulate_frames(2)
	assert_bool(game.is_pause_open()).is_false()
	assert_bool(get_tree().paused).is_false()
	Mobile.press_back()
	await runner.simulate_frames(2)
	assert_bool(game.is_pause_open()).is_true()


func test_sim_does_not_advance_while_paused() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.start_wave()
	await runner.simulate_frames(5)
	game.hud.pause_button.pressed.emit()
	await runner.simulate_frames(2)
	var ticks: int = game.sim.ticks
	await runner.simulate_frames(10)
	assert_int(game.sim.ticks).is_equal(ticks)
	await _key(runner, KEY_ENTER)
	await runner.simulate_frames(6)
	assert_bool(get_tree().paused).is_false()
	assert_int(game.sim.ticks).is_greater(ticks)


func test_lost_run_shows_results_books_stars_and_clears_the_save() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.sim.lives = 1
	game.start_wave()
	game.fast_forward(4000)
	await runner.simulate_frames(4)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.LOST)
	var results: ResultsScreen = game.results()
	assert_object(results).is_not_null()
	assert_bool(results.won).is_false()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(results.again_button())
	assert_bool(MetaProgress.has_saved_run(Save.data)).is_false()
	assert_int(SaveProfile.runs(Save.data)).is_equal(1)
	assert_int(Platform.backend.get_stat_int(GameConfig.STAT_RUNS)).is_greater(0)
	# The pause menu stays closed over the results.
	await _key(runner, KEY_ESCAPE)
	assert_bool(game.is_pause_open()).is_false()


func test_won_run_gives_stars_and_the_first_win() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.sim.wave = WaveTable.COUNT
	game.sim.lives = 5000
	game.start_wave()
	game.fast_forward(40000)
	await runner.simulate_frames(4)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.WON)
	assert_bool(game.results().won).is_true()
	assert_int(MetaProgress.wins(Save.data)).is_equal(1)
	assert_int(MetaProgress.stars(Save.data)).is_greater_equal(MetaProgress.WIN_STARS)
	(
		assert_bool(Platform.backend.is_achievement_unlocked(GameConfig.ACHIEVEMENT_FIRST_WIN))
		. is_true()
	)


func test_continue_restores_bricks_toys_wave_and_coins() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_bool(_place_any(game)).is_true()
	game.build.arm_toy(ToyCatalog.Toy.WATER)
	game.build.tap_cell(_first_free_brick(game))
	var bricks: int = game.sim.grid.brick_count()
	var coins: int = game.sim.coins
	# What a restart of the app sees: the save file, not the memory.
	Save.load_game()
	var again: GdUnitSceneRunner = await _start(RunRequest.Mode.CONTINUE)
	var resumed: Game = _game(again)
	assert_int(resumed.sim.run_seed).is_equal(1003)
	assert_int(resumed.sim.grid.brick_count()).is_equal(bricks)
	assert_int(resumed.sim.combat.towers.size()).is_equal(1)
	assert_int(resumed.sim.combat.towers[0].toy).is_equal(ToyCatalog.Toy.WATER)
	assert_int(resumed.sim.coins).is_equal(coins)
	assert_int(resumed.room.toys.toy_count()).is_equal(1)


func test_continue_without_a_save_starts_a_new_run() -> void:
	var runner: GdUnitSceneRunner = await _start(RunRequest.Mode.CONTINUE)
	var game: Game = _game(runner)
	assert_int(game.sim.wave).is_equal(1)
	assert_int(game.sim.grid.brick_count()).is_equal(0)


func test_daily_run_uses_the_date_seed_and_records_the_score() -> void:
	var runner: GdUnitSceneRunner = await _start(RunRequest.Mode.DAILY)
	var game: Game = _game(runner)
	var today: Dictionary = Time.get_date_dict_from_system(true)
	var year: int = today["year"]
	var month: int = today["month"]
	var day: int = today["day"]
	assert_str(game.daily_key).is_equal(MetaProgress.date_key(year, month, day))
	assert_int(game.sim.run_seed).is_equal(SimRng.daily_seed(year, month, day))
	assert_bool(MetaProgress.saved_run_is_daily(Save.data)).is_true()
	game.sim.lives = 1
	game.start_wave()
	game.fast_forward(6000)
	await runner.simulate_frames(4)
	assert_object(game.results()).is_not_null()
	assert_int(MetaProgress.daily_best(Save.data, game.daily_key)).is_equal(game.sim.score())
	assert_str(game.results().daily_key).is_equal(game.daily_key)


func test_hud_fits_portrait_and_landscape() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.layout(true)
	var tall: Rect2 = game.hud.free_rect()
	assert_bool(game.hud.is_portrait()).is_true()
	assert_float(tall.size.x).is_greater(0.9)
	game.hud.layout(false)
	var wide: Rect2 = game.hud.free_rect()
	assert_bool(game.hud.is_portrait()).is_false()
	assert_float(wide.size.x).is_less(0.8)
	assert_float(wide.size.y).is_greater(0.7)
	game.room.fit(wide, 16.0 / 9.0, true)
	var corner: Vector2 = game.room.screen_fraction(RoomSpace.cell_center(Vector2i(0, 0)))
	assert_bool(wide.grow(0.02).has_point(corner)).is_true()
	assert_that(game.room.pick_cell(corner, false)).is_equal(Vector2i(0, 0))


func test_wave_message_shows_in_the_bubble_then_the_tip_returns() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.banner("Hello", 0.05)
	assert_str(game.hud.tip_key()).is_equal("Hello")
	game.hud.show_tip("TIP_START")
	assert_str(game.hud.tip_key()).is_equal("Hello")
	await runner.simulate_frames(20)
	assert_str(game.hud.tip_key()).is_equal("TIP_START")
