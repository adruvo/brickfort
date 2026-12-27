class_name BuildInput
extends Node
## Turns pointer, touch, keyboard and gamepad input into building: bricks with a ghost, toys,
## a toy to upgrade or sell. Asks the sim for every rule and draws through RoomView and the HUD.

## The sim changed (brick placed, toy bought, sold or upgraded, brick skipped).
signal changed

enum Mode { IDLE, PIECE, TOY, CURSOR }

## How far above the finger a dragged piece floats, measured to its lowest row on screen, so
## the finger never covers any of it (a 4-long brick too).
const TOUCH_LIFT: float = 150.0
const TAP_PIXELS: float = 16.0
## A dragged piece slides along the edge while the pointer is this many cells off the rug.
const EDGE_CELLS: int = 4
const NO_HINT: Vector4i = Vector4i(-1, 0, 0, 0)

var sim: TdSim
var room: RoomView
var hud: GameHud
var mode: Mode = Mode.IDLE
var offer: int = -1
var rotation: int = 0
var origin: Vector2i = Vector2i(4, 6)
var cursor: Vector2i = Vector2i(5, 7)
var armed_toy: int = -1
var selected: TdTower
## The brick that was picked up from the rug, in Mode.PIECE.
var lifts: LiftHand = LiftHand.new()
## Set while a menu or dialog is open over the game.
var blocked: bool = false
## Text of a puzzle box, and the spot its last hint points at: where a brick goes as
## (index in PuzzleDef.pieces, rotation, x, y), or a toy as (toy, column, x, y).
var puzzle_tip: String = ""
var hint_brick: Vector4i = NO_HINT
var hint_toy: Vector4i = NO_HINT
## What BuildView draws from: the words about the last refusal, and how the player holds things.
## Sell was pressed once on a toy that gives back less than it cost; the second sells.
var sell_armed: bool = false
var by_keys: bool = false
var ghost_cell: Vector2i = Vector2i(-9, -9)
## One of the toy in the hand was bought since it was picked up.
var toy_known: bool = false
var note: String = ""
var note_bad: bool = false

var _dragging: bool = false
var _from_card: bool = false
var _press_on_ghost: bool = false
var _grab: Vector2i = Vector2i.ZERO
## Screen distance between the finger and the cell it holds the piece by; 0 for the mouse and
## for a ghost picked up where it lies, so a piece never jumps when it is touched.
var _lift: float = 0.0
## Where a finger came down off the ghost: a tap moves the piece there, a drag lifts it.
var _press_cell: Vector2i = LiftHand.NONE
var _moved: float = 0.0
var _touch: bool = false
var _ghost_valid: bool = false
## The press of the button flicked a bug: letting go of it does nothing more.
var _flicked: bool = false
var _aim: FlickAim = FlickAim.new()


