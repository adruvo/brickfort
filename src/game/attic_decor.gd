class_name AtticDecor
extends RefCounted
## Builds the attic around the patchwork quilt: dusty boards, the hole in the gable under
## the round window, the trapdoor, boxes under the roof beams, and an old suitcase in the
## middle of the quilt as the toy box.

const HALF: Vector2 = RoomDecor.RUG_HALF
const BEAM: Color = Color("6e4a32")
const WALL: Color = Color("9a7458")
const CARD: Color = Color("c99b63")
const LEATHER: Color = Color("a4532f")
const BRASS: Color = Color("f0c24a")
## The round window in the gable.
const WINDOW_Y: float = 6.2
const WINDOW_R: float = 2.5
## The sun goes down behind the roofs of the town.
const SUNSET: Dictionary = {
	"high": Color("8a4f8f"),
	"low": Color("ffb469"),
	"cloud": Color("ff9d86"),
	"land": Color("5a3560"),
	"land_height": 0.3,
	"sun": Color("fff0b8"),
	"sun_at": Vector2(0.64, 0.5),
}


static func build(parent: Node3D) -> void:
	RoomDecor.add_plane(parent, Vector2(90.0, 90.0), 0.0, GameMaterials.attic_boards())
	RoomDecor.add_plane(parent, HALF * 2.0, 0.006, GameMaterials.quilt())
	# Furniture at the edges casts no shadow: it would lie as a dark band over the quilt.
	for mesh: Mesh in [_gable(), _eaves()]:
		var big: MeshInstance3D = RoomDecor.add(parent, mesh, GameMaterials.matte())
		big.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RoomDecor.add(parent, _suitcase(), GameMaterials.matte())
	RoomDecor.add(parent, _junk(), GameMaterials.matte())
	var dark: MeshInstance3D = RoomDecor.add(parent, _darkness(), RoomDecor.dark_material())
	var lights: MeshInstance3D = RoomDecor.add(parent, _lights(), _glowing())
	_windows(parent)
	for flat: MeshInstance3D in [dark, lights]:
		flat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The round window in the gable, and one under the roof that landscape sees behind the quilt.
static func _windows(parent: Node3D) -> void:
	var gable: WallKit = WallKit.create(false, Vector3(0.0, 0.0, -HALF.y - 1.0))
	var sky: ShaderMaterial = GameMaterials.special(GameMaterials.SKY, SUNSET)
	gable.porthole(parent, Vector3(0.0, WINDOW_Y, 0.0), WINDOW_R, BEAM, sky)
	gable.finish_into(parent)
	var roof: WallKit = WallKit.create(true, Vector3(-HALF.x - 3.2, 0.0, 0.0))
	sky = GameMaterials.special(GameMaterials.SKY, SUNSET)
	roof.porthole(parent, Vector3(-1.0, 4.6, 0.0), 2.0, BEAM, sky)
	roof.finish_into(parent)


static func _glowing() -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	return material


## The hole in the gable and the open trapdoor.
static func _darkness() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var front: float = -HALF.y - 1.0
	kit.box(Vector3(0.0, 0.5, front - 0.1), Vector3(1.9, 1.0, 0.3), Color.WHITE)
	kit.cylinder(
		Vector3(0.0, 1.0, front - 0.1), 0.95, 0.3, Color.WHITE, 20, -1.0, ToyModels.FORWARD
	)
	kit.box(Vector3(0.0, 0.012, HALF.y + 1.15), Vector3(2.6, 0.02, 1.7), Color.WHITE)
	return kit.commit()


