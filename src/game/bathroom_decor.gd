class_name BathroomDecor
extends RefCounted
## Builds the bathroom around the bath mat: the tiled floor, the washing machine the bugs
## come out from under, the tub with the ducks, the sink, the drain, the laundry basket as
## the toy box and what fell off the shelf.

const HALF: Vector2 = RoomDecor.RUG_HALF
const WHITE: Color = Color("f4f6f4")
const WALL: Color = Color("f2b8a8")
const TILE_LINE: Color = Color("fbe3d8")
const WOOD: Color = Color("e0b27a")
const STEEL: Color = Color("cfd6df")
const WATER: Color = Color("9fdcf0")
const DUCK: Color = Color("ffd02e")


static func build(parent: Node3D) -> void:
	RoomDecor.add_plane(parent, Vector2(90.0, 90.0), 0.0, GameMaterials.bath_tiles())
	RoomDecor.add_plane(parent, HALF * 2.0, 0.006, GameMaterials.bath_mat())
	# Furniture at the edges casts no shadow: it would lie as a dark band over the mat.
	var white: MeshInstance3D = RoomDecor.add(parent, _back_row(), GameMaterials.plastic())
	var side: MeshInstance3D = RoomDecor.add(parent, _side_row(), GameMaterials.matte())
	for big: MeshInstance3D in [white, side]:
		big.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RoomDecor.add(parent, _basket(), GameMaterials.matte())
	RoomDecor.add(parent, _things(), GameMaterials.plastic())
	var dark: MeshInstance3D = RoomDecor.add(parent, _darkness(), RoomDecor.dark_material())
	dark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _entry(index: int) -> Vector3:
	return RoomSpace.cell_center(RoomCatalog.entries(RoomCatalog.Room.BATHROOM)[index])


## Under the washing machine and down the drain.
static func _darkness() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.box(Vector3(_entry(0).x, 0.45, -HALF.y - 2.95), Vector3(4.4, 0.9, 4.0), Color.WHITE)
	kit.cylinder(Vector3(HALF.x + 0.75, 0.016, _entry(1).z), 0.68, 0.02, Color.WHITE, 24)
	return kit.commit()


static func _back_row() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var front: float = -HALF.y - 0.75
	var x: float = _entry(0).x
	# The washing machine on its feet, with the round window and the soap drawer.
	for side: float in [-2.1, 2.1]:
		kit.cylinder(Vector3(x + side, 0.45, front - 0.4), 0.2, 0.9, GameColors.INK, 10)
	kit.bevel_box(Vector3(x, 2.35, front - 2.2), Vector3(5.0, 3.0, 4.4), 0.2, WHITE)
	kit.cylinder(Vector3(x, 1.95, front + 0.02), 0.98, 0.16, STEEL, 28, -1.0, ToyModels.FORWARD)
	kit.cylinder(
		Vector3(x, 1.95, front + 0.1), 0.76, 0.1, Color("3a5a78"), 28, -1.0, ToyModels.FORWARD
	)
	var socks: Array[Color] = [Color("e5383b"), Color("ffc61a"), Color("3dba5c")]
	for index: int in socks.size():
		var angle: float = TAU * float(index) / 3.0
		var at: Vector3 = Vector3(x + cos(angle) * 0.35, 1.9 + sin(angle) * 0.35, front + 0.14)
		kit.ball(at, Vector3(0.28, 0.24, 0.06), socks[index], 10, 5)
	kit.box(Vector3(x - 1.6, 3.2, front + 0.02), Vector3(1.3, 0.5, 0.08), Color("dfe5e6"))
	for knob: int in 3:
		kit.cylinder(
			Vector3(x + 0.5 + float(knob) * 0.6, 3.2, front + 0.06),
			0.18,
			0.14,
			Color("53b9ff") if knob < 2 else Color("ff6b5e"),
			14,
			-1.0,
			ToyModels.FORWARD
		)
	# The tub to the left: a long white rim with foam and two ducks.
	var tub: float = x - 8.6
	kit.bevel_box(Vector3(tub, 0.95, front - 2.2), Vector3(11.2, 1.9, 4.4), 0.25, WHITE)
	kit.box(Vector3(tub, 1.93, front - 2.2), Vector3(10.2, 0.06, 3.4), WATER)
	for bubble: int in 26:
		var t: float = float(bubble) / 25.0
		var size: float = 0.34 + 0.2 * absf(sin(float(bubble) * 2.7))
		kit.ball(
			Vector3(
				tub + lerpf(-4.8, 4.8, t), 1.95, front - 1.4 - 1.5 * absf(sin(float(bubble) * 1.9))
			),
			Vector3.ONE * size,
			Color.WHITE if bubble % 3 != 0 else Color("dff3fb"),
			10,
			6
		)
	_duck(kit, Vector3(tub + 2.4, 2.35, front - 0.9), 1.25, 0.4)
	_duck(kit, Vector3(tub - 2.6, 2.3, front - 1.3), 0.95, -0.5)
	kit.box(Vector3(tub, 1.1, front + 0.03), Vector3(9.8, 0.12, 0.06), Color("53b9ff"))
	# A stool with towels to the right and the wall.
	var stool: float = x + 5.2
	kit.box(Vector3(stool, 1.3, front - 1.4), Vector3(2.8, 0.22, 2.2), WOOD)
	for side: float in [-1.1, 1.1]:
		kit.box(Vector3(stool + side, 0.6, front - 0.6), Vector3(0.24, 1.2, 0.24), WOOD)
	var towels: Array[Color] = [Color("53b9ff"), Color("fff3c4"), Color("ff8fa8")]
	for index: int in towels.size():
		var y: float = 1.62 + float(index) * 0.4
		kit.bevel_box(Vector3(stool, y, front - 1.4), Vector3(2.3, 0.38, 1.7), 0.12, towels[index])
	kit.box(Vector3(0.0, 2.6, front - 4.9), Vector3(52.0, 5.2, 0.3), WALL)
	for line: int in 12:
		kit.box(
			Vector3(-22.0 + float(line) * 4.0, 2.6, front - 4.72),
			Vector3(0.08, 5.2, 0.04),
			TILE_LINE
		)
	return kit.commit()


