class_name KitchenDecor
extends RefCounted
## The kitchen at night: a lamp over the worktop, two tall windows, copper pans, a stove with the
## last embers, a hole gnawed under the cupboards and a linen cloth on the floor.

const PAINT: Color = Color("4a625c")
const WOOD: Color = Color("6e4c32")
const BRASS: Color = Color("a8853f")
const LAMP: Vector3 = Vector3(-9.0, 6.9, 1.2)


static func build(room: Node3D, walls: Node3D, tall: Node3D) -> void:
	var ground: Dictionary = {
		"style": 0,
		"size": 2.3,
		"tone_a": Color("56606a"),
		"tone_b": Color("343c46"),
		"joint": Color("12151a"),
		"gloss": 0.5,
	}
	var rug: Dictionary = {
		"style": 1,
		"field": Color("8b8674"),
		"field_b": Color("7a7667"),
		"trim": Color("3c4a63"),
		"trim_b": Color("7a352c"),
	}
	RoomDecor.floors(room, ground, rug)
	_walls(walls)
	_furniture(room)
	_things(room)
	var kit: MeshKit = MeshKit.new()
	RoomProps.fruit(kit, Vector3(-4.6, 0.0, 12.2), 1.1, Color("8b7d3a"))
	FloorFinds.keys(kit, Vector3(4.4, 0.0, 12.2), 1.0)
	RoomDecor.add(tall, kit.commit(), GameMaterials.prop(0.8, 0.16))


static func _walls(walls: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-11.6, -1.8, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, -1.8, -13.3))
	var look: Dictionary = {
		"style": 1,
		"base": Color("55625f"),
		"second": Color("7a8378"),
		"panel_height": 0.0,
		"shine": Vector3(1.5, 0.94, 0.52),
		"shine_at": Vector2(LAMP.z, 7.4),
		"shine_size": 0.018,
		"corner": -13.3,
	}
	side.paper(walls, look)
	look.merge(
		{"shine_at": Vector2(-3.0, 7.0), "shine": Vector3(0.8, 0.5, 0.28), "corner": -11.6}, true
	)
	back.paper(walls, look)
	for middle: float in [-8.6, 0.4]:
		var moon: Vector2 = Vector2(0.74 if middle > -1.0 else 2.0, 0.6)
		side.window(
			walls, Vector2(middle, 9.0), Vector2(5.0, 5.6), Color("756c60"), {"disc_at": moon}
		)
	# Copper pans on a rail and a shelf of jars.
	side.kit.finish(MeshKit.Finish.STEEL)
	side.rod(Vector3(4.4, 10.9, 0.5), Vector3(12.4, 10.9, 0.5), 0.07, Color("6a6c6f"))
	for pan: int in 4:
		var x: float = 5.2 + 2.0 * float(pan)
		var big: float = 0.95 - 0.12 * float(pan)
		side.kit.finish(MeshKit.Finish.STEEL)
		side.rod(Vector3(x, 10.9, 0.55), Vector3(x, 9.3, 0.55), 0.075, Color("6d665d"))
		side.kit.finish(MeshKit.Finish.BRASS)
		side.peg(Vector3(x, 9.3 - big, 0.5), big, 0.3, Color("b8693c"), 30)
		side.peg(Vector3(x, 9.3 - big, 0.67), big * 0.86, 0.05, Color("8f5330"), 30)
	back.shelf(Vector3(2.0, 8.6, 0.0), 15.0, 1.7, WOOD)
	var glass: Array[Color] = [Color("3f5a49"), Color("6a4327"), Color("4d646e")]
	for jar: int in 7:
		var foot: Vector3 = back.to_room(Vector3(-4.4 + 2.0 * float(jar), 8.72, 0.95))
		RoomProps.bottle(
			back.kit, foot, 0.75 + 0.12 * float(jar % 3), glass[jar % 3], Color("b3a88a")
		)
	_cuckoo(back, Vector3(-5.6, 12.2, 0.2))
	side.finish_into(walls)
	back.finish_into(walls)


