class_name BathroomDecor
extends RefCounted
## The bathroom at night: a cold lamp over the mirror, frosted glass, a candle at the tub, the old
## washing machine the bugs come out from under, the open drain and a laundry basket with the toys.

const ROOM: int = RoomCatalog.Room.BATHROOM
const HALF: Vector2 = RoomDecor.RUG_HALF
const ENAMEL: Color = Color("a3aba8")
const WOOD: Color = Color("5f5144")
const STEEL: Color = Color("8f979c")
const BRASS: Color = Color("a08345")
const WATER: Color = Color("2b4a52")


static func build(room: Node3D, walls: Node3D, tall: Node3D) -> void:
	var ground: Dictionary = {
		"style": 2,
		"size": 0.92,
		"tone_a": Color("6d7a7d"),
		"tone_b": Color("263036"),
		"joint": Color("161c20"),
		"gloss": 0.6,
	}
	var rug: Dictionary = {
		"style": 2,
		"field": Color("7e8b88"),
		"field_b": Color("6c7b79"),
		"trim": Color("3f6069"),
		"trim_b": Color("a8a08a"),
	}
	RoomDecor.floors(room, ground, rug)
	_walls(walls)
	# Furniture at the edges casts no shadow: it would lie as a dark band over the mat.
	var kit: MeshKit = MeshKit.new()
	_machine(kit)
	_tub(kit)
	_sink(kit)
	_shelf(kit)
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.5, 0.12), false)
	_holes(room)
	_things(room)
	var more: MeshKit = MeshKit.new()
	FloorFinds.coins(more, Vector3(-4.6, 0.0, 12.0), 4)
	_brush(more, Vector3(2.4, 0.1, 12.4), Vector3(5.4, 0.1, 11.8))
	RoomDecor.add(tall, more.commit(), GameMaterials.prop(0.8, 0.1))


static func _walls(walls: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-11.6, -1.8, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, -1.8, -13.3))
	var look: Dictionary = {
		"style": 3,
		"base": Color("4d5c60"),
		"second": Color("7d8c8c"),
		"panel": Color("2f4a55"),
		"panel_height": 0.0,
		"shine": Vector3(1.35, 1.1, 0.82),
		"shine_at": Vector2(2.2, 8.6),
		"shine_size": 0.018,
		"corner": -13.3,
	}
	side.paper(walls, look)
	look.merge(
		{"shine_at": Vector2(-5.0, 6.0), "shine": Vector3(0.75, 0.5, 0.3), "corner": -11.6}, true
	)
	back.paper(walls, look)
	var frosted: Dictionary = {"disc_at": Vector2(0.5, 0.62), "disc_size": 0.12, "roofs": 0.0}
	side.window(walls, Vector2(-6.4, 9.4), Vector2(4.6, 5.0), Color("7b8481"), frosted)
	_mirror(side, Vector3(2.2, 7.6, 0.1))
	# Pipes run up the wall, the boiler hangs in the corner.
	side.kit.finish(MeshKit.Finish.BRASS)
	for pipe: float in [9.2, 9.8]:
		side.rod(Vector3(pipe, 3.0, 0.35), Vector3(pipe, 16.0, 0.35), 0.13, Color("9a5f38"))
	for joint: float in [5.4, 11.0]:
		side.rod(Vector3(9.2, joint, 0.35), Vector3(9.2, joint + 0.4, 0.35), 0.19, BRASS)
	side.kit.finish(MeshKit.Finish.STEEL)
	side.rod(Vector3(12.6, 7.4, 1.4), Vector3(12.6, 12.6, 1.4), 1.2, Color("7c868a"))
	side.kit.finish(MeshKit.Finish.BRASS)
	side.peg(Vector3(12.6, 9.0, 2.62), 0.34, 0.12, BRASS, 18)
	# A towel on a rail and a small cupboard over the tub.
	back.kit.finish(MeshKit.Finish.STEEL)
	back.rod(Vector3(-9.6, 9.2, 0.5), Vector3(-4.6, 9.2, 0.5), 0.08, STEEL)
	back.kit.finish(MeshKit.Finish.CLOTH)
	back.box(Vector3(-8.0, 7.6, 0.5), Vector3(2.2, 3.3, 0.24), Color("8c5148"))
	back.box(Vector3(-8.0, 6.4, 0.63), Vector3(2.2, 0.24, 0.02), Color("b0a78e"))
	back.box(Vector3(-5.6, 8.0, 0.5), Vector3(1.7, 2.5, 0.24), Color("a29c88"))
	back.shelf(Vector3(3.0, 8.4, 0.0), 8.4, 1.4, WOOD)
	var glass: Array[Color] = [Color("5a4a2a"), Color("35524f"), Color("6a3a2c")]
	for jar: int in 5:
		var foot: Vector3 = back.to_room(Vector3(-0.2 + 1.6 * float(jar), 8.52, 0.7))
		RoomProps.bottle(
			back.kit, foot, 0.7 + 0.14 * float(jar % 3), glass[jar % 3], Color("b3a88a")
		)
	side.finish_into(walls)
	back.finish_into(walls)