## The sink cupboard, a shelf with rolls and the wall on the left.
static func _side_row() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var x: float = -HALF.x - 1.3
	var depth: float = 3.6
	var mid: float = x - depth * 0.5
	kit.box(Vector3(mid - 0.2, 0.3, -2.2), Vector3(depth, 0.6, 7.0), Color("b98a5a"))
	kit.box(Vector3(mid, 1.3, -2.2), Vector3(depth, 1.5, 7.2), WOOD)
	for door: int in 3:
		var z: float = -4.5 + float(door) * 2.3
		kit.box(Vector3(x + 0.04, 1.3, z), Vector3(0.08, 1.2, 2.05), WOOD.lightened(0.25))
		kit.ball(Vector3(x + 0.14, 1.5, z + 0.75), Vector3.ONE * 0.11, STEEL, 8, 5)
	kit.box(Vector3(mid, 2.14, -2.2), Vector3(depth + 0.2, 0.18, 7.5), WHITE)
	# The basin with its tap, a cup with tooth brushes and the soap.
	kit.cylinder(Vector3(mid + 0.2, 2.4, -2.4), 1.0, 0.45, WHITE, 24, 1.45)
	kit.cylinder(Vector3(mid + 0.2, 2.6, -2.4), 1.22, 0.06, WATER, 24)
	kit.cylinder(Vector3(mid - 1.2, 2.8, -2.4), 0.13, 1.1, STEEL, 10)
	kit.box(Vector3(mid - 0.7, 3.3, -2.4), Vector3(1.2, 0.2, 0.24), STEEL)
	kit.cylinder(Vector3(mid + 0.8, 2.6, 0.2), 0.34, 0.7, Color("7fd0ff"), 14, 0.4)
	for brush: int in 2:
		var lean: Basis = Basis(Vector3.RIGHT, 0.3 - 0.6 * float(brush))
		var color: Color = Color("ff6b5e") if brush == 0 else Color("3dba5c")
		kit.box(
			Vector3(mid + 0.8, 3.15, 0.05 + float(brush) * 0.3), Vector3(0.1, 1.0, 0.1), color, lean
		)
	kit.bevel_box(Vector3(mid + 0.9, 2.4, -4.9), Vector3(0.9, 0.34, 1.3), 0.12, Color("ff8fa8"))
	# A tower of paper rolls and a plant on a low shelf.
	kit.box(Vector3(mid + 0.4, 0.75, 5.0), Vector3(2.6, 0.2, 5.0), WOOD)
	for side: float in [2.7, 7.3]:
		kit.box(Vector3(mid + 0.4, 0.35, side), Vector3(2.4, 0.7, 0.2), WOOD)
	for roll: int in 5:
		var row: int = 0 if roll < 3 else 1
		var z: float = 3.6 + float(roll % 3) * 1.15 + (0.55 if row == 1 else 0.0)
		_roll(kit, Vector3(mid + 0.5, 1.3 + float(row) * 0.95, z), 0.55, Basis.IDENTITY)
	kit.cylinder(Vector3(mid + 0.5, 1.2, 6.9), 0.4, 0.7, Color("ff8a5c"), 14, 0.52)
	for leaf: int in 7:
		var angle: float = TAU * float(leaf) / 7.0
		var lean: Basis = Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, 0.7)
		kit.ball(
			Vector3(mid + 0.5, 1.6, 6.9) + lean * Vector3(0.0, 0.55, 0.0),
			Vector3(0.2, 0.65, 0.08),
			Color("3f9e5a").lightened(0.1 * float(leaf % 3)),
			8,
			5,
			lean
		)
	kit.box(Vector3(x - depth - 0.1, 2.6, 0.0), Vector3(0.3, 5.2, 52.0), WALL)
	for line: int in 12:
		kit.box(
			Vector3(x - depth + 0.08, 2.6, -22.0 + float(line) * 4.0),
			Vector3(0.04, 5.2, 0.08),
			TILE_LINE
		)
	return kit.commit()


