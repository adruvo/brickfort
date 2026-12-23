class_name BedroomDecor
extends RefCounted
## The bedroom after dark: a wall lamp, the moon between heavy curtains, light under the door to the
## hall, the bed the bugs come from under, and the box of old toys they are after.

const ROOM: int = RoomCatalog.Room.BEDROOM
const WOOD: Color = Color("57402f")
const BED: Color = Color("5a3d29")
const PAINT: Color = Color("5c5145")
const BRASS: Color = Color("a8853f")
## The lamp on the wall between window and door.
const LAMP: Vector3 = Vector3(-6.75, 7.0, -0.15)


static func build(room: Node3D, walls: Node3D, tall: Node3D) -> void:
	var ground: Dictionary = {
		"style": 1,
		"size": 1.7,
		"tone_a": Color("6b4a33"),
		"tone_b": Color("533828"),
		"joint": Color("120d0a"),
		"gloss": 0.5,
		"dusty": 0.14,
	}
	var rug: Dictionary = {
		"style": 0,
		"field": Color("85795f"),
		"field_b": Color("7a7059"),
		"trim": Color("5c2422"),
		"trim_b": Color("25344a"),
	}
	RoomDecor.floors(room, ground, rug)
	_walls(walls)
	_bed(room)
	_door(room)
	_things(room)
	_tall_things(tall)


static func _walls(walls: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-7.98, 0.0, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, 0.0, -18.4))
	var look: Dictionary = {
		"style": 0,
		"base": Color("49626a"),
		"second": Color("3b515a"),
		"panel": Color("54473b"),
		"panel_height": 3.4,
		"shine": Vector3(1.7, 0.98, 0.48),
		"shine_at": Vector2(LAMP.z, 7.4),
		"shine_size": 0.022,
		"corner": -18.4,
	}
	side.paper(walls, look)
	look.merge(
		{"shine_at": Vector2(-4.0, 8.0), "shine": Vector3(0.7, 0.42, 0.22), "corner": -7.98}, true
	)
	back.paper(walls, look)
	side.window(
		walls,
		Vector2(-5.4, 8.4),
		Vector2(6.0, 6.8),
		WOOD.lightened(0.12),
		{"disc_at": Vector2(0.66, 0.68)}
	)
	side.kit.finish(MeshKit.Finish.BRASS)
	side.rod(Vector3(-10.6, 12.7, 0.75), Vector3(-0.4, 12.7, 0.75), 0.1, BRASS)
	for way: float in [-1.0, 1.0]:
		side.curtain(
			Vector3(-5.4 + way * 3.4, 12.6, 0.75), 3.4, 10.4, way, Color("6a3431"), Color("8c7347")
		)
	# A ship in a bottle on the sill, a shelf of books, a map of the garden and a clock.
	_bottled_ship(side, Vector3(-6.4, 4.65, 0.7))
	side.frame(Vector2(11.6, 11.3), Vector2(4.6, 3.0), Color("3f2b1f"), Color("9a8f70"))
	_map_lines(side, Vector2(11.6, 11.3))
	side.shelf(Vector3(11.4, 7.4, 0.0), 7.4, 1.5, WOOD)
	var spines: Array[Color] = [Color("6a3431"), Color("3b515a"), Color("7a6238"), Color("465a42")]
	side.books(Vector3(7.9, 7.52, 0.0), spines, 9)
	RoomProps.bottle(
		side.kit, side.to_room(Vector3(12.4, 7.52, 0.8)), 0.8, Color("3a5348"), Color("a39573")
	)
	RoomProps.candle(side.kit, side.to_room(Vector3(13.6, 7.52, 0.8)), 0.8, 0.17)
	FloorFinds.web(
		side.kit,
		side.to_room(Vector3(18.2, 14.5, 0.1)),
		side.turn * Vector3(-4.4, 0.0, 0.1),
		side.turn * Vector3(0.0, -3.8, 0.1)
	)
	_headboard(back)
	side.finish_into(walls)
	back.finish_into(walls, 0.3)


