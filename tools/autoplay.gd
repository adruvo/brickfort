extends Node
## Scripted visual playtest. Plays the game with simulated mouse, keyboard and gamepad
## events and saves a PNG after each step to out/autoplay/. Needs a real window (not
## --headless): the screenshots come from the rendered viewport.
##
##   tools\autoplay.cmd [WxH] [smoke|play]
##   godot --path . --resolution 540x960 -- --autoplay=play
##
## smoke: menu, settings, the first bricks and toys, one wave, pause, back to the menu.
## play:  smoke, then resume from the save, lose a run, spend stars on the toy shelf and
##        win a whole run with the bot building at 8x speed, then the kitchen and the daily.
## looks: every toy variant side by side and the kitchen, for a quick look at the art.
## Exit code 0 means every step saw what it expected.

const OUT_DIR: String = "res://out/autoplay"
const SETTINGS_PATH: String = "user://autoplay_settings.cfg"
const SAVE_PATH: String = "user://autoplay_save.json"
const WIN_SEED: int = 1003
const WIN_BOT_SEED: int = 80
const KITCHEN_SEED: int = 1003
const KITCHEN_BOT_SEED: int = 80

## Scenario name from --autoplay=NAME.
var argument: String = "smoke"

var _shot_index: int = 0
var _failed: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	# Keeps Godot from importing the screenshots as project assets.
	FileAccess.open("res://out/.gdignore", FileAccess.WRITE).close()
	# Never touch the developer's real settings and save.
	for path: String in [SETTINGS_PATH, SAVE_PATH, SAVE_PATH + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	Settings.use_path(SETTINGS_PATH)
	Settings.set_language("en")
	Save.use_path(SAVE_PATH)
	await _wait(0.3)
	get_tree().reload_current_scene()
	if argument == "looks":
		await _looks()
	else:
		await _smoke()
	if argument == "play" and not _failed:
		await _play()
	if not _failed:
		print("AUTOPLAY OK: %d screenshots in %s" % [_shot_index, OUT_DIR])
	get_tree().quit(1 if _failed else 0)


func _smoke() -> void:
	await _wait(1.5)
	_expect_scene("MainMenu")
	await _shot("menu")
	await _key(KEY_DOWN)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _shot("menu_gamepad_focus")
	await _key(KEY_ENTER)
	await _wait(0.5)
	_expect_node("ShelfScreen")
	await _shot("shelf_empty")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _wait(0.5)
	_expect_node("SettingsScreen")
	await _shot("settings")
	for step: int in 9:
		await _key(KEY_DOWN)
	await _key(KEY_RIGHT)
	await _wait(0.3)
	await _shot("settings_slovak")
	await _key(KEY_LEFT)
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	_expect_node_gone("SettingsScreen")
	for step: int in 3:
		await _key(KEY_UP)
	await _key(KEY_ENTER)
	await _wait(1.2)
	_expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	await _shot("game_first_tip")
	# Drag the first brick offer onto the rug with the mouse.
	var card: Vector2 = _center(game.hud.cards[0])
	var target: Vector2 = _cell_point(game, Vector2i(5, 5))
	await _mouse_button(card, true)
	for step: int in 8:
		await _mouse_move(card.lerp(target, float(step + 1) / 8.0))
	await _shot("brick_dragging")
	await _mouse_button(target, false)
	_expect(game.build.mode == BuildInput.Mode.PIECE, "piece is held after the drag")
	# A tap on the ghost turns it.
	await _click(_cell_point(game, game.build.origin))
	await _shot("brick_turned")
	await _click(_center(game.hud.confirm_button))
	_expect(game.sim.grid.brick_count() > 0, "first brick placed with the mouse")
	await _wait(0.5)
	await _shot("brick_placed")
	# Undo gives the same offer back; place it again.
	await _click(_center(game.hud.undo_button))
	_expect(game.sim.grid.brick_count() == 0, "undo took the brick back")
	await _mouse_button(card, true)
	await _mouse_move(target)
	await _mouse_button(target, false)
	await _click(_center(game.hud.confirm_button))
	_expect(game.sim.grid.brick_count() > 0, "brick placed again after the undo")
	# The second brick with the keyboard.
	await _key(KEY_ENTER)
	await _key(KEY_DOWN)
	await _key(KEY_DOWN)
	await _key(KEY_LEFT)
	await _key(KEY_SHIFT)
	await _shot("brick_keyboard")
	var before: int = game.sim.grid.brick_count()
	await _key(KEY_ENTER)
	if game.sim.grid.brick_count() == before:
		# The spot was not free: move away and place again.
		for step: int in 3:
			await _key(KEY_RIGHT)
		await _key(KEY_ENTER)
	_expect(game.sim.grid.brick_count() > before, "second brick placed with the keyboard")
	await _wait(0.4)
	# A toy with the mouse: tap the toy, then a brick.
	await _click(_center(game.hud.toy_buttons[ToyCatalog.Toy.SOLDIER]))
	await _mouse_move(_cell_point(game, _brick_cell(game, 0), true))
	await _wait(0.2)
	await _shot("toy_ghost")
	await _click(_cell_point(game, _brick_cell(game, 0), true))
	await _click(_cell_point(game, _brick_cell(game, 1), true))
	_expect(game.sim.combat.towers.size() == 2, "two toys bought with the mouse")
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	await _shot("toys_placed")
	await _click(_center(game.hud.start_button))
	_expect(game.sim.phase == TdSim.Phase.WAVE, "wave started")
	await _wait(5.0)
	await _shot("wave_one")
	await _click(_center(game.hud.speed_button))
	game.time_boost = 3
	await _until(func() -> bool: return game.sim.phase != TdSim.Phase.WAVE, 60.0)
	game.time_boost = 1
	await _wait(0.6)
	await _shot("wave_cleared")
	# Pick a toy on the rug and upgrade it.
	await _click(_cell_point(game, game.sim.combat.towers[0].cell, true))
	_expect(game.build.selected != null, "toy selected")
	await _shot("toy_selected")
	await _click(_center(game.hud.branch_a))
	await _click(_center(game.hud.close_button))
	# Gamepad: cursor on the rug.
	await _pad(JOY_BUTTON_X)
	await _pad(JOY_BUTTON_DPAD_LEFT)
	await _shot("gamepad_cursor")
	await _pad(JOY_BUTTON_B)
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	_expect_node("PauseMenu")
	await _shot("pause")
	await _key(KEY_DOWN)
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _wait(0.5)
	await _shot("pause_confirm")
	await _key(KEY_RIGHT)
	await _key(KEY_ENTER)
	await _wait(1.5)
	_expect_scene("MainMenu")
	await _shot("menu_with_saved_run")


func _play() -> void:
	# Resume the saved run.
	var saved_bricks: int = (
		TdSim
		. from_dict(SimJson.dict_of(MetaProgress.saved_run(Save.data).get("sim")))
		. grid
		. brick_count()
	)
	await _key(KEY_ENTER)
	await _wait(1.2)
	_expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.wave == 2, "resumed in wave 2")
	_expect(game.sim.grid.brick_count() == saved_bricks, "bricks restored from the save")
	_expect(game.sim.combat.towers.size() == 2, "toys restored from the save")
	await _shot("resumed_run")
	# Lose: start the waves without building anything more.
	game.time_boost = 6
	var seen_sticker: bool = false
	while game.results() == null and not _failed:
		if game.sticker_picker() != null:
			if not seen_sticker:
				seen_sticker = true
				await _wait(0.4)
				await _shot("sticker_choice")
			await _key(KEY_ENTER)
			await _wait(0.3)
		elif game.sim.phase == TdSim.Phase.BUILD:
			game.start_wave()
		await _wait(0.25)
	_expect(game.sim.phase == TdSim.Phase.LOST, "the unattended run is lost")
	await _wait(2.0)
	await _shot("results_lost")
	_expect(MetaProgress.stars(Save.data) > 0, "a lost run still earns stars")
	# Spend the stars on the toy shelf.
	var stars: int = MetaProgress.stars(Save.data)
	Save.data["profile"]["stars"] = maxi(stars, 6)
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _wait(0.5)
	_expect_node("ShelfScreen")
	await _key(KEY_ENTER)
	await _wait(0.4)
	_expect(MetaProgress.is_unlocked(Save.data, "stud_coin"), "coin studs bought with stars")
	await _shot("shelf_bought")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	# The friendly upsell screen (shown by itself after a win in the free version).
	game.results().open_upsell()
	await _wait(0.6)
	await _shot("upsell")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	# Play again and win: everything unlocked, the bot builds, 8x speed.
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	RunRequest.forced_seed = WIN_SEED
	await _click(_center(game.results().again_button()))
	await _wait(1.5)
	_expect_scene("Game")
	game = _game()
	if game == null:
		return
	await _bot_run(game, WIN_BOT_SEED, "bedroom")
	_expect(game.sim.phase == TdSim.Phase.WON, "the bot wins the unlocked run")
	await _wait(3.0)
	await _shot("results_won")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	_expect_scene("MainMenu")
	await _shot("menu_after_win")
	await _room_select()
	if _failed:
		return
	# The daily run.
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _wait(1.5)
	_expect_scene("Game")
	game = _game()
	if game == null:
		return
	_expect(not game.daily_key.is_empty(), "daily run has a date")
	game.time_boost = 8
	while game.results() == null and not _failed:
		if game.sticker_picker() != null:
			await _key(KEY_ENTER)
		elif game.sim.phase == TdSim.Phase.BUILD:
			game.start_wave()
		await _wait(0.2)
	await _wait(2.0)
	await _shot("results_daily")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	_expect_node("ConfirmDialog")
	await _shot("quit_confirm")