## The bulbs on the string.
static func _lights() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var front: float = -HALF.y - 1.0
	for bulb: int in 15:
		var t: float = float(bulb) / 14.0
		var sag: float = 0.55 * absf(sin(t * PI * 3.0))
		var color: Color = [Color("ffd98a"), Color("ff9d6b"), Color("9fe0d0")][bulb % 3]
		kit.ball(
			Vector3(lerpf(-11.0, 11.0, t), 2.75 - sag, front + 0.5), Vector3.ONE * 0.15, color, 8, 5
		)
		kit.ball(
			Vector3(-HALF.x - 2.0, 2.9 - sag, lerpf(-7.0, 11.0, t)), Vector3.ONE * 0.15, color, 8, 5
		)
	return kit.commit()


static func _gable() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var front: float = -HALF.y - 1.0
	for board: int in 24:
		var y: float = 0.28 + float(board % 8) * 0.56
		var tone: Color = WALL.darkened(0.05 * float(board % 3))
		if y < 2.0:
			# Boards end at the hole.
			kit.box(Vector3(-8.0, y, front - 0.3), Vector3(14.1, 0.53, 0.2), tone)
			kit.box(Vector3(8.0, y, front - 0.3), Vector3(14.1, 0.53, 0.2), tone)
		else:
			kit.box(Vector3(0.0, y, front - 0.3), Vector3(30.0, 0.53, 0.2), tone)
	# Splintered edge of the hole.
	for splinter: int in 9:
		var angle: float = PI * float(splinter) / 8.0
		var at: Vector3 = Vector3(cos(angle) * 1.0, 1.0 + sin(angle) * 1.0, front - 0.1)
		kit.box(
			at,
			Vector3(0.22, 0.5 + 0.2 * float(splinter % 2), 0.16),
			WALL.lightened(0.18),
			Basis(Vector3.BACK, angle - PI * 0.5 + 0.25 * sin(float(splinter) * 3.0))
		)
	for x: float in [-11.0, -5.2, 5.2, 11.0]:
		kit.box(Vector3(x, 2.2, front + 0.05), Vector3(0.5, 4.6, 0.5), BEAM)
	_carton(kit, Vector3(-3.4, 0.0, front + 0.35), Vector3(2.0, 1.2, 1.2), 0.1, Color("3f7fc0"))
	_carton(kit, Vector3(-3.2, 1.2, front + 0.3), Vector3(1.4, 0.8, 1.0), -0.2, Color("d9534f"))
	_carton(kit, Vector3(3.5, 0.0, front + 0.3), Vector3(1.9, 1.5, 1.2), -0.1, Color("3f9e5a"))
	_trunk(kit, Vector3(8.2, 0.0, front + 0.1), Vector3(3.6, 1.5, 1.6), Color("40617a"))
	_trunk(kit, Vector3(-8.2, 0.0, front + 0.1), Vector3(3.6, 1.4, 1.6), Color("7a4a6a"))
	return kit.commit()


