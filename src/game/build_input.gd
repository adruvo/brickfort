class_name BuildInput
extends Node
## Turns pointer, touch, keyboard and gamepad input into building: holding and placing a
## brick piece with a ghost preview, putting toys on bricks, picking a toy to upgrade or
## sell. Asks the sim for every rule; draws previews through RoomView and the HUD.

## The sim changed (brick placed, toy bought, sold or upgraded, brick skipped).
signal changed

enum Mode { IDLE, PIECE, TOY, CURSOR }

## How far above the finger a dragged piece floats, measured to its lowest row on screen, so
## the finger never covers any of it (a 4-long brick too).
const TOUCH_LIFT: float = 150.0
const TAP_PIXELS: float = 16.0
## A dragged piece slides along the edge while the pointer is this many cells off the rug.
const EDGE_CELLS: int = 2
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
## Set while a menu or dialog is open over the game.
var blocked: bool = false
## Text of a puzzle box, and the spot its last hint points at: where a brick goes as
## (index in PuzzleDef.pieces, rotation, x, y), or a toy as (toy, column, x, y).
var puzzle_tip: String = ""
var hint_brick: Vector4i = NO_HINT
var hint_toy: Vector4i = NO_HINT

var _dragging: bool = false
var _from_card: bool = false
var _press_on_ghost: bool = false
var _grab: Vector2i = Vector2i.ZERO
## Screen distance between the finger and the cell it holds the piece by; 0 for the mouse and
## for a ghost picked up where it lies, so a piece never jumps when it is touched.
var _lift: float = 0.0
## Where a finger came down off the ghost: a tap moves the piece there, a drag lifts it.
var _press_cell: Vector2i = Vector2i(-1, -1)
## Sell was pressed once on a toy that gives back less than it cost; the second sells.
var _sell_armed: bool = false
var _moved: float = 0.0
var _touch: bool = false
var _keys: bool = false
var _ghost_toy_cell: Vector2i = Vector2i(-9, -9)
var _ghost_toy_valid: bool = false
var _note: String = ""
var _note_bad: bool = false


func bind(run_sim: TdSim, room_view: RoomView, game_hud: GameHud) -> void:
	sim = run_sim
	room = room_view
	hud = game_hud
	hud.piece_pressed.connect(_on_piece_pressed)
	hud.skip_pressed.connect(skip)
	hud.undo_pressed.connect(undo)
	hud.toy_pressed.connect(arm_toy)
	hud.rotate_pressed.connect(rotate_piece)
	hud.confirm_pressed.connect(confirm_piece)
	hud.cancel_pressed.connect(cancel)
	hud.upgrade_pressed.connect(upgrade_selected)
	hud.sell_pressed.connect(sell_selected)
	hud.close_tower_pressed.connect(cancel)


func _on_piece_pressed(index: int) -> void:
	pick_piece(index, Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))


# Actions (also used by tests and the scripted playtest)


func pick_piece(index: int, by_pointer: bool = false) -> void:
	if not sim.can_place_bricks() or index < 0 or index >= sim.brick_offer.size():
		return
	_reset()
	mode = Mode.PIECE
	offer = index
	rotation = 0
	var hinted: BrickPiece = _hinted_piece()
	if hinted != null and sim.brick_offer[offer] == hinted:
		rotation = hint_brick.y
	_grab = _held_by()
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


## Moves the held piece so its middle is on the cell.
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
	GameSfx.play(&"brick_rotate")
	update_view()


func confirm_piece() -> bool:
	if mode != Mode.PIECE:
		return false
	var check: TdGrid.Check = sim.check_brick(offer, rotation, origin)
	if check != TdGrid.Check.OK or not sim.place_brick(offer, rotation, origin):
		GameSfx.play(&"brick_bad")
		update_view()
		return false
	cursor = origin + _center_offset()
	BuildTips.mark("brick")
	if sim.wave >= 2:
		BuildTips.mark("maze")
	_reset()
	changed.emit()
	update_view()
	_refocus()
	return true


func skip() -> void:
	if sim.skip_brick():
		GameSfx.play(&"coin")
		_reset()
		changed.emit()
		update_view()
		_refocus()


## Takes the last placed brick back.
func undo() -> void:
	if sim.undo_brick():
		GameSfx.play(&"brick_pick")
		_reset()
		changed.emit()
		update_view()
		_refocus()