## A round mirror gone blind at the edge and the lamp above it.
static func _mirror(wall: WallKit, at: Vector3) -> void:
	wall.kit.finish(MeshKit.Finish.BRASS)
	wall.peg(at, 2.1, 0.24, BRASS, 40)
	wall.kit.finish(MeshKit.Finish.STEEL)
	wall.peg(at + Vector3(0.0, 0.0, 0.1), 1.9, 0.12, Color("9fb2b8"), 40)
	wall.kit.finish(MeshKit.Finish.BRASS)
	wall.rod(at + Vector3(-1.5, 2.9, 0.4), at + Vector3(1.5, 2.9, 0.4), 0.16, BRASS)
	wall.kit.finish(MeshKit.Finish.LAMP)
	for bulb: float in [-1.0, 0.0, 1.0]:
		wall.ball(at + Vector3(bulb, 2.9, 0.75), Vector3.ONE * 0.27, Color("ffe6bd"))


static func _holes(room: Node3D) -> void:
	var kit: MeshKit = MeshKit.new()
	kit.box(
		Vector3(RoomDecor.entry(ROOM, 0).x, 0.45, -HALF.y - 2.95),
		Vector3(4.4, 0.9, 4.0),
		Color.BLACK
	)
	kit.cylinder(
		Vector3(HALF.x + 0.75, 0.016, RoomDecor.entry(ROOM, 1).z), 0.68, 0.02, Color.BLACK, 24
	)
	RoomDecor.add_dark(room, kit)


## An enamel washing machine of the fifties: a porthole, a wringer, rust at the feet.
static func _machine(kit: MeshKit) -> void:
	var front: float = -HALF.y - 0.75
	var x: float = RoomDecor.entry(ROOM, 0).x
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-2.1, 2.1]:
		kit.cylinder(Vector3(x + side, 0.45, front - 0.4), 0.17, 0.9, Color("3a3d40"), 10)
	kit.finish(MeshKit.Finish.TIN)
	kit.bevel_box(Vector3(x, 2.35, front - 2.2), Vector3(5.0, 3.0, 4.4), 0.24, ENAMEL)
	kit.box(Vector3(x, 1.02, front + 0.01), Vector3(4.7, 0.1, 0.06), Color("4d5a5c"))
	kit.finish(MeshKit.Finish.STEEL)
	kit.cylinder(Vector3(x, 2.15, front + 0.04), 1.0, 0.2, STEEL, 30, -1.0, ToyModels.FORWARD)
	for bolt: int in 8:
		var a: float = TAU * float(bolt) / 8.0
		kit.ball(
			Vector3(x + cos(a) * 0.88, 2.15 + sin(a) * 0.88, front + 0.15),
			Vector3.ONE * 0.055,
			STEEL,
			6,
			4
		)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.cylinder(
		Vector3(x, 2.15, front + 0.13), 0.76, 0.06, Color("0f1a20"), 30, -1.0, ToyModels.FORWARD
	)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(x - 0.2, 1.86, front + 0.15), Vector3(0.44, 0.3, 0.05), Color("6a3431"), 12, 6)
	kit.ball(Vector3(x + 0.3, 1.8, front + 0.15), Vector3(0.36, 0.24, 0.05), Color("7a7664"), 12, 6)
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(
		Vector3(x + 0.92, 2.4, front + 0.2),
		Vector3(x + 1.12, 1.9, front + 0.24),
		0.07,
		0.07,
		BRASS,
		8
	)
	for knob: int in 2:
		kit.cylinder(
			Vector3(x + 1.3 + float(knob) * 0.6, 3.4, front + 0.06),
			0.2,
			0.14,
			BRASS,
			14,
			-1.0,
			ToyModels.FORWARD
		)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(
		Vector3(x - 1.5, 3.36, front + 0.04),
		0.3,
		0.08,
		Color("b5ab8e"),
		18,
		-1.0,
		ToyModels.FORWARD
	)
	kit.rod(
		Vector3(x - 1.5, 3.36, front + 0.1),
		Vector3(x - 1.34, 3.56, front + 0.1),
		0.02,
		0.012,
		ToyModels.INK,
		4
	)
	RoomProps.mug(
		kit, Vector3(x + 1.6, 3.85, front - 1.0), 0.7, Color("4a665c"), Color("10181a"), 2.0
	)
	# A box of soap flakes and a stool with folded towels to the right.
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(
		Vector3(x - 1.2, 4.5, front - 1.3),
		Vector3(1.0, 1.3, 0.6),
		Color("8a5a3a"),
		Basis(Vector3.UP, 0.2)
	)
	kit.box(
		Vector3(x - 1.14, 4.5, front - 0.99),
		Vector3(0.7, 0.5, 0.02),
		Color("b9ab80"),
		Basis(Vector3.UP, 0.2)
	)
	var stool: float = x + 5.2
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(Vector3(stool, 1.3, front - 1.4), Vector3(2.8, 0.22, 2.2), WOOD)
	for side: float in [-1.1, 1.1]:
		kit.box(Vector3(stool + side, 0.6, front - 0.6), Vector3(0.24, 1.2, 0.24), WOOD)
	kit.finish(MeshKit.Finish.CLOTH)
	var towels: Array[Color] = [Color("506a72"), Color("a29c88"), Color("7a4a42")]
	for index: int in towels.size():
		var y: float = 1.62 + float(index) * 0.4
		kit.bevel_box(Vector3(stool, y, front - 1.4), Vector3(2.3, 0.38, 1.7), 0.14, towels[index])