func bind(run_sim: TdSim, room_view: RoomView, game_hud: GameHud) -> void:
	sim = run_sim
	room = room_view
	hud = game_hud
	hud.piece_pressed.connect(
		func(index: int) -> void:
			pick_piece(index, Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	)
	hud.skip_pressed.connect(skip)
	hud.undo_pressed.connect(undo)
	hud.toy_pressed.connect(arm_toy)
	hud.rotate_pressed.connect(rotate_piece)
	hud.confirm_pressed.connect(confirm_piece)
	hud.cancel_pressed.connect(cancel)
	hud.upgrade_pressed.connect(upgrade_selected)
	hud.sell_pressed.connect(sell_selected)
	hud.close_tower_pressed.connect(cancel)


# Actions (also used by tests and the scripted playtest)


func pick_piece(index: int, by_pointer: bool = false) -> void:
	if not sim.can_place_bricks() or index < 0 or index >= sim.brick_offer.size():
		return
	_reset()
	mode = Mode.PIECE
	offer = index
	rotation = 0
	var hinted: BrickPiece = BuildView.hinted(self)
	if hinted != null and sim.brick_offer[offer] == hinted:
		rotation = hint_brick.y
	_grab = HeldPiece.grip(held(), rotation, _touch, hud.is_portrait())
	_lift = TOUCH_LIFT if by_pointer and _touch else 0.0
	origin = _clamped(cursor - _grab)
	if hinted != null and sim.brick_offer[offer] == hinted:
		origin = Vector2i(hint_brick.z, hint_brick.w)
	_dragging = by_pointer
	_from_card = by_pointer
	_moved = 0.0
	GameSfx.play(&"brick_pick")
	if not by_pointer:
		get_viewport().gui_release_focus()
	update_view()


## The piece in the hand, new or lifted. Null for none.
func held() -> BrickPiece:
	if lifts.brick != null:
		return lifts.brick.piece
	return sim.brick_offer[offer] if offer >= 0 and offer < sim.brick_offer.size() else null


func is_dragging_brick() -> bool:
	return lifts.brick != null and _dragging and not lifts.carried


## Picks up a brick that lies on the rug, with its toys. False when none can be picked up here.
func lift_brick(cell: Vector2i, by_pointer: bool = false) -> bool:
	var brick: LyingBrick = sim.lift.brick_at(sim, cell)
	if brick == null:
		return false
	_reset()
	mode = Mode.PIECE
	lifts.brick = brick
	rotation = brick.rotation
	origin = brick.origin
	_grab = cell - origin
	_lift = 0.0
	_dragging = by_pointer
	_from_card = false
	_moved = TAP_PIXELS
	GameSfx.play(&"brick_lift", 0.05)
	get_viewport().gui_release_focus()
	update_view()
	return true


func move_piece_to(cell: Vector2i) -> void:
	if mode != Mode.PIECE:
		return
	_set_origin(cell - _center_offset())


func rotate_piece() -> void:
	if mode != Mode.PIECE:
		return
	var middle: Vector2i = origin + _center_offset()
	rotation = (rotation + 1) % 4
	origin = _clamped(middle - _center_offset())
	if _dragging:
		_grab = HeldPiece.grip(held(), rotation, _touch, hud.is_portrait())
	GameSfx.play(&"brick_rotate")
	update_view()


func confirm_piece() -> bool:
	if mode != Mode.PIECE:
		return false
	var lifted: bool = lifts.brick != null
	if lifted and lifts.is_home(rotation, origin):
		cancel()
		return false
	var laid: bool = (
		sim.lift.move(sim, lifts.brick, rotation, origin)
		if lifted
		else sim.place_brick(offer, rotation, origin)
	)
	if not laid:
		GameSfx.play(&"brick_bad")
		update_view()
		return false
	cursor = origin + _center_offset()
	BuildTips.mark("lift" if lifted else "brick")
	if sim.wave >= 2:
		BuildTips.mark("maze")
	var stay: bool = lifted and by_keys
	_reset()
	if stay:
		mode = Mode.CURSOR
	changed.emit()
	update_view()
	if not stay:
		_refocus()
	return true


func skip() -> void:
	if sim.skip_brick():
		GameSfx.play(&"coin")
		_done()


func undo() -> void:
	if sim.undo_brick():
		GameSfx.play(&"brick_pick")
		_done()


## Puts everything down: the held piece goes back to the tray, the toy is disarmed.
func cancel() -> void:
	if mode == Mode.IDLE and selected == null:
		return
	var on_rug: bool = lifts.brick != null and by_keys
	_reset()
	Audio.play_ui(&"ui_back")
	if on_rug:
		mode = Mode.CURSOR
	update_view()
	if not on_rug:
		_refocus()


func arm_toy(toy: int) -> void:
	if armed_toy == toy and mode == Mode.TOY:
		cancel()
		return
	if not sim.setup.allows_toy(toy) or sim.is_over():
		return
	_reset()
	mode = Mode.TOY
	armed_toy = toy
	by_keys = not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not _touch
	if by_keys:
		cursor = sim.combat.free_brick_near(cursor)
		get_viewport().gui_release_focus()
	update_view()


func tap_cell(cell: Vector2i) -> void:
	if not TdGrid.in_bounds(cell):
		if mode == Mode.IDLE and selected != null:
			cancel()
		return
	var tower: TdTower = sim.combat.tower_at(cell)
	if tower != null:
		_reset()
		selected = tower
		BuildTips.mark("upgrade")
		Audio.play_ui(&"ui_click")
		update_view()
		_refocus()
		return
	if mode == Mode.TOY:
		_buy_at(cell)
	elif selected == null and lift_brick(cell):
		# It hangs on the mouse now, the next click lays it.
		lifts.carried = not by_keys and not _touch
		_dragging = lifts.carried
	elif selected == null and not LiftHand.refusal(sim, cell).is_empty():
		GameSfx.play(&"brick_bad")
		note = LiftHand.refusal(sim, cell)
		note_bad = true
		update_view()
	elif selected != null or mode == Mode.CURSOR:
		cancel()


func upgrade_selected(branch: int = ToyCatalog.Branch.A) -> void:
	if selected != null and sim.upgrade_toy(selected.cell, branch):
		sell_armed = false
		GameSfx.play(&"toy_upgrade")
		changed.emit()
		update_view()
		_refocus()


## Sells the open toy. One that gives back less than was spent on it asks for a second press.
func sell_selected() -> void:
	if selected == null:
		return
	if not sell_armed and sim.sell_value(selected) < selected.spent:
		sell_armed = true
		Audio.play_ui(&"ui_click")
		update_view()
		return
	if sim.sell_toy(selected.cell):
		GameSfx.play(&"toy_sell")
		_done()


## False when there is no bug or no flick left.
func flick(slot: int) -> bool:
	if slot < 0 or not sim.flicks.use(sim, slot):
		return false
	GameSfx.play(&"flick", 0.08)
	BuildTips.mark("flick")
	return true


## Drops any mode when the phase changes or a menu opens.
func reset() -> void:
	_reset()
	update_view()


# Input


func _process(_delta: float) -> void:
	if sim != null:
		_aim.follow(self, not _touch and not by_keys)


## Events before the GUI sees them. Returns true when the event is used up.
func handle_input(event: InputEvent) -> bool:
	if blocked or sim == null:
		return false
	if event is InputEventScreenTouch:
		_touch = true
		var finger: InputEventScreenTouch = event
		if finger.pressed and finger.index > 0 and _dragging and mode == Mode.PIECE:
			# The other thumb turns what the first one carries.
			rotate_piece()
			return true
	elif event is InputEventMouseButton or event is InputEventMouseMotion:
		_touch = event.device == InputEvent.DEVICE_ID_EMULATION
		return _pointer_input(event)
	elif (
		event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion
	):
		return _key_input(event)
	return false


## Pointer events the HUD did not take: presses and moves over the room.
func handle_room_input(event: InputEvent) -> void:
	if blocked or sim == null:
		return
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		_aim.pointer = _fraction(motion.position)
		if mode == Mode.TOY and not _dragging:
			by_keys = false
			_hover_toy(room.pick_cell(_aim.pointer))
	if not event is InputEventMouseButton:
		return
	var button: InputEventMouseButton = event
	if button.button_index == MOUSE_BUTTON_RIGHT and button.pressed:
		if mode == Mode.PIECE:
			rotate_piece()
		else:
			cancel()
		return
	if button.button_index != MOUSE_BUTTON_LEFT:
		return
	by_keys = false
	_aim.pointer = _fraction(button.position)
	if button.pressed:
		var free: bool = mode == Mode.IDLE or (mode == Mode.TOY and not _touch)
		_flicked = free and flick(_aim.under(self, FlickAim.TOUCH if _touch else FlickAim.MOUSE))
		if mode == Mode.IDLE or mode == Mode.CURSOR:
			lifts.press(sim, room, room.pick_cell(_aim.pointer), button.position)
	if _flicked:
		return
	if mode == Mode.TOY and button.pressed and _touch:
		# A finger shows the toy and its reach while it is down; lifting it buys.
		_hover_toy(room.pick_cell(_fraction(button.position)))
		return
	if mode == Mode.PIECE:
		if button.pressed:
			_press_piece(room.pick_cell(_fraction(button.position), false))
		return
	if not button.pressed:
		tap_cell(room.pick_cell(_fraction(button.position)))


## The mouse or the finger, wherever it is. True when the event is used up.
func _pointer_input(event: InputEvent) -> bool:
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		var pulled: Vector2i = lifts.dragged(motion.position, _touch)
		if mode != Mode.PIECE and pulled != LiftHand.NONE:
			by_keys = false
			lift_brick(pulled, true)
		if mode == Mode.PIECE and _dragging:
			_drag(motion)
	elif event is InputEventMouseButton:
		var button: InputEventMouseButton = event
		if button.button_index != MOUSE_BUTTON_LEFT or button.pressed:
			return false
		lifts.release()
		if mode == Mode.PIECE and _dragging:
			return _let_go(button.position)
	return false


func _drag(motion: InputEventMouseMotion) -> void:
	_moved += motion.relative.length()
	if not _from_card and _moved < TAP_PIXELS:
		return
	if lifts.brick != null and _touch:
		var high: float = hud.get_viewport_rect().size.y
		_lift = maxf(_lift, lifts.rise(room, motion.position, _grab, rotation, high))
	var at: Vector2 = lifts.steady(motion.position, _touch) - Vector2(0.0, _lift)
	var cell: Vector2i = room.pick_cell(_fraction(at), false, EDGE_CELLS)
	if TdGrid.in_bounds(cell):
		_set_origin(cell - _grab)


## A new piece stays where it is let go and waits for a word, a lifted brick lies there at once.
func _let_go(at: Vector2) -> bool:
	if lifts.brick != null and _moved >= TAP_PIXELS:
		if hud.free_rect().has_point(_fraction(at)):
			_dragging = false
			lifts.carried = false
			confirm_piece()
			return true
		if lifts.carried:
			# On its way to a button of the tray.
			return false
		cancel()
		return true
	_dragging = false
	if not _from_card and _moved < TAP_PIXELS:
		if _press_on_ghost:
			rotate_piece()
		elif TdGrid.in_bounds(_press_cell):
			_set_origin(_press_cell - _center_offset())
	_press_cell = LiftHand.NONE
	update_view()
	return false


func _press_piece(cell: Vector2i) -> void:
	if not TdGrid.in_bounds(cell) or lifts.carried:
		return
	_dragging = true
	_from_card = false
	_moved = 0.0
	_press_on_ghost = held().cells_at(rotation, origin).has(cell)
	_press_cell = LiftHand.NONE
	_lift = 0.0
	if _press_on_ghost:
		_grab = cell - origin
	elif _touch:
		# Wait: a tap puts the piece here, a drag lifts it above the finger.
		_press_cell = cell
		_grab = HeldPiece.grip(held(), rotation, _touch, hud.is_portrait())
		_lift = TOUCH_LIFT
	else:
		_grab = _center_offset()
		_set_origin(cell - _grab)


func _key_input(event: InputEvent) -> bool:
	if mode == Mode.IDLE:
		return _idle_key(event)
	var step: Vector2i = RoomSpace.grid_step(event, hud.is_portrait())
	var used: bool = true
	if step != Vector2i.ZERO:
		_step_cursor(step)
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"action_primary"):
		if mode == Mode.PIECE:
			confirm_piece()
		elif mode != Mode.CURSOR or not flick(FlickAim.at_cursor(self)):
			tap_cell(cursor)
	elif event.is_action_pressed(&"action_secondary"):
		rotate_piece()
	elif event.is_action_pressed(&"ui_cancel"):
		cancel()
	else:
		# Keep focus navigation away while a piece or the cursor is being moved.
		used = false
		for action: StringName in [&"ui_left", &"ui_right", &"ui_up", &"ui_down"]:
			used = used or event.is_action(action)
	return used