## Puts everything down: the held piece goes back to the tray, the toy is disarmed.
func cancel() -> void:
	if mode == Mode.IDLE and selected == null:
		return
	_reset()
	Audio.play_ui(&"ui_back")
	update_view()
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
	_keys = not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not _touch
	if _keys:
		cursor = sim.combat.free_brick_near(cursor)
		get_viewport().gui_release_focus()
	update_view()


## A tap or click on a cell of the rug.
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
	elif selected != null or mode == Mode.CURSOR:
		cancel()


func upgrade_selected(branch: int = ToyCatalog.Branch.A) -> void:
	if selected != null and sim.upgrade_toy(selected.cell, branch):
		_sell_armed = false
		GameSfx.play(&"toy_upgrade")
		changed.emit()
		update_view()
		_refocus()


## Sells the open toy. One that would give back less than was spent on it asks first: the
## button says so, and a second press sells. A slip from Close costs nothing.
func sell_selected() -> void:
	if selected == null:
		return
	if not _sell_armed and sim.sell_value(selected) < selected.spent:
		_sell_armed = true
		Audio.play_ui(&"ui_click")
		update_view()
		return
	if sim.sell_toy(selected.cell):
		GameSfx.play(&"toy_sell")
		_reset()
		changed.emit()
		update_view()
		_refocus()


## Drops any mode when the phase changes or a menu opens.
func reset() -> void:
	_reset()
	update_view()


# Input


## Events before the GUI sees them. Returns true when the event is used up.
func handle_input(event: InputEvent) -> bool:
	if blocked or sim == null:
		return false
	if event is InputEventScreenTouch:
		_touch = true
	elif event is InputEventMouseButton or event is InputEventMouseMotion:
		_touch = event.device == InputEvent.DEVICE_ID_EMULATION
		_pointer_input(event)
	elif (
		event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion
	):
		return _key_input(event)
	return false


## Pointer events the HUD did not take: presses and moves over the room.
func handle_room_input(event: InputEvent) -> void:
	if blocked or sim == null:
		return
	if event is InputEventMouseMotion and mode == Mode.TOY and not _dragging:
		var motion: InputEventMouseMotion = event
		_keys = false
		_hover_toy(room.pick_cell(_fraction(motion.position)))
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
	_keys = false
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


func _pointer_input(event: InputEvent) -> void:
	if mode != Mode.PIECE or not _dragging:
		return
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		_moved += motion.relative.length()
		if not _from_card and _moved < TAP_PIXELS:
			return
		var at: Vector2 = motion.position
		at.y -= _lift
		var cell: Vector2i = room.pick_cell(_fraction(at), false, EDGE_CELLS)
		if TdGrid.in_bounds(cell):
			_set_origin(cell - _grab)
	elif event is InputEventMouseButton:
		var button: InputEventMouseButton = event
		if button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
			_dragging = false
			if not _from_card and _moved < TAP_PIXELS:
				if _press_on_ghost:
					rotate_piece()
				elif TdGrid.in_bounds(_press_cell):
					_set_origin(_press_cell - _center_offset())
			_press_cell = Vector2i(-1, -1)
			update_view()


func _press_piece(cell: Vector2i) -> void:
	if not TdGrid.in_bounds(cell):
		return
	_dragging = true
	_from_card = false
	_moved = 0.0
	_press_on_ghost = sim.brick_offer[offer].cells_at(rotation, origin).has(cell)
	_press_cell = Vector2i(-1, -1)
	_lift = 0.0
	if _press_on_ghost:
		_grab = cell - origin
	elif _touch:
		# Wait: a tap puts the piece here, a drag lifts it above the finger.
		_press_cell = cell
		_grab = _held_by()
		_lift = TOUCH_LIFT
	else:
		_grab = _center_offset()
		_set_origin(cell - _grab)


func _key_input(event: InputEvent) -> bool:
	if mode == Mode.IDLE:
		return _idle_key(event)
	var step: Vector2i = _direction(event)
	var used: bool = true
	if step != Vector2i.ZERO:
		_step_cursor(step)
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"action_primary"):
		if mode == Mode.PIECE:
			confirm_piece()
		else:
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
		_reset()
		mode = Mode.CURSOR
		_keys = true
		get_viewport().gui_release_focus()
		update_view()
		return true
	if event.is_action_pressed(&"ui_cancel") and selected != null:
		cancel()
		return true
	return false


func _step_cursor(step: Vector2i) -> void:
	_keys = true
	if mode == Mode.PIECE:
		_set_origin(origin + step)
		return
	cursor = (cursor + step).clamp(Vector2i.ZERO, Vector2i(TdGrid.WIDTH - 1, TdGrid.HEIGHT - 1))
	GameSfx.play(&"brick_move", 0.0)
	if mode == Mode.TOY:
		_hover_toy(cursor)
	update_view()


