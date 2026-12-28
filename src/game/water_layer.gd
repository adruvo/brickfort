class_name WaterLayer
extends Node3D
## The water in the cellar (TideCatalog): one sheet that comes from its side of the room and ends in
## a straight line, so every cell is wet or dry. It rises and falls slowly between two waves. The
## floor it leaves stays dark and wet for a while. What the next tide will change is drawn on the
## floor as soon as the last one is over, with the wave after which it comes (docs/second-half.md).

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
## Rows a wet floor dries in a second.
const DRIES: float = 0.07
const NUMBER_FROM_RUG: float = 1.15

var _sheet: MeshInstance3D
## Made with the sheet: in the other rooms nobody would ever free it.
var _marks: Node3D
var _life: WaterMarks
var _side: int = 0
var _marked: Vector3i = Vector3i(-1, -1, -1)
## Rows from the side, now, where it goes and how far the floor is wet.
var _rows: float = 0.0
var _wanted: float = 0.0
var _wet: float = 0.0
var _pace: float = 1.0


## Only the cellar has water.
func sync(sim: TdSim, animate: bool) -> void:
	visible = sim.room == RoomCatalog.Room.CELLAR
	if not visible:
		return
	if _sheet == null:
		_side = TideCatalog.side(sim.run_seed)
		_sheet = RoomDecor.add(self, _mesh(), GameMaterials.water(), false)
		_sheet.custom_aabb = AABB(
			Vector3(-WIDE * 0.5, -0.1, -FAR), Vector3(WIDE, HIGH + 0.2, FAR * 2.0)
		)
		_marks = Node3D.new()
		add_child(_marks)
		_life = WaterMarks.new()
		add_child(_life)
	_wanted = float(_depth(sim.grid))
	_pace = absf(_wanted - _rows) / SECONDS
	if not animate or Juice.reduced_motion:
		_rows = _wanted
		_wet = maxf(_wet, _rows)
	_place()
	_mark(sim)
	_life.show_silent(sim)


func update(delta: float, sim: TdSim) -> void:
	if _sheet == null or not visible:
		return
	_life.follow(sim)
	if _rows == _wanted and _wet <= _rows:
		return
	_rows = move_toward(_rows, _wanted, _pace * delta)
	_wet = maxf(_wet - DRIES * delta, _rows)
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
	_sheet.visible = _rows > 0.01 or _wet > 0.01
	_sheet.position = _from_side(_rows, 0.0, 0.02)
	match _side:
		TideCatalog.Side.BACK:
			_sheet.rotation.y = PI
		TideCatalog.Side.RIGHT:
			_sheet.rotation.y = PI * 0.5
	GameMaterials.water().set_shader_parameter("wet", _wet - _rows)


## What the next tide changes: the line it will stand at with small arrows, strokes over the cells
## between here and there, and the number of the wave after which it comes.
func _mark(sim: TdSim) -> void:
	var tide: Vector2i = TdMoves.next_tide(sim.plan, sim.run_seed, sim.wave)
	var now: int = roundi(_wanted)
	var key: Vector3i = Vector3i(now, tide.x, tide.y)
	if key == _marked:
		return
	_marked = key
	for child: Node in _marks.get_children():
		_marks.remove_child(child)
		child.queue_free()
	if tide.y == 0:
		return
	var rows: int = tide.x
	var comes: bool = rows > now
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STONE)
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		if not TideCatalog.is_under(sim.run_seed, rows, cell):
			continue
		for way: Vector2i in TdGrid.NEIGHBOURS:
			var next: Vector2i = cell + way
			if not TdGrid.in_bounds(next) or TideCatalog.is_under(sim.run_seed, rows, next):
				continue
			_chalk(kit, cell, way, comes)
	RoomDecor.add(_marks, kit.commit(), GameMaterials.surface(), false)
	_hatch(float(mini(rows, now)), float(maxi(rows, now)), comes)
	_number(rows, tide.y)


func _hatch(from: float, to: float, comes: bool) -> void:
	var middle: float = (from + to) * 0.5
	var long: float = TdGrid.HEIGHT if _side == TideCatalog.Side.RIGHT else TdGrid.WIDTH
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(long, to - from)
	var shape: MeshInstance3D = RoomDecor.add(_marks, plane, GameMaterials.tide_mark(comes), false)
	shape.position = _from_side(middle, 0.0, 0.03 if comes else HIGH + 0.02)
	if _side == TideCatalog.Side.RIGHT:
		shape.rotation.y = PI * 0.5


## Beside the rug, at the end of the chalk line that the camera sees best.
func _number(rows: int, wave: int) -> void:
	var label: Label3D = EntryLayer.make_count(_marks)
	label.name = "TideWave"
	label.font_size = 60
	label.modulate = CHALK.lightened(0.35)
	label.text = tr("TIDE_AFTER").format({"wave": wave})
	var half: float = RoomSpace.HALF.y if _side == TideCatalog.Side.RIGHT else RoomSpace.HALF.x
	label.position = _from_side(float(rows), half - NUMBER_FROM_RUG, 0.9)


## A place so many rows from the side of the water and so far along its line.
func _from_side(rows: float, along: float, high: float) -> Vector3:
	match _side:
		TideCatalog.Side.FRONT:
			return Vector3(along, high, RoomSpace.HALF.y - rows)
		TideCatalog.Side.BACK:
			return Vector3(along, high, rows - RoomSpace.HALF.y)
	return Vector3(RoomSpace.HALF.x - rows, high, along)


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


## A sheet that begins at z = 0 with a slope and goes on to +z. Before it lies the floor that is
## still wet.
static func _mesh() -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[Vector2] = [Vector2(-FAR, 0.0), Vector2.ZERO]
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
