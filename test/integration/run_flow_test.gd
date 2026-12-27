extends GdUnitTestSuite
## Runs the real game scene: pause, the end of a run and its statistics,
## saving and continuing, the daily run, the kitchen.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("run_flow")
	DevTools.force_automated = true
	RunRequest.all_toys = true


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
	RunRequest.all_toys = false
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


## A window without the focus sends nothing when it is made small: it is asked for.
func test_a_window_made_small_pauses_the_run() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	DevTools.force_automated = false
	game.watch.is_small = func() -> bool: return true
	await runner.simulate_frames(3, 200)
	DevTools.force_automated = true
	game.watch.is_small = func() -> bool: return false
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
	assert_bool(results.book.won).is_false()
	# The tray of the run does not show through the results.
	assert_bool(game.hud.is_tray_open()).is_false()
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
	assert_bool(game.results().book.won).is_true()
	assert_int(MetaProgress.wins(Save.data)).is_equal(1)
	assert_int(MetaProgress.stars(Save.data)).is_greater_equal(MetaProgress.WIN_STARS)
	(
		assert_bool(
			Platform.backend.is_achievement_unlocked(AchievementCatalog.api_name("first_win"))
		)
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
	assert_str(game.start.daily_key).is_equal(MetaProgress.date_key(year, month, day))
	assert_int(game.sim.run_seed).is_equal(SimRng.daily_seed(year, month, day))
	assert_bool(MetaProgress.saved_run_is_daily(Save.data)).is_true()
	game.sim.lives = 1
	game.start_wave()
	game.fast_forward(6000)
	await runner.simulate_frames(4)
	assert_object(game.results()).is_not_null()
	assert_int(MetaProgress.daily_best(Save.data, game.start.daily_key)).is_equal(game.sim.score())
	assert_str(game.results().book.daily_key).is_equal(game.start.daily_key)


func test_kitchen_run_starts_when_open_and_falls_back_when_not() -> void:
	RunRequest.room = RoomCatalog.Room.KITCHEN
	RunRequest.rung = 2
	var locked: Game = _game(await _start())
	assert_int(locked.sim.room).is_equal(RoomCatalog.Room.BEDROOM)
	assert_int(locked.sim.rung).is_equal(0)
	if not Platform.entitlements.is_full_game():
		return
	var rooms: Dictionary = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
	Save.data["profile"]["wins"] = Road.LADDER_WINS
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


func _open_all() -> void:
	Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
	Save.data["profile"]["wins"] = Road.ENDLESS_WINS


func test_endless_run_is_booked_on_the_local_list_and_the_board() -> void:
	if not Platform.entitlements.is_full_game():
		return
	_open_all()
	var runner: GdUnitSceneRunner = await _start(RunRequest.Mode.ENDLESS)
	var game: Game = _game(runner)
	assert_bool(game.sim.plan.endless).is_true()
	assert_object(game.sticker_picker()).is_not_null()
	game.sticker_picker().button(0).pressed.emit()
	await runner.simulate_frames(2)
	game.start_wave()
	game.sim.waves_cleared = 3
	game.sim.lives = 1
	game.fast_forward(9000)
	await runner.simulate_frames(4)
	var results: ResultsScreen = game.results()
	assert_object(results).is_not_null()
	assert_bool(results.book.endless).is_true()
	assert_int(results.book.place).is_equal(1)
	assert_int(MetaProgress.endless_list(Save.data, 0).size()).is_equal(1)
	# The room is not won by an endless run.
	assert_int(MetaProgress.room_wins(Save.data, 0)).is_equal(1)


func test_weekly_run_shows_its_rules_and_keeps_its_week() -> void:
	if not Platform.entitlements.is_full_game():
		return
	var runner: GdUnitSceneRunner = await _start(RunRequest.Mode.WEEKLY)
	var game: Game = _game(runner)
	assert_str(game.start.week).is_not_empty()
	assert_array(game.sim.plan.twists).is_equal(TwistCatalog.for_week(game.start.week))
	assert_bool(game.hud.tip_key().contains("\n")).is_true()
	Save.load_game()
	var again: Game = _game(await _start(RunRequest.Mode.CONTINUE))
	assert_str(again.start.week).is_equal(game.start.week)
	assert_array(again.sim.plan.twists).is_equal(game.sim.plan.twists)


func test_puzzle_can_be_failed_retried_hinted_and_solved() -> void:
	var saved: Dictionary = TdSim.new(5).to_dict()
	MetaProgress.save_run(Save.data, saved, "")
	RunRequest.puzzle = 0
	var runner: GdUnitSceneRunner = await _start(RunRequest.Mode.PUZZLE)
	var game: Game = _game(runner)
	var box: TdPuzzleSim = game.sim
	assert_bool(game.hud.hint_button.is_visible_in_tree()).is_true()
	assert_bool(game.hud.skip_button.visible).is_false()
	# Nothing built: the bugs walk straight in. The floor comes back by itself.
	game.hud.start_button.pressed.emit()
	game.fast_forward(9000)
	await runner.simulate_frames(2)
	assert_int(box.phase).is_equal(TdSim.Phase.LOST)
	game.hud.start_button.pressed.emit()
	assert_int(box.phase).is_equal(TdSim.Phase.BUILD)
	# First the idea, then one spot after the other until everything is in place.
	game.hud.hint_button.pressed.emit()
	assert_str(game.build.puzzle_tip).is_equal(box.puzzle.hint_key())
	assert_str(game.hud.tip_key()).is_equal(box.puzzle.hint_key())
	for row: Vector4i in box.puzzle.solution_bricks:
		game.hud.hint_button.pressed.emit()
		assert_object(game.build.hint_brick).is_equal(row)
		game.build.pick_piece(box.brick_offer.find(box.puzzle.pieces[row.x]))
		assert_bool(game.build.confirm_piece()).is_true()
	for row: Vector4i in box.puzzle.solution_toys:
		game.hud.hint_button.pressed.emit()
		assert_object(game.build.hint_toy).is_equal(row)
		game.build.arm_toy(row.x)
		game.build.tap_cell(Vector2i(row.z, row.w))
	game.hud.start_button.pressed.emit()
	game.fast_forward(9000)
	await runner.simulate_frames(4)
	assert_int(box.phase).is_equal(TdSim.Phase.WON)
	var done: PuzzleDoneScreen = runner.find_child("PuzzleDoneScreen", true, false)
	assert_object(done).is_not_null()
	assert_int(done.next_index()).is_equal(1)
	assert_int(MetaProgress.puzzle_mark(Save.data, "long_way")).is_equal(1)
	assert_bool(AchievementBook.has(Save.data, "puzzle_1")).is_true()
	# The saved run was not touched.
	assert_bool(MetaProgress.has_saved_run(Save.data)).is_true()


func test_clear_puts_every_brick_and_toy_back_into_the_box() -> void:
	RunRequest.puzzle = 0
	var game: Game = _game(await _start(RunRequest.Mode.PUZZLE))
	var box: TdPuzzleSim = game.sim
	assert_bool(box.apply_layout(box.puzzle.solution_bricks, box.puzzle.solution_toys)).is_true()
	game.hud.clear_button.pressed.emit()
	assert_int(box.brick_offer.size()).is_equal(box.puzzle.pieces.size())
	assert_int(box.combat.towers.size()).is_equal(0)


func test_a_wave_without_a_new_bug_introduces_nobody() -> void:
	var game: Game = _game(await _start())
	# The rows of the table, without the cards of this seed.
	game.sim.plan.evening = Evening.new()
	game.sim.wave = 13
	assert_int(game.sim.plan.new_kind(13)).is_equal(-1)
	game.start_wave()
	assert_str(game.hud.tip_key()).is_not_equal(tr("BUG_STAG_TEXT"))
	game.sim.wave = 20
	game.sim.phase = TdSim.Phase.BUILD
	game.start_wave()
	assert_str(game.hud.tip_key()).is_equal(tr("BUG_QUEEN_TEXT"))


func test_the_side_tray_holds_every_toy_and_the_start_button() -> void:
	Settings.set_language("sk")
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	for sticker: int in 6:
		game.sim.stickers.append(sticker)
	game.hud.layout(false)
	var tray: PanelContainer = game.hud.find_child("Tray", false, false)
	# The window of the tests is high: the tray takes up to 120 pixels more than on 16:9.
	var limit: float = 1200.0 - 2.0 * GameHud.MARGIN
	game.hud.refresh(game.sim)
	await runner.simulate_frames(2)
	assert_float(tray.get_combined_minimum_size().y).is_less_equal(limit)
	var cell: Vector2i = Vector2i(2, 5)
	game.sim.grid.place([cell], 0, -1, 0)
	assert_bool(game.sim.buy_toy(ToyCatalog.Toy.SOLDIER, cell)).is_true()
	game.build.tap_cell(cell)
	assert_object(game.build.selected).is_not_null()
	game.hud.refresh(game.sim)
	await runner.simulate_frames(2)
	assert_float(tray.get_combined_minimum_size().y).is_less_equal(limit)


func test_fourteen_toys_would_fit_beside_the_rug_too() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.layout(false)
	game.hud.refresh(game.sim)
	var grid: GridContainer = game.hud.toy_buttons[0].get_parent()
	var count: int = game.hud.toy_buttons.size()
	game.hud.shop.fit(14)
	while count < 14:
		var more: Control = Control.new()
		more.custom_minimum_size = game.hud.toy_buttons[0].custom_minimum_size
		grid.add_child(more)
		count += 1
	await runner.simulate_frames(2)
	assert_int(grid.columns).is_equal(5)
	var tray: PanelContainer = game.hud.find_child("Tray", false, false)
	assert_float(tray.get_combined_minimum_size().y).is_less_equal(1200.0 - 2.0 * GameHud.MARGIN)


## Nobody buys blind: the card tells what a toy is before a coin is gone, then it makes room.
func test_a_toy_is_explained_before_it_costs_anything() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	var card: ToyCard = game.hud.toy_card
	assert_bool(card.visible).is_false()
	var cell: Vector2i = Vector2i(2, 5)
	game.sim.grid.place([cell], 0, -1, 0)
	game.sim.coins = 500
	for portrait: bool in [true, false]:
		game.hud.layout(portrait)
		game.build.arm_toy(ToyCatalog.Toy.FROG)
		await runner.simulate_frames(3)
		assert_bool(card.visible).is_true()
		assert_str(card.toy_name()).is_equal("Hungry frog")
		assert_str(card.hint()).is_not_empty()
		assert_int(game.sim.coins).is_equal(500)
		# It never lies on the niches or over the edge of the screen.
		var shop: Rect2 = game.hud.shop.get_global_rect()
		assert_float(card.get_global_rect().end.y).is_less_equal(shop.position.y)
		# A press on it puts the toy back.
		card.pressed.emit()
		assert_int(game.build.armed_toy).is_equal(-1)
		assert_bool(card.visible).is_false()
	game.build.arm_toy(ToyCatalog.Toy.FROG)
	game.build.tap_cell(cell)
	await runner.simulate_frames(2)
	assert_int(game.sim.coins).is_less(500)
	assert_bool(card.visible).is_false()


func test_the_lane_shows_news_before_tips_and_never_lies_on_the_rug() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var board: TrayBoard = _game(runner).hud.board
	board.show_tip("TIP_BRICK")
	assert_bool(board.has_text()).is_true()
	board.announce("Hello", 5.0)
	var label: Label = null
	var tray: Node = _game(runner).hud.find_child("Tray", false, false)
	assert_bool(tray.is_ancestor_of(board)).is_true()
	for child: Node in board.get_children():
		if child is Label:
			label = child
	assert_str(label.text).is_equal("Hello")
	board.end_banner()
	assert_str(label.text).is_not_equal("Hello")


func test_the_portrait_tray_fills_with_cards_and_keeps_the_start_button() -> void:
	await _portrait_tray(RunRequest.Mode.NEW)


func test_the_portrait_tray_of_a_puzzle_box_keeps_the_start_button() -> void:
	# The box shows hint and clear as well: here big cards once pushed the start row out.
	RunRequest.puzzle = 0
	await _portrait_tray(RunRequest.Mode.PUZZLE)


func _portrait_tray(mode: RunRequest.Mode) -> void:
	var runner: GdUnitSceneRunner = await _start(mode)
	var game: Game = _game(runner)
	# The phases are set by hand: an empty wave would be cleared at once.
	game.set_process(false)
	game.hud.layout(true)
	var tray: PanelContainer = game.hud.find_child("Tray", false, false)
	var limit: float = GameHud.TRAY_HEIGHT
	# Building with offers and toys, then a wave, then the build phase again: the cards of the
	# strip grow into the free height but never push the start row out of the tray.
	for round: int in 3:
		game.hud.refresh(game.sim)
		await runner.simulate_frames(3)
		assert_float(tray.get_combined_minimum_size().y).is_less_equal(limit)
		if game.sim.phase == TdSim.Phase.BUILD:
			assert_bool(game.hud.start_button.is_visible_in_tree()).is_true()
			assert_int(game.hud.strip.kind_count()).is_greater(0)
			if mode == RunRequest.Mode.NEW:
				# Beside the start button the next wave is a picture, not a sign.
				assert_float(game.hud.strip.picture_side()).is_greater_equal(150.0)
		game.sim.phase = (
			TdSim.Phase.WAVE if game.sim.phase == TdSim.Phase.BUILD else TdSim.Phase.BUILD
		)
	game.sim.phase = TdSim.Phase.BUILD


## In a wave the bugs left are one slim row, so the rug and the niches keep their room, and the
## stickers do not shrink it.
func test_stickers_leave_the_bugs_of_a_wave_big_in_portrait() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.set_process(false)
	game.hud.layout(true)
	for sticker: int in 6:
		game.sim.stickers.append(sticker)
	# The rows of the table: the last one has the most kinds of bugs.
	game.sim.plan.evening = Evening.new()
	game.sim.wave = 19
	game.sim.phase = TdSim.Phase.WAVE
	game.hud.refresh(game.sim)
	await runner.simulate_frames(3)
	assert_int(game.hud.strip.kind_count()).is_greater(2)
	assert_float(game.hud.strip.picture_side()).is_greater_equal(WaveStrip.ROW_FIGHT_MANY)
	assert_bool(game.hud.pace_button.is_visible_in_tree()).is_true()
	var tray: PanelContainer = game.hud.find_child("Tray", false, false)
	assert_float(tray.get_combined_minimum_size().y).is_less_equal(GameHud.TRAY_HEIGHT)
	game.sim.phase = TdSim.Phase.BUILD


func test_the_pause_names_the_room_and_the_wave() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_str(game.where_line()).contains("Bedroom")
	assert_str(game.where_line()).contains("Wave 1/20")