## The bed is as big as a house: a carved headboard with posts and two pillows.
static func _headboard(back: WallKit) -> void:
	back.kit.finish(MeshKit.Finish.WOOD)
	back.box(Vector3(-2.0, 3.6, 0.5), Vector3(16.6, 6.0, 0.4), BED.darkened(0.12))
	back.box(Vector3(-2.0, 6.7, 0.55), Vector3(17.4, 0.4, 0.7), BED.lightened(0.05))
	for bar: int in 5:
		var x: float = -8.4 + 3.2 * float(bar)
		back.box(Vector3(x, 4.7, 0.72), Vector3(2.7, 2.7, 0.1), BED.lightened(0.05))
		back.box(Vector3(x, 4.7, 0.78), Vector3(2.1, 2.1, 0.12), BED.darkened(0.1))
	var post: Array[Vector2] = [
		Vector2(0.45, 0.0),
		Vector2(0.42, 5.8),
		Vector2(0.55, 6.1),
		Vector2(0.36, 6.5),
		Vector2(0.5, 7.0),
		Vector2(0.0, 7.6)
	]
	for x: float in [-10.5, 6.5]:
		back.kit.turned(back.to_room(Vector3(x, 0.0, 0.5)), post, BED.lightened(0.05), 16)
	back.frame(Vector2(-6.2, 11.2), Vector2(3.0, 3.8), Color("6d5530"), Color("7d8072"))
	_portrait(back, Vector2(-6.2, 11.2))
	back.frame(Vector2(1.9, 10.8), Vector2(4.4, 2.8), Color("3f2b1f"), Color("66706c"))
	back.kit.finish(MeshKit.Finish.CLOTH)
	back.box(Vector3(1.9, 10.2, 0.1), Vector3(4.3, 1.4, 0.05), Color("3f4a3b"))
	back.ball(Vector3(3.0, 11.3, 0.05), Vector3(0.4, 0.4, 0.08), Color("b4a67c"))
	for pillow: float in [-5.8, 1.6]:
		back.ball(Vector3(pillow, 3.4, 2.2), Vector3(3.3, 0.95, 1.5), Color("a8a496"))


## Somebody long gone looks out of the frame: a dark coat and a pale oval, no more.
static func _portrait(wall: WallKit, at: Vector2) -> void:
	wall.kit.finish(MeshKit.Finish.CLOTH)
	wall.box(Vector3(at.x, at.y, 0.1), Vector3(2.5, 3.3, 0.03), Color("3b3a31"))
	wall.ball(Vector3(at.x, at.y - 1.2, 0.08), Vector3(1.05, 0.95, 0.1), Color("1e1d1f"))
	wall.ball(Vector3(at.x, at.y + 0.25, 0.1), Vector3(0.42, 0.58, 0.1), Color("a08a70"))
	wall.ball(Vector3(at.x, at.y + 0.68, 0.11), Vector3(0.47, 0.3, 0.1), Color("2a221c"))


static func _map_lines(wall: WallKit, at: Vector2) -> void:
	var ink: Color = Color("5a4630")
	wall.kit.finish(MeshKit.Finish.CLOTH)
	var land: Array[Vector2] = [
		Vector2(-1.9, 0.2),
		Vector2(-1.3, 0.9),
		Vector2(-0.3, 0.7),
		Vector2(0.4, 1.1),
		Vector2(1.5, 0.5),
		Vector2(1.7, -0.5),
		Vector2(0.7, -0.9),
		Vector2(-0.6, -0.6),
		Vector2(-1.4, -1.0)
	]
	for point: int in land.size():
		var a: Vector2 = land[point] + at
		var b: Vector2 = land[(point + 1) % land.size()] + at
		wall.rod(Vector3(a.x, a.y, 0.1), Vector3(b.x, b.y, 0.1), 0.03, ink)
	for dash: int in 6:
		var x: float = -1.0 + 0.4 * float(dash)
		var y: float = 0.24 * sin(float(dash))
		wall.box(
			Vector3(at.x + x, at.y + y, 0.1),
			Vector3(0.2, 0.06, 0.02),
			Color("7a2f26"),
			0.4 * cos(float(dash))
		)


