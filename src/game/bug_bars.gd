class_name BugBars
extends MultiMeshInstance3D
## The health bars over the bugs (EnemyLayer), one draw call for all of them. Bugs show their health
## only a short time after a hit and only once they lost a good part of it: a crowd stays a crowd of
## bugs and not one of bars.

const CAPACITY: int = 190
const TICKS: float = 26.0
const FROM: float = 0.7
## Champions show it from the first hit on.
const FROM_CHAMPION: float = 0.97
## How much of a crowd a bug may stand in before its bar fades away.
const CROWD: float = 0.45
const SIZE: float = 0.95
const BOSS_SIZE: float = 2.4

var _used: int = 0


func _init() -> void:
	name = "BugBars"
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.62, 0.124)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = quad
	multimesh.instance_count = CAPACITY
	multimesh.visible_instance_count = 0
	material_override = GameMaterials.bar()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = BugMeshes.EVERYWHERE


func start() -> void:
	_used = 0


func finish() -> void:
	multimesh.visible_instance_count = _used


## A bug that was hit a moment ago, unless it walks in a crowd (narrow). A champion always shows it.
func hurt(bugs: TdEnemies, slot: int, at: Vector3, narrow: float) -> void:
	var share: float = bugs.hp[slot] / bugs.max_hp[slot]
	var champion: bool = bugs.elite[slot] != 0
	if share >= (FROM_CHAMPION if champion else FROM):
		return
	var left: float = TICKS - float(bugs.tick - bugs.hit_tick[slot])
	var shown: float = clampf(left / 8.0, 0.0, 1.0)
	if not champion:
		shown *= clampf((CROWD - narrow) * 5.0, 0.0, 1.0)
	if shown > 0.02:
		var high: float = EnemyModels.BAR_HEIGHT[bugs.kind[slot]]
		_put(Vector3(at.x, high, at.z), SIZE, share, shown)


func boss(bugs: TdEnemies, slot: int, at: Vector3) -> void:
	var high: float = EnemyModels.BAR_HEIGHT[bugs.kind[slot]]
	_put(Vector3(at.x, high, at.z), BOSS_SIZE, bugs.hp[slot] / bugs.max_hp[slot], 1.0)


func _put(at: Vector3, size: float, share: float, solid: float) -> void:
	if _used >= CAPACITY or share >= 0.995:
		return
	multimesh.set_instance_transform(_used, Transform3D(Basis.from_scale(Vector3.ONE * size), at))
	multimesh.set_instance_custom_data(_used, Color(share, solid, 0.0, 0.0))
	_used += 1
