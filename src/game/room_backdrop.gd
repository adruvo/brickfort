class_name RoomBackdrop
extends RefCounted
## The big walls behind every room and what hangs on them: seen from the rug everything is
## huge. The menu looks across the rug at them. During a run in landscape the camera stands higher,
## so sink() lowers them: windows and shelves then stand right behind the rug.

const HIGH: float = 18.0
const SPAN: float = 60.0
## The walls of the kitchen and the bathroom stand deeper, so the menu sees their windows whole.
const LOWER: float = -1.8
const NODE: NodePath = ^"Backdrop"
## How far the walls go down in the view of a run, by room.
const SINK: PackedFloat32Array = [2.6, 1.7, 2.3, 0.0, 0.0]
const PASTEL: Array[Color] = [
	Color("ff8a80"), Color("ffd166"), Color("7fd6a8"), Color("7cc4f5"), Color("c39bf0")
]
const SPINES: Array[Color] = [
	Color("c9483f"), Color("2f6fb5"), Color("e9b13c"), Color("3f9e6a"), Color("7a56b8")
]


static func build(room_node: Node3D, room: int) -> void:
	var parent: Node3D = Node3D.new()
	parent.name = "Backdrop"
	room_node.add_child(parent)
	match room:
		RoomCatalog.Room.KITCHEN:
			_kitchen(parent)
		RoomCatalog.Room.BATHROOM:
			_bathroom(parent)
		RoomCatalog.Room.ATTIC:
			_attic(parent)
		RoomCatalog.Room.GARDEN:
			_garden(parent)
		_:
			_bedroom(parent)


## Lowers the walls for the view of a run, or puts them back for the menu.
static func sink(room_node: Node3D, room: int, low: bool) -> void:
	var walls: Node3D = room_node.get_node_or_null(NODE) as Node3D
	if walls != null:
		walls.position.y = -SINK[room] if low else 0.0


static func _wall(wall: WallKit, parent: Node3D, look: Dictionary) -> void:
	var material: ShaderMaterial = GameMaterials.special(GameMaterials.WALL, look)
	wall.card(parent, Vector3(0.0, HIGH * 0.5, 0.0), Vector2(SPAN, HIGH), material)


