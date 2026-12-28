class_name CellarDecor
extends RefCounted
## The cellar: a vault of old bricks, a boiler with a glow behind its door, coal, shelves of dusty
## jars, barrels on a rack and one small barred window up at the street. The toy box is an old
## crate that somebody put down here years ago.

const HALF: Vector2 = RoomDecor.RUG_HALF
const BRICK: Color = Color("5a4038")
const STONE: Color = Color("4a4c4e")
const IRON: Color = Color("34383b")
const RUST: Color = Color("6b4029")
const WOOD: Color = Color("4e3b2a")
const COAL: Color = Color("15161a")
const EMBER: Color = Color("ff7a2a")
## Where the boiler stands on the left wall.
const BOILER_Z: float = 5.6


static func build(room: Node3D, walls: Node3D, tall: Node3D) -> void:
	var ground: Dictionary = {
		"style": 0,
		"size": 2.7,
		"tone_a": Color("484b4c"),
		"tone_b": Color("3f4344"),
		"joint": Color("101214"),
		"gloss": 0.42,
		"dusty": 0.1,
	}
	var rug: Dictionary = {
		"style": 5,
		"field": Color("5b5f5b"),
		"field_b": Color("4b5351"),
		"trim": Color("2f3a34"),
		"trim_b": Color("4a4038"),
	}
	RoomDecor.floors(room, ground, rug)
	_walls(walls)
	var kit: MeshKit = MeshKit.new()
	_boiler(kit)
	_coal(kit)
	_barrels(kit)
	_shelf(kit)
	_pipes(kit)
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.5, 0.3), false)
	var dark: MeshKit = MeshKit.new()
	for entry: Vector2i in RoomCatalog.entries(RoomCatalog.Room.CELLAR):
		var out: Vector2i = RoomCatalog.outside(entry)
		var way: Vector3 = Vector3(float(out.x), 0.0, float(out.y))
		var at: Vector3 = RoomSpace.cell_center(entry) + way * 2.05
		dark.box(at + Vector3(0.0, 0.5, 0.0), Vector3(1.3, 1.0, 1.3), Color.BLACK)
	RoomDecor.add_dark(room, dark)
	var things: MeshKit = MeshKit.new()
	_arches(things)
	RoomProps.chest(things, RoomDecor.goal(RoomCatalog.Room.CELLAR), WOOD, RUST)
	FloorFinds.torch(things, Vector3(7.6, 0.0, 2.8), 0.9, 0.7)
	FloorFinds.shoe(things, Vector3(7.8, 0.0, -4.6), 0.9, 1.1, Color("3a2a22"))
	RoomDecor.add(room, things.commit(), GameMaterials.prop(0.8, 0.3))
	var more: MeshKit = MeshKit.new()
	FloorFinds.keys(more, Vector3(-5.0, 0.0, 12.2), 1.0)
	RoomProps.bottle(more, Vector3(4.6, 0.0, 12.3), 1.0, Color("33483c"), Color("8a7d5c"))
	RoomDecor.add(tall, more.commit(), GameMaterials.prop(0.8, 0.3))


static func _walls(walls: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-HALF.x - 5.2, 0.0, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, 0.0, -HALF.y - 4.6))
	var look: Dictionary = {
		"style": 1,
		"base": BRICK.darkened(0.25),
		"second": BRICK,
		"panel_height": 0.0,
		"shine": Vector3(1.5, 0.62, 0.22),
		"shine_at": Vector2(BOILER_Z, 2.6),
		"shine_size": 0.03,
		"corner": -HALF.y - 4.6,
	}
	side.paper(walls, look)
	look.merge(
		{
			"shine_at": Vector2(-6.0, 3.0),
			"shine": Vector3(0.5, 0.26, 0.12),
			"corner": -HALF.x - 5.2
		},
		true
	)
	back.paper(walls, look)
	# One window at the height of the street, with bars and the feet of the grass before it.
	var view: Dictionary = {"disc_at": Vector2(0.7, 0.66), "disc_size": 0.12, "roofs": 0.4}
	side.window(walls, Vector2(-4.4, 6.0), Vector2(3.4, 1.7), Color("3f4346"), view)
	side.kit.finish(MeshKit.Finish.STEEL)
	for bar: int in 5:
		var x: float = -5.7 + 0.65 * float(bar)
		side.rod(Vector3(x, 5.1, 0.3), Vector3(x, 6.9, 0.3), 0.06, IRON)
	# The ribs of the vault.
	for wall: WallKit in [side, back]:
		wall.kit.finish(MeshKit.Finish.STONE)
		for pillar: int in 5:
			var x: float = -16.0 + 8.0 * float(pillar)
			wall.box(Vector3(x, 2.4, 0.3), Vector3(1.3, 4.8, 0.7), STONE.darkened(0.1))
			wall.box(Vector3(x, 4.9, 0.35), Vector3(1.7, 0.4, 0.9), STONE)
			for stone: int in 12:
				var a: float = PI * (float(stone) + 0.5) / 12.0
				var at: Vector3 = Vector3(x + 4.0 - cos(a) * 3.7, 5.1 + sin(a) * 2.9, 0.3)
				var tone: Color = STONE.darkened(0.07 * float(stone % 3))
				wall.box(at, Vector3(0.9, 0.74, 0.62), tone, PI * 0.5 - a)
	side.finish_into(walls, 0.3)
	back.finish_into(walls, 0.3)


