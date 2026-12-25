class_name Chalk
extends RefCounted
## Dashes of chalk around cells of the rug: the place a brick came from, the one the ball rolls to
## and the brick the woodworm has chosen.

const HIGH: float = 0.035
const WIDE: float = 0.07


## Around all cells together, not between them. out: how far beside their edge.
static func outline(kit: MeshKit, cells: Array[Vector2i], color: Color, out: float = 0.0) -> void:
	kit.finish(MeshKit.Finish.STONE)
	for cell: Vector2i in cells:
		var middle: Vector3 = RoomSpace.cell_center(cell, HIGH)
		for way: Vector2i in TdGrid.NEIGHBOURS:
			if cells.has(cell + way):
				continue
			var side: Vector3 = Vector3(float(way.x), 0.0, float(way.y)) * (0.5 + out)
			var along: Vector3 = Vector3(absf(float(way.y)), 0.0, absf(float(way.x)))
			for dash: float in [-0.25, 0.25]:
				var size: Vector3 = Vector3(WIDE, 0.02, WIDE) + along * 0.24
				kit.box(middle + side + along * dash, size, color)


## A cross over the middle of all cells: something will stand here.
static func cross(kit: MeshKit, cells: Array[Vector2i], color: Color) -> void:
	kit.finish(MeshKit.Finish.STONE)
	var middle: Vector3 = Vector3.ZERO
	for cell: Vector2i in cells:
		middle += RoomSpace.cell_center(cell, HIGH) / float(cells.size())
	var long: float = 0.62 * sqrt(float(cells.size()))
	for turn: float in [PI * 0.25 + 0.06, -PI * 0.25]:
		var basis: Basis = Basis(Vector3.UP, turn)
		for piece: int in 3:
			var along: Vector3 = basis * Vector3((float(piece) - 1.0) * long / 3.0, 0.0, 0.0)
			kit.box(middle + along, Vector3(long / 3.0 - 0.05, 0.02, WIDE * 1.5), color, basis)


static func mesh(cells: Array[Vector2i], color: Color, out: float = 0.0) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	outline(kit, cells, color, out)
	return kit.commit()
