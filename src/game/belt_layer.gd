class_name BeltLayer
extends MultiMeshInstance3D
## The conveyor belts on the kitchen floor: one quad per belt tile, turned to the way it
## runs.

const HEIGHT: float = 0.02
const CAPACITY: int = 64

var _shown: PackedByteArray = PackedByteArray()


func _init() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(1.0, 1.0)
	multimesh.mesh = plane
	multimesh.instance_count = CAPACITY
	multimesh.visible_instance_count = 0
	material_override = GameMaterials.belt()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Lays the belts of the grid. Returns true when they changed since the last call.
func sync(grid: TdGrid) -> bool:
	if grid.belt == _shown:
		return false
	_shown = grid.belt.duplicate()
	var slot: int = 0
	for index: int in TdGrid.SIZE:
		if grid.belt[index] == 0 or slot >= CAPACITY:
			continue
		var way: Vector2i = RoomCatalog.belt_way(grid.belt[index])
		var basis: Basis = Basis.looking_at(Vector3(float(way.x), 0.0, float(way.y)), Vector3.UP)
		var at: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(index), HEIGHT)
		multimesh.set_instance_transform(slot, Transform3D(basis, at))
		slot += 1
	multimesh.visible_instance_count = slot
	return true


func tile_count() -> int:
	return multimesh.visible_instance_count
