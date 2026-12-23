class_name AtticDecor
extends RefCounted
## The attic at night: the moon in the round window, an oil lamp on a beam, things under sheets, a
## gramophone, a rocking horse, and an old suitcase in the middle of the quilt as the toy box.

const HALF: Vector2 = RoomDecor.RUG_HALF
const BEAM: Color = Color("5a4130")
const WALL: Color = Color("705540")
const CARD: Color = Color("8f7350")
const LEATHER: Color = Color("7a4a30")
const BRASS: Color = Color("ad8a42")
const STEEL: Color = Color("7a7f82")
const SHEET: Color = Color("918d82")
## The round window in the gable.
const WINDOW_Y: float = 6.2
const WINDOW_R: float = 2.5
const NIGHT: Dictionary = {"disc_at": Vector2(0.56, 0.62), "disc_size": 0.13, "roofs": 1.6}


static func build(room: Node3D, walls: Node3D, tall: Node3D) -> void:
	var ground: Dictionary = {
		"style": 1,
		"size": 2.1,
		"tone_a": Color("6d5138"),
		"tone_b": Color("57402e"),
		"joint": Color("140d08"),
		"gloss": 0.12,
		"dusty": 0.45,
	}
	var rug: Dictionary = {
		"style": 3,
		"field": Color("8a7f64"),
		"field_b": Color("7d8068"),
		"trim": Color("3e4f42"),
		"trim_b": Color("5e3229"),
	}
	RoomDecor.floors(room, ground, rug)
	_windows(walls)
	var kit: MeshKit = MeshKit.new()
	_gable(kit)
	_eaves(kit)
	# Furniture at the edges casts no shadow: it would lie as a dark band over the quilt.
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.5, 0.45), false)
	_holes(room)
	var things: MeshKit = MeshKit.new()
	_suitcase(things)
	_junk(things)
	RoomDecor.add(room, things.commit(), GameMaterials.prop(0.8, 0.3))
	var more: MeshKit = MeshKit.new()
	FloorFinds.dominoes(more, Vector3(3.0, 0.0, 12.2), Vector3(0.4, 0.0, 0.12), 8)
	FloorFinds.keys(more, Vector3(-5.2, 0.0, 12.0), 1.0)
	RoomDecor.add(tall, more.commit(), GameMaterials.prop(0.8, 0.3))


## The round window in the gable, and one under the roof that landscape sees behind the quilt.
static func _windows(walls: Node3D) -> void:
	var gable: WallKit = WallKit.create(false, Vector3(0.0, 0.0, -HALF.y - 1.0))
	gable.porthole(walls, Vector3(0.0, WINDOW_Y, 0.0), WINDOW_R, BEAM.lightened(0.1), NIGHT)
	gable.finish_into(walls)
	var roof: WallKit = WallKit.create(true, Vector3(-HALF.x - 3.2, 0.0, 0.0))
	roof.porthole(walls, Vector3(-1.0, 4.6, 0.0), 2.0, BEAM.lightened(0.1), NIGHT)
	roof.finish_into(walls)
	# The dark under the ridge.
	var look: Dictionary = {
		"style": 2,
		"base": WALL,
		"second": WALL.darkened(0.2),
		"shine": Vector3(1.1, 0.6, 0.26),
		"shine_at": Vector2(3.0, 5.0),
		"shine_size": 0.02,
		"corner": -11.0,
	}
	var side: WallKit = WallKit.create(true, Vector3(-HALF.x - 6.4, 0.0, 0.0))
	side.paper(walls, look)
	look.merge({"shine_at": Vector2(-6.0, 4.0), "shine": Vector3(0.8, 0.45, 0.2)}, true)
	var back: WallKit = WallKit.create(false, Vector3(0.0, 0.0, -HALF.y - 1.5))
	back.paper(walls, look)


