class_name LuggageLayer
extends Node3D
## Draws what the bugs of the first waves carry on their backs, one MultiMesh per thing. Asks the
## EnemyLayer where it drew the bug, so a thing never slips off.

const CAPACITY: int = 16
## Things are drawn this much bigger than their models: they have to be known at a glance.
const SIZE: float = 1.3
## The back of a bug as a share of the height of its health bar.
const BACK: float = 0.46

## Slots of the bugs that carry something, found new in every frame.
var carriers: PackedInt32Array = PackedInt32Array()

var _multis: Array[MultiMesh] = []
var _used: PackedInt32Array = PackedInt32Array()
var _time: float = 0.0


func _ready() -> void:
	_used.resize(LuggageCatalog.COUNT)
	for item: int in LuggageCatalog.COUNT:
		var multi: MultiMesh = MultiMesh.new()
		_multis.append(multi)
		if item == LuggageCatalog.Item.NONE:
			continue
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = LuggageModels.mesh(item)
		multi.instance_count = CAPACITY
		multi.visible_instance_count = 0
		var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
		instance.multimesh = multi
		instance.material_override = GameMaterials.toy()
		instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
		add_child(instance)


func update(enemies: TdEnemies, layer: EnemyLayer, delta: float) -> void:
	_time += delta
	carriers.clear()
	_used.fill(0)
	var carry: PackedByteArray = enemies.loads.carry
	if carry.count(0) < carry.size():
		for slot: int in enemies.count:
			if carry[slot] != 0 and enemies.alive[slot] != 0:
				_draw(enemies, layer, slot, carry[slot])
	for item: int in range(1, _multis.size()):
		_multis[item].visible_instance_count = _used[item]


func _draw(enemies: TdEnemies, layer: EnemyLayer, slot: int, item: int) -> void:
	var used: int = _used[item]
	if used >= CAPACITY:
		return
	carriers.append(slot)
	var kind: int = enemies.kind[slot]
	var back: float = EnemyModels.BAR_HEIGHT[kind] - EnemyModels.DRAW_HEIGHT[kind]
	var at: Vector3 = layer.spot(slot)
	var step: float = _time * EnemyCatalog.SPEED[kind] * 9.0 + float(slot)
	var tilt: float = 0.0 if Juice.reduced_motion else sin(step) * 0.09
	var basis: Basis = Basis(Vector3.UP, layer.turn(slot)) * Basis(Vector3.BACK, tilt)
	if item == LuggageCatalog.Item.BALLOON:
		basis = Basis(Vector3.BACK, sin(_time * 1.7 + float(slot)) * 0.12)
	at.y += back * BACK + absf(tilt) * 0.3
	_multis[item].set_instance_transform(used, Transform3D(basis.scaled(Vector3.ONE * SIZE), at))
	_used[item] = used + 1