static func _bottled_ship(wall: WallKit, at: Vector3) -> void:
	wall.kit.finish(MeshKit.Finish.WOOD)
	wall.box(at + Vector3(0.0, 0.1, 0.0), Vector3(2.0, 0.2, 0.5), BED)
	wall.box(at + Vector3(0.0, 0.52, 0.0), Vector3(1.0, 0.16, 0.24), Color("6b4a30"))
	for mast: float in [-0.25, 0.2]:
		wall.rod(at + Vector3(mast, 0.5, 0.0), at + Vector3(mast, 1.35, 0.0), 0.025, BED)
		wall.kit.finish(MeshKit.Finish.CLOTH)
		wall.box(at + Vector3(mast + 0.04, 0.98, 0.03), Vector3(0.36, 0.5, 0.03), Color("b5ab8e"))
		wall.kit.finish(MeshKit.Finish.WOOD)
	wall.kit.finish(MeshKit.Finish.STEEL)
	for rib: float in [-0.85, 0.75]:
		wall.peg(at + Vector3(rib, 0.9, 0.0), 0.05, 0.6, Color("7c8a88"), 8)
	wall.rod(at + Vector3(0.8, 0.9, 0.0), at + Vector3(1.5, 0.9, 0.0), 0.16, Color("6f8580"))


static func _bed(room: Node3D) -> void:
	var kit: MeshKit = MeshKit.new()
	var front: float = -RoomDecor.RUG_HALF.y - 0.75
	kit.finish(MeshKit.Finish.WOOD)
	for x: float in [-9.6, 5.6]:
		kit.cylinder(Vector3(x, 0.65, front - 0.25), 0.3, 1.3, BED, 14, 0.4)
	kit.box(Vector3(-2.0, 1.45, front - 4.5), Vector3(16.2, 0.4, 9.0), BED)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(Vector3(-2.0, 2.0, front - 4.5), Vector3(15.8, 0.8, 8.8), Color("9b978a"))
	# The blanket lies in soft hills and falls over the edge in folds. In the middle it is pulled up:
	# there the ants march out of the dark.
	var shape: Callable = func(u: float, v: float) -> Vector3:
		var x: float = lerpf(-10.2, 6.3, u)
		var lifted: float = smoothstep(2.6, 1.5, absf(x + 0.5))
		var low: float = lerpf(0.72 + 0.09 * sin(x * 1.7), 1.86, lifted)
		var fold: float = 0.16 * sin(x * 2.3) + 0.07 * sin(x * 5.3 + 1.0)
		if v < 0.6:
			var way: float = v / 0.6
			var hill: float = 0.24 * sin(x * 0.7 + way * 5.0) * sin(way * 6.0 + x * 0.35)
			return Vector3(x, 2.68 + hill * (1.0 - way * way), lerpf(front - 6.4, front - 0.3, way))
		var fall: float = (v - 0.6) / 0.4
		var bend: float = minf(fall * 3.0, 1.0)
		var y: float = 2.68 - 0.4 * bend * bend - (2.28 - low) * maxf(fall - 0.12, 0.0) / 0.88
		return Vector3(x, y, front - 0.3 + 0.5 * sin(bend * PI * 0.5) + fold * fall)
	# Army wool with two stripes.
	var paint: Callable = func(_u: float, v: float) -> Color:
		if v > 0.94 or absf(v - 0.87) < 0.016:
			return Color("8e7c52")
		return Color("55605a")
	kit.sheet(99, 44, Vector3(0.0, 0.7, 0.7), shape, paint)
	kit.box(Vector3(-2.0, 2.74, front - 6.7), Vector3(16.3, 0.34, 1.6), Color("a8a496"))
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.35, 0.1), false)
	var dark: MeshKit = MeshKit.new()
	dark.box(Vector3(-2.0, 0.62, front - 4.2), Vector3(15.6, 1.24, 8.0), Color.BLACK)
	RoomDecor.add_dark(room, dark)