## The tub on lion feet, dark water in it and a duck that has seen better days.
static func _tub(kit: MeshKit) -> void:
	var front: float = -HALF.y - 0.75
	var tub: float = RoomDecor.entry(ROOM, 0).x - 8.6
	kit.finish(MeshKit.Finish.TIN)
	kit.bevel_box(Vector3(tub, 1.2, front - 2.2), Vector3(11.0, 1.6, 4.2), 0.5, ENAMEL)
	kit.bevel_box(
		Vector3(tub, 1.98, front - 2.2), Vector3(11.5, 0.24, 4.6), 0.12, ENAMEL.lightened(0.1)
	)
	kit.finish(MeshKit.Finish.WAX)
	kit.box(Vector3(tub, 2.06, front - 2.2), Vector3(10.2, 0.1, 3.4), WATER)
	kit.finish(MeshKit.Finish.BRASS)
	for foot: float in [-4.4, 4.4]:
		kit.ball(Vector3(tub + foot, 0.24, front - 0.5), Vector3(0.34, 0.24, 0.3), BRASS, 12, 7)
		kit.rod(
			Vector3(tub + foot, 0.3, front - 0.5),
			Vector3(tub + foot * 0.96, 0.8, front - 0.4),
			0.2,
			0.26,
			BRASS,
			10
		)
	kit.rod(
		Vector3(tub - 4.6, 2.1, front - 3.6),
		Vector3(tub - 4.6, 3.4, front - 3.6),
		0.14,
		0.14,
		BRASS,
		10
	)
	kit.rod(
		Vector3(tub - 4.6, 3.3, front - 3.6),
		Vector3(tub - 3.6, 3.1, front - 3.2),
		0.12,
		0.16,
		BRASS,
		10
	)
	duck(kit, Vector3(tub + 2.6, 2.34, front - 1.3), 1.1, 0.7)
	RoomProps.candle(kit, Vector3(tub - 1.0, 2.1, front - 0.2), 0.55, 0.15)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(Vector3(tub + 0.4, 2.2, front - 2.2), Vector3(1.0, 0.14, 4.9), WOOD)
	RoomProps.tome(
		kit, Vector3(tub + 0.4, 2.27, front - 1.2), Vector3(0.8, 0.16, 1.1), 0.3, Color("6a3431")
	)


