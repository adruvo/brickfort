class_name ToyBatches
extends Node3D
## Draws all toys of a room: one MultiMesh for the feet and one for the heads of every model, so
## forty toys of eight kinds cost as many draw calls as eight, and one for the tiles they stand on.
## ToyLayer says who stands where.

## Room for so many toys of a model, more when they are needed.
const STEP: int = 8

## The tiles under the toys, whatever they do on it, by how many toys were joined to the one above.
var _tiles: Array[MultiMesh] = []
## The kind and the number of the tile in a cell.
var _tile_at: Dictionary[int, Vector2i] = {}
## By the key of the model (toy * 10 + variant): feet and heads.
var _feet: Dictionary[int, MultiMesh] = {}
var _heads: Dictionary[int, MultiMesh] = {}
## By the cell of a toy: its model and its place among those of the model.
var _model: Dictionary[int, int] = {}
var _place: Dictionary[int, int] = {}


## A toy that is in the hand of the player leaves no tile behind.
func show_tile(cell: int, on_rug: bool) -> void:
	if not _tile_at.has(cell):
		return
	var at: Vector2i = _tile_at[cell]
	var size: Vector3 = Vector3.ONE if on_rug else Vector3.ONE * 0.001
	var spot: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(cell), ToyLayer.TOP)
	_tiles[at.x].set_instance_transform(at.y, Transform3D(Basis.from_scale(size), spot))


## The toys of the room, model by cell, and by cell how many toys were joined to them. Every one of
## them has to be put() again.
func lay_out(
	models: Dictionary[int, int], joined: Dictionary[int, int], material: Material
) -> void:
	_model = models.duplicate()
	_place.clear()
	_tile_at.clear()
	var used: PackedInt32Array = PackedInt32Array()
	for kind: int in EndlessTable.MAX_JOINED + 1:
		used.append(0)
		if _tiles.size() <= kind:
			_tiles.append(_add(ToyModels.tile(kind), material, false))
			_tiles[kind].instance_count = TdGrid.SIZE
	for cell: int in models:
		var at: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(cell), ToyLayer.TOP)
		var inside: int = joined.get(cell, 0)
		_tiles[inside].set_instance_transform(used[inside], Transform3D(Basis.IDENTITY, at))
		_tile_at[cell] = Vector2i(inside, used[inside])
		used[inside] += 1
	for kind: int in _tiles.size():
		_tiles[kind].visible_instance_count = used[kind]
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


## shades: it throws a shadow. A flat tile on a brick has none to throw.
func _add(mesh: ArrayMesh, material: Material, shades: bool = true) -> MultiMesh:
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = material
	if not shades:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)
	return multi