func _idle_key(event: InputEvent) -> bool:
	if event.is_action_pressed(&"action_secondary") and not sim.is_over():
		if selected != null and lift_brick(selected.cell):
			by_keys = true
			return true
		_reset()
		mode = Mode.CURSOR
		by_keys = true
		get_viewport().gui_release_focus()
		update_view()
		return true
	if event.is_action_pressed(&"ui_cancel") and selected != null:
		cancel()
		return true
	return false


func _step_cursor(step: Vector2i) -> void:
	by_keys = true
	if mode == Mode.PIECE:
		_set_origin(origin + step)
		return
	cursor = (cursor + step).clamp(Vector2i.ZERO, Vector2i(TdGrid.WIDTH - 1, TdGrid.HEIGHT - 1))
	GameSfx.play(&"brick_move", 0.0)
	if mode == Mode.TOY:
		_hover_toy(cursor)
	update_view()


# View


## Redraws the previews and the tray for the current mode.
func update_view() -> void:
	if sim != null:
		BuildView.draw(self)


func _hover_toy(cell: Vector2i) -> void:
	var valid: bool = TdGrid.in_bounds(cell) and sim.can_buy_toy(armed_toy, cell)
	if cell == ghost_cell and valid == _ghost_valid:
		return
	ghost_cell = cell
	_ghost_valid = valid
	var free: bool = TdGrid.in_bounds(cell) and sim.combat.tower_at(cell) == null
	room.toys.set_ghost(armed_toy if free else -1, cell, valid)
	BuildView.draw_toys(self)


