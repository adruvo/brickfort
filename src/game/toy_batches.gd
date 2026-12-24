class_name ToyBatches
extends Node3D
## Draws all toys of a room: one MultiMesh for the feet and one for the heads of every model, so
## forty toys of eight kinds cost as many draw calls as eight, and one for the tiles they stand on.
## ToyLayer says who stands where.

## Room for so many toys of a model, more when they are needed.
const STEP: int = 8

## The tile under every toy, whatever the toy does on it.
var _tiles: MultiMesh
## By the key of the model (toy * 10 + variant): feet and heads.
var _feet: Dictionary[int, MultiMesh] = {}
var _heads: Dictionary[int, MultiMesh] = {}
## By the cell of a toy: its model and its place among those of the model.
var _model: Dictionary[int, int] = {}
var _place: Dictionary[int, int] = {}


## The toys of the room, model by cell. Every one of them has to be put() again.
func lay_out(models: Dictionary[int, int], material: Material) -> void:
	_model = models.duplicate()
	_place.clear()
	if _tiles == null:
		_tiles = _add(ToyModels.tile(), material)
		_tiles.instance_count = TdGrid.SIZE
	var slot: int = 0
	for cell: int in models:
		var at: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(cell), ToyLayer.TOP)
		_tiles.set_instance_transform(slot, Transform3D(Basis.IDENTITY, at))
		slot += 1
	_tiles.visible_instance_count = slot
	var many: Dictionary[int, int] = {}
	for cell: int in models:
		var model: int = models[cell]
		var place: int = many.get(model, 0)
		_place[cell] = place
		many[model] = place + 1
	for model: int in many:
		if not _feet.has(model):
			_feet[model] = _add(ToyLayer.base_mesh(model / 10, model % 10), material)
			_heads[model] = _add(ToyLayer.head_mesh(model / 10, model % 10), material)
	for model: int in _feet:
		for part: MultiMesh in [_feet[model], _heads[model]]:
			var count: int = many.get(model, 0)
			if count > part.instance_count:
				part.instance_count = ceili(float(count) / float(STEP)) * STEP
			part.visible_instance_count = count


func put(cell: int, foot: ToyPose, head: ToyPose) -> void:
	var stand: Transform3D = foot.placed()
	var model: int = _model[cell]
	var place: int = _place[cell]
	_feet[model].set_instance_transform(place, stand)
	_heads[model].set_instance_transform(place, stand * head.placed())


func _add(mesh: ArrayMesh, material: Material) -> MultiMesh:
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = material
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)
	return multi
