class_name WormMarks
extends Node3D
## The bricks the woodworms of the next wave have chosen: tooth marks and round holes on the side
## they will gnaw from, fine sawdust before it, and a dull knocking now and then.

const DUST: Color = Color("cdae7a")
const HOLE: Color = Color("140b07")
const RIM: Color = Color("d8bb86")
## Seconds between two knocks.
const REST: float = 5.0

## The cells of the bricks, for the knock.
var cells: Array[Vector2i] = []

var _shown: Array[Vector3i] = []
var _wait: float = 1.6


## Shows these marks (TdWorm.marks). True when a worm changed its mind.
func sync(grid: TdGrid, marks: Array[Vector3i]) -> bool:
	var now: Array[Vector3i] = []
	for mark: Vector3i in marks:
		if mark.x > 0 and grid.piece.has(mark.x):
			now.append(mark)
	cells.clear()
	for mark: Vector3i in now:
		cells.append_array(TdRug.cells_of(grid, mark.x))
	if now == _shown:
		return false
	var moved: bool = not _shown.is_empty() and not now.is_empty()
	_shown = now
	for child: Node in get_children():
		child.queue_free()
	for mark: Vector3i in now:
		var bitten: MeshInstance3D = MeshInstance3D.new()
		bitten.mesh = _mesh(TdRug.cells_of(grid, mark.x), TdGrid.cell_of(mark.y))
		bitten.material_override = GameMaterials.surface()
		bitten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(bitten)
	return moved


## True when it is time to knock again.
func knocks(delta: float) -> bool:
	if _shown.is_empty():
		_wait = 1.6
		return false
	_wait -= delta
	if _wait > 0.0:
		return false
	_wait = REST + fposmod(float(_shown[0].x) * 0.37, 2.0)
	return true


static func _mesh(brick: Array[Vector2i], stand: Vector2i) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var rng: SimRng = SimRng.new(stand.x * 31 + stand.y)
	Chalk.outline(kit, brick, DUST, 0.03)
	for cell: Vector2i in brick:
		var to_worm: Vector2i = stand - cell
		var top: Vector3 = RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT + 0.004)
		for hole: int in 3:
			var at: Vector3 = Vector3(rng.range_float(-0.42, 0.42), 0.0, (float(hole) - 1.0) * 0.44)
			_hole(kit, top + at, 0.05 + 0.025 * float(hole % 2), Vector3.UP)
		if absi(to_worm.x) + absi(to_worm.y) == 1:
			_bite(kit, cell, Vector3(float(to_worm.x), 0.0, float(to_worm.y)), rng)
	return kit.commit()


## The side it gnaws from: a ragged hollow, scratches of two teeth and a heap of dust.
static func _bite(kit: MeshKit, cell: Vector2i, way: Vector3, rng: SimRng) -> void:
	var across: Vector3 = Vector3(-way.z, 0.0, way.x)
	var face: Vector3 = RoomSpace.cell_center(cell) + way * 0.485
	kit.finish(MeshKit.Finish.CLOTH)
	for part: int in 7:
		var out: Vector3 = across * rng.range_float(-0.24, 0.24)
		out.y = 0.2 + rng.range_float(-0.12, 0.2)
		var size: float = rng.range_float(0.07, 0.15)
		kit.ball(face + out, Vector3.ONE * size * 0.6 + across.abs() * size * 0.5, HOLE, 8, 6)
	kit.finish(MeshKit.Finish.WOOD)
	for tooth: int in 8:
		var slip: Vector3 = across * (float(tooth) - 3.5) * 0.1
		var edge: Vector3 = face + slip + Vector3(0.0, RoomSpace.BRICK_HEIGHT - 0.03, 0.0)
		var long: float = rng.range_float(0.07, 0.2)
		kit.rod(edge, edge - way * long + Vector3(0.0, 0.035, 0.0), 0.03, 0.012, RIM, 5)
	kit.finish(MeshKit.Finish.STONE)
	for grain: int in 26:
		var far: float = rng.range_float(0.0, 1.0)
		var spot: Vector3 = face + way * (0.06 + 0.4 * far * far)
		spot += across * rng.range_float(-0.36, 0.36) * (1.0 - 0.4 * far)
		spot.y = 0.02 + 0.07 * (1.0 - far)
		var bit: float = rng.range_float(0.03, 0.09) * (1.2 - 0.6 * far)
		kit.ball(spot, Vector3(bit, bit * 0.55, bit), DUST.darkened(0.16 * float(grain % 3)), 6, 4)


static func _hole(kit: MeshKit, at: Vector3, size: float, _up: Vector3) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.cylinder(at, size * 1.35, 0.01, RIM, 10)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(at + Vector3(0.0, 0.006, 0.0), size, 0.01, HOLE, 10)