## A clock with weights on chains.
static func _cuckoo(wall: WallKit, at: Vector3) -> void:
	wall.kit.finish(MeshKit.Finish.WOOD)
	wall.box(at, Vector3(1.7, 2.0, 0.5), Color("4a3222"))
	for side: float in [-1.0, 1.0]:
		wall.box(
			at + Vector3(side * 0.62, 1.32, 0.0),
			Vector3(1.7, 0.22, 0.8),
			Color("5c3f2a"),
			-side * 0.75
		)
	wall.kit.finish(MeshKit.Finish.CLOTH)
	wall.peg(at + Vector3(0.0, -0.1, 0.28), 0.6, 0.06, Color("b5ab8e"), 24)
	wall.kit.finish(MeshKit.Finish.BRASS)
	for weight: float in [-0.35, 0.35]:
		wall.rod(
			at + Vector3(weight, -1.0, 0.0), at + Vector3(weight, -3.2 - weight, 0.0), 0.02, BRASS
		)
		wall.rod(
			at + Vector3(weight, -3.2 - weight, 0.0),
			at + Vector3(weight, -4.0 - weight, 0.0),
			0.12,
			BRASS
		)
	wall.kit.finish(MeshKit.Finish.CLOTH)
	wall.rod(at + Vector3(0.0, -0.1, 0.33), at + Vector3(0.1, 0.32, 0.33), 0.03, GameColors.INK)
	wall.rod(at + Vector3(0.0, -0.1, 0.33), at + Vector3(-0.26, -0.2, 0.33), 0.035, GameColors.INK)


static func _furniture(room: Node3D) -> void:
	var kit: MeshKit = MeshKit.new()
	var paint: Color = PAINT
	var top: Color = Color("6e4c32")
	var hole: float = RoomDecor.entry(RoomCatalog.Room.KITCHEN, 1).z
	var x: float = -RoomDecor.RUG_HALF.x - 1.3
	RoomProps.cupboards(kit, Vector3(x, 0.0, hole + 2.3), 25.0, 10, paint, top, BRASS)
	kit.finish(MeshKit.Finish.WOOD)
	# The board below has a hole gnawed into it.
	kit.box(Vector3(x - 0.3, 0.34, hole - 6.0), Vector3(0.3, 0.7, 10.3), paint.darkened(0.5))
	kit.box(Vector3(x - 0.3, 0.34, hole + 8.1), Vector3(0.3, 0.7, 14.5), paint.darkened(0.5))
	for tooth: int in 7:
		var side: float = -1.0 if tooth % 2 == 0 else 1.0
		kit.box(
			Vector3(
				x - 0.3, 0.12 + 0.1 * float(tooth), hole + side * (0.78 + 0.05 * float(tooth % 3))
			),
			Vector3(0.31, 0.11, 0.2),
			paint.darkened(0.45),
			Basis(Vector3.RIGHT, 0.3 * side)
		)
	# The dresser at the far end, on feet: the first entry leads under it.
	var door: float = RoomDecor.entry(RoomCatalog.Room.KITCHEN, 0).x
	var front: float = -RoomDecor.RUG_HALF.y - 0.75
	kit.box(Vector3(door + 3.4, 1.95, front - 2.3), Vector3(17.0, 2.1, 4.4), paint.darkened(0.1))
	kit.box(Vector3(door + 3.4, 3.08, front - 2.2), Vector3(17.2, 0.18, 4.7), top)
	for drawer: int in 6:
		var at: float = door - 3.6 + 2.8 * float(drawer)
		kit.box(Vector3(at, 1.95, front - 0.06), Vector3(2.6, 1.8, 0.1), paint)
		kit.box(Vector3(at, 1.95, front - 0.01), Vector3(2.1, 1.3, 0.08), paint.lightened(0.05))
		kit.finish(MeshKit.Finish.BRASS)
		kit.ball(Vector3(at + 0.9, 2.05, front + 0.06), Vector3.ONE * 0.12, BRASS, 10, 6)
		kit.finish(MeshKit.Finish.WOOD)
	for foot: float in [-2.6, 2.4, 8.0]:
		kit.cylinder(
			Vector3(door + foot, 0.45, front - 0.4), 0.22, 0.9, top.darkened(0.2), 12, 0.32
		)
	_stove(kit, Vector3(x + 0.12, 0.0, -7.6))
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.5, 0.25), false)
	var dark: MeshKit = MeshKit.new()
	dark.box(Vector3(door + 3.4, 0.45, front - 3.0), Vector3(17.0, 0.9, 4.0), Color("050506"))
	dark.box(Vector3(x - 0.6, 0.4, hole), Vector3(0.4, 0.8, 1.7), Color("050506"))
	RoomDecor.add_dark(room, dark)


