class_name ToyPose
extends RefCounted
## Where one part of a toy stands and how it is turned and stretched, without a node for it
## (ToyLayer moves the parts, ToyBatches draws them).

var position: Vector3 = Vector3.ZERO
var rotation: Vector3 = Vector3.ZERO
var scale: Vector3 = Vector3.ONE


func placed() -> Transform3D:
	return Transform3D(Basis.from_euler(rotation) * Basis.from_scale(scale), position)