## The low side under the roof: slanted beams and everything nobody needs any more.
static func _eaves() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var x: float = -HALF.x - 1.2
	for board: int in 11:
		var tone: Color = WALL.darkened(0.12 + 0.05 * float(board % 3))
		var out: float = float(board) * 0.46
		kit.box(
			Vector3(x - 2.9 + out * 0.16, 0.3 + out, 0.0),
			Vector3(0.2, 0.5, 44.0),
			tone,
			Basis(Vector3.BACK, -0.2)
		)
	for beam: int in 6:
		var z: float = -8.0 + float(beam) * 4.4
		kit.box(
			Vector3(x - 2.0, 2.2, z), Vector3(0.45, 5.4, 0.45), BEAM, Basis(Vector3.BACK, -0.24)
		)
	_carton(kit, Vector3(x - 0.9, 0.0, -5.8), Vector3(1.8, 1.7, 2.4), 0.06, Color("f0c24a"))
	_carton(kit, Vector3(x - 1.0, 1.7, -5.9), Vector3(1.5, 0.9, 1.7), -0.15, Color("3f7fc0"))
	_trunk(kit, Vector3(x - 1.0, 0.0, -1.6), Vector3(1.8, 1.5, 3.4), Color("8c3b3b"))
	# Books on the trunk.
	for book: int in 4:
		var tone: Color = [Color("3f9e5a"), Color("d9534f"), Color("f0c24a"), Color("3f7fc0")][book]
		kit.box(
			Vector3(x - 1.0, 1.72 + float(book) * 0.2, -2.2),
			Vector3(1.1 - float(book) * 0.08, 0.19, 1.5),
			tone,
			Basis(Vector3.UP, 0.2 * sin(float(book) * 2.0))
		)
	_horse(kit, Vector3(x - 0.5, 0.0, 3.4))
	_carton(kit, Vector3(x - 1.1, 0.0, 7.4), Vector3(1.8, 1.3, 2.2), -0.08, Color("d9534f"))
	# An old globe on the carton.
	kit.cylinder(Vector3(x - 1.1, 1.45, 7.4), 0.4, 0.16, BEAM, 14, 0.28)
	kit.ball(Vector3(x - 1.1, 2.2, 7.4), Vector3.ONE * 0.62, Color("5aa7c4"), 16, 10)
	kit.ball(Vector3(x - 0.86, 2.4, 7.2), Vector3(0.44, 0.4, 0.4), Color("8fb85a"), 10, 6)
	kit.ball(Vector3(x - 0.9, 1.98, 7.75), Vector3(0.36, 0.34, 0.34), Color("8fb85a"), 10, 6)
	_carton(kit, Vector3(x - 1.0, 0.0, 10.8), Vector3(1.9, 1.8, 2.4), 0.1, Color("3f9e5a"))
	return kit.commit()


static func _carton(kit: MeshKit, at: Vector3, size: Vector3, turn: float, tape: Color) -> void:
	var way: Basis = Basis(Vector3.UP, turn)
	var mid: Vector3 = at + Vector3(0.0, size.y * 0.5, 0.0)
	kit.box(mid, size, CARD, way)
	kit.box(mid, Vector3(size.x * 0.22, size.y + 0.02, size.z + 0.02), CARD.darkened(0.16), way)
	kit.box(
		mid + way * Vector3(size.x * 0.28, -size.y * 0.1, 0.0),
		Vector3(size.x * 0.3, size.y * 0.36, size.z + 0.03),
		tape,
		way
	)
	kit.box(
		mid + way * Vector3(0.0, -size.y * 0.1, size.z * 0.22),
		Vector3(size.x + 0.03, size.y * 0.36, size.z * 0.3),
		tape,
		way
	)


static func _trunk(kit: MeshKit, at: Vector3, size: Vector3, color: Color) -> void:
	var mid: Vector3 = at + Vector3(0.0, size.y * 0.5, 0.0)
	kit.bevel_box(mid, size, 0.16, color)
	var long_x: bool = size.x > size.z
	for part: float in [-0.3, 0.3]:
		var band: Vector3 = Vector3(0.2, size.y + 0.04, size.z + 0.04)
		var off: Vector3 = Vector3(size.x * part, 0.0, 0.0)
		if not long_x:
			band = Vector3(size.x + 0.04, size.y + 0.04, 0.2)
			off = Vector3(0.0, 0.0, size.z * part)
		kit.box(mid + off, band, BRASS.darkened(0.15))
	var lock: Vector3 = Vector3(0.0, size.y * 0.1, size.z * 0.5 + 0.04)
	if not long_x:
		lock = Vector3(size.x * 0.5 + 0.04, size.y * 0.1, 0.0)
	kit.box(mid + lock, Vector3(0.34, 0.34, 0.34) * 0.8, BRASS)


