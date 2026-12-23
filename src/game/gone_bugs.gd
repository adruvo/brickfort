class_name GoneBugs
extends RefCounted
## The last moment of a bug, after the sim forgot it: one that pops is pressed flat and light for a
## blink, a boss swells up first, and one the finger of the player popped flies off the rug head
## over heels. EnemyLayer draws them with its own models.

const SECONDS: float = 0.16
const BOSS_SECONDS: float = 0.75
const FLING_SECONDS: float = 0.7
const FLING_FAR: float = 5.0
const FLING_HIGH: float = 2.0
const CAPACITY: int = 24

var _kind: PackedInt32Array = PackedInt32Array()
var _left: PackedFloat32Array = PackedFloat32Array()
var _at: Array[Transform3D] = []
## Where a flung bug flies to, zero for the others.
var _away: PackedVector3Array = PackedVector3Array()


func pop(kind: int, at: Vector3, yaw: float) -> void:
	var basis: Basis = Basis(Vector3.UP, yaw).scaled(Vector3.ONE * EnemyModels.DRAW_SCALE[kind])
	var high: float = EnemyModels.DRAW_HEIGHT[kind]
	_add(
		kind,
		BOSS_SECONDS if EnemyCatalog.is_boss(kind) else SECONDS,
		Transform3D(basis, Vector3(at.x, high, at.z)),
		Vector3.ZERO
	)


## away: the way it flies, one unit long.
func fling(kind: int, at: Vector3, away: Vector3) -> void:
	_add(kind, FLING_SECONDS, Transform3D(Basis.IDENTITY, at), away)


func draw(layer: EnemyLayer, delta: float) -> void:
	for index: int in range(_kind.size() - 1, -1, -1):
		_left[index] -= delta
		if _left[index] <= 0.0:
			_kind.remove_at(index)
			_left.remove_at(index)
			_at.remove_at(index)
			_away.remove_at(index)
			continue
		var kind: int = _kind[index]
		if _away[index] != Vector3.ZERO:
			var t: float = 1.0 - _left[index] / FLING_SECONDS
			layer.put(kind, _flying(kind, _at[index].origin, _away[index], t), 0.0)
			continue
		var place: Transform3D = _at[index]
		place.basis *= Basis.from_scale(_stretch(kind, _left[index]))
		layer.put(kind, place, EnemyLayer.FLASH * FramePacing.flash)


func _add(kind: int, seconds: float, at: Transform3D, away: Vector3) -> void:
	if Juice.reduced_motion or _kind.size() >= CAPACITY:
		return
	_kind.append(kind)
	_left.append(seconds)
	_at.append(at)
	_away.append(away)


static func _stretch(kind: int, left: float) -> Vector3:
	if EnemyCatalog.is_boss(kind):
		var t: float = 1.0 - left / BOSS_SECONDS
		var swell: float = 1.0 + 0.34 * t * t
		return Vector3(swell, swell * (1.0 + 0.06 * sin(t * 20.0) * t), swell)
	var t: float = 1.0 - left / SECONDS
	return Vector3(1.0 + 0.4 * t, 1.0 - 0.72 * t, 1.0 + 0.4 * t)


static func _flying(kind: int, from: Vector3, away: Vector3, t: float) -> Transform3D:
	var at: Vector3 = from + away * t * FLING_FAR
	at.y += sin(PI * minf(t * 1.1, 1.0)) * FLING_HIGH
	var size: float = EnemyModels.DRAW_SCALE[kind] * (1.0 - 0.5 * t * t)
	var over: Basis = Basis(Vector3.UP.cross(away).normalized(), t * TAU * 1.5)
	return Transform3D(over.scaled(Vector3.ONE * size), at)