## What stands on the worktop, hangs over it and lies around the rug.
static func _things(room: Node3D) -> void:
	var kit: MeshKit = MeshKit.new()
	var x: float = -RoomDecor.RUG_HALF.x - 1.3
	var high: float = 2.31
	var lamp: MeshKit = MeshKit.new()
	RoomProps.lamp(lamp, LAMP, 1.1, Color("4a665c"), 9.0)
	RoomDecor.add(room, lamp.commit(), GameMaterials.prop(0.8, 0.16), false)
	RoomProps.bottle(kit, Vector3(x - 1.5, high, -5.2), 0.95, Color("35523f"), Color("b8ab8a"))
	RoomProps.bottle(kit, Vector3(x - 2.1, high, -6.1), 0.8, Color("6a4327"), Color("a08a60"))
	RoomProps.pot(kit, Vector3(x - 1.7, high, -3.2), 0.95, Color("b8693c"), MeshKit.Finish.BRASS)
	RoomProps.mug(kit, Vector3(x - 0.9, high, -1.2), 0.62, Color("9aa0a4"), Color("1c120b"), 0.8)
	# A bowl of pears.
	kit.finish(MeshKit.Finish.STONE)
	kit.turned(
		Vector3(x - 1.5, high, 4.2),
		(
			[
				Vector2(0.4, 0.0),
				Vector2(0.45, 0.08),
				Vector2(0.95, 0.42),
				Vector2(1.12, 0.62),
				Vector2(1.04, 0.6),
				Vector2(0.5, 0.2)
			]
			as Array[Vector2]
		),
		Color("8b887c"),
		26
	)
	var skins: Array[Color] = [Color("8b7d3a"), Color("6f6f34"), Color("8a5a2c")]
	for pear: int in 5:
		var a: float = TAU * float(pear) / 5.0
		RoomProps.fruit(
			kit,
			Vector3(x - 1.5 + cos(a) * 0.5, high + 0.32, 4.2 + sin(a) * 0.5),
			0.85,
			skins[pear % 3]
		)
	# A board with a heel of bread and a knife.
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(
		Vector3(x - 1.4, high + 0.06, 8.2),
		Vector3(1.9, 0.12, 2.8),
		Color("8a6440"),
		Basis(Vector3.UP, 0.15)
	)
	kit.finish(MeshKit.Finish.STONE)
	kit.ball(Vector3(x - 1.5, high + 0.42, 7.8), Vector3(0.62, 0.44, 0.9), Color("8a5a30"), 14, 8)
	kit.finish(MeshKit.Finish.STEEL)
	kit.box(
		Vector3(x - 0.75, high + 0.15, 8.4),
		Vector3(0.2, 0.03, 1.3),
		Color("9a9da0"),
		Basis(Vector3.UP, 0.3)
	)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(
		Vector3(x - 1.02, high + 0.16, 7.5),
		Vector3(0.18, 0.1, 0.7),
		Color("2a1c14"),
		Basis(Vector3.UP, 0.3)
	)
	RoomProps.candle(kit, Vector3(x - 0.8, high, 11.4), 0.7, 0.16)
	RoomProps.chest(kit, RoomDecor.goal(RoomCatalog.Room.KITCHEN), Color("6b4a30"), BRASS)
	# On the floor: a plate, a tin with a key, a fork, corks, a match box.
	kit.finish(MeshKit.Finish.STONE)
	kit.turned(
		Vector3(-0.9, 0.0, 9.8),
		(
			[
				Vector2(0.55, 0.0),
				Vector2(0.7, 0.05),
				Vector2(1.05, 0.14),
				Vector2(1.03, 0.17),
				Vector2(0.62, 0.08),
				Vector2(0.0, 0.07)
			]
			as Array[Vector2]
		),
		Color("a3a093"),
		28
	)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(Vector3(-1.5, 0.2, 9.2), Vector3(0.9, 0.12, 10.9), 0.07, 0.1, Color("9a9da0"), 6)
	RoomProps.trunk(kit, Vector3(4.9, 0.0, 10.4), Vector3(1.1, 0.5, 1.7), Color("6e6a55"), 0.4)
	for cork: int in 3:
		kit.finish(MeshKit.Finish.WOOD)
		var at: Vector3 = Vector3(7.5 + 0.3 * float(cork), 0.16, 2.0 - 1.1 * float(cork))
		var lie: Vector3 = Vector3(sin(float(cork) * 2.0), 0.0, cos(float(cork) * 2.0)) * 0.24
		kit.rod(at - lie, at + lie, 0.15, 0.17, Color("a07c52"), 12)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(Vector3(-7.1, 0.07, 6.6), Vector3(-7.2, 0.07, 3.4), 0.08, 0.07, Color("8d9092"), 6)
	kit.ball(Vector3(-7.2, 0.12, 3.0), Vector3(0.24, 0.08, 0.38), Color("8d9092"), 12, 6)
	FloorFinds.spool(kit, Vector3(7.6, 0.0, -2.6), 1.1, Color("6b2a26"), 0.7)
	FloorFinds.coins(kit, Vector3(7.7, 0.0, 5.6), 5)
	RoomProps.grinder(kit, Vector3(-5.2, 0.0, 10.4), 1.35)
	_mouse_trap(kit, Vector3(-7.0, 0.0, -4.4))
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.8, 0.16))


