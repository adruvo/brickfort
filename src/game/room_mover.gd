class_name RoomMover
extends Node3D
## What moves in the quiet rooms, as things: the beach ball of the bedroom, the plugs in the drains
## of the bathroom and the trapdoors of the attic. The place of the next move is marked with chalk.

const RADIUS: float = 0.97
## Where the ball lies until it rolls for the first time: beside the rug.
const REST: Vector3 = Vector3(-1.0, RADIUS, 9.2)
const ROLL_SECONDS: float = 1.5
const SWING_SECONDS: float = 0.7
const NEXT: Color = Color("e07a3a")
const RUBBER: Color = Color("7c2f24")
const COPPER: Color = PipeLayer.RING
const CHROME: Color = Color("9aa3a6")
const BALL: Array[Color] = [
	Color("a8402e"),
	Color("d9cfb4"),
	Color("2f4f74"),
	Color("d9cfb4"),
	Color("c08a34"),
	Color("d9cfb4")
]

var _room: int = -1
var _things: Dictionary[Vector2i, Node3D] = {}
## How far a lid is closed, now and where it goes, by the cell of its hole.
var _closed: Dictionary[Vector2i, Vector2] = {}
var _ball: MeshInstance3D
var _from: Vector3 = REST
var _to: Vector3 = REST
## 0 to 1 while the ball rolls, 1 when it lies.
var _way: float = 1.0
var _marks: Node3D = Node3D.new()
var _next: Array[Vector2i] = []


func _ready() -> void:
	add_child(_marks)


## Puts everything where it is in this wave. ahead: the rug after the next move, null without one.
func sync(sim: TdSim, ahead: TdMoves, animate: bool) -> void:
	if _room != sim.room:
		_room = sim.room
		_furnish(sim)
	if _ball != null:
		var target: Vector3 = REST
		if not sim.grid.ball.is_empty():
			target = RoomSpace.cell_center(sim.grid.ball[0], RADIUS) + Vector3(0.5, 0.0, 0.5)
		if target != _to:
			_from = _to
			_to = target
			_way = 0.0 if animate and not Juice.reduced_motion else 1.0
	for cell: Vector2i in _things:
		var open: bool = sim.grid.entries.has(cell) or sim.grid.pipe[TdGrid.index_of(cell)] >= 0
		var wanted: float = 0.0 if open else 1.0
		var now: float = _closed[cell].x if animate and not Juice.reduced_motion else wanted
		_closed[cell] = Vector2(now, wanted)
		_swing(cell)
	_mark(sim.grid, ahead)


## The ball rolls now.
func is_rolling() -> bool:
	return _way < 1.0


func update(delta: float) -> void:
	if _ball != null and _way < 1.0:
		_way = minf(_way + delta / ROLL_SECONDS, 1.0)
		_roll()
	for cell: Vector2i in _things:
		var lid: Vector2 = _closed[cell]
		if lid.x != lid.y:
			_closed[cell].x = move_toward(lid.x, lid.y, delta / SWING_SECONDS)
			_swing(cell)


## It hops over the bricks and comes to rest with two small bounces.
func _roll() -> void:
	var t: float = smoothstep(0.0, 1.0, _way)
	var way: Vector3 = _to - _from
	_ball.position = _from.lerp(_to, t)
	_ball.position.y += absf(sin(_way * PI * 3.0)) * 1.5 * (1.0 - _way)
	var axis: Vector3 = Vector3.UP.cross(way).normalized()
	if axis.is_normalized():
		_ball.basis = Basis(axis, way.length() * (t - 1.0) / RADIUS) * _pose()


## Every place shows another side of it.
func _pose() -> Basis:
	return Basis.from_euler(Vector3(0.5, _to.x * 0.9 + _to.z * 0.4, 0.35))


