extends GdUnitTestSuite
## The view of a run: the room behind the rug in landscape, the tray that fits the screen, bugs
## and stickers a pad can read, the end of a run before its results.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("play_view")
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


func _start() -> GdUnitSceneRunner:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	return runner


func _game(runner: GdUnitSceneRunner) -> Game:
	var game: Game = runner.scene()
	return game


func _joy(runner: GdUnitSceneRunner, button: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventJoypadButton = InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await runner.simulate_frames(2)


func test_landscape_shows_the_room_behind_the_rug() -> void:
	var game: Game = _game(await _start())
	var free: Rect2 = Rect2(0.01, 0.13, 0.67, 0.78)
	game.room.fit(free, 16.0 / 9.0, true)
	var far: Vector2 = game.room.screen_fraction(Vector3(-RoomDecor.RUG_HALF.x, 0.0, 0.0))
	var near: Vector2 = game.room.screen_fraction(Vector3(RoomDecor.RUG_HALF.x, 0.0, 0.0))
	# A quarter of the screen for the wall, and the rug still gets more than half.
	assert_float(far.y).is_greater(0.25)
	assert_float(near.y - far.y).is_greater(0.5)
	# The sill of the window stands on the screen, in the menu it hangs higher.
	var walls: Node3D = game.room.get_node(RoomDecor.WALLS)
	assert_float(walls.position.y).is_less(0.0)
	game.room.stage(false, 16.0 / 9.0)
	assert_float(walls.position.y).is_equal(0.0)


func test_a_cell_is_found_under_its_own_place_in_both_views() -> void:
	var game: Game = _game(await _start())
	for sideways: bool in [true, false]:
		var aspect: float = 16.0 / 9.0 if sideways else 9.0 / 16.0
		game.room.fit(Rect2(0.02, 0.1, 0.7, 0.8), aspect, sideways)
		for cell: Vector2i in [Vector2i(0, 0), Vector2i(10, 14), Vector2i(5, 7)]:
			var at: Vector2 = game.room.screen_fraction(RoomSpace.cell_center(cell))
			assert_object(game.room.pick_cell(at, false)).is_equal(cell)


func test_a_pad_reads_the_bugs_of_the_wave() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	var card: Control = null
	for node: Node in game.hud.strip.find_children("*", "Control", true, false):
		if node.has_meta(&"tells"):
			card = node
			break
	assert_object(card).is_not_null()
	assert_int(card.focus_mode).is_equal(Control.FOCUS_ALL)
	card.grab_focus()
	await runner.simulate_frames(2)
	assert_str(game.hud.board.news()).is_equal(tr("BUG_ANT_TEXT"))
	game.hud.end_banner()
	await _joy(runner, JOY_BUTTON_A)
	assert_str(game.hud.board.news()).is_equal(tr("BUG_ANT_TEXT"))
	# The same bug keeps the focus when the cards are built anew.
	game.hud.layout(not game.hud.is_portrait())
	game.hud.refresh(game.sim)
	await runner.simulate_frames(2)
	var owner: Control = get_viewport().gui_get_focus_owner()
	assert_object(owner).is_not_null()
	assert_str(str(owner.get_meta(&"tells", ""))).is_equal("bug %d" % EnemyCatalog.Kind.ANT)


func test_the_way_of_a_pad_leads_from_the_start_button_to_the_stickers() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.layout(false)
	game.sim.stickers.append(0)
	game.hud.refresh(game.sim)
	await runner.simulate_frames(2)
	game.hud.start_button.grab_focus()
	await _joy(runner, JOY_BUTTON_DPAD_UP)
	var owner: Control = get_viewport().gui_get_focus_owner()
	assert_str(str(owner.get_meta(&"tells", ""))).is_equal("sticker 0")
	assert_str(game.hud.board.news()).contains(tr(StickerCatalog.name_key(0)))


func test_a_young_run_shows_a_portrait_beside_the_rug() -> void:
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.hud.layout(false)
	game.hud.strip.refresh(game.sim, false, true, Vector2(560.0, 520.0))
	var found: Array[Node] = game.hud.strip.find_children("BugPortrait", "", true, false)
	assert_int(found.size()).is_equal(1)
	assert_int(game.hud.strip.kind_count()).is_equal(1)
	assert_int(_visible_icons(found[0])).is_greater(1)
	game.hud.strip.refresh(game.sim, false, true, Vector2(560.0, 200.0))
	await runner.simulate_frames(2)
	found = game.hud.strip.find_children("BugPortrait", "", true, false)
	assert_int(found.size()).is_equal(0)
	found = game.hud.strip.find_children("BugFacts", "", true, false)
	assert_int(found.size()).is_equal(1)
	assert_int(_visible_icons(found[0])).is_greater(1)


## The picture of the bug and the toys that help.
func _visible_icons(card: Node) -> int:
	return card.find_children("*", "TextureRect", true, false).size()


func test_the_end_of_a_run_is_shown_before_the_results_and_can_be_skipped() -> void:
	Settings.set_reduced_motion(false)
	var runner: GdUnitSceneRunner = await _start()
	var game: Game = _game(runner)
	game.sim.lives = 1
	game.start_wave()
	game.fast_forward(4000)
	await runner.simulate_frames(4)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.LOST)
	assert_object(game.results()).is_null()
	assert_object(game.hud.get_node_or_null(^"MomentCard")).is_not_null()
	# The run is booked at once: closing the game here loses nothing.
	assert_int(SaveProfile.runs(Save.data)).is_equal(1)
	await _joy(runner, JOY_BUTTON_A)
	await runner.simulate_frames(3)
	assert_object(game.results()).is_not_null()