func _buy_at(cell: Vector2i) -> void:
	note = ""
	note_bad = false
	if sim.buy_toy(armed_toy, cell):
		GameSfx.play(&"toy_place")
		ToyShop.remember(armed_toy)
		toy_known = true
		cursor = cell
		if not sim.can_afford(armed_toy):
			_reset()
			_refocus()
		else:
			ghost_cell = Vector2i(-9, -9)
			room.toys.set_ghost(-1, Vector2i.ZERO, false)
		changed.emit()
	else:
		GameSfx.play(&"brick_bad")
		note_bad = true
		if not sim.grid.is_brick(cell):
			var pad: bool = InputHints.device == InputGlyphs.Device.GAMEPAD
			note = tr(BuildTips.worded("HUD_NEEDS_BRICK", pad))
		else:
			note = tr(BuildTips.refusal(sim, armed_toy))
	update_view()


# Helpers


## The rug changed and the hand is empty again.
func _done() -> void:
	_reset()
	changed.emit()
	update_view()
	_refocus()


func _reset() -> void:
	mode = Mode.IDLE
	offer = -1
	lifts.drop()
	armed_toy = -1
	selected = null
	_dragging = false
	toy_known = false
	_press_cell = LiftHand.NONE
	sell_armed = false
	note = ""
	note_bad = false


func _set_origin(wanted: Vector2i) -> void:
	var next: Vector2i = _clamped(wanted)
	if next == origin:
		return
	origin = next
	GameSfx.play(&"brick_move", 0.0)
	update_view()


func _center_offset() -> Vector2i:
	return HeldPiece.middle(held(), rotation)


func _clamped(wanted: Vector2i) -> Vector2i:
	return HeldPiece.clamped(held(), rotation, wanted)


func _fraction(point: Vector2) -> Vector2:
	return point / hud.get_viewport_rect().size


func _refocus() -> void:
	if blocked or _touch or not hud.is_inside_tree():
		return
	var target: Control = hud.first_focus()
	if target.is_visible_in_tree() and target.focus_mode != Control.FOCUS_NONE:
		UiOverlay.focus(target)