func _swing(cell: Vector2i) -> void:
	var share: float = smoothstep(0.0, 1.0, _closed[cell].x)
	var thing: Node3D = _things[cell]
	if _room == RoomCatalog.Room.BATHROOM:
		thing.visible = share > 0.01
		thing.scale = Vector3.ONE * maxf(share, 0.01)
		thing.position.y = (1.0 - share) * 1.2
		return
	var lid: Node3D = thing.get_node(^"Lid")
	if cell.y == 0:
		# Boards before the hole in the gable.
		lid.visible = share > 0.01
		lid.position.y = (1.0 - share) * 2.0
		return
	# Toward the camera it falls flat, or it would hide the rug.
	lid.rotation.x = -(1.0 - share) * (1.8 if cell.x == 0 else 2.95)


func _furnish(sim: TdSim) -> void:
	match _room:
		RoomCatalog.Room.BEDROOM:
			_ball = RoomDecor.add(self, _ball_mesh(), GameMaterials.surface())
			_ball.position = REST
			_ball.basis = _pose()
		RoomCatalog.Room.BATHROOM:
			for cell: Vector2i in MoveCatalog.drains(_room, sim.run_seed):
				var plug: MeshInstance3D = RoomDecor.add(
					self, _plug_mesh(), GameMaterials.surface()
				)
				plug.position = RoomSpace.cell_center(cell)
				_things[cell] = plug
				_closed[cell] = Vector2.ONE
		RoomCatalog.Room.ATTIC:
			for at_stage: int in 4:
				for cell: Vector2i in MoveCatalog.entries(_room, sim.run_seed, at_stage):
					if not _things.has(cell):
						_things[cell] = _hatch(cell)
						add_child(_things[cell])
						_closed[cell] = Vector2.ONE


## A cross of chalk where something will be after this wave.
func _mark(grid: TdGrid, ahead: TdMoves) -> void:
	var cells: Array[Vector2i] = []
	if ahead != null:
		var now: Array[Vector2i] = TdMoves.places(grid)
		for cell: Vector2i in TdMoves.places(ahead.grid):
			if not now.has(cell):
				cells.append(cell)
	if cells == _next:
		return
	_next = cells
	for child: Node in _marks.get_children():
		child.queue_free()
	if cells.is_empty():
		return
	var kit: MeshKit = MeshKit.new()
	Chalk.outline(kit, cells, NEXT, 0.04)
	Chalk.cross(kit, cells, NEXT)
	RoomDecor.add(_marks, kit.commit(), GameMaterials.surface(), false).position.y = 0.01


static func _ball_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.PLASTIC)
	for gore: int in BALL.size():
		var from: float = TAU * float(gore) / float(BALL.size())
		var shape: Callable = func(u: float, v: float) -> Vector3:
			var a: float = from + u * TAU / float(BALL.size())
			var high: float = v * PI
			# A seam between two colors.
			var dent: float = 1.0 - 0.012 * pow(absf(u * 2.0 - 1.0), 8.0)
			return Vector3(sin(high) * cos(a), cos(high), sin(high) * sin(a)) * RADIUS * dent
		var tone: Color = BALL[gore]
		var paint: Callable = func(_u: float, v: float) -> Color:
			return Color("d9cfb4") if v < 0.055 or v > 0.945 else tone
		var facing: Vector3 = Vector3(cos(from + 0.5), 0.0, sin(from + 0.5))
		kit.sheet(7, 18, facing, shape, paint)
	kit.cylinder(Vector3(0.0, RADIUS * 0.99, 0.0), 0.1, 0.05, Color("bfb79f"), 14)
	return kit.commit()


