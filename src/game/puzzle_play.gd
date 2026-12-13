class_name PuzzlePlay
extends Node
## The flow of one puzzle box inside the game scene: the task, the hints one by one, the
## instant retry and the booking of a solved box. The rules are in TdPuzzleSim.

## A bug that got through stays on screen this long before the floor is ready again.
const RETRY_SECONDS: float = 1.1

var index: int = 0
var hints_used: int = 0

var _sim: TdPuzzleSim
var _room: RoomView
var _hud: GameHud
var _build: BuildInput
var _round: int = 0


static func create(puzzle_index: int) -> PuzzlePlay:
	var play: PuzzlePlay = PuzzlePlay.new()
	play.index = puzzle_index
	return play


func bind(sim: TdPuzzleSim, room: RoomView, hud: GameHud, build: BuildInput) -> void:
	_sim = sim
	_room = room
	_hud = hud
	_build = build
	_hud.puzzle_number = index + 1
	_hud.hint_pressed.connect(hint)
	_hud.clear_pressed.connect(clear)
	_build.changed.connect(_drop_spent_hint)
	_build.puzzle_tip = _sim.puzzle.text_key()


## Back to building with everything where it was. Also stops a running try.
func retry() -> void:
	if _sim.phase == TdSim.Phase.BUILD or _sim.phase == TdSim.Phase.WON:
		return
	_round += 1
	_sim.retry()
	_build.reset()
	_room.refresh()
	_hud.refresh(_sim)
	UiOverlay.focus(_hud.start_button)


## Called when a bug got through: says so and puts the player back on the floor.
func lost() -> void:
	_hud.banner("PUZZLE_LOST", 2.6)
	GameSfx.play(&"lose", 0.0)
	var round_now: int = _round
	await get_tree().create_timer(RETRY_SECONDS, false).timeout
	if is_inside_tree() and round_now == _round and _sim.phase == TdSim.Phase.LOST:
		retry()


func clear() -> void:
	if _sim.phase != TdSim.Phase.BUILD:
		return
	_sim.clear_all()
	GameSfx.play(&"brick_pick")
	_build.reset()
	_build.changed.emit()


## The first press gives the idea in words, every further one shows the spot of one brick
## or toy of a solution.
func hint() -> void:
	if _sim.phase != TdSim.Phase.BUILD:
		return
	hints_used += 1
	_build.reset()
	_build.puzzle_tip = _sim.puzzle.hint_key()
	if hints_used > 1:
		_point_at_next()
	_build.update_view()
	_hud.end_banner()


func _point_at_next() -> void:
	_build.hint_brick = BuildInput.NO_HINT
	_build.hint_toy = BuildInput.NO_HINT
	for row: Vector4i in _sim.puzzle.solution_bricks:
		if not _lies(row):
			_build.hint_brick = row
			_build.puzzle_tip = "PUZZLE_HINT_BRICK"
			return
	for row: Vector4i in _sim.puzzle.solution_toys:
		if not _stands(row):
			_build.hint_toy = row
			_build.puzzle_tip = "PUZZLE_HINT_TOY"
			return
	_build.puzzle_tip = "PUZZLE_HINT_DONE"


func _drop_spent_hint() -> void:
	if _build.hint_brick.x >= 0 and _lies(_build.hint_brick):
		_build.hint_brick = BuildInput.NO_HINT
		_build.puzzle_tip = ""
	if _build.hint_toy.x >= 0 and _stands(_build.hint_toy):
		_build.hint_toy = BuildInput.NO_HINT
		_build.puzzle_tip = ""
	if _build.puzzle_tip == _sim.puzzle.text_key():
		# The task was read once the first brick lies there.
		_build.puzzle_tip = ""


func _lies(row: Vector4i) -> bool:
	var piece: BrickPiece = _sim.puzzle.pieces[row.x]
	for cell: Vector2i in piece.cells_at(row.y, Vector2i(row.z, row.w)):
		if not _sim.grid.is_brick(cell):
			return false
	return true


func _stands(row: Vector4i) -> bool:
	var tower: TdTower = _sim.combat.tower_at(Vector2i(row.z, row.w))
	return tower != null and tower.toy == row.x