## A cast sink on a cupboard, with a tap, a glass with two brushes and a cake of soap.
static func _sink(kit: MeshKit) -> void:
	var x: float = -HALF.x - 1.3
	var depth: float = 3.6
	var mid: float = x - depth * 0.5
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(Vector3(mid - 0.2, 0.3, -2.2), Vector3(depth, 0.6, 7.0), WOOD.darkened(0.4))
	kit.box(Vector3(mid, 1.3, -2.2), Vector3(depth, 1.5, 7.2), WOOD.darkened(0.15))
	for door: int in 3:
		var z: float = -4.5 + float(door) * 2.3
		kit.box(Vector3(x + 0.04, 1.3, z), Vector3(0.08, 1.24, 2.05), WOOD)
		for slat: int in 6:
			kit.box(
				Vector3(x + 0.1, 0.86 + 0.18 * float(slat), z),
				Vector3(0.05, 0.1, 1.5),
				WOOD.lightened(0.07)
			)
	kit.finish(MeshKit.Finish.BRASS)
	for door: int in 3:
		kit.ball(Vector3(x + 0.16, 1.4, -3.65 + float(door) * 2.3), Vector3.ONE * 0.1, BRASS, 8, 5)
	kit.finish(MeshKit.Finish.STONE)
	kit.box(Vector3(mid, 2.14, -2.2), Vector3(depth + 0.2, 0.18, 7.5), Color("8b8f8c"))
	kit.finish(MeshKit.Finish.TIN)
	var basin: Array[Vector2] = [
		Vector2(0.9, 0.0),
		Vector2(1.38, 0.4),
		Vector2(1.5, 0.5),
		Vector2(1.34, 0.5),
		Vector2(1.0, 0.3),
		Vector2(0.0, 0.2)
	]
	kit.turned(Vector3(mid + 0.2, 2.2, -2.4), basin, ENAMEL.lightened(0.08), 28)
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(Vector3(mid - 1.2, 2.2, -2.4), Vector3(mid - 1.2, 3.4, -2.4), 0.13, 0.11, BRASS, 10)
	kit.rod(Vector3(mid - 1.2, 3.35, -2.4), Vector3(mid - 0.2, 3.2, -2.4), 0.11, 0.1, BRASS, 10)
	for tap: float in [-0.5, 0.5]:
		kit.rod(
			Vector3(mid - 1.2, 2.2, -2.4 + tap),
			Vector3(mid - 1.2, 2.62, -2.4 + tap),
			0.1,
			0.08,
			BRASS,
			8
		)
		kit.box(Vector3(mid - 1.2, 2.68, -2.4 + tap), Vector3(0.46, 0.08, 0.1), BRASS)
	kit.finish(MeshKit.Finish.WAX)
	kit.cylinder(Vector3(mid + 0.8, 2.58, 0.2), 0.32, 0.7, Color("5a7a80"), 16, 0.36)
	_brush(kit, Vector3(mid + 0.8, 2.4, 0.1), Vector3(mid + 0.7, 3.7, -0.24))
	_brush(kit, Vector3(mid + 0.8, 2.4, 0.3), Vector3(mid + 0.9, 3.6, 0.66))
	kit.bevel_box(Vector3(mid + 0.9, 2.36, -4.9), Vector3(0.8, 0.26, 1.2), 0.12, Color("9a9270"))
	RoomProps.bottle(kit, Vector3(mid + 0.6, 2.23, 1.0), 0.6, Color("5a4a2a"), Color("b3a88a"))


## A bench with rolled towels, a wash board and a candle that stands for the light behind it.
static func _shelf(kit: MeshKit) -> void:
	var mid: float = -HALF.x - 3.1
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(Vector3(mid + 0.4, 0.95, 5.0), Vector3(2.6, 0.2, 5.6), WOOD)
	for side: float in [2.5, 7.5]:
		kit.box(Vector3(mid + 0.4, 0.45, side), Vector3(2.4, 0.9, 0.2), WOOD.darkened(0.15))
	kit.finish(MeshKit.Finish.CLOTH)
	var rolls: Array[Color] = [Color("7a4a42"), Color("a29c88"), Color("506a72")]
	for roll: int in 3:
		var at: Vector3 = Vector3(mid + 0.4, 1.5, 3.2 + 0.98 * float(roll))
		kit.rod(
			at - Vector3(1.1, 0.0, 0.0), at + Vector3(1.1, 0.0, 0.0), 0.46, 0.46, rolls[roll], 18
		)
		kit.rod(
			at + Vector3(1.1, 0.0, 0.0),
			at + Vector3(1.12, 0.0, 0.0),
			0.3,
			0.26,
			rolls[roll].darkened(0.4),
			16
		)
	RoomProps.pot(kit, Vector3(mid + 0.4, 1.05, 6.9), 0.72, Color("7c868a"), MeshKit.Finish.STEEL)
	RoomProps.candle(kit, Vector3(mid + 0.6, 0.0, 9.6), 1.6, 0.26)