func test_the_camera_comes_closer_only_when_the_run_is_over() -> void:
	var fx: FxLayer = auto_free(FxLayer.new())
	add_child(fx)
	var moments: RoomMoments = RoomMoments.new(fx)
	moments.look(Vector3.ONE, 1.0)
	moments.update(2.0)
	assert_float(moments.closer()).is_equal(0.0)
	Settings.set_reduced_motion(false)
	for part: Callable in [
		moments.boss_arrives, moments.boss_bursts, moments.last_bug, moments.boss_swells.bind(0.5)
	]:
		part.call(Vector3.ONE)
		moments.update(0.2)
		assert_float(moments.closer()).is_equal(0.0)
	moments.run_over(Vector3.ONE, true)
	moments.update(0.1)
	assert_float(moments.closer()).is_between(0.0001, 0.05)
	moments.update(2.0)
	assert_float(moments.closer()).is_greater(0.1)


## A heavy wave with a boss, thirty toys, leaks and a kicked wagon: the picture stands still.
## Every hidden effect is drawn once as a speck while the room opens, then the specks are gone: a
## shader compiled in the middle of a wave held the picture for up to 20 ms.
func test_the_first_frames_draw_what_is_hidden_and_then_clean_up() -> void:
	var specks: FirstDraw = FirstDraw.of(_game(await _start()).room)
	assert_int(specks.get_child_count()).is_greater(10)
	specks.free()
	var game: Game = _game(await _start())
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	assert_object(game.room.get_node_or_null("FirstDraw")).is_null()


func test_the_camera_never_moves_during_a_wave() -> void:
	Settings.set_reduced_motion(false)
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	Save.data["opened"] = ["room:garden"]
	for room: int in [RoomCatalog.Room.BEDROOM, RoomCatalog.Room.GARDEN]:
		RunRequest.reset()
		RunRequest.room = room
		RunRequest.forced_seed = 1000
		var runner: GdUnitSceneRunner = await _start()
		var game: Game = _game(runner)
		assert_int(game.sim.plan.room).is_equal(room)
		var bot: TdBot = TdBot.new(7, TdBot.Style.MAZER)
		game.sim.lives = 9999
		while game.sim.wave < WaveTable.COUNT:
			game.sim.coins += 200
			bot.play_build(game.sim)
			game.sim.start_wave()
			while game.sim.phase == TdSim.Phase.WAVE:
				game.sim.step()
		game.sim.events.clear()
		bot.play_build(game.sim)
		assert_int(game.sim.combat.towers.size()).is_greater(20)
		game.build.reset()
		game.build.changed.emit()
		await runner.simulate_frames(3)
		game.start_wave()
		# The crowd comes with the test: how many live at once in a wave is a matter of balance.
		game.sim.enemies.hp_mult *= 4.0
		for extra: int in 30:
			game.sim.enemies.spawn_at_entry(EnemyCatalog.Kind.ANT, extra % 2)
		var camera: Camera3D = game.room.camera
		var place: Transform3D = camera.global_transform
		var fov: float = camera.fov
		var seen: Dictionary[int, bool] = {}
		for frame: int in 480:
			game.fast_forward(6)
			await runner.simulate_frames(1)
			if game.sim.phase != TdSim.Phase.WAVE:
				break
			seen[game.sim.enemies.alive_count] = true
			assert_bool(camera.global_transform == place).is_true()
			assert_float(camera.fov).is_equal(fov)
			assert_float(camera.h_offset).is_equal(0.0)
			assert_float(camera.v_offset).is_equal(0.0)
		assert_int(seen.size()).is_greater(20)
