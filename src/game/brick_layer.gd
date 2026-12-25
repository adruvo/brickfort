class_name BrickLayer
extends Node3D
## Draws the bricks of the grid as one MultiMesh, the special studs, the slow carpet
## tiles and the see-through ghost of the piece being placed. New bricks drop in with a
## squash.

const DROP_SECONDS: float = 0.38
const GHOST_CELLS: int = 5
const RATTLE_SECONDS: float = 0.6

var _multi: MultiMesh = MultiMesh.new()
var _known: PackedByteArray = PackedByteArray()
## Cells of the brick in the hand: it is not drawn here.
var _taken: Array[Vector2i] = []
## Seconds since a brick began to rattle, by cell.
var _rattle: Dictionary[int, float] = {}
var _grid: TdGrid
var _slot_of_cell: PackedInt32Array = PackedInt32Array()
var _drop: Dictionary[int, float] = {}
var _colors: PackedByteArray = PackedByteArray()
## The markers of the special studs by their kind, and the tiles of the slow carpet: one draw call
## for each, and none of them is built anew when a brick lands.
var _studs: Dictionary[int, MultiMesh] = {}
var _tiles: MultiMesh = MultiMesh.new()
var _ghosts: Array[MeshInstance3D] = []
var _ghost_material: ShaderMaterial = GameMaterials.ghost(Color.WHITE)
var _ghost_stud: MeshInstance3D


func _init() -> void:
	_known.resize(TdGrid.SIZE)
	_slot_of_cell.resize(TdGrid.SIZE)
	_colors.resize(TdGrid.SIZE)


func _ready() -> void:
	_multi.transform_format = MultiMesh.TRANSFORM_3D
	_multi.use_colors = true
	_multi.use_custom_data = true
	_multi.mesh = BrickModels.mesh()
	_multi.instance_count = TdGrid.SIZE
	_multi.visible_instance_count = 0
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = _multi
	instance.material_override = GameMaterials.brick()
	add_child(instance)
	_tiles.transform_format = MultiMesh.TRANSFORM_3D
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(0.94, 0.94)
	_tiles.mesh = plane
	_tiles.instance_count = TdGrid.SIZE
	_tiles.visible_instance_count = 0
	_show_many(_tiles, _slow_material(), false)
	for index: int in GHOST_CELLS:
		var ghost: MeshInstance3D = MeshInstance3D.new()
		ghost.mesh = _multi.mesh
		ghost.material_override = _ghost_material
		ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ghost.visible = false
		add_child(ghost)
		_ghosts.append(ghost)
	_ghost_stud = MeshInstance3D.new()
	_ghost_stud.visible = false
	add_child(_ghost_stud)


## Redraws from the grid. Cells that are new since the last call drop in.
## Returns the newly placed cells (for the dust puff and the click).
func sync(grid: TdGrid, animate: bool = true) -> Array[Vector2i]:
	var fresh: Array[Vector2i] = []
	var slot: int = 0
	_grid = grid
	for kind: int in _studs:
		_studs[kind].visible_instance_count = 0
	for index: int in TdGrid.SIZE:
		var value: int = grid.brick[index]
		if value == 0 or _taken.has(TdGrid.cell_of(index)):
			_known[index] = 0
			_slot_of_cell[index] = -1
			continue
		var cell: Vector2i = TdGrid.cell_of(index)
		if _known[index] == 0:
			_known[index] = 1
			if animate:
				fresh.append(cell)
				_drop[index] = 0.0
		_slot_of_cell[index] = slot
		_colors[index] = value - 1
		_multi.set_instance_color(slot, BrickModels.tint(value - 1))
		_multi.set_instance_custom_data(slot, _joined(grid, cell, value))
		_multi.set_instance_transform(slot, _transform_of(index))
		slot += 1
		if grid.stud[index] != BrickCatalog.Stud.NONE:
			_add_stud(cell, grid.stud[index])
	_multi.visible_instance_count = slot
	var tiles: int = 0
	for index: int in TdGrid.SIZE:
		if grid.slow_zone[index] != 0:
			var at: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(index), 0.012)
			_tiles.set_instance_transform(tiles, Transform3D(Basis.IDENTITY, at))
			tiles += 1
	_tiles.visible_instance_count = tiles
	return fresh