## The rubber duck: faded, a dent in its back, eyes worn off.
static func duck(kit: MeshKit, at: Vector3, s: float, turn: float) -> void:
	var way: Basis = Basis(Vector3.UP, turn)
	var tone: Color = Color("97865c")
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(at, Vector3(0.42, 0.3, 0.55) * s, tone, 16, 9, way)
	kit.ball(
		at + way * Vector3(0.0, 0.16, -0.46) * s, Vector3(0.2, 0.14, 0.2) * s, tone, 10, 6, way
	)
	kit.ball(
		at + way * Vector3(0.0, 0.45, 0.28) * s, Vector3(0.26, 0.27, 0.28) * s, tone, 14, 8, way
	)
	kit.ball(
		at + way * Vector3(0.0, 0.4, 0.58) * s,
		Vector3(0.12, 0.05, 0.15) * s,
		Color("8a4a26"),
		10,
		5,
		way
	)
	for side: float in [-1.0, 1.0]:
		kit.ball(
			at + way * Vector3(side * 0.38, 0.06, -0.08) * s,
			Vector3(0.1, 0.18, 0.32) * s,
			tone.darkened(0.12),
			10,
			6,
			way
		)
		kit.ball(
			at + way * Vector3(side * 0.2, 0.5, 0.46) * s,
			Vector3.ONE * 0.032 * s,
			ToyModels.INK,
			6,
			4
		)


static func _brush(kit: MeshKit, from: Vector3, to: Vector3) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(from, to, 0.06, 0.07, Color("8a6844"), 8)
	kit.finish(MeshKit.Finish.CLOTH)
	var way: Vector3 = (to - from).normalized()
	var side: Vector3 = way.cross(Vector3(0.3, 0.5, 0.8)).normalized()
	for tuft: int in 4:
		var root: Vector3 = to - way * (0.1 + 0.13 * float(tuft))
		kit.rod(root, root + side * 0.26, 0.055, 0.06, Color("a89c7f"), 6)


## The toys of this room are in a wicker laundry basket.
static func _basket(kit: MeshKit) -> void:
	var center: Vector3 = RoomDecor.goal(ROOM)
	var cane: Color = Color("8d6a44")
	var wide: float = 1.9
	var deep: float = 1.25
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(center + Vector3(0.0, 0.03, 0.0), Vector3(wide, 0.06, deep), cane.darkened(0.5))
	for row: int in 6:
		var y: float = 0.07 + float(row) * 0.105
		var tone: Color = cane.darkened(0.16 * float(row % 2))
		var out: float = 0.02 * float(row)
		_cane(
			kit,
			center + Vector3(-wide * 0.5 - out, y, deep * 0.5),
			center + Vector3(wide * 0.5 + out, y, deep * 0.5),
			tone
		)
		for side: float in [-1.0, 1.0]:
			var x: float = side * (wide * 0.5 + out)
			_cane(
				kit, center + Vector3(x, y, -deep * 0.5), center + Vector3(x, y, deep * 0.5), tone
			)
			if row < 4:
				_cane(
					kit,
					center + Vector3(side * 0.36, y, -deep * 0.5),
					center + Vector3(x, y, -deep * 0.5),
					tone
				)
	for post: int in 8:
		var x: float = lerpf(-wide * 0.5, wide * 0.5, float(post) / 7.0)
		_cane(
			kit,
			center + Vector3(x, 0.0, deep * 0.5 + 0.05),
			center + Vector3(x * 1.08, 0.7, deep * 0.5 + 0.05),
			cane.lightened(0.1)
		)
	for side: float in [-1.0, 1.0]:
		for post: int in 5:
			var z: float = lerpf(-deep * 0.5, deep * 0.5, float(post) / 4.0)
			_cane(
				kit,
				center + Vector3(side * (wide * 0.5 + 0.05), 0.0, z),
				center + Vector3(side * (wide * 0.5 + 0.15), 0.7, z),
				cane.lightened(0.1)
			)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(center + Vector3(-0.5, 0.34, 0.2), Vector3(0.45, 0.3, 0.4), Color("7a4a42"), 12, 7)
	kit.ball(center + Vector3(0.45, 0.32, 0.1), Vector3(0.45, 0.28, 0.45), Color("a29c88"), 12, 7)
	kit.finish(MeshKit.Finish.TIN)
	kit.ball(center + Vector3(0.5, 0.64, 0.22), Vector3.ONE * 0.26, GameColors.TOYS[0], 14, 8)
	kit.cylinder(center + Vector3(0.5, 0.64, 0.22), 0.265, 0.08, Color("c2b48e"), 16)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(
		center + Vector3(0.0, 0.5, 0.34),
		Vector3(0.34, 0.34, 0.34),
		Color("a08355"),
		Basis(Vector3.UP, 0.5)
	)
	duck(kit, center + Vector3(-0.5, 0.66, 0.15), 0.5, PI + 0.4)


