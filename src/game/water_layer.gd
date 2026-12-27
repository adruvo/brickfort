class_name WaterLayer
extends Node3D
## The water in the cellar (TideCatalog): one sheet that comes from its side of the room and ends in
## a straight line, so every cell is wet or dry. It rises and falls slowly between two waves; the
## chalk line says where it will stand after the next one.

const HIGH: float = 0.62
## Cells from the shore line until it is as high as that.
const SLOPE: float = 0.9
const SECONDS: float = 2.4
## How far a bug that wades is lifted: the backs of flat ones like a slug stay over the water too.
const FLOAT: float = 0.52
const CHALK: Color = Color("e07a3a")
## The sheet goes on under the walls.
const FAR: float = 14.0
const WIDE: float = 40.0

var _sheet: MeshInstance3D
## Made with the sheet: in the other rooms nobody would ever free it.
var _marks: Node3D
var _side: int = 0
var _marked: int = -1
## Rows from the side, now and where it goes.
var _rows: float = 0.0
var _wanted: float = 0.0
var _pace: float = 1.0


## Only the cellar has water.
func sync(sim: TdSim, ahead: TdMoves, animate: bool) -> void:
	visible = sim.room == RoomCatalog.Room.CELLAR
	if not visible:
		return
	if _sheet == null:
		_side = TideCatalog.side(sim.run_seed)
		_sheet = RoomDecor.add(self, _mesh(), GameMaterials.water(), false)
		_marks = Node3D.new()
		add_child(_marks)
	_wanted = float(_depth(sim.grid))
	_pace = absf(_wanted - _rows) / SECONDS
	if not animate or Juice.reduced_motion:
		_rows = _wanted
	_place()
	_mark(sim.run_seed, _depth(ahead.grid) if ahead != null else -1)


func update(delta: float) -> void:
	if _rows == _wanted:
		return
	_rows = move_toward(_rows, _wanted, _pace * delta)
	_place()


## How high the water carries somebody who stands here.
static func lift(grid: TdGrid, x: float, y: float) -> float:
	if not grid.has_water:
		return 0.0
	var cell: Vector2i = Vector2i(floori(x), floori(y))
	return FLOAT if TdGrid.in_bounds(cell) and TdMoves.is_wet(grid, cell) else 0.0


func _depth(grid: TdGrid) -> int:
	var count: int = grid.water.count(1)
	var line: int = TdGrid.HEIGHT if _side == TideCatalog.Side.RIGHT else TdGrid.WIDTH
	@warning_ignore("integer_division")
	return count / line


func _place() -> void:
	_sheet.visible = _rows > 0.01
	match _side:
		TideCatalog.Side.FRONT:
			_sheet.position = Vector3(0.0, 0.02, RoomSpace.HALF.y - _rows)
		TideCatalog.Side.BACK:
			_sheet.position = Vector3(0.0, 0.02, _rows - RoomSpace.HALF.y)
			_sheet.rotation.y = PI
		TideCatalog.Side.RIGHT:
			_sheet.position = Vector3(RoomSpace.HALF.x - _rows, 0.02, 0.0)
			_sheet.rotation.y = PI * 0.5


## The line the water will stand at, and small arrows that say whether it comes or goes.
func _mark(run_seed: int, rows: int) -> void:
	if rows == _marked:
		return
	_marked = rows
	for child: Node in _marks.get_children():
		child.queue_free()
	if rows < 0 or rows == roundi(_wanted):
		return
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STONE)
	var comes: bool = rows > roundi(_wanted)
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		if not TideCatalog.is_under(run_seed, rows, cell):
			continue
		for way: Vector2i in TdGrid.NEIGHBOURS:
			var next: Vector2i = cell + way
			if not TdGrid.in_bounds(next) or TideCatalog.is_under(run_seed, rows, next):
				continue
			_chalk(kit, cell, way, comes)
	RoomDecor.add(_marks, kit.commit(), GameMaterials.surface(), false)


static func _chalk(kit: MeshKit, cell: Vector2i, way: Vector2i, comes: bool) -> void:
	var out: Vector3 = Vector3(float(way.x), 0.0, float(way.y))
	var along: Vector3 = Vector3(absf(out.z), 0.0, absf(out.x))
	var edge: Vector3 = RoomSpace.cell_center(cell, 0.05) + out * 0.5
	for dash: float in [-0.25, 0.25]:
		var size: Vector3 = Vector3(0.09, 0.03, 0.09) + along * 0.3
		kit.box(edge + along * dash, size, CHALK)
	if (cell.x + cell.y) % 3 != 0:
		return
	var tip: Vector3 = edge + (out if comes else -out) * -0.1
	var back: Vector3 = (out if comes else -out) * -0.24
	for side: float in [-1.0, 1.0]:
		kit.rod(tip, tip + back + along * side * 0.2, 0.03, 0.03, CHALK, 5)


## A sheet that begins at z = 0 with a slope and goes on to +z.
static func _mesh() -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[Vector2] = [Vector2.ZERO]
	for step: int in 5:
		var t: float = float(step + 1) / 5.0
		rows.append(Vector2(SLOPE * t, HIGH * smoothstep(0.0, 1.0, t)))
	rows.append(Vector2(FAR, HIGH))
	for index: int in rows.size() - 1:
		var a: Vector2 = rows[index]
		var b: Vector2 = rows[index + 1]
		var corners: Array[Vector3] = [
			Vector3(-WIDE * 0.5, a.y, a.x),
			Vector3(WIDE * 0.5, a.y, a.x),
			Vector3(WIDE * 0.5, b.y, b.x),
			Vector3(-WIDE * 0.5, b.y, b.x),
		]
		for corner: int in [0, 1, 2, 0, 2, 3]:
			tool.set_uv(Vector2(corners[corner].z, 0.0))
			tool.set_normal(Vector3.UP)
			tool.add_vertex(corners[corner])
	return tool.commit()