## Morning: a tall window with yellow curtains, star wallpaper, a shelf of favourite things and
## the bed as big as a house.
static func _bedroom(parent: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-7.98, 0.0, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, 0.0, -18.4))
	var paper: Dictionary = {
		"style": 0,
		"base": Color("7fb0ae"),
		"second": Color("74a3a6"),
		"accent": Color("f6ecd4"),
		"panel_height": 3.4,
		"window_at": Vector2(5.2, 8.6),
		"corner": -18.4,
	}
	_wall(side, parent, paper)
	paper["window_at"] = Vector2(-7.0, 9.0)
	paper["corner"] = -7.98
	_wall(back, parent, paper)
	# Wall space of the left wall: x is -z of the room.
	var sky: ShaderMaterial = GameMaterials.special(GameMaterials.SKY, {})
	side.window(parent, Vector2(-5.4, 8.4), Vector2(6.4, 6.6), sky)
	var gold: Color = Color("f2b63c")
	side.rod(Vector3(-5.4, 12.6, 0.75), 11.4, Color("d9a441"))
	for way: float in [-1.0, 1.0]:
		side.curtain(
			Vector3(-5.4 + way * 3.6, 12.5, 0.75), 3.6, 9.2, way, Color("f5c04e"), Color("fff1cf")
		)
	side.plant(Vector3(-7.4, 5.0, 0.6), 0.9, Color("d9704a"), Color("4f9e5f"))
	side.teddy(Vector3(-3.6, 4.85, 0.75), 0.75, Color("b9814e"))
	side.shelf(Vector3(11.4, 7.6, 0.0), 7.4, 1.6, WallKit.OAK)
	side.books(Vector3(8.0, 7.72, 0.0), SPINES, 6)
	_globe(side, Vector3(12.0, 7.72, 0.8))
	side.box(Vector3(14.0, 8.2, 0.8), Vector3(0.95, 0.95, 0.95), Color("e5533f"))
	side.box(Vector3(14.1, 9.1, 0.8), Vector3(0.8, 0.8, 0.8), Color("4a90d9"), 0.12)
	side.frame(Vector2(11.4, 12.0), Vector2(3.6, 2.7), WallKit.OAK, Color("fff6e4"))
	_child_house(side, Vector2(11.4, 12.0))
	side.bunting(Vector3(0.6, 13.6, 0.5), Vector3(17.6, 13.9, 0.5), 3, PASTEL, false)
	back.bunting(Vector3(-7.6, 11.6, 0.4), Vector3(13.0, 11.6, 0.4), 4, [Color("ffd98a")], true)
	back.frame(Vector2(-2.2, 9.0), Vector2(2.6, 3.2), Color("e2745c"), Color("dff0ee"))
	_moon(back, Vector2(-2.2, 9.0))
	back.frame(Vector2(1.7, 8.7), Vector2(2.6, 2.4), Color("4a86b8"), Color("fff0d0"))
	back.peg(Vector3(1.7, 8.7, 0.26), 0.7, 0.06, gold)
	# The bed: headboard, pillows and a bear.
	back.kit.finish(MeshKit.Finish.WOOD)
	back.box(Vector3(-2.0, 3.2, 0.5), Vector3(16.6, 5.2, 0.5), Color("94603a"))
	back.pole(Vector3(-2.0, 5.85, 0.5), 0.36, 17.0, Color("a9713f"), -1.0, PI * 0.5)
	for post: float in [-10.4, 6.4]:
		back.pole(Vector3(post, 3.2, 0.5), 0.42, 6.4, Color("a9713f"))
		back.ball(Vector3(post, 6.7, 0.5), Vector3.ONE * 0.58, Color("a9713f"))
	back.kit.finish(MeshKit.Finish.CLOTH)
	for pillow: float in [-5.8, 1.6]:
		back.ball(Vector3(pillow, 3.4, 2.2), Vector3(3.3, 0.95, 1.5), Color("fdf6ea"))
	back.teddy(Vector3(-6.4, 2.9, 3.4), 1.5, Color("c08a56"))
	side.finish_into(parent)
	back.finish_into(parent)


static func _globe(wall: WallKit, foot: Vector3) -> void:
	wall.pole(foot + Vector3(0.0, 0.12, 0.0), 0.5, 0.24, WallKit.OAK, 0.3)
	wall.ball(foot + Vector3(0.0, 1.1, 0.0), Vector3.ONE * 0.82, Color("4d9fd6"))
	wall.ball(foot + Vector3(0.2, 1.34, 0.42), Vector3(0.5, 0.42, 0.46), Color("7fbf6a"))
	wall.ball(foot + Vector3(-0.4, 0.8, 0.42), Vector3(0.36, 0.4, 0.4), Color("7fbf6a"))


## A drawing by a child: a house, a sun and grass.
static func _child_house(wall: WallKit, middle: Vector2) -> void:
	var at: Vector3 = Vector3(middle.x, middle.y, 0.25)
	wall.kit.finish(MeshKit.Finish.CLOTH)
	wall.box(at + Vector3(0.0, -1.1, 0.0), Vector3(3.4, 0.4, 0.04), Color("79b85a"))
	wall.box(at + Vector3(-0.3, -0.4, 0.01), Vector3(1.3, 1.1, 0.04), Color("5aa3d9"))
	wall.box(at + Vector3(-0.3, 0.2, 0.0), Vector3(1.05, 1.05, 0.03), Color("e5533f"), PI * 0.25)
	wall.box(at + Vector3(-0.3, -0.6, 0.03), Vector3(0.36, 0.7, 0.04), Color("8a5a36"))
	wall.peg(at + Vector3(1.15, 0.75, 0.0), 0.36, 0.05, Color("ffc938"))
	wall.kit.finish(MeshKit.Finish.PLASTIC)


