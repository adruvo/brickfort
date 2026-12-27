class_name PlaytestHands
extends PlaytestEndgame
## One kind of hand at a time, for the input audit:
##   touch: only fingers (screen touch and drag events), portrait. Drags bricks from the tray,
##          taps the ghost to turn it, undoes, aims and places toys, opens a toy, starts a wave.
##          A grey disc in the pictures is where the finger is (about 10 mm on a phone).
##   pad:   only a gamepad, from the menu through every page, a run, the pause and the results.
##          Every step checks that something has the focus or the cursor is on the rug.
##   tools\autoplay.cmd 540x960 touch      tools\autoplay.cmd 1280x800 pad

## A finger tip on a phone of 1080 pixels across, in viewport units.
const FINGER: float = 80.0
const HANDS_SEED: int = 1010

var _finger: Control
var _finger_at: Vector2 = Vector2(-999.0, -999.0)


func _touch_walk() -> void:
	await _wait(1.5)
	_finger = _FingerDisc.new()
	get_tree().root.add_child.call_deferred(_finger)
	await _expect_scene("MainMenu")
	await _shot("touch_menu")
	RunRequest.forced_seed = HANDS_SEED
	await _tap(_center(_find("Next")))
	await _wait(1.4)
	await _expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	await _shot("touch_first_screen")
	# Drag the first offer to (5, 5), aiming with the ghost above the finger as a player does.
	var card: Vector2 = _center(game.hud.cards[0])
	var goal: Vector2i = Vector2i(5, 5)
	await _touch(card, true)
	var aim: Vector2 = await _drag_to_goal(game, card, goal)
	await _shot("touch_drag_held")
	_expect(_uncovered(game, aim), "the finger covers no part of the first piece")
	await _touch(aim, false)
	_expect(game.build.mode == BuildInput.Mode.PIECE, "the piece is held after the drag")
	_expect(
		_held_middle(game) == goal, "the ghost lands where it was aimed (%s)" % _held_middle(game)
	)
	await _shot("touch_drag_released")
	# A tap on the ghost turns it, a tap on a free cell moves it there.
	await _tap(_cell_point(game, _held_middle(game)))
	await _shot("touch_ghost_turned")
	var moved: Vector2i = Vector2i(6, 8)
	await _tap(_cell_point(game, moved))
	_expect(_held_middle(game) == moved, "a tap moves the ghost (%s)" % _held_middle(game))
	await _shot("touch_ghost_moved")
	# The resting mouse of a touch screen PC reports itself in the middle of the tap.
	await _touch(_center(game.hud.confirm_button), true)
	_stray_mouse()
	await _touch(_center(game.hud.confirm_button), false)
	await _wait(0.15)
	_expect(game.sim.grid.brick_count() > 0, "the brick is placed by touch")
	await _wait(0.4)
	await _shot("touch_brick_placed")
	await _tap(_center(game.hud.undo_button))
	_expect(game.sim.grid.brick_count() == 0, "undo by touch")
	await _shot("touch_undone")
	# A tap on the coming bug tells about it in the lane.
	await _tap(_center(game.hud.strip) + Vector2(20.0, 0.0))
	await _shot("touch_bug_info")
	# The long piece is the one a finger hides most: drag it slowly over the rug.
	var long: int = _longest_offer(game)
	card = _center(game.hud.cards[long])
	await _touch(card, true)
	aim = await _drag_to_goal(game, card, Vector2i(5, 9))
	var held: Vector2i = game.build.origin
	_stray_mouse()
	await _wait(0.05)
	_expect(game.build.origin == held, "the mouse does not pull the piece from the finger")
	await _shot("touch_long_piece_held")
	_expect(_uncovered(game, aim), "the finger covers no part of the dragged piece")
	await _touch(aim, false)
	await _tap(_center(game.hud.confirm_button))
	var placed: int = game.sim.grid.brick_count()
	_expect(placed > 0, "the long piece is placed by touch")
	# Toys: tap the soldier, tap a brick.
	await _tap(_center(game.hud.toy_buttons[ToyCatalog.Toy.SOLDIER]))
	await _shot("touch_toy_armed")
	var coins: int = game.sim.coins
	var spot: Vector2i = _brick_cell(game, 0)
	await _tap(_cell_point(game, spot, true))
	await _shot("touch_toy_first_tap")
	if game.sim.combat.towers.is_empty():
		await _tap(_cell_point(game, spot, true))
	_expect(game.sim.combat.towers.size() == 1, "a toy bought by touch")
	_expect(game.sim.coins < coins, "the toy was paid")
	await _shot("touch_toy_placed")
	# A slip of the finger on the rug while a toy is in hand.
	var slip: Vector2i = _brick_cell(game, 1)
	await _touch(_cell_point(game, slip, true), true)
	await _touch_drag(_cell_point(game, slip, true) + Vector2(70.0, 40.0))
	await _touch(_cell_point(game, slip, true) + Vector2(70.0, 40.0), false)
	await _shot("touch_toy_slip")
	print("HANDS toys after a slip: %d" % game.sim.combat.towers.size())
	if game.build.mode != BuildInput.Mode.IDLE:
		await _tap(_center(game.hud.cancel_button))
	# Open the toy: what it does, the upgrades, selling.
	await _tap(_cell_point(game, game.sim.combat.towers[0].cell, true))
	_expect(game.build.selected != null, "a tap on a toy opens it")
	await _shot("touch_toy_open")
	var sell: Button = game.hud.tower.sell_button
	coins = game.sim.coins
	await _tap(_center(sell))
	await _shot("touch_sell_first_tap")
	print("HANDS toys after one tap on sell: %d" % game.sim.combat.towers.size())
	if game.build.selected != null:
		await _tap(_center(game.hud.tower.close_button))
	await _tap(_center(game.hud.start_button))
	_expect(game.sim.phase == TdSim.Phase.WAVE, "the wave starts by touch")
	await _wait(3.0)
	await _shot("touch_wave")
	await _tap_a_bug(game)
	await _shot("touch_flick")
	var beside: bool = game.hud.pace_button.is_visible_in_tree()
	await _tap(_center(game.hud.pace_button if beside else game.hud.speed_button))
	_expect(Game.chosen_speed == 2, "a tap makes the game faster")
	await _tap(_center(game.hud.pause_button))
	await _wait(0.5)
	_expect_node("PauseMenu")
	await _shot("touch_pause")
	await _tap(
		_center(_first_button(get_tree().current_scene.find_child("PauseMenu", true, false)))
	)
	await _wait(0.5)
	_expect_node_gone("PauseMenu")
	game.time_boost = 6
	await _until(func() -> bool: return game.sim.phase != TdSim.Phase.WAVE, 90.0)
	game.time_boost = 1
	await _wait(0.6)
	await _shot("touch_wave_cleared")


