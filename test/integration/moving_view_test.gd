extends GdUnitTestSuite
## The maze that moves in the hands of the player: a brick lifted with mouse, finger and pad, the
## marks of the woodworm, and the rooms that announce their move.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("moving_view")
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
	for id: String in [
		"brick", "toy", "start", "belt", "pipe", "middle", "maze", "upgrade", "door"
	]:
		BuildTips.mark(id)
	RunRequest.reset()
	RunRequest.forced_seed = 1003


func after_test() -> void:
	get_tree().paused = false
	RunRequest.reset()


func after() -> void:
	DevTools.force_automated = false
	Settings.set_reduced_motion(false)
	Save.data = SaveMigrations.defaults()


## A run in the build phase before a wave, with one long brick and a toy on its first cell.
func _run_at(runner: GdUnitSceneRunner, wave: int) -> Game:
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	game.sim.wave = wave
	game.sim.coins = 500
	var line: Array[Vector2i] = [Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6)]
	game.sim.grid.place(line, 2, -1, 0)
	game.sim.buy_toy(ToyCatalog.Toy.SOLDIER, line[0])
	game.room.refresh()
	game.build.reset()
	await runner.simulate_frames(2)
	return game


func _point(game: Game, cell: Vector2i, high: float = RoomSpace.BRICK_HEIGHT) -> Vector2:
	var share: Vector2 = game.room.screen_fraction(RoomSpace.cell_center(cell, high))
	return share * game.get_viewport_rect().size