static func _moon(wall: WallKit, middle: Vector2) -> void:
	var at: Vector3 = Vector3(middle.x, middle.y, 0.25)
	wall.peg(at, 0.85, 0.05, Color("f7cf5e"))
	wall.peg(at + Vector3(0.4, 0.25, 0.02), 0.72, 0.06, Color("dff0ee"))


## Noon: white tiles, two windows, pans on hooks and jars on a long shelf.
static func _kitchen(parent: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-11.6, LOWER, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, LOWER, -13.3))
	var tiles: Dictionary = {
		"style": 1,
		"base": Color("f0dfb8"),
		"second": Color("d8bf8f"),
		"accent": Color("8fc1b5"),
		"light": Color("fff6e0"),
		"window_at": Vector2(3.0, 9.0),
		"corner": -13.3,
	}
	_wall(side, parent, tiles)
	tiles["corner"] = -11.6
	_wall(back, parent, tiles)
	var day: Dictionary = {
		"high": Color("5fb4ea"),
		"low": Color("e6f4ee"),
		"land": Color("7cbf62"),
		"sun_at": Vector2(0.8, 0.95),
	}
	for middle: float in [-8.6, 0.4]:
		var sky: ShaderMaterial = GameMaterials.special(GameMaterials.SKY, day)
		side.window(parent, Vector2(middle, 9.0), Vector2(5.6, 6.2), sky)
		_cafe_curtain(side, Vector3(middle, 9.4, 0.62), 6.4)
	side.plant(Vector3(-10.2, 5.8, 0.6), 0.8, Color("e06a4a"), Color("57a357"))
	side.plant(Vector3(-7.4, 5.8, 0.6), 0.66, Color("f0b43c"), Color("6fb84f"))
	side.plant(Vector3(1.6, 5.8, 0.6), 0.76, Color("4a90b8"), Color("57a357"))
	# Pans and ladles on a rail.
	side.rod(Vector3(8.4, 10.6, 0.5), 7.0, Color("c9ced6"))
	var pans: Array[Color] = [Color("d0483c"), Color("3c4658"), Color("e39a3c")]
	for pan: int in 3:
		var x: float = 6.2 + float(pan) * 2.2
		var big: float = 0.95 - 0.12 * float(pan)
		side.kit.finish(MeshKit.Finish.TIN)
		side.box(Vector3(x, 9.7, 0.55), Vector3(0.22, 1.7, 0.14), Color("55504e"))
		side.peg(Vector3(x, 8.1, 0.55), big, 0.34, pans[pan], 26)
		side.peg(Vector3(x, 8.1, 0.74), big * 0.84, 0.05, Color("8b93a1"), 26)
	side.kit.finish(MeshKit.Finish.PLASTIC)
	back.shelf(Vector3(2.0, 8.0, 0.0), 15.0, 1.8, Color("b97a48"))
	for jar: int in 7:
		var foot: Vector3 = Vector3(-4.2 + 2.0 * float(jar), 8.12, 0.95)
		var high: float = 1.5 - 0.3 * float(jar % 3)
		back.pole(foot + Vector3(0.0, high * 0.5, 0.0), 0.62, high, PASTEL[jar % 5])
		back.kit.finish(MeshKit.Finish.WOOD)
		back.pole(foot + Vector3(0.0, high + 0.12, 0.0), 0.66, 0.24, Color("8a5a36"))
		back.kit.finish(MeshKit.Finish.CLOTH)
		back.box(foot + Vector3(0.0, high * 0.5, 0.62), Vector3(0.66, 0.5, 0.06), WallKit.CREAM)
		back.kit.finish(MeshKit.Finish.PLASTIC)
	_clock(back, Vector2(-7.4, 10.4), 1.5)
	back.bunting(Vector3(-11.0, 13.6, 0.4), Vector3(12.0, 13.6, 0.4), 4, PASTEL, false)
	side.finish_into(parent)
	back.finish_into(parent)


