extends GdUnitTestSuite
## Runs the real game scene: pause, the end of a run and its statistics,
## saving and continuing, the daily run, the kitchen.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("run_flow")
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


func test_kitchen_run_starts_when_open_and_falls_back_when_not() -> void:
	RunRequest.room = RoomCatalog.Room.KITCHEN
	RunRequest.rung = 2
	var locked: Game = _game(await _start())
	assert_int(locked.sim.room).is_equal(RoomCatalog.Room.BEDROOM)
	assert_int(locked.sim.rung).is_equal(0)
	if not Platform.entitlements.is_full_game():
		return
	var rooms: Dictionary = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
	rooms["kitchen"] = {"best_wave": 20, "wins": 1, "rung": 1}
	Save.data["rooms"] = rooms
	RunRequest.room = RoomCatalog.Room.KITCHEN
	RunRequest.rung = 2
	RunRequest.forced_seed = 1003
	var game: Game = _game(await _start())
	assert_int(game.sim.room).is_equal(RoomCatalog.Room.KITCHEN)
	assert_int(game.sim.rung).is_equal(2)
	assert_bool(game.sim.grid.has_belts).is_true()
	assert_int(game.room.belts.tile_count()).is_greater(8)
	assert_object(MetaProgress.last_choice(Save.data)).is_equal(Vector2i(1, 2))
	# A brick on a belt is refused with a reason.
	game.build.pick_piece(0)
	for index: int in TdGrid.SIZE:
		if game.sim.grid.belt[index] != 0:
			game.build.move_piece_to(TdGrid.cell_of(index))
			break
	assert_bool(game.hud.status_bad).is_true()


func test_a_finished_run_offers_its_statistics() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_bool(_place_any(game)).is_true()
	game.build.arm_toy(ToyCatalog.Toy.SOLDIER)
	game.build.tap_cell(_first_free_brick(game))
	game.build.cancel()
	game.sim.lives = 1
	game.start_wave()
	game.fast_forward(40000)
	while game.sim.phase != TdSim.Phase.LOST:
		game.sim.lives = 1
		game.sim.sticker_offer.clear()
		game.start_wave()
		game.fast_forward(40000)
	await runner.simulate_frames(4)
	game.results().open_stats()
	await runner.simulate_frames(2)
	var stats: StatsScreen = get_tree().root.find_child("StatsScreen", true, false)
	assert_object(stats).is_not_null()
	assert_int(stats.row_count()).is_equal(1)
	await _key(runner, KEY_ESCAPE)
	await runner.simulate_frames(2)
	assert_object(get_tree().root.find_child("StatsScreen", true, false)).is_null()
	assert_object(game.results()).is_not_null()