## A finger on a bug flicks it back.
func _tap_a_bug(game: Game) -> void:
	for attempt: int in 40:
		for slot: int in game.sim.enemies.count:
			if not game.sim.enemies.is_alive(slot):
				continue
			var body: Vector3 = Vector3(0.0, FlickAim.BODY, 0.0)
			var at: Vector2 = game.room.screen_fraction(game.room.enemies.spot(slot) + body)
			await _tap(at * get_viewport().get_visible_rect().size)
			if game.sim.flicks.charges < TdFlick.MOST:
				return
		await _wait(0.25)
	_expect(false, "a tap on a bug flicks it")


## What Windows sends for a pointer that nobody moves when some window opens or closes. It used
## to cancel the tap that was under way: the reason this walk failed now and then.
func _stray_mouse() -> void:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = Vector2(100.0, 300.0)
	event.global_position = event.position
	Input.parse_input_event(event)


## Moves the finger from a card towards the goal cell until the held piece sits on it. Returns
## where the finger is.
func _drag_to_goal(game: Game, from: Vector2, goal: Vector2i) -> Vector2:
	var target: Vector2 = _cell_point(game, goal)
	var at: Vector2 = from
	for step: int in 10:
		at = from.lerp(target, float(step + 1) / 10.0)
		await _touch_drag(at)
	# Correct like a player watching the ghost, a few small moves at most.
	for attempt: int in 12:
		var middle: Vector2i = _held_middle(game)
		if middle == goal:
			break
		var off: Vector2 = target - _cell_point(game, middle)
		at += off.limit_length(40.0)
		await _touch_drag(at)
	print("HANDS finger %s above the goal cell for %s" % [target - at, goal])
	return at


