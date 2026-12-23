class_name PipeLayer
extends Node3D
## The pipe in the bathroom: a copper ring with a dark hole at both ends and the hose that
## joins them as a dotted line on the mat, so it is clear where a bug comes out again.

const RING: Color = Color("a3643a")
const RING_LIGHT: Color = Color("d29a62")
const HOLE: Color = Color("08090c")
const HOSE: Color = Color("7f5236")

var _shown: PackedInt32Array = PackedInt32Array()


## Lays the pipe of the grid. Returns true when it changed since the last call.
func sync(grid: TdGrid) -> bool:
	if grid.pipe == _shown:
		return false
	_shown = grid.pipe.duplicate()
	for child: Node in get_children():
		child.queue_free()
	var ends: Array[Vector3] = []
	for index: int in TdGrid.SIZE:
		if grid.pipe[index] >= 0:
			ends.append(RoomSpace.cell_center(TdGrid.cell_of(index)))
	if ends.size() != 2:
		return true
	var rings: MeshInstance3D = RoomDecor.add(self, _rings(ends), GameMaterials.surface())
	rings.name = "Rings"
	var hose: MeshInstance3D = RoomDecor.add(self, _hose(ends[0], ends[1]), GameMaterials.surface())
	hose.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return true


static func _rings(ends: Array[Vector3]) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.BRASS)
	for at: Vector3 in ends:
		kit.cylinder(at + Vector3(0.0, 0.03, 0.0), 0.47, 0.06, RING.darkened(0.25), 24)
		for piece: int in 18:
			var angle: float = TAU * float(piece) / 18.0
			var tone: Color = RING_LIGHT if piece % 6 == 0 else RING
			kit.box(
				at + Vector3(cos(angle) * 0.39, 0.09, sin(angle) * 0.39),
				Vector3(0.13, 0.13, 0.15),
				tone,
				Basis(Vector3.UP, -angle)
			)
		kit.finish(MeshKit.Finish.CLOTH)
		kit.cylinder(at + Vector3(0.0, 0.066, 0.0), 0.34, 0.02, HOLE, 20)
		kit.cylinder(at + Vector3(0.0, 0.08, 0.0), 0.2, 0.01, HOLE.darkened(0.5), 16)
		kit.finish(MeshKit.Finish.BRASS)
	return kit.commit()


## Short flat pieces of hose under the bricks, an arc between the two ends.
static func _hose(from: Vector3, to: Vector3) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var way: Vector3 = to - from
	var side: Vector3 = way.cross(Vector3.UP).normalized() * way.length() * 0.12
	var pieces: int = roundi(way.length() * 2.2)
	for piece: int in range(1, pieces):
		var t: float = float(piece) / float(pieces)
		var at: Vector3 = from + way * t + side * sin(t * PI)
		if at.distance_to(from) < 0.6 or at.distance_to(to) < 0.6:
			continue
		var ahead: Vector3 = way + side * PI * cos(t * PI)
		var turn: Basis = Basis(Vector3.UP, atan2(ahead.x, ahead.z))
		kit.box(at + Vector3(0.0, 0.012, 0.0), Vector3(0.2, 0.012, 0.24), HOSE, turn)
		kit.box(at + Vector3(0.0, 0.019, 0.0), Vector3(0.07, 0.004, 0.24), RING_LIGHT, turn)
	return kit.commit()
