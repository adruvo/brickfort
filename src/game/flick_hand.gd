class_name FlickHand
extends Node3D
## The hand of the player over the rug: the jointed wooden hand of a draughtsman that waits beside
## the bug under the pointer and flicks it with its finger, and a ring around the bug that says
## which one is meant.

const REST: float = 0.62
const SWING: float = 0.16
const BACK: float = 0.24
const SIZE: float = 0.78
const RING: float = 0.62
const TINT: Color = Color("e2c98e")
const EMPTY: Color = Color("7f858f")

## Slot of the bug under the pointer, -1 for none.
var aim: int = -1
## False while no flick is left: the ring turns grey and the hand stays away.
var ready_now: bool = true
## The view looks from here: the hand comes from the side of the player.
var eye: Vector3 = Vector3.BACK

var _hand: MeshInstance3D = MeshInstance3D.new()
var _ring: MeshInstance3D = MeshInstance3D.new()
var _ring_material: ShaderMaterial
## Seconds since the last flick, and where it went.
var _since: float = 9.0
var _target: Vector3 = Vector3.ZERO


func _ready() -> void:
	_hand.mesh = LuggageModels.hand()
	_hand.material_override = GameMaterials.toy()
	_hand.visible = false
	add_child(_hand)
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	_ring.mesh = plane
	_ring_material = GameMaterials.ring(TINT, 0.1)
	_ring.material_override = _ring_material
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.scale = Vector3.ONE * RING
	_ring.visible = false
	add_child(_ring)


func flick(at: Vector3) -> void:
	_target = at
	_since = 0.0


func update(enemies: TdEnemies, layer: EnemyLayer, delta: float) -> void:
	_since += delta
	var busy: bool = _since < SWING + BACK
	var aims: bool = aim >= 0 and enemies.is_alive(aim)
	_ring.visible = aims and not busy
	if _ring.visible:
		var under: Vector3 = layer.spot(aim)
		_ring.position = Vector3(under.x, maxf(under.y, 0.0) + 0.06, under.z)
		_ring_material.set_shader_parameter("color", TINT if ready_now else EMPTY)
	_hand.visible = busy or (aims and ready_now)
	if not _hand.visible:
		return
	if not busy:
		_target = layer.spot(aim) + Vector3(0.0, 0.25, 0.0)
	# It comes from the near right, its finger points at the bug.
	var side: Vector3 = Vector3.UP.cross(eye).normalized()
	var from: Vector3 = (Vector3(eye.x, 0.0, eye.z).normalized() + side * 0.8).normalized()
	from = (from + Vector3.UP * 0.75).normalized()
	var away: float = REST
	if busy and not Juice.reduced_motion:
		away = lerpf(REST, -0.12, smoothstep(0.0, 1.0, minf(_since / SWING, 1.0)))
		if _since > SWING:
			away = lerpf(-0.12, REST, smoothstep(0.0, 1.0, (_since - SWING) / BACK))
	_hand.transform = Transform3D(
		Basis.looking_at(from, Vector3.UP).scaled(Vector3.ONE * SIZE), _target + from * away
	)