static func _horse(kit: MeshKit, at: Vector3) -> void:
	var coat: Color = Color("e8dcc6")
	var red: Color = Color("c9443c")
	for side: float in [-0.35, 0.35]:
		for piece: int in 7:
			var t: float = float(piece) / 6.0 * 2.0 - 1.0
			kit.box(
				at + Vector3(side, 0.08 + t * t * 0.3, t * 1.15),
				Vector3(0.12, 0.12, 0.42),
				red,
				Basis(Vector3.RIGHT, -t * 0.5)
			)
		for leg: float in [-0.5, 0.5]:
			kit.cylinder(at + Vector3(side * 0.85, 0.55, leg), 0.1, 0.9, coat, 8)
	kit.ball(at + Vector3(0.0, 1.2, 0.0), Vector3(0.42, 0.42, 0.8), coat, 14, 8)
	var neck: Basis = Basis(Vector3.RIGHT, 0.6)
	kit.cylinder(at + Vector3(0.0, 1.65, 0.7), 0.3, 0.95, coat, 10, 0.2, neck)
	kit.ball(at + Vector3(0.0, 2.1, 1.1), Vector3(0.22, 0.24, 0.42), coat, 10, 6, neck)
	for tuft: int in 5:
		kit.ball(
			at + Vector3(0.0, 1.55 + float(tuft) * 0.16, 0.42 + float(tuft) * 0.12),
			Vector3(0.1, 0.17, 0.14),
			red,
			8,
			5
		)
	kit.ball(at + Vector3(0.0, 1.2, -0.95), Vector3(0.12, 0.4, 0.16), red, 8, 5)
	kit.bevel_box(at + Vector3(0.0, 1.62, 0.0), Vector3(0.7, 0.16, 0.6), 0.06, red)


## The toy box of this room stands in the middle: a small open suitcase, as big as its cell.
static func _suitcase() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var center: Vector3 = RoomSpace.cell_center(RoomCatalog.goal(RoomCatalog.Room.ATTIC))
	var wide: float = 0.94
	var high: float = 0.34
	kit.box(center + Vector3(0.0, 0.03, 0.0), Vector3(wide, 0.06, wide), LEATHER.darkened(0.4))
	for side: float in [-1.0, 1.0]:
		var edge: float = side * wide * 0.5
		kit.box(center + Vector3(edge, high * 0.5, 0.0), Vector3(0.09, high, wide), LEATHER)
		kit.box(center + Vector3(0.0, high * 0.5, edge), Vector3(wide, high, 0.09), LEATHER)
		for other: float in [-1.0, 1.0]:
			kit.box(
				center + Vector3(edge, high * 0.5, other * wide * 0.5),
				Vector3(0.17, high + 0.06, 0.17),
				BRASS
			)
	# The lid leans back on the side away from both cameras.
	var lean: Basis = Basis(Vector3.UP, -PI * 0.25) * Basis(Vector3.RIGHT, -0.5)
	var hinge: Vector3 = center + Vector3(-0.38, high + 0.3, -0.38)
	kit.box(hinge, Vector3(0.95, 0.72, 0.1), LEATHER.lightened(0.08), lean)
	kit.box(hinge + lean * Vector3(0.0, 0.0, 0.06), Vector3(0.8, 0.56, 0.02), Color("e9c9a0"), lean)
	kit.cylinder(
		hinge + lean * Vector3(0.0, 0.0, 0.09), 0.2, 0.03, BRASS, 5, -1.0, lean * ToyModels.FORWARD
	)
	kit.ball(center + Vector3(-0.16, 0.36, 0.14), Vector3.ONE * 0.21, Color("2f7fe6"), 12, 7)
	kit.ball(center + Vector3(0.2, 0.36, -0.1), Vector3.ONE * 0.19, Color("ffc61a"), 12, 7)
	kit.box(
		center + Vector3(0.2, 0.36, 0.22),
		Vector3(0.24, 0.24, 0.24),
		Color("3dba5c"),
		Basis(Vector3.UP, 0.6)
	)
	kit.ball(center + Vector3(-0.18, 0.38, -0.18), Vector3.ONE * 0.17, Color("e5383b"), 10, 6)
	return kit.commit()