## The room select screen, then a whole run in the kitchen with the bot.
func _room_select() -> void:
	await _key(KEY_ENTER)
	await _wait(1.2)
	_expect_node("RoomSelectScreen")
	await _shot("rooms")
	var rooms: RoomSelectScreen = get_tree().root.find_child("RoomSelectScreen", true, false)
	if rooms == null:
		return
	await _click(_center(rooms.harder_button()))
	await _shot("rooms_step_one")
	await _click(_center(rooms.easier_button()))
	await _click(_center(rooms.card(RoomCatalog.Room.KITCHEN)))
	await _wait(0.3)
	await _shot("rooms_kitchen")
	RunRequest.forced_seed = KITCHEN_SEED
	await _click(_center(rooms.start_button()))
	await _wait(1.6)
	_expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.room == RoomCatalog.Room.KITCHEN, "the kitchen run started")
	await _shot("kitchen_start")
	await _bot_run(game, KITCHEN_BOT_SEED, "kitchen")
	await _wait(3.0)
	await _shot("results_kitchen")
	game.results().open_stats()
	await _wait(0.6)
	_expect_node("StatsScreen")
	await _shot("stats")
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	_expect_scene("MainMenu")
	await _shot("menu_kitchen")


## Lets the bot play the run to the end, with pictures of chosen waves and big crowds.
func _bot_run(game: Game, bot_seed: int, label: String) -> void:
	game.bot = TdBot.new(bot_seed, true)
	game.time_boost = 4
	var shots: Dictionary[int, bool] = {}
	var busiest: int = 0
	while game.results() == null and not _failed:
		var wave: int = game.sim.wave
		var alive: int = game.sim.enemies.alive_count
		if game.sim.phase == TdSim.Phase.WAVE and alive > 9:
			if (wave in [5, 9, 12, 20]) and not shots.has(wave):
				shots[wave] = true
				await _shot("%s_wave_%02d" % [label, wave])
			if wave >= 13 and alive > busiest + 12:
				busiest = alive
				await _shot("%s_busy_%d_bugs" % [label, alive])
		await _wait(0.1)