## The hole in the gable and the open trapdoor.
static func _holes(room: Node3D) -> void:
	var kit: MeshKit = MeshKit.new()
	var front: float = -HALF.y - 1.0
	kit.box(Vector3(0.0, 0.5, front - 0.1), Vector3(1.9, 1.0, 0.3), Color.BLACK)
	kit.cylinder(
		Vector3(0.0, 1.0, front - 0.1), 0.95, 0.3, Color.BLACK, 20, -1.0, ToyModels.FORWARD
	)
	kit.box(Vector3(0.0, 0.012, HALF.y + 1.15), Vector3(2.6, 0.02, 1.7), Color.BLACK)
	RoomDecor.add_dark(room, kit)


static func _gable(kit: MeshKit) -> void:
	var front: float = -HALF.y - 1.0
	kit.finish(MeshKit.Finish.WOOD)
	for board: int in 8:
		var y: float = 0.28 + float(board) * 0.56
		var tone: Color = WALL.darkened(0.06 * float(board % 3))
		if y < 2.0:
			# Boards end at the hole.
			kit.box(Vector3(-8.0, y, front - 0.3), Vector3(14.1, 0.53, 0.2), tone)
			kit.box(Vector3(8.0, y, front - 0.3), Vector3(14.1, 0.53, 0.2), tone)
		elif y < WINDOW_Y - WINDOW_R:
			kit.box(Vector3(0.0, y, front - 0.3), Vector3(30.0, 0.53, 0.2), tone)
	for splinter: int in 11:
		var angle: float = PI * float(splinter) / 10.0
		var at: Vector3 = Vector3(cos(angle), 1.0 + sin(angle), front - 0.1)
		var turn: float = angle - PI * 0.5 + 0.35 * sin(float(splinter) * 3.0)
		var size: Vector3 = Vector3(0.17, 0.46 + 0.26 * float(splinter % 2), 0.12)
		kit.box(at, size, WALL.lightened(0.14), Basis(Vector3.BACK, turn))
	for x: float in [-11.0, -5.2, 5.2, 11.0]:
		kit.box(Vector3(x, 2.2, front + 0.05), Vector3(0.5, 4.6, 0.5), BEAM)
	FloorFinds.web(
		kit, Vector3(5.0, 4.4, front + 0.34), Vector3(-2.3, 0.0, 0.0), Vector3(0.0, -2.0, 0.0)
	)
	_carton(kit, Vector3(-3.4, 0.0, front + 0.35), Vector3(2.0, 1.2, 1.2), 0.1)
	_carton(kit, Vector3(-3.2, 1.2, front + 0.3), Vector3(1.4, 0.8, 1.0), -0.2)
	_covered(kit, Vector3(-8.0, 0.0, front - 0.2), Vector3(3.8, 2.6, 1.6))
	_carton(kit, Vector3(3.5, 0.0, front + 0.3), Vector3(1.9, 1.5, 1.2), -0.1)
	RoomProps.tome(
		kit, Vector3(3.5, 1.5, front + 0.3), Vector3(1.0, 0.22, 0.8), 0.3, Color("6a3431")
	)
	RoomProps.tome(
		kit, Vector3(3.5, 1.72, front + 0.3), Vector3(0.9, 0.2, 0.7), -0.1, Color("465a42")
	)
	RoomProps.trunk(kit, Vector3(8.2, 0.0, front + 0.1), Vector3(3.6, 1.5, 1.6), Color("4a5a60"))
	FloorFinds.clock(kit, Vector3(7.4, 1.5, front + 0.3), 0.9, 0.2)