## True when no cell of the held piece lies under the finger tip.
func _uncovered(game: Game, finger: Vector2) -> bool:
	var build: BuildInput = game.build
	if build.mode != BuildInput.Mode.PIECE:
		return false
	var piece: BrickPiece = game.sim.brick_offer[build.offer]
	var closest: float = 9999.0
	for cell: Vector2i in piece.cells_at(build.rotation, build.origin):
		closest = minf(closest, _cell_point(game, cell).distance_to(finger))
	print("HANDS closest cell of the held piece: %.0f from the finger" % closest)
	return closest > FINGER


func _held_middle(game: Game) -> Vector2i:
	var build: BuildInput = game.build
	if build.mode != BuildInput.Mode.PIECE:
		return Vector2i(-1, -1)
	var piece: BrickPiece = game.sim.brick_offer[build.offer]
	var extent: Vector2i = BrickCatalog.extent(piece.shape, build.rotation)
	@warning_ignore("integer_division")
	return build.origin + Vector2i((extent.x - 1) / 2, (extent.y - 1) / 2)


func _longest_offer(game: Game) -> int:
	var best: int = 0
	var length: int = 0
	for index: int in game.sim.brick_offer.size():
		var extent: Vector2i = BrickCatalog.extent(game.sim.brick_offer[index].shape, 0)
		if maxi(extent.x, extent.y) > length:
			length = maxi(extent.x, extent.y)
			best = index
	return best


func _first_button(root: Node) -> Control:
	if root == null:
		_fail("no menu to tap")
		return Control.new()
	for found: Node in root.find_children("*", "Button", true, false):
		var button: Button = found as Button
		if button != null and button.is_visible_in_tree():
			return button
	_fail("no button in %s" % root.name)
	return Control.new()


func _touch(point: Vector2, pressed: bool) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = 0
	event.position = _to_window(point)
	event.pressed = pressed
	Input.parse_input_event(event)
	_show_finger(point if pressed else Vector2(-999.0, -999.0))
	await _wait(0.08)


func _touch_drag(point: Vector2) -> void:
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.index = 0
	event.position = _to_window(point)
	event.relative = _to_window(point) - _to_window(_finger_at)
	event.screen_relative = event.relative
	Input.parse_input_event(event)
	_show_finger(point)
	await _wait(0.05)


func _tap(point: Vector2) -> void:
	await _touch(point, true)
	await _touch(point, false)
	await _wait(0.15)


func _show_finger(point: Vector2) -> void:
	_finger_at = point
	if _finger != null:
		_finger.position = point
		_finger.queue_redraw()