static func _duck(kit: MeshKit, at: Vector3, s: float, turn: float) -> void:
	var way: Basis = Basis(Vector3.UP, turn)
	kit.ball(at, Vector3(0.42, 0.32, 0.55) * s, DUCK, 14, 8, way)
	kit.ball(at + way * Vector3(0.0, 0.45, 0.3) * s, Vector3.ONE * 0.28 * s, DUCK, 12, 7)
	kit.ball(
		at + way * Vector3(0.0, 0.42, 0.6) * s,
		Vector3(0.14, 0.06, 0.14) * s,
		Color("ff8a1f"),
		8,
		5,
		way
	)
	for side: float in [-1.0, 1.0]:
		kit.ball(
			at + way * Vector3(side * 0.13, 0.54, 0.52) * s,
			Vector3.ONE * 0.05 * s,
			GameColors.INK,
			6,
			4
		)
		kit.ball(
			at + way * Vector3(side * 0.38, 0.06, -0.08) * s,
			Vector3(0.1, 0.18, 0.3) * s,
			DUCK.darkened(0.08),
			8,
			5,
			way
		)


static func _roll(kit: MeshKit, at: Vector3, size: float, turn: Basis) -> void:
	kit.cylinder(at, size, 0.9, WHITE, 18, -1.0, turn)
	kit.cylinder(at + turn * Vector3(0.0, 0.46, 0.0), size * 0.38, 0.02, WOOD.darkened(0.3), 12)


