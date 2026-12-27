class_name LuggageModels
extends RefCounted
## Meshes of what the bugs carry (LuggageCatalog) and of the hand that flicks them. The things are
## as big as the bug under them: a biscuit on legs is easy to spot. The origin is the back of the
## bug.

const DOUGH: Color = Color("a88350")
const RUBBER: Color = Color("8a2a26")
const PAPER: Color = Color("bdb394")
const JAM: Color = Color("3b2350")
const BRASS: Color = Color("b08d45")
const WOOD: Color = Color("a9855a")
const CAP: Color = Color("c3c9cf")

static var _meshes: Dictionary[int, ArrayMesh] = {}


static func mesh(item: int) -> ArrayMesh:
	if _meshes.has(item):
		return _meshes[item]
	var kit: MeshKit = MeshKit.new()
	match item:
		LuggageCatalog.Item.BISCUIT:
			_biscuit(kit)
		LuggageCatalog.Item.BALLOON:
			_balloon(kit)
		LuggageCatalog.Item.FIRECRACKER:
			_firecracker(kit)
		LuggageCatalog.Item.JAM:
			_jam(kit)
		LuggageCatalog.Item.BRICK, LuggageCatalog.Item.MOVED_BRICK:
			_brick(kit)
		LuggageCatalog.Item.STUD:
			_stud(kit)
		LuggageCatalog.Item.CAP:
			_cap(kit)
		_:
			_music_box(kit)
	_meshes[item] = kit.commit()
	return _meshes[item]


## A ship's biscuit with a pricked pattern, carried flat like a plate.
static func _biscuit(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.STONE)
	kit.cylinder(Vector3(0.0, 0.07, 0.0), 0.3, 0.11, DOUGH, 18, 0.28)
	for index: int in 16:
		var angle: float = TAU * float(index) / 16.0
		var at: Vector3 = Vector3(cos(angle) * 0.29, 0.06, sin(angle) * 0.29)
		kit.ball(at, Vector3(0.05, 0.05, 0.05), DOUGH.darkened(0.15), 6, 4)
	for hole: int in 9:
		var at: Vector3 = Vector3(float(hole % 3) - 1.0, 0.0, float(hole / 3) - 1.0) * 0.12
		kit.cylinder(at + Vector3(0.0, 0.126, 0.0), 0.02, 0.006, DOUGH.darkened(0.6), 6)


## The balloon hangs over the bug: the string goes up from its back. The rubber is old and dull.
static func _balloon(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	kit.rod(Vector3.ZERO, Vector3(0.0, 0.6, 0.0), 0.012, 0.012, PAPER, 5)
	kit.finish(MeshKit.Finish.WAX)
	kit.cylinder(Vector3(0.0, 0.6, 0.0), 0.06, 0.06, RUBBER.darkened(0.3), 9, 0.02)
	var skin: Array[Vector2] = [
		Vector2(0.03, 0.0),
		Vector2(0.14, 0.12),
		Vector2(0.27, 0.32),
		Vector2(0.3, 0.5),
		Vector2(0.22, 0.68),
		Vector2(0.0, 0.76)
	]
	kit.turned(Vector3(0.0, 0.6, 0.0), skin, RUBBER, 16)


## A paper cracker lying across the back, with a fuse that glows.
static func _firecracker(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	kit.rod(Vector3(-0.25, 0.13, 0.0), Vector3(0.25, 0.13, 0.0), 0.12, 0.12, RUBBER, 14)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.15, 0.13, 0.0),
			Vector3(side * 0.21, 0.13, 0.0),
			0.126,
			0.126,
			PAPER,
			14
		)
	kit.rod(Vector3(0.25, 0.13, 0.0), Vector3(0.38, 0.27, 0.0), 0.018, 0.014, GameColors.INK, 5)
	kit.finish(MeshKit.Finish.LAMP)
	kit.ball(Vector3(0.38, 0.28, 0.0), Vector3.ONE * 0.05, Color("ff9a4a"), 7, 5)


## A jar with a paper label and a cloth over the lid, tied with string.
static func _jam(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.WAX)
	kit.cylinder(Vector3(0.0, 0.17, 0.0), 0.19, 0.32, JAM, 16)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(Vector3(0.0, 0.16, 0.0), 0.194, 0.13, PAPER, 16)
	kit.cylinder(Vector3(0.0, 0.33, 0.0), 0.25, 0.1, Color("5a6f74"), 14, 0.19)
	kit.cylinder(Vector3(0.0, 0.385, 0.0), 0.19, 0.03, Color("5a6f74"), 14, 0.16)
	kit.cylinder(Vector3(0.0, 0.33, 0.0), 0.225, 0.025, PAPER.darkened(0.2), 14)


## A small brick with its studs: the player's own.
static func _brick(kit: MeshKit) -> void:
	var color: Color = GameColors.BRICKS[1]
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.bevel_box(Vector3(0.0, 0.13, 0.0), Vector3(0.56, 0.24, 0.34), 0.02, color)
	for x: float in [-0.14, 0.14]:
		kit.cylinder(Vector3(x, 0.28, 0.0), 0.085, 0.07, color, 12)