## Grid step for a direction press. In landscape the room is seen from the side.
func _direction(event: InputEvent) -> Vector2i:
	var screen: Vector2i = Vector2i.ZERO
	if event.is_action_pressed(&"move_left", true) or event.is_action_pressed(&"ui_left", true):
		screen = Vector2i.LEFT
	elif event.is_action_pressed(&"move_right", true) or event.is_action_pressed(&"ui_right", true):
		screen = Vector2i.RIGHT
	elif event.is_action_pressed(&"move_up", true) or event.is_action_pressed(&"ui_up", true):
		screen = Vector2i.UP
	elif event.is_action_pressed(&"move_down", true) or event.is_action_pressed(&"ui_down", true):
		screen = Vector2i.DOWN
	if hud.is_portrait():
		return screen
	return Vector2i(screen.y, -screen.x)


# View


## Redraws the previews and the tray for the current mode.
func update_view() -> void:
	if sim == null:
		return
	var status: String = _note
	var bad: bool = _note_bad
	var walk_after: int = -1
	if mode == Mode.PIECE and offer < sim.brick_offer.size():
		var piece: BrickPiece = sim.brick_offer[offer]
		var cells: Array[Vector2i] = piece.cells_at(rotation, origin)
		var check: TdGrid.Check = sim.check_brick(offer, rotation, origin)
		var valid: bool = check == TdGrid.Check.OK
		room.bricks.set_ghost(
			cells, GameColors.brick(piece.color), valid, piece.stud_cell, piece.stud
		)
		var none: Array[Vector2i] = []
		room.show_preview_path(cells if valid else none)
		hud.confirm_button.disabled = not valid
		if valid:
			walk_after = sim.path_after(offer, rotation, origin)
			status = tr("HUD_PATH").format({"from": sim.path_now(), "to": walk_after})
			if sim.grid.walk_ahead() >= 0:
				var later: int = sim.grid.shortest_walk(sim.grid.fields_with(cells)[1])
				status += (
					"\n" + tr("HUD_PATH_LATER").format({"from": sim.grid.walk_ahead(), "to": later})
				)
			if piece.stud != BrickCatalog.Stud.NONE:
				status += "\n" + tr(BrickCatalog.stud_key(piece.stud))
		else:
			status = tr(BuildTips.check_key(check))
			bad = true
	else:
		_show_brick_hint()
	hud.walk_after = walk_after
	_draw_toy_previews()
	if status.is_empty():
		status = BuildTips.status(sim, hud, armed_toy, selected)
	hud.placing = mode == Mode.PIECE
	hud.tower.sell_asks = _sell_armed
	hud.armed_toy = armed_toy
	hud.selected = selected
	hud.status_text = status
	hud.status_bad = bad
	hud.refresh(sim)
	var tip: String = "" if blocked or sim.phase == TdSim.Phase.WAVE else puzzle_tip
	if tip.is_empty() and not blocked:
		tip = BuildTips.tip(sim, mode == Mode.PIECE, mode == Mode.TOY)
		tip = BuildTips.worded(tip, InputHints.device == InputGlyphs.Device.GAMEPAD)
	hud.show_tip(tip)
	BuildTips.button_hints(hud, mode, selected != null)


## The outline of the brick a puzzle hint asks for, or nothing.
func _show_brick_hint() -> void:
	var cells: Array[Vector2i] = []
	var piece: BrickPiece = _hinted_piece()
	if piece == null or sim.phase != TdSim.Phase.BUILD:
		room.bricks.set_ghost(cells, Color.WHITE, true, -1, 0)
	else:
		cells = piece.cells_at(hint_brick.y, Vector2i(hint_brick.z, hint_brick.w))
		var color: Color = GameColors.brick(piece.color)
		room.bricks.set_ghost(cells, color, true, piece.stud_cell, piece.stud)
		cells = []
	room.show_preview_path(cells)


func _hinted_piece() -> BrickPiece:
	if hint_brick.x < 0 or not sim is TdPuzzleSim:
		return null
	var box: TdPuzzleSim = sim
	return box.puzzle.pieces[hint_brick.x]