## The low side under the roof: beams and everything nobody needs any more.
static func _eaves(kit: MeshKit) -> void:
	var x: float = -HALF.x - 1.2
	kit.finish(MeshKit.Finish.WOOD)
	for board: int in 5:
		var tone: Color = WALL.darkened(0.12 + 0.06 * float(board % 3))
		var out: float = float(board) * 0.46
		var at: Vector3 = Vector3(x - 2.9 + out * 0.16, 0.3 + out, 0.0)
		kit.box(at, Vector3(0.2, 0.5, 44.0), tone, Basis(Vector3.BACK, -0.2))
	for beam: int in 6:
		var at: Vector3 = Vector3(x - 2.0, 2.6, -8.0 + float(beam) * 4.4)
		kit.box(at, Vector3(0.45, 6.2, 0.45), BEAM, Basis(Vector3.BACK, -0.24))
	_carton(kit, Vector3(x - 0.9, 0.0, -5.8), Vector3(1.8, 1.5, 2.4), 0.06)
	RoomProps.gramophone(kit, Vector3(x - 0.9, 1.5, -5.8), 0.95)
	RoomProps.trunk(kit, Vector3(x - 1.0, 0.0, -1.6), Vector3(1.8, 1.4, 3.4), Color("6a3431"))
	RoomProps.tome(kit, Vector3(x - 0.9, 1.42, -2.4), Vector3(1.1, 0.24, 1.4), 0.1, Color("3b515a"))
	RoomProps.tome(kit, Vector3(x - 0.9, 1.66, -2.4), Vector3(1.0, 0.2, 1.3), 0.4, Color("7a6238"))
	_oil_lamp(kit, Vector3(x - 0.8, 1.42, -0.7))
	_horse(kit, Vector3(x - 0.5, 0.0, 3.4))
	_carton(kit, Vector3(x - 1.1, 0.0, 7.4), Vector3(1.8, 1.3, 2.2), -0.08)
	_globe(kit, Vector3(x - 1.1, 1.3, 7.4))
	_covered(kit, Vector3(x - 1.2, 0.0, 11.0), Vector3(2.0, 2.4, 2.8))


## A sheet over something with corners: it hangs in folds down to the floor.
static func _covered(kit: MeshKit, at: Vector3, size: Vector3) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	var shape: Callable = func(u: float, v: float) -> Vector3:
		var a: float = u * TAU
		var square: float = 1.0 / maxf(absf(cos(a)), absf(sin(a)))
		var round_out: float = lerpf(square, 1.12, 0.35)
		if v < 0.35:
			var flat: float = v / 0.35
			var bump: float = 0.08 * sin(a * 2.0 + 1.0) * flat + 0.3 * (1.0 - flat)
			var top: Vector3 = (
				Vector3(cos(a) * size.x, 0.0, sin(a) * size.z) * 0.5 * round_out * flat
			)
			return at + top + Vector3(0.0, size.y + bump, 0.0)
		var fall: float = (v - 0.35) / 0.65
		var fold: float = 1.0 + fall * (0.14 + 0.09 * sin(a * 9.0))
		var side: Vector3 = Vector3(cos(a) * size.x, 0.0, sin(a) * size.z) * 0.5 * round_out * fold
		return at + side + Vector3(0.0, size.y * (1.0 - fall), 0.0)
	var paint: Callable = func(u: float, v: float) -> Color:
		return SHEET.darkened(0.12 * v * (0.5 + 0.5 * sin(u * TAU * 9.0 + 2.0)))
	kit.sheet(72, 14, Vector3.UP, shape, paint)


## A paraffin lamp with a small flame.
static func _oil_lamp(kit: MeshKit, at: Vector3) -> void:
	kit.finish(MeshKit.Finish.BRASS)
	var foot: Array[Vector2] = [
		Vector2(0.4, 0.0),
		Vector2(0.38, 0.1),
		Vector2(0.12, 0.2),
		Vector2(0.12, 0.3),
		Vector2(0.36, 0.42),
		Vector2(0.36, 0.6),
		Vector2(0.16, 0.74),
		Vector2(0.2, 0.82)
	]
	kit.turned(at, foot, BRASS, 20)
	kit.finish(MeshKit.Finish.LAMP)
	var glass: Array[Vector2] = [
		Vector2(0.12, 0.0), Vector2(0.22, 0.2), Vector2(0.2, 0.4), Vector2(0.1, 0.6)
	]
	kit.turned(at + Vector3(0.0, 0.82, 0.0), glass, Color("ffb45e"), 16)
	kit.finish(MeshKit.Finish.STEEL)
	kit.cylinder(at + Vector3(0.0, 1.6, 0.0), 0.1, 0.34, Color("4a4540"), 14, 0.12)