## Every variant of every toy on one rug, the branch cards, then the bugs in a row.
func _looks() -> void:
	await _wait(0.5)
	RunRequest.forced_seed = KITCHEN_SEED
	for room: int in RoomCatalog.COUNT:
		Save.data["profile"]["best_wave"] = 20
		Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
		RunRequest.room = room
		SceneRouter.go_to_game()
		await _wait(1.6)
		var game: Game = _game()
		if game == null:
			return
		await _shot("looks_room_%d" % room)
		for toy: int in ToyCatalog.COUNT:
			for column: int in ToyCatalog.VARIANTS:
				var cell: Vector2i = Vector2i(1 + column * 2, 1 + toy + (toy + 1) / 2)
				game.sim.grid.place([cell], (toy + column) % 6, -1, 0)
				var tower: TdTower = TdTower.new()
				tower.toy = toy
				tower.level = ToyCatalog.level_of(column)
				tower.branch = ToyCatalog.branch_of(column)
				tower.cell = cell
				tower.aim = tower.center() + Vector2(0.4, 1.0)
				game.sim.combat.add(tower)
		game.room.refresh()
		await _wait(1.0)
		await _shot("looks_toys_%d" % room)
		if room == RoomCatalog.Room.BEDROOM:
			await _slovak_cards(game)
		for kind: int in EnemyCatalog.COUNT:
			for copy: int in 3:
				var slot: int = game.sim.enemies.spawn(
					kind, 1.0 + float(copy) * 3.4, 0.8 + float(kind) * 1.3, 0
				)
				game.sim.enemies.target_cell[slot] = 0
				if copy == 1:
					game.sim.enemies.make_champion(slot)
				if copy == 2:
					game.sim.enemies.shell[slot] = 0
					game.sim.enemies.hp[slot] *= 0.5
		await _wait(0.2)
		await _shot("looks_bugs_%d" % room)


