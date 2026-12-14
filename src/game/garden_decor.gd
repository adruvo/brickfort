class_name GardenDecor
extends RefCounted
## Builds the garden around the sandbox: the fence with two gaps the bugs come through,
## flower beds, a watering can and things left on the lawn. The toy box itself stands on the
## wagon, see WagonLayer.

const HALF: Vector2 = RoomDecor.RUG_HALF
const FRAME: Color = Color("c98a4b")
const FENCE: Color = Color("f4ead6")
const LEAF: Color = Color("3f8f4a")
const EARTH: Color = Color("6b4a35")
const CAN: Color = Color("4aa6c9")
const PETALS: Array[Color] = [
	Color("ff6b8a"), Color("ffd23e"), Color("b06be0"), Color("ff8a3c"), Color("ffffff")
]
## Turns a four sided cone so that it sits flat on a plank.
const _POINT: Basis = Basis(Vector3(0.7071, 0, -0.1), Vector3(0, 1, 0), Vector3(0.7071, 0, 0.1))


static func build(parent: Node3D) -> void:
	RoomDecor.add_plane(parent, Vector2(90.0, 90.0), 0.0, GameMaterials.lawn())
	RoomDecor.add_plane(parent, HALF * 2.0, 0.006, GameMaterials.sand())
	RoomDecor.add(parent, _frame(), GameMaterials.matte())
	# The fence and the beds cast no shadow: it would lie as a dark band over the sand.
	for mesh: Mesh in [_fence(), _beds()]:
		var big: MeshInstance3D = RoomDecor.add(parent, mesh, GameMaterials.matte())
		big.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RoomDecor.add(parent, _things(), GameMaterials.plastic())
	var dark: MeshInstance3D = RoomDecor.add(parent, _darkness(), RoomDecor.dark_material())
	dark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _holes() -> Array[float]:
	var result: Array[float] = []
	for entry: Vector2i in RoomCatalog.entries(RoomCatalog.Room.GARDEN):
		result.append(RoomSpace.cell_center(entry).x)
	return result


## Planks around the sand, open where the bugs come in.
static func _frame() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var high: Vector3 = Vector3(0.0, 0.1, 0.0)
	for side: float in [-1.0, 1.0]:
		kit.bevel_box(
			high + Vector3(side * (HALF.x + 0.14), 0.0, 0.0),
			Vector3(0.34, 0.22, HALF.y * 2.0 + 0.6),
			0.05,
			FRAME
		)
	kit.bevel_box(
		high + Vector3(0.0, 0.0, HALF.y + 0.14), Vector3(HALF.x * 2.0, 0.22, 0.34), 0.05, FRAME
	)
	var from: float = -HALF.x
	for hole: float in _holes() + [HALF.x + 0.62]:
		var to: float = hole - 0.62
		kit.bevel_box(
			high + Vector3((from + to) * 0.5, 0.0, -HALF.y - 0.14),
			Vector3(to - from, 0.22, 0.34),
			0.05,
			FRAME
		)
		from = hole + 0.62
	return kit.commit()


static func _fence() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var back: float = -HALF.y - 1.5
	var left: float = -HALF.x - 2.3
	var holes: Array[float] = _holes()
	for plank: int in 34:
		var x: float = left + 0.3 + float(plank) * 0.68
		var low: float = 0.0
		for hole: float in holes:
			# The planks over a gap are broken off below.
			if absf(x - hole) < 0.62:
				low = 0.95
		_plank(kit, Vector3(x, low, back), 2.3 - low + 0.08 * sin(float(plank) * 2.1), 0.0)
	for plank: int in 34:
		var z: float = back + 0.4 + float(plank) * 0.68
		_plank(kit, Vector3(left, 0.0, z), 2.2 + 0.08 * sin(float(plank) * 1.7), PI * 0.5)
	for rail: float in [0.75, 1.65]:
		if rail > 1.0:
			kit.box(Vector3(3.0, rail, back - 0.1), Vector3(24.0, 0.16, 0.08), FENCE.darkened(0.2))
		kit.box(Vector3(left - 0.1, rail, 2.0), Vector3(0.08, 0.16, 24.0), FENCE.darkened(0.2))
	return kit.commit()


static func _plank(kit: MeshKit, at: Vector3, high: float, turn: float) -> void:
	var way: Basis = Basis(Vector3.UP, turn)
	var tone: Color = FENCE.darkened(0.04 * absf(sin(at.x * 3.1 + at.z * 2.3)))
	kit.box(at + Vector3(0.0, high * 0.5, 0.0), Vector3(0.56, high, 0.09), tone, way)
	kit.cylinder(at + Vector3(0.0, high + 0.13, 0.0), 0.39, 0.26, tone, 4, 0.0, way * _POINT)


## The gaps in the fence.
static func _darkness() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	for hole: float in _holes():
		kit.box(Vector3(hole, 0.5, -HALF.y - 1.62), Vector3(1.5, 1.0, 0.1), Color.WHITE)
	return kit.commit()


