class_name FxCards
extends MultiMeshInstance3D
## A pool of flat cards that show something for a moment and fade: the shots, the hits and the rings
## of FxLayer. All cards of a pool are one draw call. What a card shows lies in its color and its
## four numbers: how much of its time is left (1 to 0), the shape, one more for the shape and how
## solid it is.

## Seconds left of every card, 0 for one that rests.
var life: PackedFloat32Array = PackedFloat32Array()

var _total: PackedFloat32Array = PackedFloat32Array()
var _look: PackedColorArray = PackedColorArray()
var _busy: int = 0


static func create(mesh: Mesh, count: int, shader: Shader) -> FxCards:
	var cards: FxCards = FxCards.new()
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.use_custom_data = true
	multi.mesh = mesh
	multi.instance_count = count
	multi.visible_instance_count = 0
	cards.multimesh = multi
	cards.material_override = GameMaterials.special(shader, {})
	cards.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cards.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	cards.life.resize(count)
	cards._total.resize(count)
	cards._look.resize(count)
	for index: int in count:
		cards._rest(index)
	return cards


func size() -> int:
	return life.size()


## extra: the length of a streak in its widths, the turn of a hit.
func show_card(
	index: int, place: Transform3D, color: Color, shape: int, extra: float, seconds: float
) -> void:
	life[index] = seconds
	_total[index] = seconds
	_look[index] = Color(1.0, float(shape), extra, color.a)
	multimesh.set_instance_transform(index, place)
	multimesh.set_instance_color(index, color.srgb_to_linear())
	multimesh.set_instance_custom_data(index, _look[index])


func move(index: int, place: Transform3D) -> void:
	multimesh.set_instance_transform(index, place)


## Share of its time a card has left.
func share(index: int) -> float:
	return life[index] / _total[index]


func update(delta: float) -> void:
	var last: int = 0
	for index: int in life.size():
		if life[index] <= 0.0:
			continue
		life[index] -= delta
		if life[index] <= 0.0:
			_rest(index)
			continue
		_look[index].r = life[index] / _total[index]
		multimesh.set_instance_custom_data(index, _look[index])
		last = index + 1
	if last != _busy:
		_busy = last
		multimesh.visible_instance_count = last


## A card without a size draws nothing.
func _rest(index: int) -> void:
	life[index] = 0.0
	multimesh.set_instance_transform(
		index, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO)
	)