func _draw_toy_previews() -> void:
	if mode == Mode.TOY:
		var tower: TdTower = TdTower.new()
		tower.toy = armed_toy
		tower.cell = _ghost_toy_cell if TdGrid.in_bounds(_ghost_toy_cell) else cursor
		if TdGrid.in_bounds(_ghost_toy_cell):
			room.toys.show_range(tower.center(), sim.combat.reach_of(tower), Color("ffffff"))
		else:
			room.toys.hide_range()
	elif selected != null:
		room.toys.show_range(selected.center(), sim.combat.reach_of(selected), Color("ffe14d"))
	else:
		room.toys.hide_range()
	if mode != Mode.TOY:
		var spot: Vector2i = Vector2i(hint_toy.z, hint_toy.w)
		room.toys.set_ghost(hint_toy.x, spot, hint_toy.x >= 0)
		_ghost_toy_cell = Vector2i(-9, -9)
	if _keys and (mode == Mode.CURSOR or mode == Mode.TOY):
		room.toys.show_cursor(cursor, sim.grid.is_brick(cursor))
	else:
		room.toys.hide_cursor()


func _hover_toy(cell: Vector2i) -> void:
	var valid: bool = TdGrid.in_bounds(cell) and sim.can_buy_toy(armed_toy, cell)
	if cell == _ghost_toy_cell and valid == _ghost_toy_valid:
		return
	_ghost_toy_cell = cell
	_ghost_toy_valid = valid
	var free: bool = TdGrid.in_bounds(cell) and sim.combat.tower_at(cell) == null
	room.toys.set_ghost(armed_toy if free else -1, cell, valid)
	_draw_toy_previews()


func _buy_at(cell: Vector2i) -> void:
	_note = ""
	_note_bad = false
	if sim.buy_toy(armed_toy, cell):
		GameSfx.play(&"toy_place")
		BuildTips.mark("toy")
		cursor = cell
		if not sim.can_afford(armed_toy):
			_reset()
			_refocus()
		else:
			_ghost_toy_cell = Vector2i(-9, -9)
			room.toys.set_ghost(-1, Vector2i.ZERO, false)
		changed.emit()
	else:
		GameSfx.play(&"brick_bad")
		_note_bad = true
		if not sim.grid.is_brick(cell):
			var pad: bool = InputHints.device == InputGlyphs.Device.GAMEPAD
			_note = tr(BuildTips.worded("HUD_NEEDS_BRICK", pad))
		else:
			_note = tr("HUD_NONE_LEFT" if sim.plan.is_puzzle() else "HUD_NO_COINS")
	update_view()


# Helpers


func _reset() -> void:
	mode = Mode.IDLE
	offer = -1
	armed_toy = -1
	selected = null
	_dragging = false
	_press_cell = Vector2i(-1, -1)
	_sell_armed = false
	_note = ""
	_note_bad = false


func _set_origin(wanted: Vector2i) -> void:
	var next: Vector2i = _clamped(wanted)
	if next == origin:
		return
	origin = next
	GameSfx.play(&"brick_move", 0.0)
	update_view()


func _center_offset() -> Vector2i:
	if offer < 0 or offer >= sim.brick_offer.size():
		return Vector2i.ZERO
	var extent: Vector2i = BrickCatalog.extent(sim.brick_offer[offer].shape, rotation)
	@warning_ignore("integer_division")
	return Vector2i((extent.x - 1) / 2, (extent.y - 1) / 2)


## The cell of the piece a finger holds: the middle of its lowest row on screen, so the piece
## floats whole above the finger. The mouse and the keys hold it by the middle.
func _held_by() -> Vector2i:
	var middle: Vector2i = _center_offset()
	if not _touch or offer < 0 or offer >= sim.brick_offer.size():
		return middle
	var extent: Vector2i = BrickCatalog.extent(sim.brick_offer[offer].shape, rotation)
	# In landscape the room is seen from the side: down on screen is +x on the grid.
	if hud.is_portrait():
		return Vector2i(middle.x, extent.y - 1)
	return Vector2i(extent.x - 1, middle.y)


func _clamped(wanted: Vector2i) -> Vector2i:
	if offer < 0 or offer >= sim.brick_offer.size():
		return wanted
	var extent: Vector2i = BrickCatalog.extent(sim.brick_offer[offer].shape, rotation)
	return wanted.clamp(Vector2i.ZERO, Vector2i(TdGrid.WIDTH, TdGrid.HEIGHT) - extent)


func _fraction(point: Vector2) -> Vector2:
	return point / hud.get_viewport_rect().size


func _refocus() -> void:
	if blocked or _touch or not hud.is_inside_tree():
		return
	var target: Control = hud.first_focus()
	if target.is_visible_in_tree() and target.focus_mode != Control.FOCUS_NONE:
		UiOverlay.focus(target)
