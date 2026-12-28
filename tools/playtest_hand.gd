class_name PlaytestHand
extends Node
## The hands and eyes of the scripted playtest (tools/autoplay.gd): simulated mouse,
## keyboard and gamepad, screenshots, and checks that remember a failure.

const OUT_DIR: String = "res://out/autoplay"
## Walks whose pictures show a real run take the kit that lies there.
const PACKING: Array[String] = [
	"gallery",
	"galleryrooms",
	"gallerylife",
	"gallerycrowd",
	"late",
	"grey",
	"second",
	"secondcellar",
	"secondbugs"
]

var packs_kit: bool = false

var _shot_index: int = 0
var _failed: bool = false
## Set for the walks in Slovak: every picture also lists the texts that do not fit their box.
var _scan_text: bool = false


func _game() -> Game:
	var scene: Node = get_tree().current_scene
	if scene is Game:
		var game: Game = scene
		if packs_kit and game.evening.together.page != null:
			# A run has six toys, so the pictures of it show six.
			game.evening.together.page.close()
		return game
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
	_check_size(image.get_size())
	_shot_index += 1
	var file: String = "%s/%02d_%s.png" % [OUT_DIR, _shot_index, label]
	var error: Error = image.save_png(ProjectSettings.globalize_path(file))
	if error != OK:
		_fail("cannot save %s" % file)
	if _scan_text:
		_scan_overflow(get_tree().root, label)


## A window that does not fit on the monitor is cut without a word: then the picture proves nothing.
## --size=WxH says what was asked for.
func _check_size(got: Vector2i) -> void:
	for word: String in OS.get_cmdline_user_args():
		if word.begins_with("--size="):
			var want: PackedStringArray = word.trim_prefix("--size=").split("x")
			var asked: Vector2i = Vector2i(int(want[0]), int(want[1]))
			if got != asked:
				_fail("the picture is %s, not %s: take a smaller size" % [got, asked])
			return
	_fail("say --size=WxH, or nobody knows whether the picture is whole")


## Prints every button and one-line label on show whose text is wider than its box, so the
## pictures of a long language are checked for cut text by numbers too.
func _scan_overflow(node: Node, label: String) -> void:
	for child: Node in node.get_children():
		_scan_overflow(child, label)
	var control: Control = node as Control
	if control == null or not control.is_visible_in_tree():
		return
	var text: String = ""
	var box: Control = control
	if control is Button:
		var button: Button = control
		text = button.text if button.autowrap_mode == TextServer.AUTOWRAP_OFF else ""
	elif control is Label:
		var line: Label = control
		var single: bool = line.autowrap_mode == TextServer.AUTOWRAP_OFF
		text = line.text if single else ""
	if text.is_empty() or box.size.x < 4.0:
		return
	var font: Font = box.get_theme_font(&"font")
	var size: int = box.get_theme_font_size(&"font_size")
	var room: float = box.size.x
	if box is Button:
		room -= box.get_theme_stylebox(&"normal").get_minimum_size().x
	for part: String in tr(text).split("\n"):
		var wide: float = font.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if wide > room + 1.0:
			print("TEXT OVERFLOW %s: %s '%s' %.0f > %.0f" % [label, box.name, part, wide, room])


func _expect(condition: bool, what: String) -> void:
	if not condition:
		_fail("expected: %s" % what)


## Waits for a scene that is still loading: on a busy PC a room takes some seconds.
func _expect_scene(scene_name: String) -> void:
	for turn: int in 40:
		if get_tree().current_scene != null and get_tree().current_scene.name == scene_name:
			break
		await _wait(0.2)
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


## Clicks a button of the current scene or of an open page by its node name.
func _press(node_name: String) -> void:
	var found: Node = get_tree().current_scene.find_child(node_name, true, false)
	if found is Control:
		var control: Control = found
		if not control.is_visible_in_tree():
			_fail("button %s is hidden" % node_name)
			return
		await _click(_center(control))
	else:
		_fail("no button %s on screen" % node_name)


## Lets the bot play the run to the end, with pictures of chosen waves and big crowds.
func _bot_run(game: Game, bot_seed: int, label: String) -> void:
	game.bot = TdBot.new(bot_seed, TdBot.Style.MAZER)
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
		await _watch_the_house(label)
		await _wait(0.1)


## A seed with which the bot reaches the end of this run: it is played on the side first, so
## the walk does not depend on yesterday's balance.
func _winning_seed(room: int, run_seed: int, first: int) -> int:
	for bot_seed: int in range(first, first + 12):
		var sim: TdSim = TdSim.new(run_seed, RunSetup.everything(), room)
		TdBot.new(bot_seed, TdBot.Style.MAZER).run(sim)
		if sim.phase == TdSim.Phase.WON:
			return bot_seed
	return first


## The ending after a win in the garden: a picture of the first and of the last line, then on.
func _watch_the_house(label: String) -> void:
	var house: HouseScreen = get_tree().root.find_child("HouseScreen", true, false)
	if house == null:
		return
	await _wait(2.5)
	await _shot("%s_ending_first" % label)
	await _wait(8.0)
	await _shot("%s_ending_last" % label)
	await _click(_center(house.continue_button()))
	await _wait(0.5)


## A run brought a toy: a picture of the two on the table, and the first one is taken.
func _take_gift(pad: bool = false) -> void:
	if get_tree().root.find_child("ToyGiftPage", true, false) == null:
		return
	await _shot("gift")
	if pad:
		await _pad(JOY_BUTTON_A)
	else:
		await _key(KEY_ENTER)
	await _wait(0.6)
	_expect(ToyGifts.waiting(Save.data, true) == 0, "the toy was taken")


## The control with this name on screen, a failure when it is missing.
func _find(node_name: String) -> Control:
	var found: Control = get_tree().current_scene.find_child(node_name, true, false) as Control
	if found == null:
		_fail("no control %s on screen" % node_name)
		found = Control.new()
	return found