static func _cane(kit: MeshKit, from: Vector3, to: Vector3, tone: Color) -> void:
	kit.rod(from, to, 0.05, 0.05, tone, 6)


## The drain with its grate pushed aside and what lies around the mat.
static func _things(room: Node3D) -> void:
	var kit: MeshKit = MeshKit.new()
	_basket(kit)
	var drain: Vector3 = Vector3(HALF.x + 0.75, 0.03, RoomDecor.entry(ROOM, 1).z)
	kit.finish(MeshKit.Finish.STEEL)
	for piece: int in 24:
		var angle: float = TAU * float(piece) / 24.0
		var spot: Vector3 = drain + Vector3(cos(angle) * 0.74, 0.0, sin(angle) * 0.74)
		kit.box(spot, Vector3(0.14, 0.08, 0.21), STEEL, Basis(Vector3.UP, -angle))
	var lid: Vector3 = drain + Vector3(1.25, 0.05, 1.0)
	kit.cylinder(lid, 0.7, 0.06, STEEL, 24)
	kit.finish(MeshKit.Finish.CLOTH)
	for slot: int in 5:
		var long: float = 0.9 - 0.2 * absf(float(slot) - 2.0)
		var spot: Vector3 = lid + Vector3(-0.4 + float(slot) * 0.2, 0.034, 0.0)
		kit.box(spot, Vector3(0.08, 0.01, long), RoomDecor.DARK)
	kit.finish(MeshKit.Finish.WAX)
	kit.bevel_box(Vector3(8.0, 0.18, 1.7), Vector3(0.9, 0.36, 1.4), 0.15, Color("9a9270"))
	kit.finish(MeshKit.Finish.STEEL)
	# An open razor, a comb with gaps and a tin of pomade.
	kit.box(Vector3(7.8, 0.06, 4.2), Vector3(0.34, 0.03, 1.4), STEEL, Basis(Vector3.UP, 0.4))
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.box(
		Vector3(8.2, 0.06, 5.3), Vector3(0.24, 0.1, 1.3), Color("2a1c17"), Basis(Vector3.UP, -0.5)
	)
	var comb: Basis = Basis(Vector3.UP, 0.25)
	kit.box(Vector3(7.6, 0.07, 7.4), Vector3(0.18, 0.08, 1.9), Color("5a3520"), comb)
	for tooth: int in 15:
		if tooth in [5, 6, 11]:
			continue
		var root: Vector3 = (
			Vector3(7.6, 0.07, 7.4) + comb * Vector3(0.26, 0.0, -0.88 + 0.126 * float(tooth))
		)
		kit.box(root, Vector3(0.42, 0.05, 0.06), Color("5a3520"), comb)
	kit.finish(MeshKit.Finish.TIN)
	kit.cylinder(Vector3(-4.6, 0.16, 9.9), 0.6, 0.32, Color("3f5a4a"), 26)
	kit.cylinder(Vector3(-4.6, 0.33, 9.9), 0.5, 0.03, Color("a8925a"), 26)
	kit.cylinder(Vector3(-3.4, 0.05, 10.2), 0.62, 0.1, Color("3f5a4a"), 26)
	FloorFinds.shoe(kit, Vector3(0.8, 0.0, 10.4), 1.35, 1.3, Color("3f3a36"))
	FloorFinds.chessman(kit, Vector3(-7.1, 0.0, 8.0), 0.6, false, Color("9a7a50"))
	FloorFinds.coins(kit, Vector3(4.6, 0.0, 9.8), 3)
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.8, 0.1))
