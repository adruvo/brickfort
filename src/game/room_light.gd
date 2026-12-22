class_name RoomLight
extends RefCounted
## The light of every room and its time of day: a bright morning in the bedroom, noon in the
## kitchen, a fresh late morning in the bathroom, sunset in the attic and a late summer
## afternoon in the garden. Read by RoomView (sun, sky, grading) and by GameMaterials (the
## patch of sun on the floor).

## Shape of the patch of sun (sun_patch in room.gdshaderinc).
const PATCH: PackedInt32Array = [1, 2, 3, 4, 5]
const SUN: Array[Color] = [
	Color("ffd8a6"), Color("fff6e6"), Color("f2fbff"), Color("ffc38a"), Color("ffeccb")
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
	Vector3(1.3, 1.12, 0.84),
	Vector3(1.2, 1.1, 0.88),
	Vector3(1.14, 1.14, 1.06),
	Vector3(1.42, 1.08, 0.7),
	Vector3(1.24, 1.13, 0.84),
]
const _SHADE_TINT: Array[Vector3] = [
	Vector3(0.82, 0.83, 0.98),
	Vector3(0.84, 0.89, 1.0),
	Vector3(0.84, 0.92, 1.02),
	Vector3(0.74, 0.7, 0.92),
	Vector3(0.78, 0.86, 0.9),
]


static func sun_tint(room: int) -> Vector3:
	return _SUN_TINT[room]


static func shade_tint(room: int) -> Vector3:
	return _SHADE_TINT[room]
