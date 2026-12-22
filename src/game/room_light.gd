class_name RoomLight
extends RefCounted
## The light of every room and its time of day: a bright morning in the bedroom, noon in the
## kitchen, a fresh late morning in the bathroom, sunset in the attic and a late summer
## afternoon in the garden. Read by RoomView (sun, sky, grading) and by GameMaterials (the
## patch of sun on the floor).

## Shape of the patch of sun (sun_patch in room.gdshaderinc).
const PATCH: PackedInt32Array = [1, 2, 3, 4, 5]
const SUN: Array[Color] = [
	Color("ffe9c4"), Color("fff6e6"), Color("f2fbff"), Color("ffc38a"), Color("ffeccb")
]
const SUN_ENERGY: PackedFloat32Array = [0.95, 0.98, 0.92, 0.95, 0.95]
## How high the sun stands and where it comes from, in degrees.
const SUN_PITCH: PackedFloat32Array = [-50.0, -60.0, -54.0, -42.0, -50.0]
const SUN_YAW: PackedFloat32Array = [-128.0, -120.0, -132.0, -140.0, -124.0]
const SKY: Array[Color] = [
	Color("aeb9e0"), Color("c2d2e0"), Color("bcd8e6"), Color("a08cc4"), Color("b2cfe8")
]
const SKY_ENERGY: PackedFloat32Array = [0.62, 0.62, 0.68, 0.6, 0.6]
## What the dark behind everything looks like.
const DEPTH: Array[Color] = [
	Color("4a3550"), Color("5d5148"), Color("4c6474"), Color("241a30"), Color("8fc4e8")
]
const _SUN_TINT: Array[Vector3] = [
	Vector3(1.16, 1.07, 0.9),
	Vector3(1.1, 1.06, 0.96),
	Vector3(1.05, 1.08, 1.08),
	Vector3(1.32, 1.02, 0.7),
	Vector3(1.12, 1.07, 0.9),
]
const _SHADE_TINT: Array[Vector3] = [
	Vector3(0.86, 0.85, 0.93),
	Vector3(0.88, 0.91, 0.98),
	Vector3(0.88, 0.94, 1.0),
	Vector3(0.7, 0.66, 0.86),
	Vector3(0.78, 0.86, 0.9),
]


static func sun_tint(room: int) -> Vector3:
	return _SUN_TINT[room]


static func shade_tint(room: int) -> Vector3:
	return _SHADE_TINT[room]
