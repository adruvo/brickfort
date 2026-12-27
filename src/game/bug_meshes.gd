class_name BugMeshes
extends RefCounted
## The bugs of a frame as MultiMeshes, one per model (EnemyLayer): who is put here is drawn, and
## once more shining through where a toy or a brick hides it (xray.gdshader). No node per bug.

const CAPACITY: int = 420
const BOSS_CAPACITY: int = 6
## The models after the last of BugLooks.models(): a snail whose shell broke, and the balls of the
## bugs that roll up.
const BARE_SNAIL: int = EnemyCatalog.COUNT - 1
const ROLLED: int = EnemyCatalog.COUNT
const ROLLED_BIG: int = EnemyCatalog.COUNT + 1
const EVERYWHERE: AABB = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))

## The model of every kind: read for every bug in every frame.
static var of_kind: PackedInt32Array = PackedInt32Array()

var _multis: Array[MultiMesh] = []
var _room_for: PackedInt32Array = PackedInt32Array()
var _used: PackedInt32Array = PackedInt32Array()


func _init(parent: Node3D) -> void:
	var models: Array[int] = BugLooks.models()
	if of_kind.is_empty():
		for kind: int in EnemyCatalog.COUNT:
			var dust: bool = kind == EnemyCatalog.Kind.DUSTLING
			of_kind.append(models.find(EnemyCatalog.Kind.BUNNY if dust else kind))
	for kind: int in models:
		var few: bool = EnemyCatalog.is_boss(kind) or EnemyCatalog.is_single(kind)
		var above: bool = EnemyCatalog.STRAIGHT.has(kind)
		_add_model(parent, EnemyModels.mesh(kind), BOSS_CAPACITY if few else CAPACITY, above)
	_add_model(parent, EnemyModels.bare_snail(), CAPACITY)
	_add_model(parent, EnemyModels.rolled_woodlouse(), CAPACITY)
	_add_model(parent, SecondBossModels.rolled_isopod(), BOSS_CAPACITY)
	_used.resize(_multis.size())


func start() -> void:
	_used.fill(0)


## Is there room for one more of this model?
func has_room(model: int) -> bool:
	return _used[model] < _room_for[model]


## look: INSTANCE_CUSTOM of bug.gdshader.
func put(model: int, place: Transform3D, look: Color) -> void:
	var used: int = _used[model]
	if used >= _room_for[model]:
		return
	var multi: MultiMesh = _multis[model]
	multi.set_instance_transform(used, place)
	multi.set_instance_custom_data(used, look)
	_used[model] = used + 1


func finish() -> void:
	for index: int in _multis.size():
		_multis[index].visible_instance_count = _used[index]


func _add_model(parent: Node3D, mesh: ArrayMesh, capacity: int, above: bool = false) -> void:
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = capacity
	for index: int in multi.instance_count:
		# Neighbours in a crowd differ a little in tone.
		var tone: float = 0.9 + float((index * 7) % 5) * 0.06
		multi.set_instance_color(index, Color(tone, tone, tone))
	multi.visible_instance_count = 0
	_multis.append(multi)
	_room_for.append(capacity)
	var boss: bool = capacity == BOSS_CAPACITY
	_add_instance(parent, multi, GameMaterials.bug(boss, above))
	# The same bugs once more, only where something hides them.
	var hidden: MultiMeshInstance3D = _add_instance(parent, multi, GameMaterials.xray(boss))
	hidden.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _add_instance(parent: Node3D, multi: MultiMesh, look: Material) -> MultiMeshInstance3D:
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = look
	instance.custom_aabb = EVERYWHERE
	parent.add_child(instance)
	return instance