## The frame and the lid of the trapdoor and what lies around the quilt.
static func _junk() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var trap: Vector3 = Vector3(0.0, 0.05, HALF.y + 1.15)
	for side: float in [-1.0, 1.0]:
		kit.box(trap + Vector3(side * 1.4, 0.0, 0.0), Vector3(0.22, 0.12, 2.0), BEAM)
		kit.box(trap + Vector3(0.0, 0.0, side * 0.94), Vector3(3.0, 0.12, 0.2), BEAM)
		# The ladder looks out.
		kit.box(trap + Vector3(side * 0.5, 0.2, 0.5), Vector3(0.14, 0.7, 0.16), CARD)
	kit.box(trap + Vector3(0.0, 0.22, 0.5), Vector3(1.0, 0.12, 0.12), CARD)
	for board: int in 3:
		kit.box(
			trap + Vector3(2.8, 0.04, -0.5 + float(board) * 0.55),
			Vector3(2.3, 0.12, 0.5),
			WALL.lightened(0.05 * float(board))
		)
	kit.box(trap + Vector3(2.2, 0.12, 0.05), Vector3(0.2, 0.06, 1.6), BEAM)
	# Right of the quilt: a ball of wool, a chess pawn, marbles, a fan of cards, a key.
	kit.ball(Vector3(8.4, 0.62, -5.6), Vector3.ONE * 0.62, Color("d9534f"), 16, 9)
	for loop: int in 4:
		var spin: Basis = Basis(Vector3(1.0, 0.4 * float(loop), 0.6).normalized(), float(loop))
		kit.cylinder(Vector3(8.4, 0.62, -5.6), 0.645, 0.08, Color("f08a7a"), 18, -1.0, spin)
	for knot: int in 9:
		kit.ball(
			Vector3(7.7 - 0.14 * sin(float(knot)), 0.05, -5.0 + float(knot) * 0.26),
			Vector3(0.05, 0.05, 0.17),
			Color("d9534f"),
			6,
			4
		)
	for pawn: int in 2:
		var at: Vector3 = Vector3(8.0 + float(pawn) * 0.9, 0.0, -0.6 + float(pawn) * 0.7)
		var tone: Color = Color("f2e6cf") if pawn == 0 else Color("4a3340")
		kit.cylinder(at + Vector3(0.0, 0.1, 0.0), 0.34, 0.2, tone, 16)
		kit.cylinder(at + Vector3(0.0, 0.5, 0.0), 0.25, 0.65, tone, 14, 0.12)
		kit.ball(at + Vector3(0.0, 0.95, 0.0), Vector3.ONE * 0.23, tone, 12, 7)
	for card: int in 4:
		var turn: Basis = Basis(Vector3.UP, -0.5 + float(card) * 0.32)
		var at: Vector3 = (
			Vector3(8.3, 0.03 + float(card) * 0.015, 3.6) + turn * Vector3(0.0, 0.0, 0.5)
		)
		kit.box(at, Vector3(0.75, 0.02, 1.1), Color("f7f0e0"), turn)
		var pip: Color = Color("c9443c") if card % 2 == 0 else GameColors.INK
		kit.box(
			at + Vector3(0.0, 0.014, 0.0),
			Vector3(0.24, 0.01, 0.24),
			pip,
			turn * Basis(Vector3.UP, 0.78)
		)
	for marble: int in 5:
		kit.ball(
			Vector3(7.5 + sin(float(marble) * 2.4) * 0.5, 0.17, 6.4 + float(marble) * 0.42),
			Vector3.ONE * 0.17,
			GameColors.brick(marble),
			10,
			6
		)
	kit.cylinder(Vector3(-5.2, 0.05, 10.0), 0.32, 0.08, BRASS, 14)
	kit.box(Vector3(-4.3, 0.05, 10.0), Vector3(1.4, 0.08, 0.14), BRASS)
	for tooth: int in 2:
		kit.box(Vector3(-3.75 + float(tooth) * 0.24, 0.05, 10.18), Vector3(0.12, 0.08, 0.3), BRASS)
	return kit.commit()