## A rubber plug in a copper ring, with its chain of beads.
static func _plug_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.BRASS)
	kit.cylinder(Vector3(0.0, 0.016, 0.0), 0.44, 0.03, COPPER, 26)
	kit.finish(MeshKit.Finish.WAX)
	kit.cylinder(Vector3(0.0, 0.05, 0.0), 0.35, 0.06, RUBBER, 24, 0.31)
	kit.finish(MeshKit.Finish.STEEL)
	kit.cylinder(Vector3(0.0, 0.095, 0.0), 0.05, 0.04, CHROME, 10)
	for bead: int in 9:
		var a: float = float(bead) * 0.42
		var at: Vector3 = Vector3(cos(a) * 0.06 * float(bead), 0.1, sin(a) * 0.05 * float(bead))
		at.y = maxf(0.1 - 0.012 * float(bead), 0.03)
		kit.ball(at, Vector3.ONE * 0.026, CHROME.darkened(0.1), 7, 5)
	return kit.commit()


## A hole in the attic beside its cell: a dark pit in a frame and a lid of boards on hinges.
static func _hatch(cell: Vector2i) -> Node3D:
	var hatch: Node3D = Node3D.new()
	var out: Vector2i = RoomCatalog.outside(cell)
	var way: Vector3 = Vector3(float(out.x), 0.0, float(out.y))
	hatch.basis = Basis(Vector3.UP.cross(way), Vector3.UP, way)
	hatch.position = RoomSpace.cell_center(cell) + way * 0.72
	var lid: Node3D = Node3D.new()
	lid.name = "Lid"
	var wood: Color = AtticDecor.CARD
	var boards: MeshKit = MeshKit.new()
	boards.finish(MeshKit.Finish.WOOD)
	if cell.y == 0:
		for plank: int in 4:
			var lean: Basis = Basis(Vector3.BACK, 0.09 * float(plank % 2) - 0.04)
			boards.box(
				Vector3(0.05 * float(plank), 0.28 + 0.46 * float(plank), 0.62),
				Vector3(2.5, 0.38, 0.1),
				wood.darkened(0.1 * float(plank % 3)),
				lean
			)
		hatch.add_child(lid)
		RoomDecor.add(lid, boards.commit(), GameMaterials.surface())
		return hatch
	# Beside the trunks under the roof there is room for a small one only.
	var long: float = 1.0 if cell.x == 0 else 1.6
	var pit: MeshKit = MeshKit.new()
	pit.box(Vector3(0.0, 0.014, long * 0.5), Vector3(1.9, 0.02, long), Color.BLACK)
	RoomDecor.add_dark(hatch, pit)
	var frame: MeshKit = MeshKit.new()
	frame.finish(MeshKit.Finish.WOOD)
	for side: float in [-1.0, 1.0]:
		frame.box(
			Vector3(side * 1.0, 0.05, long * 0.5), Vector3(0.12, 0.1, long + 0.2), AtticDecor.BEAM
		)
	for rail: float in [-0.45, 0.45]:
		# The ladder looks out.
		frame.box(Vector3(rail, 0.16, long * 0.72), Vector3(0.12, 0.5, 0.14), AtticDecor.CARD)
	frame.box(Vector3(0.0, 0.2, long * 0.72), Vector3(0.9, 0.1, 0.1), AtticDecor.CARD)
	frame.box(Vector3(0.0, 0.05, long + 0.05), Vector3(2.1, 0.1, 0.12), AtticDecor.BEAM)
	RoomDecor.add(hatch, frame.commit(), GameMaterials.surface())
	for plank: int in 4:
		var x: float = (float(plank) - 1.5) * 0.46
		var tone: Color = wood.darkened(0.08 * float(plank % 3))
		boards.box(Vector3(x, 0.0, -long * 0.5), Vector3(0.44, 0.08, long), tone)
	for bar: float in [-0.22, -0.78]:
		boards.box(Vector3(0.0, 0.055, bar * long), Vector3(1.8, 0.05, 0.12), wood.darkened(0.3))
	boards.finish(MeshKit.Finish.BRASS)
	boards.cylinder(Vector3(0.0, 0.07, -long * 0.86), 0.09, 0.04, AtticDecor.BRASS, 14)
	lid.position = Vector3(0.0, 0.1, long)
	hatch.add_child(lid)
	RoomDecor.add(lid, boards.commit(), GameMaterials.surface())
	return hatch