## The longest texts: the branch cards of every toy in Slovak.
func _slovak_cards(game: Game) -> void:
	Settings.set_language("sk")
	for toy: int in ToyCatalog.COUNT:
		game.build.tap_cell(game.sim.combat.towers[toy * ToyCatalog.VARIANTS].cell)
		await _wait(0.2)
		await _shot("looks_cards_%s" % ToyCatalog.IDS[toy])
		game.build.cancel()
	Settings.set_language("en")


func _game() -> Game:
	var scene: Node = get_tree().current_scene
	if scene is Game:
		return scene
	_fail("the game scene is not open")
	return null


## Screen point (viewport units) of a cell of the rug.
func _cell_point(game: Game, cell: Vector2i, on_brick: bool = false) -> Vector2:
	var height: float = RoomSpace.BRICK_HEIGHT if on_brick else 0.0
	var fraction: Vector2 = game.room.screen_fraction(RoomSpace.cell_center(cell, height))
	return fraction * get_viewport().get_visible_rect().size


func _brick_cell(game: Game, skip: int) -> Vector2i:
	var left: int = skip
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		if game.sim.grid.brick[index] != 0 and game.sim.combat.tower_at(cell) == null:
			if left == 0:
				return cell
			left -= 1
	return Vector2i.ZERO


func _center(control: Control) -> Vector2:
	return control.get_global_rect().get_center()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _until(condition: Callable, timeout: float) -> void:
	var left: float = timeout
	while left > 0.0 and not condition.call():
		await _wait(0.1)
		left -= 0.1
	if left <= 0.0:
		_fail("timed out waiting")


func _key(keycode: Key) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)
		await _wait(0.06)
	await _wait(0.12)


func _pad(button: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventJoypadButton = InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await _wait(0.06)
	await _wait(0.12)


## Mouse events take window pixels; point is in viewport units.
func _to_window(point: Vector2) -> Vector2:
	return get_viewport().get_final_transform() * point


func _mouse_move(point: Vector2) -> void:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = _to_window(point)
	event.global_position = event.position
	event.relative = Vector2(24.0, 24.0)
	event.button_mask = (
		MOUSE_BUTTON_MASK_LEFT if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) else 0
	)
	Input.parse_input_event(event)
	await _wait(0.05)


func _mouse_button(point: Vector2, pressed: bool) -> void:
	await _mouse_move(point)
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = _to_window(point)
	event.global_position = event.position
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	Input.parse_input_event(event)
	await _wait(0.08)


func _click(point: Vector2) -> void:
	await _mouse_button(point, true)
	await _mouse_button(point, false)
	await _wait(0.12)


func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	_shot_index += 1
	var file: String = "%s/%02d_%s.png" % [OUT_DIR, _shot_index, label]
	var error: Error = image.save_png(ProjectSettings.globalize_path(file))
	if error != OK:
		_fail("cannot save %s" % file)


func _expect(condition: bool, what: String) -> void:
	if not condition:
		_fail("expected: %s" % what)


func _expect_scene(scene_name: String) -> void:
	var scene: Node = get_tree().current_scene
	if scene == null or scene.name != scene_name:
		_fail("expected scene %s, got %s" % [scene_name, scene.name if scene != null else "null"])


func _expect_node(node_name: String) -> void:
	var scene: Node = get_tree().current_scene
	if scene == null or scene.find_child(node_name, true, false) == null:
		_fail("expected node %s on screen" % node_name)


func _expect_node_gone(node_name: String) -> void:
	var scene: Node = get_tree().current_scene
	var found: Node = scene.find_child(node_name, true, false) if scene != null else null
	if found != null and not found.is_queued_for_deletion():
		_fail("node %s should be closed" % node_name)


func _fail(message: String) -> void:
	_failed = true
	printerr("AUTOPLAY FAIL: %s" % message)