## The foot of the wall and the door, as high as a house for a toy. Light of the hall falls through
## the keyhole and under the door.
static func _door(room: Node3D) -> void:
	var kit: MeshKit = MeshKit.new()
	var x: float = -RoomDecor.RUG_HALF.x - 1.35
	var z: float = RoomDecor.DOOR_Z
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(Vector3(x - 0.02, 0.4, z - 9.1), Vector3(0.18, 0.8, 15.4), PAINT.darkened(0.15))
	kit.box(Vector3(x - 0.02, 0.4, z + 13.1), Vector3(0.18, 0.8, 23.4), PAINT.darkened(0.15))
	kit.box(Vector3(x - 0.15, 4.0, z), Vector3(0.16, 7.4, 2.4), PAINT)
	for row: int in 2:
		for side: float in [-0.52, 0.52]:
			var high: float = 2.2 if row == 0 else 2.9
			var middle: Vector3 = Vector3(x - 0.06, 1.75 if row == 0 else 4.75, z + side)
			kit.box(middle, Vector3(0.06, high, 0.8), PAINT.darkened(0.35))
			kit.box(
				middle + Vector3(0.03, 0.0, 0.0),
				Vector3(0.05, high - 0.3, 0.52),
				PAINT.lightened(0.05)
			)
	for side: float in [-1.36, 1.36]:
		kit.box(Vector3(x - 0.05, 3.95, z + side), Vector3(0.28, 7.9, 0.36), PAINT.lightened(0.04))
	kit.box(Vector3(x - 0.05, 7.95, z), Vector3(0.36, 0.5, 3.5), PAINT.lightened(0.04))
	kit.finish(MeshKit.Finish.BRASS)
	kit.box(Vector3(x - 0.04, 3.3, z + 0.98), Vector3(0.05, 0.9, 0.24), BRASS)
	kit.ball(Vector3(x + 0.12, 3.5, z + 0.98), Vector3.ONE * 0.18, BRASS, 12, 8)
	kit.finish(MeshKit.Finish.LAMP)
	kit.box(Vector3(x - 0.01, 3.08, z + 0.98), Vector3(0.02, 0.16, 0.07), Color("ffc27a"))
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.4, 0.25), false)
	# The door stays shut until bugs come through it: a black slot read as an entry before there was
	# one. RoomView opens it with the entry.
	var open: MeshKit = MeshKit.new()
	open.box(Vector3(x - 0.01, 0.14, z), Vector3(0.3, 0.28, 2.3), Color.BLACK)
	var gap: MeshInstance3D = RoomDecor.add_dark(room, open)
	gap.name = RoomDecor.DOOR_GAP
	gap.visible = false
	var shut: MeshKit = MeshKit.new()
	shut.finish(MeshKit.Finish.WOOD)
	shut.box(Vector3(x - 0.01, 0.17, z), Vector3(0.3, 0.24, 2.3), PAINT.darkened(0.05))
	shut.finish(MeshKit.Finish.LAMP)
	shut.box(Vector3(x - 0.02, 0.03, z), Vector3(0.3, 0.05, 2.3), Color("ffb868"))
	var filled: MeshInstance3D = RoomDecor.add(
		room, shut.commit(), GameMaterials.prop(0.4, 0.25), false
	)
	filled.name = RoomDecor.DOOR_SHUT


