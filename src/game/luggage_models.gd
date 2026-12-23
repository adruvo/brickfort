class_name LuggageModels
extends RefCounted
## Meshes of what the bugs carry (LuggageCatalog) and of the hand that flicks them. The things are
## as big as the bug under them: a biscuit on legs is the joke. The origin is the back of the bug.

const DOUGH: Color = Color("e2a552")
const CHOCOLATE: Color = Color("6b3a1e")
const RUBBER: Color = Color("ff4f5e")
const PAPER: Color = Color("fff3dc")
const JAM: Color = Color("d8234f")
const GLOVE: Color = Color("fffaf0")
const CUFF: Color = Color("2f7fe6")
const NOTES: Color = Color("7a56d8")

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
		LuggageCatalog.Item.BRICK:
			_brick(kit)
		_:
			_music_box(kit)
	_meshes[item] = kit.commit()
	return _meshes[item]


## A round biscuit with a wavy edge and chocolate drops, carried flat like a plate.
static func _biscuit(kit: MeshKit) -> void:
	kit.cylinder(Vector3(0.0, 0.07, 0.0), 0.3, 0.12, DOUGH, 14, 0.27)
	for index: int in 12:
		var angle: float = TAU * float(index) / 12.0
		var at: Vector3 = Vector3(cos(angle) * 0.29, 0.06, sin(angle) * 0.29)
		kit.ball(at, Vector3(0.06, 0.055, 0.06), DOUGH.darkened(0.08), 6, 4)
	for spot: Vector2 in [
		Vector2(0.0, 0.02),
		Vector2(0.15, 0.08),
		Vector2(-0.14, 0.1),
		Vector2(0.05, -0.16),
		Vector2(-0.15, -0.09),
		Vector2(0.17, -0.09)
	]:
		kit.ball(Vector3(spot.x, 0.135, spot.y), Vector3(0.045, 0.03, 0.045), CHOCOLATE, 6, 4)


## The balloon hangs over the bug: the string goes up from its back.
static func _balloon(kit: MeshKit) -> void:
	kit.cylinder(Vector3(0.0, 0.3, 0.0), 0.012, 0.6, PAPER, 5)
	kit.cylinder(Vector3(0.0, 0.62, 0.0), 0.05, 0.06, RUBBER.darkened(0.15), 8, 0.0)
	kit.ball(Vector3(0.0, 0.95, 0.0), Vector3(0.3, 0.35, 0.3), RUBBER, 14, 10)
	kit.ball(Vector3(0.1, 1.1, 0.16), Vector3(0.06, 0.09, 0.05), Color("ffc4c9"), 8, 5)


## A red tube lying across the back, with paper ends and a fuse that glows.
static func _firecracker(kit: MeshKit) -> void:
	var lying: Basis = Basis(Vector3.BACK, PI * 0.5)
	kit.cylinder(Vector3(0.0, 0.13, 0.0), 0.12, 0.5, Color("e5383b"), 12, -1.0, lying)
	for side: float in [-1.0, 1.0]:
		kit.cylinder(Vector3(side * 0.17, 0.13, 0.0), 0.126, 0.07, PAPER, 12, -1.0, lying)
	var fuse: Basis = Basis(Vector3.BACK, -0.7)
	kit.cylinder(Vector3(0.31, 0.2, 0.0), 0.018, 0.18, CHOCOLATE, 5, -1.0, fuse)
	kit.finish(MeshKit.Finish.LAMP)
	kit.ball(Vector3(0.38, 0.28, 0.0), Vector3.ONE * 0.05, Color("ffd23e"), 6, 5)
	kit.finish(MeshKit.Finish.PLASTIC)


static func _jam(kit: MeshKit) -> void:
	kit.cylinder(Vector3(0.0, 0.17, 0.0), 0.19, 0.32, JAM, 12)
	kit.cylinder(Vector3(0.0, 0.17, 0.0), 0.194, 0.15, PAPER, 12)
	kit.ball(Vector3(0.0, 0.17, 0.17), Vector3(0.06, 0.06, 0.04), JAM, 7, 5)
	kit.cylinder(Vector3(0.0, 0.36, 0.0), 0.2, 0.07, Color("53b8d8"), 12, 0.18)


## A small brick with its studs: the player's own.
static func _brick(kit: MeshKit) -> void:
	var color: Color = GameColors.BRICKS[1]
	kit.bevel_box(Vector3(0.0, 0.13, 0.0), Vector3(0.56, 0.24, 0.34), 0.03, color)
	for x: float in [-0.14, 0.14]:
		kit.cylinder(Vector3(x, 0.28, 0.0), 0.085, 0.07, color.lightened(0.08), 10)


## A box with a crank and a dancer on top.
static func _music_box(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.bevel_box(Vector3(0.0, 0.13, 0.0), Vector3(0.4, 0.24, 0.34), 0.03, NOTES)
	kit.finish(MeshKit.Finish.TIN)
	kit.box(Vector3(0.0, 0.13, 0.172), Vector3(0.3, 0.05, 0.01), GameColors.GOLD)
	kit.cylinder(
		Vector3(0.25, 0.14, 0.0),
		0.015,
		0.12,
		GameColors.GOLD,
		5,
		-1.0,
		Basis(Vector3.BACK, PI * 0.5)
	)
	kit.cylinder(Vector3(0.31, 0.2, 0.0), 0.02, 0.13, GameColors.GOLD, 5)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.cylinder(Vector3(0.0, 0.33, 0.0), 0.11, 0.17, Color("ff8fc0"), 10, 0.03)
	kit.ball(Vector3(0.0, 0.45, 0.0), Vector3.ONE * 0.055, GameColors.SKIN, 7, 5)


## A white glove, its first finger stretched out to +Z, the others rolled in. The origin is the tip
## of the finger.
static func hand() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.CLOTH)
	var along: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	kit.ball(Vector3(0.0, 0.0, -0.09), Vector3(0.095, 0.095, 0.1), GLOVE, 9, 6)
	kit.cylinder(Vector3(0.0, 0.0, -0.3), 0.095, 0.44, GLOVE, 10, -1.0, along)
	kit.ball(Vector3(-0.06, 0.02, -0.68), Vector3(0.25, 0.2, 0.27), GLOVE, 12, 8)
	for finger: int in 3:
		var x: float = -0.1 - 0.13 * float(finger)
		kit.ball(Vector3(x, -0.04, -0.46), Vector3(0.09, 0.11, 0.12), GLOVE.darkened(0.05), 8, 6)
	kit.ball(Vector3(0.02, -0.13, -0.45), Vector3(0.08, 0.08, 0.16), GLOVE.darkened(0.04), 8, 6)
	kit.cylinder(Vector3(-0.06, 0.02, -0.97), 0.2, 0.16, CUFF, 12, 0.24, along)
	kit.cylinder(Vector3(-0.06, 0.02, -1.06), 0.25, 0.06, PAPER, 12, -1.0, along)
	return kit.commit()