## Flowers along the fence, with room for the gaps.
static func _beds() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var left: float = -HALF.x - 1.5
	var back: float = -HALF.y - 0.9
	kit.box(Vector3(left, 0.05, 1.0), Vector3(1.0, 0.1, 17.0), EARTH)
	for plant: int in 17:
		var z: float = -7.0 + float(plant) * 1.0
		var at: Vector3 = Vector3(left + 0.22 * sin(float(plant) * 2.7), 0.0, z)
		_flower(kit, at, 0.7 + 0.35 * absf(sin(float(plant) * 1.3)), PETALS[plant % 5])
	var holes: Array[float] = _holes()
	for plant: int in 16:
		var x: float = -HALF.x + 0.4 + float(plant) * 0.86
		var near: bool = false
		for hole: float in holes:
			near = near or absf(x - hole) < 1.1
		if not near:
			_flower(
				kit, Vector3(x, 0.0, back), 0.6 + 0.2 * sin(float(plant)), PETALS[(plant * 2) % 5]
			)
	return kit.commit()


static func _flower(kit: MeshKit, at: Vector3, high: float, color: Color) -> void:
	kit.cylinder(at + Vector3(0.0, high * 0.5, 0.0), 0.035, high, LEAF, 6)
	for leaf: float in [-1.0, 1.0]:
		kit.ball(
			at + Vector3(leaf * 0.16, high * 0.35, 0.0),
			Vector3(0.18, 0.05, 0.09),
			LEAF.lightened(0.1),
			8,
			4,
			Basis(Vector3.BACK, leaf * 0.5)
		)
	var tilt: Basis = Basis(Vector3.RIGHT, 0.5) * Basis(Vector3.BACK, -0.4)
	var head: Vector3 = at + Vector3(0.0, high, 0.0)
	for petal: int in 6:
		var angle: float = TAU * float(petal) / 6.0
		kit.ball(
			head + tilt * Vector3(cos(angle) * 0.17, 0.0, sin(angle) * 0.17),
			Vector3(0.11, 0.05, 0.11),
			color,
			8,
			4,
			tilt
		)
	kit.ball(head + tilt * Vector3(0.0, 0.04, 0.0), Vector3.ONE * 0.1, Color("ffc61a"), 8, 5)


## On the lawn: the watering can, a bucket with a spade, a ball and sand moulds.
static func _things() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var can: Vector3 = Vector3(8.6, 0.0, -5.0)
	kit.cylinder(can + Vector3(0.0, 0.6, 0.0), 0.7, 1.2, CAN, 18, 0.6)
	var spout: Basis = Basis(Vector3.RIGHT, 0.9)
	kit.cylinder(can + Vector3(0.0, 0.95, 1.0), 0.16, 1.5, CAN.darkened(0.1), 10, 0.11, spout)
	kit.cylinder(can + spout * Vector3(0.0, 0.8, 0.0) + Vector3(0.0, 0.95, 1.0), 0.3, 0.16, CAN, 14)
	for piece: int in 9:
		var angle: float = PI * float(piece) / 8.0
		kit.ball(
			can + Vector3(0.0, 1.2 + sin(angle) * 0.5, -cos(angle) * 0.5),
			Vector3.ONE * 0.09,
			CAN.lightened(0.2),
			8,
			5
		)
	var bucket: Vector3 = Vector3(8.2, 0.0, 1.2)
	kit.cylinder(bucket + Vector3(0.0, 0.42, 0.0), 0.42, 0.84, Color("e5383b"), 16, 0.56)
	kit.ball(bucket + Vector3(0.0, 0.82, 0.0), Vector3(0.52, 0.22, 0.52), Color("d8b87c"), 14, 7)
	var dig: Basis = Basis(Vector3.BACK, -0.35)
	kit.cylinder(bucket + Vector3(0.28, 1.35, 0.0), 0.06, 1.0, Color("ffc61a"), 8, -1.0, dig)
	kit.box(bucket + Vector3(0.46, 1.85, 0.0), Vector3(0.4, 0.1, 0.1), Color("ffc61a"), dig)
	for mould: int in 3:
		var at: Vector3 = Vector3(
			7.7 + 0.6 * sin(float(mould) * 2.0), 0.0, 3.6 + float(mould) * 1.15
		)
		kit.cylinder(at + Vector3(0.0, 0.15, 0.0), 0.42, 0.3, GameColors.brick(mould + 2), 5, 0.3)
		kit.ball(at + Vector3(0.0, 0.3, 0.0), Vector3(0.16, 0.1, 0.16), Color.WHITE, 8, 4)
	kit.ball(Vector3(8.5, 0.6, 7.8), Vector3.ONE * 0.6, Color.WHITE, 16, 9)
	for patch: int in 5:
		var angle: float = TAU * float(patch) / 5.0
		kit.ball(
			Vector3(8.5 + cos(angle) * 0.42, 0.85, 7.8 + sin(angle) * 0.42),
			Vector3(0.2, 0.2, 0.2),
			GameColors.brick(patch),
			8,
			5
		)
	# Stepping stones and a forgotten brick below the sandbox.
	for stone: int in 5:
		kit.cylinder(
			Vector3(-4.5 + float(stone) * 2.1, 0.03, 10.1 + 0.3 * sin(float(stone) * 2.0)),
			0.62,
			0.08,
			Color("85827c"),
			9,
			0.56
		)
	return kit.commit()
