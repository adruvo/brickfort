class_name BoxAlarm
extends MeshInstance3D
## A red ring around the toy box: the closer the first bug, the stronger it glows. It comes and goes
## slowly and does not beat; a beating ring nagged through every wave.

## Bugs closer to the toy box than this many cells make it glow.
const CELLS: float = 7.0
const RED: Color = Color("ff3d2e")
const SIZE: float = 1.45
const SPEED: float = 0.7

## How close the first bug is, 0 far to 1 there.
var wanted: float = 0.0
var level: float = 0.0

var _material: ShaderMaterial = GameMaterials.ring(RED, 0.3, true)


func _init() -> void:
	name = "BoxAlarm"
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	mesh = plane
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scale = Vector3(SIZE, 1.0, SIZE)
	visible = false


func update(box: Vector3, delta: float) -> void:
	level = move_toward(level, wanted, delta * SPEED)
	visible = level > 0.02
	if visible:
		position = box + Vector3(0.0, 0.045, 0.0)
		_material.set_shader_parameter("fade", level * 0.85)