static func _globe(kit: MeshKit, at: Vector3) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.cylinder(at + Vector3(0.0, 0.1, 0.0), 0.42, 0.2, BEAM, 18, 0.26)
	kit.finish(MeshKit.Finish.BRASS)
	var middle: Vector3 = at + Vector3(0.0, 0.95, 0.0)
	for piece: int in 14:
		var a: float = lerpf(-1.9, 1.9, float(piece) / 14.0)
		var b: float = lerpf(-1.9, 1.9, float(piece + 1) / 14.0)
		var from: Vector3 = Vector3(0.0, sin(a), cos(a)) * 0.7
		kit.rod(middle + from, middle + Vector3(0.0, sin(b), cos(b)) * 0.7, 0.035, 0.035, BRASS, 5)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(middle, Vector3.ONE * 0.62, Color("6d7f78"), 20, 12)
	var land: Color = Color("9a8a5e")
	for patch: Vector3 in [
		Vector3(0.8, 0.4, -0.3),
		Vector3(0.7, -0.3, 0.5),
		Vector3(0.5, 0.6, 0.6),
		Vector3(0.1, 0.2, 0.95)
	]:
		kit.ball(middle + patch.normalized() * 0.3, Vector3.ONE * 0.335, land, 12, 8)


static func _carton(kit: MeshKit, at: Vector3, size: Vector3, turn: float) -> void:
	var way: Basis = Basis(Vector3.UP, turn)
	var mid: Vector3 = at + Vector3(0.0, size.y * 0.5, 0.0)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(mid, size, CARD, way)
	kit.box(mid, Vector3(size.x + 0.02, size.y + 0.02, size.z * 0.16), CARD.darkened(0.25), way)
	kit.box(
		mid + way * Vector3(0.0, -size.y * 0.1, size.z * 0.3),
		Vector3(size.x + 0.03, size.y * 0.3, size.z * 0.24),
		Color("a89c7f"),
		way
	)
	kit.box(
		mid + way * Vector3(size.x * 0.26, -size.y * 0.1, 0.0),
		Vector3(size.x * 0.26, size.y * 0.3, size.z + 0.03),
		Color("a89c7f"),
		way
	)


## A rocking horse whose paint came off, with a mane of real hair.
static func _horse(kit: MeshKit, at: Vector3) -> void:
	var coat: Color = Color("8f8672")
	var dark: Color = Color("3a2c24")
	var red: Color = Color("6b2a26")
	kit.finish(MeshKit.Finish.WOOD)
	for side: float in [-0.35, 0.35]:
		for piece: int in 7:
			var t: float = float(piece) / 3.0 - 1.0
			var spot: Vector3 = at + Vector3(side, 0.08 + t * t * 0.3, t * 1.15)
			kit.box(spot, Vector3(0.12, 0.12, 0.42), red, Basis(Vector3.RIGHT, -t * 0.5))
		for leg: float in [-0.5, 0.5]:
			var hip: Vector3 = at + Vector3(side * 0.6, 1.05, leg * 0.9)
			var knee: Vector3 = at + Vector3(side * 0.85, 0.62, leg * 1.35)
			kit.rod(hip, knee, 0.16, 0.09, coat, 9)
			kit.rod(knee, at + Vector3(side * 0.95, 0.2, leg * 1.5), 0.085, 0.07, coat, 8)
	kit.ball(at + Vector3(0.0, 1.2, 0.0), Vector3(0.38, 0.4, 0.82), coat, 18, 10)
	kit.rod(at + Vector3(0.0, 1.35, 0.55), at + Vector3(0.0, 2.05, 0.95), 0.33, 0.19, coat, 12)
	kit.rod(at + Vector3(0.0, 2.1, 0.88), at + Vector3(0.0, 1.78, 1.42), 0.22, 0.12, coat, 12)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			at + Vector3(side * 0.1, 2.2, 0.86),
			at + Vector3(side * 0.13, 2.42, 0.86),
			0.06,
			0.01,
			coat,
			6
		)
	kit.finish(MeshKit.Finish.CLOTH)
	for tuft: int in 8:
		var t: float = float(tuft) / 7.0
		var root: Vector3 = at + Vector3(0.0, 2.3, 0.78).lerp(Vector3(0.0, 1.5, 0.3), t)
		kit.rod(
			root, root + Vector3(0.12 * sin(float(tuft) * 2.0), -0.34, -0.14), 0.08, 0.02, dark, 6
		)
	kit.rod(at + Vector3(0.0, 1.3, -0.78), at + Vector3(0.06, 0.7, -1.2), 0.12, 0.03, dark, 8)
	kit.box(at + Vector3(0.0, 1.6, 0.02), Vector3(0.62, 0.1, 0.62), red)
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(at + Vector3(-0.24, 1.9, 1.16), at + Vector3(0.24, 1.9, 1.16), 0.03, 0.03, BRASS, 6)


