class_name MoveLayer
extends Node3D
## The maze that moves, as the player sees it: the brick in the hand (LiftView), the marks of the
## woodworm (WormMarks), what moves in the room (RoomMover), bricks that come loose and the ones
## that break out of the wall.

## A brick that will fall, or that waits for the first lift, rattles so often.
const RATTLE_SECONDS: float = 2.8
const FLYING: int = 40
const FLIGHT_SECONDS: float = 0.75
const GRAVITY: float = 13.0
const DUST: Color = Color("cdae7a")

var lifted: LiftView = LiftView.new()
var worms: WormMarks = WormMarks.new()
var mover: RoomMover = RoomMover.new()
var water: WaterLayer = WaterLayer.new()
## The rug after the next move of the room, null without one.
var ahead: TdMoves

var _room: RoomView
var _sim: TdSim
var _in_hand: int = 0
## Cells of the bricks that rattle, and the seconds until they do it again.
var _loose: Array[Vector2i] = []
var _wait: float = 1.0
var _stage: int = -1
var _dirty: bool = false
var _pieces: MultiMesh = MultiMesh.new()
var _spots: PackedVector3Array = PackedVector3Array()
var _pace: PackedVector3Array = PackedVector3Array()
var _age: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	for part: Node3D in [worms, mover, water, lifted]:
		add_child(part)
	_pieces.transform_format = MultiMesh.TRANSFORM_3D
	_pieces.use_colors = true
	_pieces.use_custom_data = true
	_pieces.mesh = BrickModels.mesh()
	_pieces.instance_count = FLYING
	_pieces.visible_instance_count = 0
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = _pieces
	instance.material_override = GameMaterials.brick()
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)


func bind(room: RoomView, sim: TdSim) -> void:
	_room = room
	_sim = sim
	_stage = -1


## Redraws everything after the rug changed. The way after the next move goes to later.
func sync(later: PathLayer, entries: Array[int]) -> void:
	var building: bool = _sim.phase == TdSim.Phase.BUILD
	ahead = TdMoves.ahead(_sim)
	var stage: int = TdMoves.stage(_sim.plan, _sim.wave)
	var moved: bool = _stage >= 0 and stage != _stage
	mover.sync(_sim, ahead, moved)
	water.sync(_sim, ahead, moved)
	_stage = stage
	var marks: Array[Vector3i] = TdWorm.marks_of(_sim) if building else _sim.worms.marks
	if worms.sync(_sim.grid, marks) and building:
		GameSfx.play(&"worm_knock", 0.1)
	_loose.clear()
	if ahead == null:
		later.hide_paths()
	else:
		later.show_paths(ahead.grid, ahead.grid.dist, entries, _sim.grid)
		for id: int in ahead.falls:
			_loose.append_array(TdRug.cells_of(_sim.grid, id))
	if building and _sim.lift.is_open(_sim) and not BuildTips.seen("lift"):
		_loose.append_array(TdRug.cells_of(_sim.grid, LiftHand.idle_brick(_sim)))


## The brick in the hand of the player, null for none.
func hold(brick: LyingBrick, rotation_now: int, origin: Vector2i) -> void:
	var id: int = brick.id if brick != null else 0
	if id != _in_hand:
		_in_hand = id
		var riders: Dictionary[int, TdTower] = {}
		var cells: Array[Vector2i] = []
		if brick != null:
			cells = brick.cells
			for index: int in cells.size():
				var tower: TdTower = _sim.combat.tower_at(cells[index])
				if tower != null:
					riders[index] = tower
		lifted.take(brick, riders)
		_room.bricks.take(cells)
		_room.toys.away = cells
	if brick != null:
		lifted.aim(rotation_now, origin)


## A bite of a worm, or a cell of a brick that is gone.
func play(events: TdEvents, index: int) -> void:
	var a: float = events.value(index, 0)
	var x: float = events.value(index, 1)
	var y: float = events.value(index, 2)
	if events.kind_at(index) == TdEvents.Kind.GNAW:
		_room.fx.burst(RoomSpace.world(x, y, 0.3), DUST, roundi(3.0 + 4.0 * a), 1.5, 0.6)
		return
	var cell: Vector2i = Vector2i(int(x), int(y))
	_dirty = true
	_room.fx.burst(RoomSpace.cell_center(cell, 0.4), DUST, 6, 2.4)
	if _age.size() >= FLYING or Juice.reduced_motion:
		return
	var used: int = _age.size()
	_pieces.set_instance_color(used, BrickModels.tint(int(events.value(index, 3))))
	_pieces.set_instance_custom_data(used, Color(0.0, 0.0, 0.0, 0.0))
	_spots.append(RoomSpace.cell_center(cell, 0.1))
	var side: float = float((used * 7) % 5) - 2.0
	_pace.append(Vector3(side * 0.5, 4.2 + 0.5 * float(used % 3), 0.8 - 0.5 * float(used % 4)))
	_age.append(0.0)


func update(delta: float) -> void:
	water.update(delta)
	if _dirty:
		_dirty = false
		_room.refresh()
	lifted.update(delta)
	mover.update(delta)
	_fly(delta)
	_face_worms()
	if _sim.phase != TdSim.Phase.BUILD:
		return
	if worms.knocks(delta):
		GameSfx.play(&"worm_knock", 0.08)
		_room.bricks.rattle(worms.cells)
	_wait -= delta
	if _wait <= 0.0:
		_wait = RATTLE_SECONDS
		_room.bricks.rattle(_loose)


## A worm that gnaws looks at its brick.
func _face_worms() -> void:
	for slot: int in _sim.worms.gnawing():
		var bugs: TdEnemies = _sim.enemies
		var wall: Vector2 = (
			_sim.worms.wall_of(_sim.grid, slot) - Vector2(bugs.x[slot], bugs.y[slot])
		)
		_room.enemies.face(slot, atan2(wall.x, wall.y))


func _fly(delta: float) -> void:
	var left: int = 0
	for index: int in _age.size():
		_age[index] += delta
		_pace[index].y -= GRAVITY * delta
		_spots[index] += _pace[index] * delta
		var t: float = _age[index] / FLIGHT_SECONDS
		left += int(t < 1.0)
		# Never so far over that one looks into it from below.
		var turn: Basis = Basis(Vector3(0.8, 0.0, 0.6), t * (0.5 + 0.25 * float(index % 3)))
		var size: float = clampf((1.0 - t) * 3.0, 0.001, 0.96)
		_pieces.set_instance_transform(
			index, Transform3D(turn.scaled(Vector3.ONE * size), _spots[index])
		)
	if left == 0:
		_age.clear()
		_spots.clear()
		_pace.clear()
	_pieces.visible_instance_count = _age.size()