## 1 for every side (+x, -x, +z, -z) where the next brick has the same color. Cells that are
## still dropping grow together as well: a piece falls in one go.
func _joined(grid: TdGrid, cell: Vector2i, value: int) -> Color:
	var sides: Array[float] = []
	for way: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		var next: Vector2i = cell + way
		var same: bool = TdGrid.in_bounds(next) and grid.brick[TdGrid.index_of(next)] == value
		sides.append(1.0 if same else 0.0)
	return Color(sides[0], sides[1], sides[2], sides[3])


## Takes these cells out of the picture, and lets the ones before fall back into it.
func take(cells: Array[Vector2i]) -> void:
	_taken = cells
	sync(_grid)


## Something moves inside these bricks, or under them.
func rattle(cells: Array[Vector2i]) -> void:
	if Juice.reduced_motion:
		return
	for cell: Vector2i in cells:
		_rattle[TdGrid.index_of(cell)] = 0.0


func is_moving(index: int) -> bool:
	return _drop.has(index) or _rattle.has(index)


## How high over its place the brick of a cell is now.
func height_of(index: int) -> float:
	return _transform_of(index).origin.y


func _process(delta: float) -> void:
	for index: int in _rattle.keys():
		_rattle[index] += delta
		if _rattle[index] >= RATTLE_SECONDS:
			_rattle.erase(index)
		if _slot_of_cell[index] >= 0:
			_multi.set_instance_transform(_slot_of_cell[index], _transform_of(index))
	if _drop.is_empty():
		return
	for index: int in _drop.keys():
		var time: float = _drop[index] + delta
		if time >= DROP_SECONDS:
			_drop.erase(index)
		else:
			_drop[index] = time
		if _slot_of_cell[index] >= 0:
			_multi.set_instance_transform(_slot_of_cell[index], _transform_of(index))


## Shows the piece preview. An empty list hides it.
func set_ghost(
	cells: Array[Vector2i], color: Color, valid: bool, stud_cell: int, stud: int
) -> void:
	var tint: Color = color if valid else Color("c8483a")
	_ghost_material.set_shader_parameter("tint", tint)
	_ghost_material.set_shader_parameter("alpha", 0.72 if valid else 0.5)
	_ghost_stud.visible = false
	for index: int in GHOST_CELLS:
		var ghost: MeshInstance3D = _ghosts[index]
		ghost.visible = index < cells.size()
		if not ghost.visible:
			continue
		ghost.position = RoomSpace.cell_center(cells[index], 0.12)
		if index == stud_cell and stud != BrickCatalog.Stud.NONE:
			_ghost_stud.mesh = BrickModels.stud(stud)
			_ghost_stud.material_override = GameMaterials.icon()
			_ghost_stud.position = ghost.position
			_ghost_stud.visible = true


func _transform_of(index: int) -> Transform3D:
	var origin: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(index))
	var basis: Basis = Basis.IDENTITY
	if _rattle.has(index):
		var worn: float = 1.0 - _rattle[index] / RATTLE_SECONDS
		origin.x += sin(_rattle[index] * 46.0) * 0.035 * worn
		origin.y += absf(sin(_rattle[index] * 23.0)) * 0.05 * worn
	if _drop.has(index) and not Juice.reduced_motion:
		var t: float = _drop[index] / DROP_SECONDS
		if t < 0.45:
			# Falling.
			var fall: float = 1.0 - t / 0.45
			origin.y += (1.0 - (1.0 - fall) * (1.0 - fall)) * 1.5
		else:
			# Landed: squash and settle.
			var settle: float = (t - 0.45) / 0.55
			var squash: float = sin(settle * PI * 2.0) * (1.0 - settle) * (1.0 - settle) * 0.62
			basis = Basis.from_scale(Vector3(1.0 + squash * 0.5, 1.0 - squash, 1.0 + squash * 0.5))
	return Transform3D(basis, origin)


func _add_stud(cell: Vector2i, kind: int) -> void:
	if not _studs.has(kind):
		var multi: MultiMesh = MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = BrickModels.stud(kind)
		multi.instance_count = TdGrid.SIZE
		multi.visible_instance_count = 0
		_show_many(multi, GameMaterials.stud(), true)
		_studs[kind] = multi
	var used: int = _studs[kind].visible_instance_count
	var place: Transform3D = Transform3D(Basis.IDENTITY, RoomSpace.cell_center(cell))
	_studs[kind].set_instance_transform(used, place)
	_studs[kind].visible_instance_count = used + 1


func _show_many(multi: MultiMesh, material: Material, shadow: bool) -> void:
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = material
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	if not shadow:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


static func _slow_material() -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(GameColors.STUD_SLOW, 0.38)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material