func _mouse(game: Game, at: Vector2, pressed: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = at
	if not game.build.handle_input(event):
		game.build.handle_room_input(event)


func _move(game: Game, from: Vector2, to: Vector2, device: int = 0) -> void:
	for step: int in 10:
		var event: InputEventMouseMotion = InputEventMouseMotion.new()
		event.device = device
		event.position = from.lerp(to, float(step + 1) / 10.0)
		event.relative = (to - from) / 10.0
		if not game.build.handle_input(event):
			game.build.handle_room_input(event)


func test_a_drag_lays_the_brick_somewhere_else_with_its_toy() -> void:
	var game: Game = await _run_at(scene_runner(GAME), 4)
	var from: Vector2 = _point(game, Vector2i(5, 6))
	_mouse(game, from, true)
	assert_int(game.build.mode).is_equal(BuildInput.Mode.IDLE)
	_move(game, from, _point(game, Vector2i(6, 9), 0.0))
	assert_object(game.build.lifts.brick).is_not_null()
	# Nothing happened yet: a save now still has the old rug.
	assert_bool(game.sim.grid.is_brick(Vector2i(3, 6))).is_true()
	assert_bool(game.room.moving.lifted.visible).is_true()
	assert_str(game.hud.board.news() + game.hud.status_text).contains(tr("HUD_LIFT_FREE"))
	_mouse(game, _point(game, Vector2i(6, 9), 0.0), false)
	assert_int(game.build.mode).is_equal(BuildInput.Mode.IDLE)
	assert_bool(game.sim.grid.is_brick(Vector2i(4, 9))).is_true()
	assert_bool(game.sim.grid.is_brick(Vector2i(4, 6))).is_false()
	assert_object(game.sim.combat.tower_at(Vector2i(4, 9))).is_not_null()
	assert_object(game.build.selected).is_null()
	assert_bool(game.room.moving.lifted.visible).is_false()
	game.build.undo()
	assert_object(game.sim.combat.tower_at(Vector2i(3, 6))).is_not_null()


func test_a_click_carries_it_and_the_next_one_lays_it() -> void:
	var game: Game = await _run_at(scene_runner(GAME), 4)
	var from: Vector2 = _point(game, Vector2i(5, 6))
	_mouse(game, from, true)
	_mouse(game, from, false)
	assert_bool(game.build.lifts.carried).is_true()
	game.build.rotate_piece()
	var to: Vector2 = _point(game, Vector2i(5, 9), 0.0)
	_move(game, from, to)
	_mouse(game, to, true)
	_mouse(game, to, false)
	assert_int(game.sim.lift.used).is_equal(1)
	assert_bool(game.sim.grid.is_brick(Vector2i(5, 9))).is_true()
	assert_int(game.build.mode).is_equal(BuildInput.Mode.IDLE)


func test_a_tap_on_a_toy_still_opens_it_and_x_lifts_its_brick() -> void:
	var game: Game = await _run_at(scene_runner(GAME), 4)
	var at: Vector2 = _point(game, Vector2i(3, 6))
	_mouse(game, at, true)
	_mouse(game, at, false)
	assert_object(game.build.selected).is_not_null()
	var press: InputEventJoypadButton = InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_X
	press.pressed = true
	game.build.handle_input(press)
	assert_object(game.build.lifts.brick).is_not_null()
	game.build.cancel()
	assert_object(game.build.lifts.brick).is_null()
	assert_int(game.sim.lift.used).is_equal(0)


## On every screen: the window of a headless run is as small as the tests before left it.
func test_a_slip_of_the_thumb_moves_nothing_and_the_brick_rises_over_the_finger(
	wide: int,
	tall: int,
	_test_parameters: Array = [[1280, 800], [1920, 1080], [844, 390], [390, 844]]
) -> void:
	var before: Vector2i = get_tree().root.size
	get_tree().root.size = Vector2i(wide, tall)
	var game: Game = await _run_at(scene_runner(GAME), 4)
	var finger: int = InputEvent.DEVICE_ID_EMULATION
	var down: InputEventMouseButton = InputEventMouseButton.new()
	down.device = finger
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = _point(game, Vector2i(5, 6))
	down.pressed = true
	game.build.handle_input(down)
	game.build.handle_room_input(down)
	for slip: Vector2 in [Vector2(30.0, 0.0), Vector2(-30.0, 0.0), Vector2(0.0, 30.0)]:
		_move(game, down.position, down.position + slip, finger)
		assert_that(game.build.origin).is_equal(Vector2i(3, 6))
	_move(game, down.position, down.position + Vector2(0.0, 260.0), finger)
	assert_object(game.build.lifts.brick).is_not_null()
	var second: InputEventScreenTouch = InputEventScreenTouch.new()
	second.index = 1
	second.pressed = true
	var turned: int = game.build.rotation
	assert_bool(game.build.handle_input(second)).is_true()
	assert_int(game.build.rotation).is_equal((turned + 1) % 4)
	game.build.reset()
	get_tree().root.size = before


func test_the_second_lift_says_what_it_costs() -> void:
	var game: Game = await _run_at(scene_runner(GAME), 4)
	game.sim.lift.used = 1
	game.sim.coins = 10
	game.build.tap_cell(Vector2i(5, 6))
	assert_int(game.build.mode).is_equal(BuildInput.Mode.IDLE)
	assert_str(game.hud.status_text).contains("25")
	game.sim.coins = 100
	assert_bool(game.build.lift_brick(Vector2i(5, 6))).is_true()
	assert_str(game.hud.status_text).contains("25")


func test_bricks_lie_still_before_wave_4() -> void:
	var game: Game = await _run_at(scene_runner(GAME), 3)
	assert_bool(game.build.lift_brick(Vector2i(5, 6))).is_false()
	assert_str(MoveNews.tip(game.sim)).is_empty()


func test_the_marks_of_the_worm_follow_the_maze() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	var game: Game = await _run_at(runner, 12)
	for x: int in [0, 3, 7]:
		var shape: int = BrickCatalog.Shape.I4 if x == 3 else BrickCatalog.Shape.I3
		game.sim.grid.place(BrickPiece.create(shape, 1, 0, 0).cells_at(0, Vector2i(x, 3)), 1, -1, 0)
		game.sim.grid.place(
			BrickPiece.create(shape, 1, 0, 0).cells_at(0, Vector2i(x + 1, 9)), 2, -1, 0
		)
	game.room.refresh()
	assert_array(game.room.moving.worms.cells).is_not_empty()
	assert_str(MoveNews.tip(game.sim)).is_equal("TIP_WORM")
	game.start_wave()
	assert_array(game.room.moving.worms.cells).is_not_empty()


func test_a_room_says_a_wave_before_that_it_moves() -> void:
	for room: int in RoomCatalog.COUNT:
		Save.data["rooms"][RoomCatalog.IDS[room]] = {"best_wave": 20, "wins": 1}
	for place: Vector2i in [Vector2i(0, 6), Vector2i(2, 5), Vector2i(3, 9)]:
		RunRequest.reset()
		RunRequest.forced_seed = 1003
		RunRequest.room = place.x
		var runner: GdUnitSceneRunner = scene_runner(GAME)
		await runner.simulate_frames(3)
		var game: Game = runner.scene()
		assert_int(game.sim.room).is_equal(place.x)
		game.sim.wave = place.y
		game.sim._lay_floor()
		game.room.refresh()
		game.build.reset()
		assert_object(game.room.moving.ahead).is_not_null()
		if place.x == RoomCatalog.Room.ATTIC:
			assert_int(game.room.later.multimesh.visible_instance_count).is_greater(0)
		assert_str(MoveNews.soon_tip(game.sim)).is_not_empty()
		game.sim.wave += 1
		TdMoves.move(game.sim)
		game.room.refresh()
		assert_object(game.room.moving.ahead).is_null()
		assert_int(game.room.later.multimesh.visible_instance_count).is_equal(0)


func test_every_sound_of_the_maze_is_registered() -> void:
	var made: Dictionary[StringName, AudioStreamWAV] = {}
	MazeSounds.add(made)
	for sound: StringName in [
		&"brick_lift", &"brick_out", &"worm_knock", &"gnaw", &"ball_roll", &"plug", &"hatch"
	]:
		assert_bool(made.has(sound)).is_true()