## Two arches at the foot of the walls the bugs come through.
static func _arches(kit: MeshKit) -> void:
	for entry: Vector2i in RoomCatalog.entries(RoomCatalog.Room.CELLAR):
		var out: Vector2i = RoomCatalog.outside(entry)
		var way: Vector3 = Vector3(float(out.x), 0.0, float(out.y))
		var along: Vector3 = Vector3(absf(way.z), 0.0, absf(way.x))
		var at: Vector3 = RoomSpace.cell_center(entry) + way * 1.35
		kit.finish(MeshKit.Finish.STONE)
		for stone: int in 9:
			var a: float = PI * float(stone) / 8.0
			var place: Vector3 = at + along * cos(a) * 0.86 + Vector3(0.0, 0.3 + sin(a) * 0.86, 0.0)
			var tone: Color = STONE.lightened(0.05 * float(stone % 3))
			kit.box(place, Vector3(0.36, 0.36, 0.36), tone, Basis(way, a))
		kit.finish(MeshKit.Finish.STEEL)
		kit.rod(at + along * 0.5, at + along * 0.62 + Vector3(0.0, 1.0, 0.0), 0.04, 0.04, RUST, 6)


## A fat iron boiler on its side: the glow behind the bars of its door is the second light.
static func _boiler(kit: MeshKit) -> void:
	var at: Vector3 = Vector3(-HALF.x - 3.0, 0.0, BOILER_Z)
	kit.finish(MeshKit.Finish.STONE)
	kit.box(at + Vector3(0.0, 0.2, 0.0), Vector3(3.2, 0.4, 3.4), STONE)
	kit.finish(MeshKit.Finish.STEEL)
	kit.cylinder(at + Vector3(0.0, 2.1, 0.0), 1.45, 3.4, IRON, 28)
	for ring: float in [0.62, 1.7, 2.8, 3.7]:
		kit.cylinder(at + Vector3(0.0, ring, 0.0), 1.53, 0.16, RUST, 28)
	kit.ball(at + Vector3(0.0, 3.8, 0.0), Vector3(1.4, 0.7, 1.4), IRON.lightened(0.05), 24, 10)
	kit.rod(at + Vector3(0.0, 4.3, 0.0), at + Vector3(-0.6, 9.0, 0.0), 0.4, 0.4, RUST, 14)
	var door: Vector3 = at + Vector3(1.42, 1.25, 0.0)
	kit.box(door, Vector3(0.2, 1.3, 1.5), IRON.lightened(0.1))
	kit.finish(MeshKit.Finish.LAMP)
	kit.box(door + Vector3(0.09, 0.0, 0.0), Vector3(0.06, 0.8, 1.0), EMBER)
	kit.finish(MeshKit.Finish.STEEL)
	for bar: int in 5:
		var z: float = -0.4 + 0.2 * float(bar)
		kit.box(door + Vector3(0.14, 0.0, z), Vector3(0.05, 0.86, 0.07), COAL)
	kit.finish(MeshKit.Finish.BRASS)
	kit.cylinder(at + Vector3(1.4, 2.6, 0.5), 0.26, 0.14, Color("9a7d3e"), 18, -1.0, _side())
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(at + Vector3(1.48, 2.6, 0.5), 0.2, 0.06, Color("b9b19c"), 18, -1.0, _side())


static func _side() -> Basis:
	return Basis(Vector3.BACK, PI * 0.5)


static func _coal(kit: MeshKit) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	var at: Vector3 = Vector3(-HALF.x - 2.4, 0.0, BOILER_Z + 4.0)
	kit.finish(MeshKit.Finish.STEEL)
	for lump: int in 90:
		var far: float = sqrt(rng.randf()) * 1.7
		var a: float = rng.randf() * TAU
		var high: float = maxf(1.3 - far * 0.85, 0.08) * rng.randf_range(0.6, 1.0)
		var size: float = rng.randf_range(0.22, 0.44)
		var turn: Basis = Basis.from_euler(Vector3(rng.randf() * 3.0, rng.randf() * 3.0, 0.4))
		var place: Vector3 = at + Vector3(cos(a) * far, high, sin(a) * far)
		kit.box(place, Vector3(size, size * 0.8, size * 0.9), COAL.lightened(0.05), turn)
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(at + Vector3(0.9, 0.4, -0.6), at + Vector3(-0.8, 3.0, -1.2), 0.07, 0.06, WOOD, 7)