## Half a curtain in red checks over the lower part of a window.
static func _cafe_curtain(wall: WallKit, top: Vector3, wide: float) -> void:
	wall.kit.finish(MeshKit.Finish.CLOTH)
	var shape: Callable = func(u: float, v: float) -> Vector3:
		return wall.to_room(top + Vector3((u - 0.5) * wide, -2.6 * v, 0.14 * sin(u * TAU * 7.0)))
	var paint: Callable = func(u: float, v: float) -> Color:
		var tone: int = int(floorf(u * 20.0)) % 2 + int(floorf(v * 8.0)) % 2
		return Color("fff8ee").lerp(Color("d8574a"), float(tone) * 0.46)
	wall.kit.sheet(60, 8, wall.turn * Vector3.BACK, shape, paint)
	wall.rod(top + Vector3(0.0, 0.08, 0.0), wide + 0.5, Color("c9a25a"))


static func _clock(wall: WallKit, middle: Vector2, size: float) -> void:
	var at: Vector3 = Vector3(middle.x, middle.y, 0.15)
	wall.peg(at, size, 0.3, Color("d9534a"), 32)
	wall.peg(at + Vector3(0.0, 0.0, 0.14), size * 0.84, 0.1, Color("fffaf0"), 32)
	for hour: int in 12:
		var spin: Basis = Basis(Vector3.BACK, TAU * float(hour) / 12.0)
		var mark: Vector3 = at + spin * Vector3(0.0, size * 0.7, 0.2)
		wall.box(mark, Vector3(0.1, 0.22, 0.04), GameColors.INK, TAU * float(hour) / 12.0)
	wall.box(at + Vector3(0.0, size * 0.26, 0.22), Vector3(0.12, size * 0.56, 0.04), GameColors.INK)
	wall.box(
		at + Vector3(0.12, size * 0.16, 0.24), Vector3(0.13, size * 0.4, 0.04), GameColors.INK, -0.6
	)


## Late morning: sea green tiles, a frosted porthole, a round mirror and towels.
static func _bathroom(parent: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-11.2, LOWER, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, LOWER, -13.8))
	var tiles: Dictionary = {
		"style": 2,
		"base": Color("a9e0d2"),
		"second": Color("f4fffb"),
		"accent": Color("f79a86"),
		"light": Color("e8fbff"),
		"window_at": Vector2(5.0, 9.5),
		"corner": -13.8,
	}
	_wall(side, parent, tiles)
	tiles["corner"] = -11.2
	_wall(back, parent, tiles)
	var sea: Dictionary = {
		"high": Color("7fc6ea"),
		"low": Color("f2fbfa"),
		"land": Color("6cbcc9"),
		"sun_at": Vector2(0.3, 0.8),
	}
	var sky: ShaderMaterial = GameMaterials.special(GameMaterials.SKY, sea)
	side.window(parent, Vector2(-6.4, 9.4), Vector2(6.0, 5.4), sky)
	side.plant(Vector3(-8.4, 6.6, 0.6), 0.8, Color("5fb0c4"), Color("4f9e6f"))
	BathroomDecor.duck(side.kit, side.to_room(Vector3(-4.9, 6.75, 0.6)), 1.1, 0.9)
	# The mirror over the sink.
	side.peg(Vector3(2.4, 8.6, 0.12), 2.5, 0.24, Color("e0b27a"), 36)
	side.peg(Vector3(2.4, 8.6, 0.24), 2.2, 0.1, Color("a9d8e6"), 36)
	side.box(Vector3(1.7, 9.0, 0.32), Vector3(0.5, 2.6, 0.02), Color("d8f2f8"), -0.6)
	side.box(Vector3(2.5, 8.9, 0.32), Vector3(0.24, 2.6, 0.02), Color("d8f2f8"), -0.6)
	side.shelf(Vector3(9.4, 8.2, 0.0), 6.0, 1.6, Color("e0b27a"))
	for bottle: int in 5:
		var foot: Vector3 = Vector3(7.2 + 1.1 * float(bottle), 8.32, 0.8)
		var high: float = 1.2 + 0.35 * float(bottle % 3)
		side.pole(foot + Vector3(0.0, high * 0.5, 0.0), 0.4, high, PASTEL[bottle])
		side.pole(foot + Vector3(0.0, high + 0.2, 0.0), 0.16, 0.4, Color.WHITE)
	# Towels over a rail.
	back.rod(Vector3(3.6, 9.4, 0.6), 8.0, Color("d5dbe2"))
	for towel: int in 3:
		_towel(back, Vector3(1.0 + 2.6 * float(towel), 9.5, 0.72), PASTEL[(towel * 2 + 3) % 5])
	_clock(back, Vector2(-5.6, 9.6), 1.4)
	side.finish_into(parent)
	back.finish_into(parent)