## The iron stove in the row of cupboards. Embers glow behind its grate.
static func _stove(kit: MeshKit, at: Vector3) -> void:
	var iron: Color = Color("3a3c40")
	kit.finish(MeshKit.Finish.STEEL)
	kit.box(at + Vector3(-1.4, 1.35, 0.0), Vector3(2.8, 1.75, 3.2), iron)
	kit.box(at + Vector3(-1.4, 2.3, 0.0), Vector3(3.0, 0.2, 3.4), iron.lightened(0.1))
	kit.finish(MeshKit.Finish.LAMP)
	kit.box(at + Vector3(0.0, 1.2, 0.0), Vector3(0.06, 0.66, 1.3), Color("ff6a2a"))
	kit.finish(MeshKit.Finish.STEEL)
	for bar: int in 7:
		var z: float = -0.6 + 0.2 * float(bar)
		kit.box(at + Vector3(0.05, 1.2, z), Vector3(0.05, 0.7, 0.09), Color("202226"))
	for side: float in [-1.0, 1.0]:
		kit.box(
			at + Vector3(0.05, 1.2 + side * 0.42, 0.0),
			Vector3(0.08, 0.14, 1.7),
			iron.lightened(0.14)
		)
		kit.box(
			at + Vector3(0.05, 1.2, side * 0.76), Vector3(0.08, 0.98, 0.16), iron.lightened(0.14)
		)
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(at + Vector3(0.2, 1.95, -1.4), at + Vector3(0.2, 1.95, 1.4), 0.05, 0.05, BRASS, 8)
	kit.finish(MeshKit.Finish.STEEL)
	# A black kettle on top.
	var kettle: Array[Vector2] = [
		Vector2(0.62, 0.0),
		Vector2(0.74, 0.16),
		Vector2(0.66, 0.6),
		Vector2(0.3, 0.86),
		Vector2(0.1, 0.9),
		Vector2(0.0, 1.04)
	]
	kit.turned(at + Vector3(-1.2, 2.4, 0.3), kettle, iron.lightened(0.06), 20)
	kit.rod(at + Vector3(-1.2, 2.8, 0.9), at + Vector3(-1.2, 3.3, 1.45), 0.14, 0.07, iron, 8)


static func _mouse_trap(kit: MeshKit, at: Vector3) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(at + Vector3(0.0, 0.06, 0.0), Vector3(0.8, 0.12, 1.7), Color("8a6a48"))
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-0.3, 0.3]:
		kit.rod(
			at + Vector3(side, 0.15, 0.0),
			at + Vector3(side, 0.18, 0.7),
			0.03,
			0.03,
			Color("8d9094"),
			5
		)
	kit.rod(
		at + Vector3(-0.3, 0.18, 0.7), at + Vector3(0.3, 0.18, 0.7), 0.03, 0.03, Color("8d9094"), 5
	)
	kit.rod(
		at + Vector3(-0.34, 0.16, 0.0),
		at + Vector3(0.34, 0.16, 0.0),
		0.06,
		0.06,
		Color("8d9094"),
		7
	)
	kit.finish(MeshKit.Finish.WAX)
	kit.ball(at + Vector3(0.0, 0.2, -0.45), Vector3(0.14, 0.1, 0.12), Color("b9963f"), 8, 5)
