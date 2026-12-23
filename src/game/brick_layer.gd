class_name BrickLayer
extends Node3D
## Draws the bricks of the grid as one MultiMesh, the special studs, the slow carpet
## tiles and the see-through ghost of the piece being placed. New bricks drop in with a
## squash.

const DROP_SECONDS: float = 0.38
const GHOST_CELLS: int = 5

var _multi: MultiMesh = MultiMesh.new()
var _known: PackedByteArray = PackedByteArray()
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
	_multi.mesh = brick_mesh()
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


## One grid cell of brick: a beveled block with four round studs. White, tinted per instance;
## brick.gdshader pulls the edges toward neighbours of the same color.
static func brick_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var height: float = RoomSpace.BRICK_HEIGHT
	kit.bevel_box(Vector3(0.0, height * 0.5, 0.0), Vector3(0.96, height, 0.96), 0.075, Color.WHITE)
	for x: float in [-0.24, 0.24]:
		for z: float in [-0.24, 0.24]:
			kit.cylinder(Vector3(x, height + 0.037, z), 0.15, 0.07, Color.WHITE, 14)
			kit.cylinder(Vector3(x, height + 0.085, z), 0.15, 0.03, Color.WHITE, 14, 0.12)
	return kit.commit()


## The marker of a special stud: a colored plate with four small tokens.
static func stud_mesh(kind: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var color: Color = GameColors.stud(kind)
	var top: float = RoomSpace.BRICK_HEIGHT
	kit.cylinder(Vector3(0.0, top + 0.13, 0.0), 0.44, 0.06, color, 20, 0.4)
	kit.cylinder(Vector3(0.0, top + 0.17, 0.0), 0.3, 0.03, color.lightened(0.45), 16)
	match kind:
		BrickCatalog.Stud.BOOST:
			for turn: int in 3:
				var z: float = -0.14 + float(turn) * 0.14
				kit.box(Vector3(0.0, top + 0.2, z), Vector3(0.3, 0.03, 0.06), Color("ffe14d"))
		BrickCatalog.Stud.SLOW:
			for turn: int in 3:
				var spin: Basis = Basis(Vector3.UP, float(turn) * PI / 3.0)
				kit.box(Vector3(0.0, top + 0.2, 0.0), Vector3(0.42, 0.03, 0.05), Color.WHITE, spin)
		_:
			kit.cylinder(Vector3(0.0, top + 0.21, 0.0), 0.2, 0.05, Color("ffe98a"), 14)
			kit.box(Vector3(0.0, top + 0.24, 0.0), Vector3(0.05, 0.02, 0.2), Color("c98a12"))
	return kit.commit()


## Redraws from the grid. Cells that are new since the last call drop in.
## Returns the newly placed cells (for the dust puff and the click).
func sync(grid: TdGrid, animate: bool = true) -> Array[Vector2i]:
	var fresh: Array[Vector2i] = []
	var slot: int = 0
	for kind: int in _studs:
		_studs[kind].visible_instance_count = 0
	for index: int in TdGrid.SIZE:
		var value: int = grid.brick[index]
		if value == 0:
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
		_multi.set_instance_color(slot, GameColors.brick(value - 1))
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


func _process(delta: float) -> void:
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
	var tint: Color = color if valid else Color("ff5a5a")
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
			_ghost_stud.mesh = stud_mesh(stud)
			_ghost_stud.material_override = GameMaterials.icon()
			_ghost_stud.position = ghost.position
			_ghost_stud.visible = true


func _transform_of(index: int) -> Transform3D:
	var origin: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(index))
	var basis: Basis = Basis.IDENTITY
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
		multi.mesh = stud_mesh(kind)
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