## The toy box of this room: a laundry basket with the toys in it.
static func _basket() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var goal: Vector2i = RoomCatalog.goal(RoomCatalog.Room.BATHROOM)
	var center: Vector3 = RoomSpace.cell_center(goal) + Vector3(0.0, 0.0, 0.42)
	var blue: Color = Color("3f9fe0")
	var wide: float = 1.9
	var deep: float = 1.25
	kit.box(center + Vector3(0.0, 0.03, 0.0), Vector3(wide, 0.06, deep), blue.darkened(0.45))
	for row: int in 3:
		var y: float = 0.1 + float(row) * 0.23
		var tone: Color = blue.lightened(0.12 * float(row))
		kit.box(center + Vector3(0.0, y, deep * 0.5), Vector3(wide + 0.1, 0.12, 0.1), tone)
		for side: float in [-1.0, 1.0]:
			kit.box(center + Vector3(side * wide * 0.5, y, 0.0), Vector3(0.1, 0.12, deep), tone)
			if row < 2:
				kit.box(
					center + Vector3(side * 0.66, y, -deep * 0.5), Vector3(0.56, 0.12, 0.1), tone
				)
	for post: int in 7:
		var x: float = -wide * 0.5 + wide * float(post) / 6.0
		kit.box(center + Vector3(x, 0.32, deep * 0.5), Vector3(0.1, 0.6, 0.12), blue)
	for side: float in [-1.0, 1.0]:
		for post: int in 3:
			var z: float = -deep * 0.5 + deep * float(post) * 0.5
			kit.box(center + Vector3(side * wide * 0.5, 0.32, z), Vector3(0.12, 0.6, 0.1), blue)
		kit.box(
			center + Vector3(side * (wide * 0.5 + 0.1), 0.64, 0.0), Vector3(0.14, 0.12, 0.6), WHITE
		)
	# Clothes and the toys between them.
	kit.ball(center + Vector3(-0.5, 0.36, 0.2), Vector3(0.45, 0.3, 0.4), Color("ff8fa8"), 10, 6)
	kit.ball(center + Vector3(0.5, 0.34, 0.1), Vector3(0.45, 0.28, 0.45), WHITE, 10, 6)
	kit.ball(center + Vector3(0.45, 0.66, 0.2), Vector3.ONE * 0.26, Color("e5383b"), 12, 7)
	kit.box(
		center + Vector3(0.0, 0.5, 0.32),
		Vector3(0.36, 0.36, 0.36),
		Color("3dba5c"),
		Basis(Vector3.UP, 0.5)
	)
	_duck(kit, center + Vector3(-0.5, 0.68, 0.15), 0.5, PI + 0.4)
	return kit.commit()


## The drain and the things on the floor around the mat.
static func _things() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var drain: Vector3 = Vector3(HALF.x + 0.75, 0.03, _entry(1).z)
	for piece: int in 24:
		var angle: float = TAU * float(piece) / 24.0
		kit.box(
			drain + Vector3(cos(angle) * 0.74, 0.0, sin(angle) * 0.74),
			Vector3(0.14, 0.08, 0.21),
			STEEL,
			Basis(Vector3.UP, -angle)
		)
	# Its grate was pushed aside.
	var lid: Vector3 = drain + Vector3(1.25, 0.05, 1.0)
	kit.cylinder(lid, 0.7, 0.06, STEEL, 24)
	for slot: int in 5:
		kit.box(
			lid + Vector3(-0.4 + float(slot) * 0.2, 0.04, 0.0),
			Vector3(0.08, 0.02, 0.9 - 0.2 * absf(float(slot) - 2.0)),
			GameColors.INK
		)
	_duck(kit, Vector3(8.5, 0.34, -6.0), 1.0, -0.9)
	_duck(kit, Vector3(7.5, 0.22, -7.4), 0.65, -0.3)
	# A bar of soap, the tooth paste, a sponge and a roll that ran away.
	kit.bevel_box(Vector3(8.2, 0.22, 1.6), Vector3(0.9, 0.44, 1.4), 0.14, Color("ff8fa8"))
	for bubble: int in 4:
		kit.ball(
			Vector3(7.6 + sin(float(bubble) * 2.3) * 0.5, 0.14, 2.6 + float(bubble) * 0.3),
			Vector3.ONE * (0.12 + 0.05 * float(bubble % 2)),
			Color("dff3fb"),
			8,
			5
		)
	var tube: Basis = Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, PI * 0.5)
	kit.cylinder(Vector3(8.4, 0.28, 5.0), 0.3, 1.5, WHITE, 12, 0.22, tube)
	kit.cylinder(
		Vector3(8.4, 0.28, 5.0) + tube * Vector3(0.0, 0.0, 0.0),
		0.31,
		0.5,
		Color("e5383b"),
		12,
		0.28,
		tube
	)
	kit.cylinder(
		Vector3(8.4, 0.28, 5.0) + tube * Vector3(0.0, 0.88, 0.0),
		0.16,
		0.26,
		Color("53b9ff"),
		10,
		-1.0,
		tube
	)
	kit.bevel_box(Vector3(8.0, 0.25, 8.2), Vector3(1.4, 0.5, 0.9), 0.1, Color("ffd65a"))
	_roll(kit, Vector3(-7.4, 0.5, 9.6), 0.5, Basis(Vector3.BACK, PI * 0.5))
	kit.box(Vector3(-6.2, 0.02, 10.2), Vector3(2.4, 0.02, 0.85), WHITE, Basis(Vector3.UP, 0.3))
	_duck(kit, Vector3(3.4, 0.3, 10.3), 0.85, 0.5)
	return kit.commit()
