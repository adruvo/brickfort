extends GdUnitTestSuite
## Runs the real game scene: building with keyboard and pointer actions, toys, waves,
## stickers, the game speed. See run_flow_test.gd for pause, results and saved runs.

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
	# Without the brick the soldier would have nothing to stand on.
	game.build.undo()
	assert_str(game.hud.tip_key()).is_equal("TIP_BRICK")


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
	game.build.move_piece_to(game.sim.grid.goal)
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
	# The rows of the table, without the cards of this seed.
	game.sim.plan.evening = Evening.new()
	game.sim.wave = 10
	game.sim.stickers.append(StickerCatalog.Sticker.DOMINO)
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
	assert_bool(game.hud.tower.branch_a.is_visible_in_tree()).is_true()
	assert_bool(game.hud.tower.branch_b.is_visible_in_tree()).is_true()
	game.hud.tower.branch_b.pressed.emit()
	assert_int(game.sim.combat.towers[0].level).is_equal(1)
	assert_int(game.sim.combat.towers[0].branch).is_equal(ToyCatalog.Branch.B)
	# The choice is final: only the second step of the same branch is left.
	assert_bool(game.hud.tower.branch_b.is_visible_in_tree()).is_false()
	assert_bool(game.hud.tower.branch_a.is_visible_in_tree()).is_true()
	assert_int(game.hud.tower.branch_a.branch).is_equal(ToyCatalog.Branch.B)
	game.hud.tower.sell_button.pressed.emit()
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


func test_selling_a_toy_at_a_loss_asks_first() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	assert_bool(_place_any(game)).is_true()
	var cell: Vector2i = _first_free_brick(game)
	assert_bool(game.sim.buy_toy(ToyCatalog.Toy.SOLDIER, cell)).is_true()
	game.sim.combat.tower_at(cell).fresh = false
	game.build.changed.emit()
	game.build.tap_cell(cell)
	game.hud.tower.sell_button.pressed.emit()
	assert_int(game.sim.combat.towers.size()).is_equal(1)
	assert_str(game.hud.tower.sell_button.text).contains(tr("HUD_SELL_SURE"))
	# Closing forgets the question.
	game.build.cancel()
	game.build.tap_cell(cell)
	assert_str(game.hud.tower.sell_button.text).contains(tr("HUD_SELL"))
	assert_str(game.hud.tower.sell_button.text).not_contains(tr("HUD_SELL_SURE"))
	game.hud.tower.sell_button.pressed.emit()
	game.hud.tower.sell_button.pressed.emit()
	assert_int(game.sim.combat.towers.size()).is_equal(0)


func test_a_wave_start_keeps_the_focus_on_something_shown() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	InputHints.set_device(InputGlyphs.Device.GAMEPAD)
	game.hud.skip_button.pressed.emit()
	game.hud.skip_button.pressed.emit()
	await runner.simulate_frames(2)
	game.hud.start_button.grab_focus()
	game.start_wave()
	await runner.simulate_frames(2)
	var owner: Control = get_viewport().gui_get_focus_owner()
	assert_object(owner).is_not_null()
	assert_bool(owner.is_visible_in_tree()).is_true()
	assert_object(owner).is_instanceof(ToyButton)
	InputHints.set_device(InputGlyphs.Device.KEYBOARD)


func test_tips_name_the_pad_buttons_for_a_pad() -> void:
	assert_str(BuildTips.worded("TIP_PLACE", false)).is_equal("TIP_PLACE")
	assert_str(BuildTips.worded("TIP_START", true)).is_equal("TIP_START")
	var pad: String = BuildTips.worded("TIP_PLACE", true)
	assert_str(pad).is_not_equal("TIP_PLACE")
	assert_str(pad).not_contains("{")


func test_start_button_runs_a_wave_and_pays_for_clearing_it() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.bot = TdBot.new(80, TdBot.Style.MAZER)
	await runner.simulate_frames(2)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.WAVE)
	assert_bool(game.hud.start_button.disabled).is_true()
	# The lane shows the wave; the start row does not repeat it, beside the rug it has the speed.
	assert_bool(game.hud.start_button.visible).is_false()
	assert_bool(game.hud.pace_button.is_visible_in_tree()).is_true()
	assert_bool(game.hud.board.has_text()).is_true()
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


func test_speed_button_goes_through_one_two_and_three() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.speed_button.pressed.emit()
	assert_int(Game.chosen_speed).is_equal(2)
	assert_str(game.hud.speed_button.text).is_equal("2x")
	await _key(runner, KEY_F)
	assert_int(Game.chosen_speed).is_equal(3)
	game.hud.speed_button.pressed.emit()
	assert_int(Game.chosen_speed).is_equal(1)
	assert_float(Engine.time_scale).is_equal(1.0)


func test_speed_three_steps_the_sim_three_times_as_fast() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.sim.lives = 9999
	game.start_wave()
	var ticks: Array[int] = []
	for speed: int in [1, 3]:
		Game.chosen_speed = speed
		var before: int = game.sim.ticks
		for frame: int in 10:
			game._process(0.05)
		ticks.append(game.sim.ticks - before)
	assert_int(ticks[0]).is_between(14, 16)
	assert_int(ticks[1]).is_between(44, 46)