static func _things(room: Node3D) -> void:
	var lamp: MeshKit = MeshKit.new()
	RoomProps.lamp(lamp, LAMP, 0.95, Color("3f5b52"), 1.0)
	lamp.finish(MeshKit.Finish.BRASS)
	var arm: Vector3 = LAMP + Vector3(-1.15, 1.3, 0.0)
	lamp.rod(LAMP + Vector3(0.0, 0.95, 0.0), arm, 0.05, 0.06, BRASS, 8)
	lamp.cylinder(arm, 0.32, 0.12, BRASS, 16, -1.0, Basis(Vector3.BACK, PI * 0.5))
	RoomDecor.add(room, lamp.commit(), GameMaterials.prop(0.8, 0.16), false)
	var kit: MeshKit = MeshKit.new()
	RoomProps.chest(kit, RoomDecor.goal(ROOM), Color("6b4a30"), BRASS)
	# Between the wall and the rug.
	RoomProps.tome(kit, Vector3(-7.15, 0.0, -6.6), Vector3(1.0, 0.24, 1.4), 0.35, Color("6a3431"))
	RoomProps.tome(kit, Vector3(-7.15, 0.24, -6.6), Vector3(0.9, 0.2, 1.25), 0.1, Color("3b515a"))
	RoomProps.tome(kit, Vector3(-7.1, 0.44, -6.65), Vector3(0.75, 0.17, 1.1), 0.7, Color("7a6238"))
	RoomProps.bottle(kit, Vector3(-7.2, 0.0, 6.9), 0.55, Color("3a5348"), Color("a39573"))
	RoomProps.trunk(kit, Vector3(-7.1, 0.0, 3.4), Vector3(0.75, 0.55, 1.5), Color("6a5037"), 0.06)
	FloorFinds.chessman(kit, Vector3(-7.2, 0.0, 1.2), 0.62, true, Color("9a7a50"))
	FloorFinds.chessman(kit, Vector3(-7.05, 0.0, 0.5), 0.62, false, Color("33251c"))
	# Left of the rug: a tin car, a clock and dominoes.
	_tin_car(kit, Vector3(1.0, 0.0, 9.9))
	FloorFinds.clock(kit, Vector3(-6.0, 0.0, 10.2), 1.15, 0.9)
	FloorFinds.dominoes(kit, Vector3(4.0, 0.0, 9.6), Vector3(0.2, 0.0, 0.4), 7)
	FloorFinds.cards(kit, Vector3(-3.0, 0.0, 9.6), 0.3)
	# In front of it: marbles, a torch, a key ring and a shoe.
	kit.finish(MeshKit.Finish.WAX)
	var glass: Array[Color] = [Color("3f7688"), Color("9a4a35"), Color("5d8456"), Color("a89560")]
	for marble: int in glass.size():
		var spot: Vector3 = Vector3(7.3 + 0.5 * float(marble % 2), 0.2, 4.4 - 0.9 * float(marble))
		kit.ball(spot, Vector3.ONE * 0.2, glass[marble], 14, 9)
	FloorFinds.torch(kit, Vector3(7.6, 0.0, -3.4), 1.1, 2.6)
	FloorFinds.keys(kit, Vector3(7.5, 0.0, 6.6), 0.8)
	FloorFinds.shoe(kit, Vector3(8.4, 0.0, -7.6), 1.6, 0.5, Color("5a3a26"))
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.8, 0.16))


static func _tin_car(kit: MeshKit, at: Vector3) -> void:
	kit.finish(MeshKit.Finish.TIN)
	kit.bevel_box(at + Vector3(0.0, 0.36, 0.0), Vector3(0.9, 0.4, 1.9), 0.08, Color("4a6b7a"))
	kit.bevel_box(at + Vector3(0.0, 0.7, 0.2), Vector3(0.78, 0.36, 0.9), 0.08, Color("37525e"))
	kit.finish(MeshKit.Finish.STEEL)
	kit.box(at + Vector3(0.0, 0.36, -0.97), Vector3(0.6, 0.26, 0.05), Color("8d9094"))
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.box(at + Vector3(0.0, 0.71, -0.26), Vector3(0.62, 0.22, 0.03), Color("10141a"))
	for x: float in [-0.46, 0.46]:
		kit.box(at + Vector3(x * 0.86, 0.71, 0.2), Vector3(0.03, 0.2, 0.7), Color("10141a"))
		for z: float in [-0.6, 0.6]:
			var hub: Vector3 = at + Vector3(x, 0.22, z)
			kit.cylinder(hub, 0.22, 0.14, Color("17171a"), 14, -1.0, Basis(Vector3.BACK, PI * 0.5))


## Portrait shows the floor in front of the rug: a pocket watch and more of what fell down.
static func _tall_things(tall: Node3D) -> void:
	var kit: MeshKit = MeshKit.new()
	FloorFinds.coins(kit, Vector3(-5.4, 0.0, 12.0), 6)
	FloorFinds.pencil(kit, Vector3(2.0, 0.09, 12.4), Vector3(5.2, 0.07, 11.6), Color("5a6a45"))
	RoomDecor.add(tall, kit.commit(), GameMaterials.prop(0.8, 0.16))