## Gamepad only: the menu, every page, a run, the pause and the results.
func _pad_walk() -> void:
	await _wait(1.5)
	await _expect_scene("MainMenu")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_DPAD_UP)
	_focus_kept("menu")
	await _shot("pad_menu")
	for page: String in ["Rooms", "Challenges", "Shelf", "Trophies", "Puzzles", "Settings"]:
		await _pad_to(page)
		await _pad(JOY_BUTTON_A)
		await _wait(0.6)
		_focus_kept(page)
		await _shot("pad_page_%s" % page.to_lower())
		for step: int in 4:
			await _pad(JOY_BUTTON_DPAD_DOWN)
		_focus_kept(page + " after moving down")
		await _shot("pad_page_%s_down" % page.to_lower())
		if page == "Settings":
			await _pad_settings_to_the_end()
		await _pad(JOY_BUTTON_B)
		await _wait(0.5)
		_focus_kept("menu after " + page)
	await _pad(JOY_BUTTON_B)
	await _wait(0.4)
	_expect_node("ConfirmDialog")
	_focus_kept("quit dialog")
	await _shot("pad_quit_dialog")
	await _pad(JOY_BUTTON_B)
	await _wait(0.4)
	_focus_kept("menu after the quit dialog")
	await _pad_puzzle()
	RunRequest.forced_seed = HANDS_SEED
	await _pad_to("Next")
	await _pad(JOY_BUTTON_A)
	await _wait(1.5)
	await _expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	_focus_kept("game start")
	await _shot("pad_game")
	# A brick: A takes the focused offer, the pad moves it, X turns it, A places it.
	await _pad(JOY_BUTTON_A)
	_expect(game.build.mode == BuildInput.Mode.PIECE, "A on an offer holds the piece")
	for button: JoyButton in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_X]:
		await _pad(button)
	await _shot("pad_piece")
	var before: int = game.sim.grid.brick_count()
	await _pad(JOY_BUTTON_A)
	for button: JoyButton in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT]:
		if game.sim.grid.brick_count() == before:
			for step: int in 2:
				await _pad(button)
			await _pad(JOY_BUTTON_A)
	_expect(game.sim.grid.brick_count() > before, "a brick placed with the pad")
	_focus_kept("after the brick")
	await _shot("pad_brick_placed")
	# A toy: walk the focus to the soldier, A, A on the nearest brick.
	await _pad_to_control(game.hud.toy_buttons[ToyCatalog.Toy.SOLDIER])
	await _pad(JOY_BUTTON_A)
	_expect(game.build.mode == BuildInput.Mode.TOY, "A on a toy arms it")
	await _shot("pad_toy_armed")
	await _pad(JOY_BUTTON_A)
	_expect(game.sim.combat.towers.size() == 1, "a toy bought with the pad")
	if game.build.mode != BuildInput.Mode.IDLE:
		await _pad(JOY_BUTTON_B)
	_focus_kept("after the toy")
	await _shot("pad_toy_placed")
	# The cursor on the rug opens the toy.
	await _pad(JOY_BUTTON_X)
	await _pad_cursor_to(game, game.sim.combat.towers[0].cell)
	await _pad(JOY_BUTTON_A)
	_expect(game.build.selected != null, "A on a toy opens it")
	_focus_kept("toy panel")
	await _shot("pad_toy_open")
	await _pad(JOY_BUTTON_B)
	_focus_kept("after closing the toy")
	await _pad_to_control(game.hud.start_button)
	await _pad(JOY_BUTTON_A)
	_expect(game.sim.phase == TdSim.Phase.WAVE, "the wave starts with the pad")
	await _wait(1.0)
	_focus_kept("wave")
	await _shot("pad_wave")
	await _pad(JOY_BUTTON_Y)
	await _pad(JOY_BUTTON_START)
	await _wait(0.5)
	_expect_node("PauseMenu")
	_focus_kept("pause")
	await _shot("pad_pause")
	for step: int in 6:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	_focus_kept("pause after moving down")
	await _pad_to("Restart")
	await _pad(JOY_BUTTON_A)
	await _wait(0.4)
	_focus_kept("restart dialog")
	await _shot("pad_restart_dialog")
	await _pad(JOY_BUTTON_B)
	await _wait(0.4)
	_focus_kept("pause after the restart dialog")
	await _pad_to_control(_button_with_text(_find("PauseMenu"), "MENU_SETTINGS"))
	await _pad(JOY_BUTTON_A)
	await _wait(0.5)
	_focus_kept("settings from the pause")
	await _shot("pad_pause_settings")
	await _pad(JOY_BUTTON_B)
	await _wait(0.5)
	_focus_kept("pause after the settings")
	await _pad(JOY_BUTTON_B)
	await _wait(0.5)
	_expect_node_gone("PauseMenu")
	_focus_kept("after the pause")
	game.time_boost = 6
	await _until(func() -> bool: return game.sim.phase != TdSim.Phase.WAVE, 90.0)
	game.time_boost = 1
	await _wait(0.8)
	_focus_kept("second build phase")
	await _shot("pad_second_build")
	await _pad_sticker(game)
	# The rest by the bot, then the results with the pad.
	game.bot = TdBot.new(FIRST_BOT_SEED, TdBot.Style.NOVICE)
	game.time_boost = 8
	await _until(func() -> bool: return game.results() != null, 400.0)
	game.time_boost = 1
	await _wait(3.0)
	await _take_gift(true)
	_focus_kept("results")
	await _shot("pad_results")
	for step: int in 3:
		await _pad(JOY_BUTTON_DPAD_RIGHT)
	_focus_kept("results after moving")
	await _shot("pad_results_moved")
	# The row of numbers in the tray has the same name.
	var numbers: Control = game.results().find_child("Stats", true, false)
	await _pad_to_control(numbers)
	await _pad(JOY_BUTTON_A)
	await _wait(0.5)
	_expect_node("StatsScreen")
	_focus_kept("statistics")
	await _shot("pad_stats")
	await _pad(JOY_BUTTON_B)
	await _wait(0.4)
	_focus_kept("results after the statistics")
	await _pad_to_control(game.results().menu_button())
	await _pad(JOY_BUTTON_A)
	await _wait(1.6)
	await _expect_scene("MainMenu")
	_focus_kept("menu after the run")
	await _shot("pad_menu_after_run")