static func _towel(wall: WallKit, top: Vector3, color: Color) -> void:
	wall.kit.finish(MeshKit.Finish.CLOTH)
	var shape: Callable = func(u: float, v: float) -> Vector3:
		return wall.to_room(
			top + Vector3((u - 0.5) * 2.0, -3.6 * v, 0.1 * sin(u * 9.0 + v * 2.0) * v)
		)
	var paint: Callable = func(_u: float, v: float) -> Color:
		return Color("fffaf2") if v > 0.76 and v < 0.86 else color
	wall.kit.sheet(12, 22, wall.turn * Vector3.BACK, shape, paint)
	wall.kit.finish(MeshKit.Finish.PLASTIC)


## Sunset: high dark boards, light from the round window and strings of lamps.
static func _attic(parent: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-10.9, 0.0, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, 0.0, -9.86))
	var boards: Dictionary = {
		"style": 3,
		"base": Color("8a5f48"),
		"second": Color("714a3c"),
		"accent": Color("ffcf8a"),
		"light": Color("ff9a4a"),
		"window_at": Vector2(0.0, 7.0),
		"corner": -9.86,
	}
	_wall(side, parent, boards)
	boards["corner"] = -10.9
	_wall(back, parent, boards)
	side.kit.finish(MeshKit.Finish.WOOD)
	for beam: int in 8:
		side.box(
			Vector3(-13.0 + 4.0 * float(beam), 9.0, 0.5), Vector3(0.7, 18.0, 0.8), Color("5f3d2e")
		)
	side.box(Vector3(0.0, 8.4, 0.8), Vector3(40.0, 0.7, 0.7), Color("5f3d2e"))
	side.bunting(
		Vector3(-12.0, 8.0, 1.3),
		Vector3(9.4, 8.0, 1.3),
		5,
		[Color("ffd98a"), Color("ff9d6b"), Color("ffe6b0")],
		true
	)
	side.shelf(Vector3(-3.0, 9.4, 0.8), 9.0, 1.6, Color("7d5138"))
	side.books(Vector3(-7.2, 9.52, 0.8), SPINES, 8)
	_globe(side, Vector3(-2.4, 9.52, 1.6))
	side.teddy(Vector3(0.2, 9.5, 1.6), 0.95, Color("a3754c"))
	side.frame(Vector2(5.0, 11.6), Vector2(3.4, 2.6), Color("c79a4a"), Color("e9dcc0"))
	_moon(side, Vector2(5.0, 11.6))
	back.kit.finish(MeshKit.Finish.WOOD)
	for beam: float in [-10.0, -5.6, 5.6, 10.0]:
		back.box(Vector3(beam, 9.0, 0.5), Vector3(0.7, 18.0, 0.8), Color("5f3d2e"))
	back.bunting(
		Vector3(-9.6, 10.6, 1.1),
		Vector3(9.6, 10.6, 1.1),
		4,
		[Color("ffd98a"), Color("ffb46b")],
		true
	)
	side.finish_into(parent)
	back.finish_into(parent)