## The toy box of this room stands in the middle: a small open suitcase, as big as its cell.
static func _suitcase(kit: MeshKit) -> void:
	var center: Vector3 = RoomSpace.cell_center(RoomCatalog.goal(RoomCatalog.Room.ATTIC))
	var wide: float = 0.94
	var high: float = 0.34
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(center + Vector3(0.0, 0.03, 0.0), Vector3(wide, 0.06, wide), LEATHER.darkened(0.5))
	for side: float in [-1.0, 1.0]:
		var edge: float = side * wide * 0.5
		kit.finish(MeshKit.Finish.CLOTH)
		kit.box(center + Vector3(edge, high * 0.5, 0.0), Vector3(0.09, high, wide), LEATHER)
		kit.box(center + Vector3(0.0, high * 0.5, edge), Vector3(wide, high, 0.09), LEATHER)
		kit.finish(MeshKit.Finish.BRASS)
		for other: float in [-1.0, 1.0]:
			var corner: Vector3 = center + Vector3(edge, high * 0.5, other * wide * 0.5)
			kit.box(corner, Vector3(0.15, high + 0.05, 0.15), BRASS)
	# The lid leans back on the side away from both cameras.
	var lean: Basis = Basis(Vector3.UP, -PI * 0.25) * Basis(Vector3.RIGHT, -0.5)
	var hinge: Vector3 = center + Vector3(-0.38, high + 0.3, -0.38)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(hinge, Vector3(0.95, 0.72, 0.1), LEATHER, lean)
	kit.box(hinge + lean * Vector3(0.0, 0.0, 0.06), Vector3(0.8, 0.56, 0.02), Color("a08f6c"), lean)
	kit.box(
		hinge + lean * Vector3(0.12, 0.06, 0.075),
		Vector3(0.3, 0.22, 0.01),
		Color("5f6a62"),
		lean * Basis(Vector3.BACK, 0.15)
	)
	kit.finish(MeshKit.Finish.TIN)
	kit.ball(center + Vector3(-0.16, 0.34, 0.14), Vector3.ONE * 0.21, GameColors.TOYS[1], 14, 8)
	kit.ball(center + Vector3(0.2, 0.34, -0.12), Vector3.ONE * 0.19, GameColors.TOYS[0], 14, 8)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(
		center + Vector3(0.2, 0.36, 0.22),
		Vector3.ONE * 0.24,
		Color("a08355"),
		Basis(Vector3.UP, 0.6)
	)
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(
		center + Vector3(-0.3, 0.3, -0.1),
		center + Vector3(-0.05, 0.62, -0.22),
		0.03,
		0.06,
		BRASS,
		8
	)