func test_hit_stop_and_the_speed_setting_do_not_overwrite_each_other() -> void:
	Settings.set_reduced_motion(false)
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.sim.lives = 9999
	game.start_wave()
	for press: int in 2:
		game.hud.speed_button.pressed.emit()
	assert_int(Game.chosen_speed).is_equal(3)
	HitStop.trigger(get_tree(), 0.1)
	assert_float(Engine.time_scale).is_less(0.2)
	assert_int(Game.chosen_speed).is_equal(3)
	# Speed changes and a second hit during the stop leave both values alone.
	game.hud.speed_button.pressed.emit()
	HitStop.trigger(get_tree(), 0.1)
	game.hud.speed_button.pressed.emit()
	assert_int(Game.chosen_speed).is_equal(2)
	assert_float(Engine.time_scale).is_less(0.2)
	var started: int = Time.get_ticks_msec()
	while Engine.time_scale != 1.0 and Time.get_ticks_msec() - started < 3000:
		await get_tree().process_frame
	assert_float(Engine.time_scale).is_equal(1.0)
	assert_bool(HitStop.is_active()).is_false()
	assert_int(Game.chosen_speed).is_equal(2)
	assert_str(game.hud.speed_button.text).is_equal("2x")
	Settings.set_reduced_motion(true)


func test_sticker_choice_comes_after_wave_two_and_applies() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.bot = TdBot.new(80, TdBot.Style.MAZER)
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
	# A drag slides along the edge a little off the rug, a tap there is outside.
	var off: Vector3 = RoomSpace.cell_center(Vector2i(-2, 4))
	var beside: Vector2 = game.room.screen_fraction(off)
	assert_that(game.room.pick_cell(beside, false)).is_equal(Vector2i(-1, -1))
	assert_that(game.room.pick_cell(beside, false, 2)).is_equal(Vector2i(0, 4))
	assert_that(game.room.pick_cell(beside, false, 1)).is_equal(Vector2i(-1, -1))


func test_a_tap_on_a_sticker_or_bug_tells_what_it_does() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.sim.stickers.append(StickerCatalog.Sticker.RULER)
	game.build.update_view()
	var badge: Node = game.hud.strip.find_children("*", "StickerBadge", true, false)[0]
	assert_object(badge).is_instanceof(StickerBadge)
	var press: InputEventMouseButton = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	badge.emit_signal(&"gui_input", press)
	assert_str(game.hud.tip_key()).contains(tr("STICKER_RULER_TEXT"))
	# The next thing the player does has the lane again.
	game.build.pick_piece(0)
	assert_str(game.hud.tip_key()).not_contains(tr("STICKER_RULER_TEXT"))


func test_a_jittering_tap_turns_the_ghost_and_never_moves_it() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.build.pick_piece(0)
	game.build.move_piece_to(Vector2i(5, 7))
	var origin: Vector2i = game.build.origin
	var cell: Vector2i = game.sim.brick_offer[0].cells_at(0, origin)[0]
	var screen: Vector2 = game.hud.get_viewport_rect().size
	# The press lies just inside the cell; the finger rolls over its edge.
	var inside: Vector3 = RoomSpace.cell_center(cell) + Vector3(0.47, 0.0, 0.0)
	var over: Vector3 = RoomSpace.cell_center(cell) + Vector3(0.55, 0.0, 0.0)
	var down: InputEventMouseButton = InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.device = InputEvent.DEVICE_ID_EMULATION
	down.position = game.room.screen_fraction(inside) * screen
	game.build.handle_input(down)
	game.build.handle_room_input(down)
	var roll: InputEventMouseMotion = InputEventMouseMotion.new()
	roll.device = InputEvent.DEVICE_ID_EMULATION
	roll.position = game.room.screen_fraction(over) * screen
	roll.relative = roll.position - down.position
	assert_float(roll.relative.length()).is_less(BuildInput.TAP_PIXELS)
	game.build.handle_input(roll)
	assert_that(game.build.origin).is_equal(origin)
	var up: InputEventMouseButton = down.duplicate()
	up.pressed = false
	game.build.handle_input(up)
	assert_int(game.build.rotation).is_equal(1)


func test_wave_message_shows_in_the_bubble_then_the_tip_returns() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.banner("Hello", 0.05)
	assert_str(game.hud.tip_key()).is_equal("Hello")
	game.hud.show_tip("TIP_START")
	assert_str(game.hud.tip_key()).is_equal("Hello")
	game.hud.board._process(Letters.reading("Hello"))
	assert_str(game.hud.tip_key()).is_equal("TIP_START")


## A long endless run collects more stickers than one row of the tray holds: they wrap, and
## the tray keeps its width instead of growing over the rug.
func test_many_stickers_keep_the_tray_off_the_rug() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.layout(false)
	for sticker: int in 20:
		game.sim.stickers.append(sticker)
	game.build.update_view()
	await runner.simulate_frames(3)
	assert_int(game.hud.strip.sticker_count()).is_equal(20)
	assert_float(game.hud.tray_width()).is_less_equal(GameHud.TRAY_WIDTH + 1.0)