## Late afternoon: hedges, trees and the family house behind the fence, under a wide sky.
static func _garden(parent: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-9.0, 0.0, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, 0.0, -11.0))
	var day: Dictionary = {
		"high": Color("5aa9e6"),
		"low": Color("ffe9c2"),
		"land": Color("6fa85a"),
		"land_height": 0.2,
		"shape": Vector2(3.0, 1.0),
		"sun_at": Vector2(0.62, 0.5),
	}
	for wall: WallKit in [side, back]:
		var sky: ShaderMaterial = GameMaterials.special(GameMaterials.SKY, day)
		wall.card(parent, Vector3(0.0, 13.0, -24.0), Vector2(120.0, 34.0), sky)
		wall.kit.finish(MeshKit.Finish.CLOTH)
		for bush: int in 17:
			var x: float = -22.0 + 2.8 * float(bush)
			var big: float = 1.9 + 0.7 * absf(sin(float(bush) * 1.9))
			var green: Color = Color("4c8f4a").lightened(0.1 * float(bush % 3))
			wall.ball(Vector3(x, big * 0.6, -1.6), Vector3(2.1, big, 1.4), green)
			wall.ball(
				Vector3(x + 0.7, big * 1.1, -1.1),
				Vector3(1.1, big * 0.6, 0.9),
				green.lightened(0.1)
			)
	for tree: int in 3:
		_tree(side, Vector3(-11.0 + 9.5 * float(tree), 0.0, -6.0), 1.0 + 0.2 * float(tree % 2))
	_tree(back, Vector3(7.0, 0.0, -6.0), 1.15)
	_house(back, Vector3(-4.0, 0.0, -12.0))
	side.finish_into(parent)
	back.finish_into(parent)


static func _tree(wall: WallKit, foot: Vector3, size: float) -> void:
	wall.kit.finish(MeshKit.Finish.WOOD)
	wall.pole(
		foot + Vector3(0.0, 2.6, 0.0) * size, 0.7 * size, 5.2 * size, Color("8a5f42"), 0.4 * size
	)
	wall.kit.finish(MeshKit.Finish.CLOTH)
	var spots: Array[Vector3] = [
		Vector3(0.0, 7.4, 0.0),
		Vector3(-2.0, 6.2, 0.4),
		Vector3(2.0, 6.4, 0.3),
		Vector3(0.3, 5.6, 1.4)
	]
	for index: int in spots.size():
		var green: Color = Color("5fa552").lightened(0.07 * float(index))
		wall.ball(foot + spots[index] * size, Vector3(2.3, 2.0, 2.0) * size, green)
	for apple: int in 6:
		var angle: float = float(apple) * 1.9
		wall.ball(
			foot + Vector3(cos(angle) * 2.4, 6.4 + sin(angle * 1.7) * 1.4, 2.2) * size,
			Vector3.ONE * 0.24 * size,
			Color("e5533f")
		)
	wall.kit.finish(MeshKit.Finish.PLASTIC)


static func _house(wall: WallKit, foot: Vector3) -> void:
	wall.kit.finish(MeshKit.Finish.CLOTH)
	wall.box(foot + Vector3(0.0, 4.0, 0.0), Vector3(13.0, 8.0, 4.0), Color("f7dfb4"))
	wall.box(foot + Vector3(0.0, 8.3, 0.4), Vector3(14.6, 0.5, 5.4), Color("fff6e6"))
	wall.kit.cylinder(
		wall.to_room(foot + Vector3(0.0, 10.6, 0.0)),
		9.6,
		4.4,
		Color("c4573f"),
		4,
		5.4,
		wall.turn * Basis(Vector3.UP, PI * 0.25)
	)
	for x: float in [-4.0, 0.0, 4.0]:
		wall.kit.finish(MeshKit.Finish.CLOTH)
		wall.box(foot + Vector3(x, 5.4, 2.0), Vector3(2.3, 2.7, 0.2), Color("fff6e6"))
		wall.kit.finish(MeshKit.Finish.LAMP)
		wall.box(foot + Vector3(x, 5.4, 2.1), Vector3(1.8, 2.2, 0.1), Color("d99a4a"))
		wall.kit.finish(MeshKit.Finish.CLOTH)
		wall.box(foot + Vector3(x, 5.4, 2.2), Vector3(0.14, 2.2, 0.1), Color("fff6e6"))
	wall.kit.finish(MeshKit.Finish.PLASTIC)
