class_name BuildView
extends RefCounted
## Draws what BuildInput holds: the ghost of a brick, the toy in the hand, the rug cursor, and the
## words and buttons of the tray that belong to it.


static func draw(build: BuildInput) -> void:
	var sim: TdSim = build.sim
	var room: RoomView = build.room
	var hud: GameHud = build.hud
	var status: String = build.note
	var bad: bool = build.note_bad
	var walk_after: int = -1
	var piece: BrickPiece = build.held()
	room.moving.hold(build.lifts.brick, build.rotation, build.origin)
	if build.mode == BuildInput.Mode.PIECE and piece != null:
		var without: int = build.lifts.brick.id if build.lifts.brick != null else 0
		var cells: Array[Vector2i] = piece.cells_at(build.rotation, build.origin)
		var check: TdGrid.Check = sim.grid.check(cells, without)
		var valid: bool = check == TdGrid.Check.OK
		room.bricks.set_ghost(
			cells, GameColors.brick(piece.color), valid, piece.stud_cell, piece.stud
		)
		var none: Array[Vector2i] = []
		room.show_preview_path(cells if valid else none, without)
		hud.confirm_button.disabled = not valid
		if valid:
			walk_after = sim.grid.shortest_walk(sim.grid.field_with(cells, without))
			status = BuildTips.walk_line(sim, piece, cells, walk_after, without)
			status += MoveNews.later_line(room.moving.ahead, cells, without)
		else:
			status = _tr(BuildTips.check_key(check))
			bad = true
		if without > 0:
			status += "\n" + LiftHand.line(sim)
	else:
		BuildTips.outline(sim, room, hinted(build), build.hint_brick)
	hud.walk_after = walk_after
	draw_toys(build)
	if status.is_empty():
		status = BuildTips.status(sim, hud, build.armed_toy, build.selected)
	hud.placing = build.mode == BuildInput.Mode.PIECE
	hud.dragging = build.is_dragging_brick()
	hud.tower.sell_asks = build.sell_armed
	hud.armed_toy = build.armed_toy
	hud.toy_known = build.toy_known
	hud.selected = build.selected
	hud.status_text = status
	hud.status_bad = bad
	hud.refresh(sim)
	var tip: String = "" if build.blocked or sim.phase == TdSim.Phase.WAVE else build.puzzle_tip
	tip = "" if hud.puzzle_note.says(tip) else tip
	if tip.is_empty() and not build.blocked and build.lifts.brick == null:
		tip = BuildTips.tip(
			sim, build.mode == BuildInput.Mode.PIECE, build.mode == BuildInput.Mode.TOY
		)
		tip = BuildTips.worded(tip, InputHints.device == InputGlyphs.Device.GAMEPAD)
	hud.show_tip(tip)
	BuildTips.button_hints(hud, build.mode, build.selected != null, sim.lift.is_open(sim))


static func draw_toys(build: BuildInput) -> void:
	var sim: TdSim = build.sim
	var room: RoomView = build.room
	room.toys.mark_partner(null if build.selected == null else TdJoin.partner(sim, build.selected))
	if build.mode == BuildInput.Mode.TOY:
		var tower: TdTower = TdTower.new()
		tower.toy = build.armed_toy
		tower.cell = build.ghost_cell if TdGrid.in_bounds(build.ghost_cell) else build.cursor
		if TdGrid.in_bounds(build.ghost_cell):
			room.toys.show_range(tower.center(), sim.combat.reach_of(tower), Color("ffffff"))
		else:
			room.toys.hide_range()
	elif build.selected != null:
		room.toys.show_range(
			build.selected.center(), sim.combat.reach_of(build.selected), Color("ffd37a")
		)
	else:
		room.toys.hide_range()
	if build.mode != BuildInput.Mode.TOY:
		var spot: Vector2i = Vector2i(build.hint_toy.z, build.hint_toy.w)
		room.toys.set_ghost(build.hint_toy.x, spot, build.hint_toy.x >= 0)
		build.ghost_cell = Vector2i(-9, -9)
	if (
		build.by_keys
		and (build.mode == BuildInput.Mode.CURSOR or build.mode == BuildInput.Mode.TOY)
	):
		room.toys.show_cursor(build.cursor, sim.grid.is_brick(build.cursor))
	else:
		room.toys.hide_cursor()


## The piece the last hint of a puzzle box points at, null without one.
static func hinted(build: BuildInput) -> BrickPiece:
	if build.hint_brick.x < 0 or not build.sim is TdPuzzleSim:
		return null
	var box: TdPuzzleSim = build.sim
	return box.puzzle.pieces[build.hint_brick.x]


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
