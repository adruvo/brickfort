class_name EnemyLayer
extends Node3D
## Draws every enemy from the sim arrays with one MultiMesh per model and one for the
## health bars. No node per enemy.

const CAPACITY: int = 420
const BAR_CAPACITY: int = 220
## Model used by each enemy kind (dustlings are small dust bunnies).
const MESH_OF_KIND: PackedInt32Array = [0, 1, 2, 3, 4, 5, 2]
const MESH_KINDS: Array[int] = [
	EnemyCatalog.Kind.ANT,
	EnemyCatalog.Kind.SPIDER,
	EnemyCatalog.Kind.BUNNY,
	EnemyCatalog.Kind.BEETLE,
	EnemyCatalog.Kind.WASP,
	EnemyCatalog.Kind.QUEEN,
]
const FLASH_TICKS: float = 3.0
## Bugs that are hit all the time would stay white with a full flash.
const FLASH_OF_KIND: PackedFloat32Array = [1.0, 1.0, 0.45, 0.45, 1.0, 0.2, 1.0]
## Small bugs show their health only this long after a hit, so a crowd stays readable.
const BAR_TICKS: float = 18.0
## Kinds that take many hits and keep their health bar.
const TOUGH: Array[bool] = [false, false, true, true, false, true, false]

var _multis: Array[MultiMesh] = []
var _bars: MultiMesh = MultiMesh.new()
var _used: PackedInt32Array = PackedInt32Array()
var _yaw: PackedFloat32Array = PackedFloat32Array()
var _yaw_born: PackedInt32Array = PackedInt32Array()


func _ready() -> void:
	_used.resize(MESH_KINDS.size())
	for kind: int in MESH_KINDS:
		var multi: MultiMesh = MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_custom_data = true
		multi.use_colors = true
		multi.mesh = EnemyModels.mesh(kind)
		multi.instance_count = CAPACITY if kind != EnemyCatalog.Kind.QUEEN else 4
		for index: int in multi.instance_count:
			multi.set_instance_color(index, Color.WHITE)
		multi.visible_instance_count = 0
		_multis.append(multi)
		var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
		instance.multimesh = multi
		instance.material_override = GameMaterials.enemy()
		instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
		add_child(instance)
	_bars.transform_format = MultiMesh.TRANSFORM_3D
	_bars.use_custom_data = true
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.5, 0.085)
	_bars.mesh = quad
	_bars.instance_count = BAR_CAPACITY
	_bars.visible_instance_count = 0
	var bar_instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	bar_instance.multimesh = _bars
	bar_instance.material_override = GameMaterials.bar()
	bar_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bar_instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(bar_instance)


## alpha is the share of the current tick that has passed (render interpolation).
func update(enemies: TdEnemies, alpha: float, delta: float) -> void:
	_used.fill(0)
	var bars: int = 0
	if _yaw.size() < enemies.count:
		_yaw.resize(enemies.count)
		_yaw_born.resize(enemies.count)
	var turn: float = minf(delta * 10.0, 1.0)
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0:
			continue
		var kind: int = enemies.kind[slot]
		var mesh_slot: int = MESH_OF_KIND[kind]
		var used: int = _used[mesh_slot]
		var multi: MultiMesh = _multis[mesh_slot]
		if used >= multi.instance_count:
			continue
		var x: float = lerpf(enemies.prev_x[slot], enemies.x[slot], alpha)
		var y: float = lerpf(enemies.prev_y[slot], enemies.y[slot], alpha)
		var dx: float = enemies.x[slot] - enemies.prev_x[slot]
		var dy: float = enemies.y[slot] - enemies.prev_y[slot]
		var yaw: float = _yaw[slot]
		if _yaw_born[slot] != enemies.born_tick[slot]:
			_yaw_born[slot] = enemies.born_tick[slot]
			yaw = atan2(dx, dy) if dx != 0.0 or dy != 0.0 else 0.0
		elif dx != 0.0 or dy != 0.0:
			yaw = lerp_angle(yaw, atan2(dx, dy), turn)
		_yaw[slot] = yaw
		# A small fixed offset per enemy so a line of ants is not one ant wide.
		var wiggle: float = float((slot * 37) % 11) / 11.0 - 0.5
		var wiggle2: float = float((slot * 53) % 7) / 7.0 - 0.5
		var size: float = EnemyModels.DRAW_SCALE[kind]
		var height: float = EnemyModels.DRAW_HEIGHT[kind]
		if height > 0.0:
			height += sin(float(enemies.tick + slot * 7) * 0.2) * 0.08
		var origin: Vector3 = RoomSpace.world(x + wiggle * 0.3, y + wiggle2 * 0.3, height)
		var basis: Basis = Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size)
		multi.set_instance_transform(used, Transform3D(basis, origin))
		var since_hit: float = float(enemies.tick - enemies.hit_tick[slot])
		var flash: float = clampf(1.0 - since_hit / FLASH_TICKS, 0.0, 1.0)
		flash *= FLASH_OF_KIND[kind]
		var slowed: bool = enemies.slow_ticks[slot] > 0
		var pace: float = EnemyCatalog.SPEED[kind] * (0.5 if slowed else 1.0)
		var chill: float = 0.0
		if slowed:
			chill = 0.35 if kind == EnemyCatalog.Kind.QUEEN else 1.0
		multi.set_instance_custom_data(used, Color(float(slot) * 1.7, flash, pace, chill))
		_used[mesh_slot] = used + 1
		var bar: bool = TOUGH[kind] or since_hit < BAR_TICKS
		if bar and enemies.hp[slot] < enemies.max_hp[slot] and bars < BAR_CAPACITY:
			var bar_at: Vector3 = origin
			bar_at.y = EnemyModels.BAR_HEIGHT[kind]
			var wide: float = 2.4 if kind == EnemyCatalog.Kind.QUEEN else 1.0
			_bars.set_instance_transform(
				bars, Transform3D(Basis.from_scale(Vector3.ONE * wide), bar_at)
			)
			_bars.set_instance_custom_data(
				bars, Color(enemies.hp[slot] / enemies.max_hp[slot], 0.0, 0.0, 0.0)
			)
			bars += 1
	for index: int in _multis.size():
		_multis[index].visible_instance_count = _used[index]
	_bars.visible_instance_count = bars


func drawn_count() -> int:
	var total: int = 0
	for value: int in _used:
		total += value
	return total
