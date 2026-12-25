class_name LiftView
extends Node3D
## The brick in the hand: it hangs over the rug with its toys on it and glides after the pointer,
## and chalk marks the place it came from.

const HIGH: float = 0.95
## How fast it follows, and how fast it comes up.
const FOLLOW: float = 20.0
const CHALK: Color = Color("e8dfc8")
const CELLS: int = 5

var _bricks: MultiMesh = MultiMesh.new()
var _stud: MeshInstance3D = MeshInstance3D.new()
var _home: MeshInstance3D = MeshInstance3D.new()
var _toys: Dictionary[int, Node3D] = {}
var _brick: LyingBrick
var _at: PackedVector3Array = PackedVector3Array()
var _to: PackedVector3Array = PackedVector3Array()


func _ready() -> void:
	_bricks.transform_format = MultiMesh.TRANSFORM_3D
	_bricks.use_colors = true
	_bricks.use_custom_data = true
	_bricks.mesh = BrickModels.mesh()
	_bricks.instance_count = CELLS
	_bricks.visible_instance_count = 0
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = _bricks
	instance.material_override = GameMaterials.brick()
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)
	_stud.material_override = GameMaterials.stud()
	add_child(_stud)
	_home.material_override = GameMaterials.surface()
	_home.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_home)
	visible = false


## Takes the brick up. riders: the toys on it by the number of their cell.
func take(brick: LyingBrick, riders: Dictionary[int, TdTower]) -> void:
	_brick = brick
	visible = brick != null
	for index: int in _toys:
		_toys[index].queue_free()
	_toys.clear()
	if brick == null:
		_bricks.visible_instance_count = 0
		return
	_home.mesh = Chalk.mesh(brick.cells, CHALK, -0.06)
	_at.clear()
	for cell: Vector2i in brick.cells:
		_at.append(RoomSpace.cell_center(cell))
	for index: int in riders:
		var tower: TdTower = riders[index]
		var toy: Node3D = ToyLayer.build(tower.toy, tower.variant(), GameMaterials.icon())
		toy.scale = Vector3.ONE * (0.94 + float(tower.level) * 0.06) * ToyLayer.DRAW_SIZE
		add_child(toy)
		_toys[index] = toy
	_stud.visible = brick.piece.stud != BrickCatalog.Stud.NONE
	if _stud.visible:
		_stud.mesh = BrickModels.stud(brick.piece.stud)
	aim(brick.rotation, brick.origin)
	_put()


## Where it should hang now.
func aim(rotation_now: int, origin: Vector2i) -> void:
	var cells: Array[Vector2i] = _brick.piece.cells_at(rotation_now, origin)
	_to.clear()
	for index: int in cells.size():
		_to.append(RoomSpace.cell_center(cells[index], HIGH))
		var sides: Color = Color(0.0, 0.0, 0.0, 0.0)
		sides.r = float(cells.has(cells[index] + Vector2i.RIGHT))
		sides.g = float(cells.has(cells[index] + Vector2i.LEFT))
		sides.b = float(cells.has(cells[index] + Vector2i.DOWN))
		sides.a = float(cells.has(cells[index] + Vector2i.UP))
		_bricks.set_instance_custom_data(index, sides)
		_bricks.set_instance_color(index, BrickModels.tint(_brick.piece.color))
	_bricks.visible_instance_count = cells.size()


func update(delta: float) -> void:
	if _brick == null:
		return
	var share: float = 1.0 if Juice.reduced_motion else 1.0 - exp(-delta * FOLLOW)
	for index: int in _at.size():
		_at[index] = _at[index].lerp(_to[index], share)
	_put()


func _put() -> void:
	for index: int in _at.size():
		_bricks.set_instance_transform(index, Transform3D(Basis.IDENTITY, _at[index]))
		if index == _brick.piece.stud_cell:
			_stud.position = _at[index]
	for index: int in _toys:
		_toys[index].position = _at[index] + Vector3(0.0, ToyLayer.TOP, 0.0)