## The stud a thief pulled out of a brick: a brass cap on its peg.
static func _stud(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.BRASS)
	kit.cylinder(Vector3(0.0, 0.16, 0.0), 0.15, 0.12, Color("c9a24a"), 16, 0.13)
	kit.cylinder(Vector3(0.0, 0.06, 0.0), 0.07, 0.12, Color("8a6a30"), 12)


## A bottle cap over the back like a shield: a bright tin roof with a crimped edge.
static func _cap(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.STEEL)
	kit.cylinder(Vector3(0.0, 0.17, 0.0), 0.36, 0.13, CAP, 21, 0.3)
	kit.cylinder(Vector3(0.0, 0.245, 0.0), 0.3, 0.03, CAP.lightened(0.15), 21, 0.27)
	for index: int in 21:
		var angle: float = TAU * float(index) / 21.0
		var out: Vector3 = Vector3(cos(angle), 0.0, sin(angle))
		kit.rod(out * 0.375 + Vector3.UP * 0.1, out * 0.31 + Vector3.UP * 0.22, 0.03, 0.018, CAP, 5)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.cylinder(Vector3(0.0, 0.262, 0.0), 0.2, 0.012, RUBBER, 18)


## An open musical movement on a wooden box: a barrel with pins, a steel comb and a crank.
static func _music_box(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.bevel_box(Vector3(0.0, 0.12, 0.0), Vector3(0.46, 0.22, 0.36), 0.02, Color("5a3a26"))
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(Vector3(-0.17, 0.32, -0.03), Vector3(0.17, 0.32, -0.03), 0.09, 0.09, BRASS, 14)
	for pin: int in 14:
		var a: float = float(pin) * 2.4
		var root: Vector3 = Vector3(-0.15 + 0.023 * float(pin), 0.32, -0.03)
		var out: Vector3 = Vector3(0.0, sin(a), cos(a))
		kit.rod(root + out * 0.08, root + out * 0.115, 0.01, 0.006, BRASS.lightened(0.2), 4)
	kit.rod(Vector3(0.17, 0.32, -0.03), Vector3(0.32, 0.32, -0.03), 0.018, 0.018, BRASS, 6)
	kit.rod(Vector3(0.32, 0.32, -0.03), Vector3(0.32, 0.46, -0.03), 0.018, 0.018, BRASS, 6)
	kit.rod(Vector3(0.32, 0.46, -0.03), Vector3(0.42, 0.46, -0.03), 0.03, 0.03, WOOD, 7)
	kit.finish(MeshKit.Finish.STEEL)
	for tooth: int in 7:
		kit.box(
			Vector3(-0.13 + 0.043 * float(tooth), 0.28, 0.1),
			Vector3(0.03, 0.02, 0.12),
			Color("8f959c")
		)


## A draughtsman's wooden hand with brass joints, its first finger stretched out to +Z, the others
## rolled in. The origin is the tip of the finger.
static func hand() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	_finger(
		kit,
		[
			Vector3(0.0, 0.0, -0.02),
			Vector3(0.0, 0.03, -0.2),
			Vector3(0.0, 0.05, -0.38),
			Vector3(-0.01, 0.02, -0.56)
		],
		0.062
	)
	for finger: int in 3:
		var x: float = -0.13 - 0.115 * float(finger)
		_finger(
			kit,
			[
				Vector3(x, -0.17, -0.5),
				Vector3(x, -0.13, -0.36),
				Vector3(x, 0.02, -0.38),
				Vector3(x, 0.03, -0.56)
			],
			0.056
		)
	_finger(
		kit,
		[Vector3(0.05, -0.15, -0.38), Vector3(0.1, -0.12, -0.52), Vector3(0.06, -0.06, -0.72)],
		0.06
	)
	kit.finish(MeshKit.Finish.WOOD)
	kit.bevel_box(Vector3(-0.12, 0.0, -0.74), Vector3(0.42, 0.16, 0.4), 0.06, WOOD)
	kit.finish(MeshKit.Finish.BRASS)
	kit.ball(Vector3(-0.12, 0.0, -0.99), Vector3.ONE * 0.085, BRASS, 10, 7)
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(
		Vector3(-0.12, 0.0, -1.02), Vector3(-0.12, 0.0, -1.24), 0.12, 0.15, WOOD.darkened(0.12), 14
	)
	return kit.commit()


## Wooden bones with a brass ball in every joint. points: from the tip to the palm.
static func _finger(kit: MeshKit, points: Array[Vector3], wide: float) -> void:
	for bone: int in points.size() - 1:
		kit.finish(MeshKit.Finish.WOOD)
		kit.rod(points[bone], points[bone + 1], wide * (0.88 + 0.08 * float(bone)), wide, WOOD, 10)
		kit.finish(MeshKit.Finish.BRASS)
		kit.ball(points[bone + 1], Vector3.ONE * wide * 0.92, BRASS, 8, 6)
	kit.finish(MeshKit.Finish.WOOD)
	kit.ball(points[0], Vector3.ONE * wide * 0.9, WOOD, 9, 6)