## The frame and the lid of the trapdoor and what lies around the quilt.
static func _junk(kit: MeshKit) -> void:
	var trap: Vector3 = Vector3(0.0, 0.05, HALF.y + 1.15)
	kit.finish(MeshKit.Finish.WOOD)
	for side: float in [-1.0, 1.0]:
		kit.box(trap + Vector3(side * 1.4, 0.0, 0.0), Vector3(0.22, 0.12, 2.0), BEAM)
		kit.box(trap + Vector3(0.0, 0.0, side * 0.94), Vector3(3.0, 0.12, 0.2), BEAM)
		# The ladder looks out.
		kit.box(trap + Vector3(side * 0.5, 0.2, 0.5), Vector3(0.14, 0.7, 0.16), CARD)
	kit.box(trap + Vector3(0.0, 0.22, 0.5), Vector3(1.0, 0.12, 0.12), CARD)
	for board: int in 3:
		var at: Vector3 = trap + Vector3(2.8, 0.04, -0.5 + float(board) * 0.55)
		kit.box(at, Vector3(2.3, 0.12, 0.5), WALL.lightened(0.05 * float(board)))
	kit.box(trap + Vector3(2.2, 0.12, 0.05), Vector3(0.2, 0.06, 1.6), BEAM)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(
		trap + Vector3(3.7, 0.14, -0.2),
		trap + Vector3(3.7, 0.14, 0.3),
		0.05,
		0.05,
		Color("6a6c6f"),
		6
	)
	# In front of the quilt: a lantern, wool, chessmen, cards and a torch.
	_lantern(kit, Vector3(8.6, 0.0, -6.6))
	kit.finish(MeshKit.Finish.CLOTH)
	var wool: Vector3 = Vector3(7.9, 0.5, -3.6)
	kit.ball(wool, Vector3.ONE * 0.5, Color("6a3431"), 16, 9)
	for loop: int in 9:
		var spin: Basis = Basis(
			Vector3(1.0, 0.4 * float(loop), 0.6).normalized(), float(loop) * 1.3
		)
		kit.cylinder(wool, 0.515, 0.05, Color("7d4139"), 20, -1.0, spin)
	FloorFinds.chessman(kit, Vector3(7.6, 0.0, -0.8), 0.9, true, Color("a08355"))
	FloorFinds.chessman(kit, Vector3(8.5, 0.0, 0.1), 0.9, false, Color("33251c"))
	FloorFinds.cards(kit, Vector3(8.0, 0.0, 3.4), 0.2)
	FloorFinds.spool(kit, Vector3(7.7, 0.0, 6.6), 1.0, Color("3f5a6a"), 0.5)
	FloorFinds.keys(kit, Vector3(-5.6, 0.0, 9.8), 1.0)
	FloorFinds.shoe(kit, Vector3(-3.2, 0.0, 10.4), 1.2, 0.5, Color("4a3626"))


## A stable lantern left on the floor: the second light of the attic.
static func _lantern(kit: MeshKit, at: Vector3) -> void:
	var tin: Color = Color("4a4f4c")
	kit.finish(MeshKit.Finish.TIN)
	var foot: Array[Vector2] = [
		Vector2(0.5, 0.0), Vector2(0.52, 0.08), Vector2(0.44, 0.34), Vector2(0.3, 0.4)
	]
	kit.turned(at, foot, tin, 20)
	var hat: Array[Vector2] = [
		Vector2(0.42, 0.0),
		Vector2(0.3, 0.16),
		Vector2(0.18, 0.2),
		Vector2(0.18, 0.34),
		Vector2(0.0, 0.36)
	]
	kit.turned(at + Vector3(0.0, 1.12, 0.0), hat, tin, 20)
	kit.finish(MeshKit.Finish.LAMP)
	var glass: Array[Vector2] = [Vector2(0.24, 0.0), Vector2(0.31, 0.3), Vector2(0.22, 0.72)]
	kit.turned(at + Vector3(0.0, 0.4, 0.0), glass, Color("ffae58"), 18)
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			at + Vector3(side * 0.44, 0.3, 0.0),
			at + Vector3(side * 0.44, 1.2, 0.0),
			0.03,
			0.03,
			STEEL,
			6
		)
	for piece: int in 8:
		var a: float = PI * float(piece) / 8.0
		var b: float = PI * float(piece + 1) / 8.0
		var from: Vector3 = at + Vector3(cos(a) * 0.48, 1.2 + sin(a) * 0.62, 0.0)
		kit.rod(from, at + Vector3(cos(b) * 0.48, 1.2 + sin(b) * 0.62, 0.0), 0.025, 0.025, STEEL, 5)