## Down through every row of the settings, then the credits from the last one.
func _pad_settings_to_the_end() -> void:
	for step: int in 40:
		if get_viewport().gui_get_focus_owner() == _find("Credits"):
			break
		await _pad(JOY_BUTTON_DPAD_DOWN)
	_expect(get_viewport().gui_get_focus_owner() == _find("Credits"), "the pad reaches the credits")
	await _shot("pad_settings_end")
	await _pad(JOY_BUTTON_A)
	await _wait(0.5)
	_expect_node("CreditsScreen")
	_focus_kept("credits")
	await _shot("pad_credits")
	await _pad(JOY_BUTTON_B)
	await _wait(0.4)
	_focus_kept("settings after the credits")


## The first puzzle box: a hint, a try that fails, back to the menu through the pause.
func _pad_puzzle() -> void:
	await _pad_to("Puzzles")
	await _pad(JOY_BUTTON_A)
	await _wait(0.5)
	await _pad_to("Puzzle0")
	await _pad(JOY_BUTTON_A)
	await _wait(1.5)
	var game: Game = _game()
	if game == null:
		return
	_focus_kept("puzzle start")
	await _pad_to_control(game.hud.hint_button)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	_focus_kept("puzzle hint")
	await _shot("pad_puzzle_hint")
	await _pad_to_control(game.hud.start_button)
	await _pad(JOY_BUTTON_A)
	await _wait(1.0)
	_focus_kept("puzzle wave")
	await _shot("pad_puzzle_wave")
	game.time_boost = 4
	await _until(func() -> bool: return game.sim.phase == TdSim.Phase.BUILD, 40.0)
	game.time_boost = 1
	_focus_kept("puzzle after a failed try")
	await _pad(JOY_BUTTON_START)
	await _wait(0.5)
	_focus_kept("puzzle pause")
	await _pad_to_control(_button_with_text(_find("PauseMenu"), "PAUSE_TO_MENU"))
	await _pad(JOY_BUTTON_A)
	await _wait(1.6)
	await _expect_scene("MainMenu")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	_focus_kept("menu after the puzzle")