static func _barrels(kit: MeshKit) -> void:
	for barrel: int in 3:
		var at: Vector3 = Vector3(-HALF.x - 2.6, 1.25, -0.6 - 2.5 * float(barrel))
		if barrel == 2:
			at = Vector3(-HALF.x - 2.6, 3.2, -1.85)
		var hoops: Array[Vector2] = []
		for step: int in 7:
			var t: float = float(step) / 6.0
			hoops.append(Vector2(0.82 + 0.3 * sin(t * PI), t * 2.2))
		kit.finish(MeshKit.Finish.WOOD)
		for ring: int in 6:
			var from: Vector2 = hoops[ring]
			var to: Vector2 = hoops[ring + 1]
			var a: Vector3 = at + Vector3(from.y - 1.1, 0.0, 0.0)
			var b: Vector3 = at + Vector3(to.y - 1.1, 0.0, 0.0)
			kit.rod(a, b, from.x, to.x, WOOD.lightened(0.06 * float(ring % 2)), 20)
		kit.finish(MeshKit.Finish.STEEL)
		for hoop: float in [-0.75, 0.75]:
			kit.cylinder(at + Vector3(hoop, 0.0, 0.0), 1.06, 0.12, IRON, 22, -1.0, _side())
		kit.finish(MeshKit.Finish.WOOD)
		kit.cylinder(
			at + Vector3(1.05, 0.0, 0.0), 0.84, 0.08, WOOD.darkened(0.3), 20, -1.0, _side()
		)
		kit.finish(MeshKit.Finish.BRASS)
		kit.rod(at + Vector3(1.05, -0.4, 0.0), at + Vector3(1.4, -0.45, 0.0), 0.06, 0.05, RUST, 7)
	kit.finish(MeshKit.Finish.WOOD)
	for beam: float in [-0.7, 0.7]:
		var foot: Vector3 = Vector3(-HALF.x - 2.6 + beam, 0.15, -1.85)
		kit.box(foot, Vector3(0.24, 0.3, 5.4), WOOD.darkened(0.25))


## Jars nobody opened for years, on boards along the back wall.
static func _shelf(kit: MeshKit) -> void:
	var front: float = -HALF.y - 3.4
	kit.finish(MeshKit.Finish.WOOD)
	for post: float in [2.6, 5.4, 8.2]:
		kit.box(Vector3(post, 1.7, front), Vector3(0.18, 3.4, 1.0), WOOD.darkened(0.2))
	for board: int in 3:
		var y: float = 0.7 + 1.1 * float(board)
		kit.box(Vector3(5.4, y, front), Vector3(5.8, 0.12, 1.1), WOOD)
	var glass: Array[Color] = [Color("3d4f3c"), Color("5a3a24"), Color("48555a"), Color("5b2a2a")]
	for jar: int in 21:
		@warning_ignore("integer_division")
		var y: float = 0.76 + 1.1 * float(jar / 7)
		var x: float = 2.95 + 0.8 * float(jar % 7)
		if jar % 5 == 3:
			continue
		var high: float = 0.55 + 0.12 * float(jar % 3)
		kit.finish(MeshKit.Finish.WAX)
		kit.cylinder(Vector3(x, y + high * 0.5, front), 0.26, high, glass[jar % 4], 14)
		kit.finish(MeshKit.Finish.CLOTH)
		kit.cylinder(Vector3(x, y + high + 0.03, front), 0.28, 0.1, Color("8a8068"), 14)
	_crates(kit, Vector3(-4.6, 0.0, front + 0.2))


static func _crates(kit: MeshKit, at: Vector3) -> void:
	for crate: int in 3:
		var size: float = 1.7 - 0.3 * float(crate)
		var place: Vector3 = at + Vector3(1.9 * float(crate % 2), size * 0.5, 0.0)
		if crate == 2:
			place = at + Vector3(0.2, 1.7 + size * 0.5, 0.0)
		var turn: Basis = Basis(Vector3.UP, 0.14 * float(crate) - 0.1)
		kit.finish(MeshKit.Finish.WOOD)
		kit.box(place, Vector3.ONE * size * 0.94, WOOD.darkened(0.45), turn)
		for slat: int in 4:
			var up: float = size * (-0.38 + 0.25 * float(slat))
			var tone: Color = WOOD.lightened(0.07 * float((slat + crate) % 3))
			var wide: Vector3 = Vector3(size, size * 0.2, size)
			kit.box(place + Vector3(0.0, up, 0.0), wide, tone, turn)


## Water pipes under the vault, one of them drips since the war.
static func _pipes(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.STEEL)
	var x: float = -HALF.x - 4.4
	for pipe: int in 2:
		var y: float = 4.2 + 0.5 * float(pipe)
		kit.rod(Vector3(x, y, -11.0), Vector3(x, y, 12.0), 0.16, 0.16, RUST.darkened(0.2), 9)
		for joint: int in 6:
			var z: float = -9.0 + 4.0 * float(joint)
			kit.cylinder(
				Vector3(x, y, z), 0.23, 0.3, RUST, 10, -1.0, Basis(Vector3.RIGHT, PI * 0.5)
			)