## The bot plays up to the first sticker, then the pad starts the wave and picks it.
func _pad_sticker(game: Game) -> void:
	var bot: TdBot = TdBot.new(FIRST_BOT_SEED, TdBot.Style.MAZER)
	for wave: int in 6:
		bot.play_build(game.sim)
		game.build.changed.emit()
		game.build.reset()
		game.hud.start_button.grab_focus()
		await _pad(JOY_BUTTON_A)
		game.time_boost = 8
		await _until(func() -> bool: return game.sim.phase != TdSim.Phase.WAVE, 90.0)
		game.time_boost = 1
		await _wait(Game.STICKER_WAIT + 0.6)
		if game.sticker_picker() != null:
			break
	_expect(game.sticker_picker() != null, "a sticker choice in the first waves")
	_focus_kept("sticker picker")
	await _shot("pad_sticker")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	_focus_kept("sticker picker after moving")
	await _pad(JOY_BUTTON_A)
	await _wait(0.5)
	_expect(game.sim.stickers.size() > 0, "the sticker was picked")
	_focus_kept("after the sticker")
	await _shot("pad_after_sticker")


## Moves the rug cursor with the d-pad. In landscape the room is seen from the side.
func _pad_cursor_to(game: Game, cell: Vector2i) -> void:
	for step: int in 30:
		var off: Vector2i = cell - game.build.cursor
		if off == Vector2i.ZERO:
			return
		var screen: Vector2i = off if game.hud.is_portrait() else Vector2i(-off.y, off.x)
		if screen.x != 0:
			await _pad(JOY_BUTTON_DPAD_RIGHT if screen.x > 0 else JOY_BUTTON_DPAD_LEFT)
		else:
			await _pad(JOY_BUTTON_DPAD_DOWN if screen.y > 0 else JOY_BUTTON_DPAD_UP)
	_fail("the rug cursor does not reach %s" % cell)


## Fails when nothing has the focus and the rug cursor is not on show either.
func _focus_kept(where: String) -> void:
	var owner: Control = get_viewport().gui_get_focus_owner()
	var game: Game = get_tree().current_scene as Game
	var on_rug: bool = game != null and game.build.mode != BuildInput.Mode.IDLE
	if owner == null and not on_rug:
		_fail("the focus is lost: %s" % where)
	elif owner != null and not owner.is_visible_in_tree():
		_fail("the focus is on a hidden control: %s (%s)" % [where, owner.name])
	elif owner != null:
		print("HANDS focus %s: %s" % [where, owner.name])


func _pad_to(node_name: String) -> void:
	await _pad_to_control(_find(node_name))


## Steps the focus with the d-pad towards a control, as a player would: the longer way first,
## the other one when the focus did not move.
func _pad_to_control(target: Control) -> void:
	var stuck: bool = false
	var been: Array[Control] = []
	for step: int in 16:
		var owner: Control = get_viewport().gui_get_focus_owner()
		if owner == target:
			return
		if owner == null:
			await _pad(JOY_BUTTON_DPAD_DOWN)
			continue
		var off: Vector2 = _center(target) - _center(owner)
		var across: bool = absf(off.x) > absf(off.y)
		# Back where it was: the other direction, as a person would try.
		if stuck or owner in been:
			across = not across
		been.append(owner)
		var button: JoyButton = JOY_BUTTON_DPAD_DOWN if off.y > 0.0 else JOY_BUTTON_DPAD_UP
		if across:
			button = JOY_BUTTON_DPAD_RIGHT if off.x > 0.0 else JOY_BUTTON_DPAD_LEFT
		await _pad(button)
		stuck = get_viewport().gui_get_focus_owner() == owner
	if get_viewport().gui_get_focus_owner() != target:
		_fail("the d-pad does not reach %s" % target.name)


class _FingerDisc:
	extends Control

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 100
		top_level = true

	func _draw() -> void:
		draw_circle(Vector2.ZERO, FINGER, Color(0.2, 0.2, 0.2, 0.35))
