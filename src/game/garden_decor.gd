class_name GardenDecor
extends RefCounted
## The garden at night: a plaid on the grass, a weathered fence with two gaps the bugs come through,
## a lantern on a post, white flowers that shine under the moon and the lit window of the house.
## The toy box itself stands on the wagon, see WagonLayer.

const HALF: Vector2 = RoomDecor.RUG_HALF
const FENCE: Color = Color("6f665a")
const LEAF: Color = Color("3f5a40")
const EARTH: Color = Color("3a2c22")
const TIN: Color = Color("5a7378")
const STEEL: Color = Color("868c8e")
const BRASS: Color = Color("a8853f")
const PETALS: Array[Color] = [
	Color("c3c2b4"), Color("9a8fa6"), Color("b9b38c"), Color("a89a8c"), Color("8f9bb0")
]


static func build(room: Node3D, walls: Node3D, tall: Node3D) -> void:
	var ground: Dictionary = {
		"style": 3,
		"tone_a": Color("36482f"),
		"tone_b": Color("26392c"),
		"joint": Color("5c5140"),
		"gloss": 0.0,
	}
	var rug: Dictionary = {
		"style": 4,
		"field": Color("7d7763"),
		"field_b": Color("767a6e"),
		"trim": Color("5a2a27"),
		"trim_b": Color("2c4352"),
	}
	RoomDecor.floors(room, ground, rug)
	_behind(walls)
	var kit: MeshKit = MeshKit.new()
	_fence(kit)
	_beds(kit)
	_post(kit)
	# The fence and the beds cast no shadow: it would lie as a dark band over the plaid.
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.6, 0.05), false)
	var dark: MeshKit = MeshKit.new()
	for hole: float in _holes():
		dark.box(Vector3(hole, 0.5, -HALF.y - 1.62), Vector3(1.5, 1.0, 0.1), Color.BLACK)
	RoomDecor.add_dark(room, dark)
	_things(room)
	var more: MeshKit = MeshKit.new()
	FloorFinds.keys(more, Vector3(-5.0, 0.0, 12.2), 1.0)
	_mushrooms(more, Vector3(4.6, 0.0, 12.4))
	RoomDecor.add(tall, more.commit(), GameMaterials.prop(0.8, 0.05))


static func _holes() -> Array[float]:
	var result: Array[float] = []
	for entry: Vector2i in RoomCatalog.entries(RoomCatalog.Room.GARDEN):
		result.append(RoomSpace.cell_center(entry).x)
	return result


## The hedge, the sky over it with the moon, and the house with one window lit.
static func _behind(walls: Node3D) -> void:
	var side: WallKit = WallKit.create(true, Vector3(-HALF.x - 9.0, 0.0, 0.0))
	var back: WallKit = WallKit.create(false, Vector3(0.0, 0.0, -HALF.y - 8.0))
	var view: Dictionary = {
		"disc_at": Vector2(0.58, 0.5),
		"disc_size": 0.05,
		"roofs": 0.0,
		"shape": Vector2(3.0, 1.0),
		"high": Color("0c1626"),
		"low": Color("24364d"),
	}
	for wall: WallKit in [side, back]:
		var sky: ShaderMaterial = GameMaterials.lit(GameMaterials.SKY, view)
		wall.card(walls, Vector3(0.0, 12.0, -1.0), Vector2(90.0, 30.0), sky)
	for wall: WallKit in [side, back]:
		_hedge(wall)
	_house(side)
	side.finish_into(walls, 0.25)
	back.finish_into(walls, 0.25)


## An old hedge nobody cut for years: a dark mass under many pointed leaves that hang every way.
static func _hedge(wall: WallKit) -> void:
	wall.kit.finish(MeshKit.Finish.CLOTH)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	for bush: int in 18:
		var x: float = -25.5 + 3.0 * float(bush)
		var high: float = 4.4 + 1.1 * sin(float(bush) * 1.9)
		wall.box(Vector3(x, high * 0.45, -0.7), Vector3(3.2, high * 0.9, 1.2), Color("465a42"))
		for leaf: int in 110:
			var up: float = rng.randf_range(0.02, 1.04)
			var root: Vector3 = Vector3(x + rng.randf_range(-1.7, 1.7), high * up, -0.15)
			var way: Vector3 = Vector3(
				rng.randf_range(-0.4, 0.4), rng.randf_range(-0.42, 0.2), rng.randf_range(0.1, 0.4)
			)
			var tone: Color = Color("5d7552").lerp(Color("8c9c6c"), up * rng.randf_range(0.3, 1.0))
			wall.kit.rod(
				wall.to_room(root),
				wall.to_room(root + way),
				rng.randf_range(0.1, 0.17),
				0.01,
				tone.darkened(rng.randf_range(0.0, 0.35)),
				3
			)
		# Weeds and shoots at its foot, so that it grows out of the grass.
		for shoot: int in 34:
			var foot: Vector3 = Vector3(
				x + rng.randf_range(-1.6, 1.6), 0.0, rng.randf_range(-0.1, 0.9)
			)
			var tip: Vector3 = Vector3(
				rng.randf_range(-0.25, 0.25), rng.randf_range(0.2, 0.75), rng.randf_range(0.0, 0.3)
			)
			var green: Color = Color("6f8a60").darkened(rng.randf_range(0.0, 0.4))
			wall.kit.rod(wall.to_room(foot), wall.to_room(foot + tip), 0.06, 0.008, green, 3)


static func _house(wall: WallKit) -> void:
	var at: Vector3 = Vector3(-3.4, 0.0, -0.5)
	wall.kit.finish(MeshKit.Finish.STONE)
	wall.box(at + Vector3(0.0, 4.0, 0.0), Vector3(9.0, 8.0, 0.6), Color("4d4742"))
	wall.kit.finish(MeshKit.Finish.WOOD)
	for side: float in [-1.0, 1.0]:
		wall.box(
			at + Vector3(side * 2.6, 9.4, 0.1), Vector3(6.6, 0.5, 1.2), Color("3a2f2c"), -side * 0.7
		)
	wall.kit.finish(MeshKit.Finish.LAMP)
	wall.box(at + Vector3(2.7, 5.2, 0.32), Vector3(1.5, 1.9, 0.05), Color("ffbe6e"))
	wall.kit.finish(MeshKit.Finish.WOOD)
	wall.box(at + Vector3(2.7, 5.2, 0.38), Vector3(0.12, 1.9, 0.06), Color("332a25"))
	wall.box(at + Vector3(2.7, 5.4, 0.38), Vector3(1.5, 0.12, 0.06), Color("332a25"))
	wall.box(at + Vector3(-1.9, 5.2, 0.32), Vector3(1.5, 1.9, 0.05), Color("141a22"))


static func _fence(kit: MeshKit) -> void:
	var back: float = -HALF.y - 1.5
	var left: float = -HALF.x - 2.3
	var holes: Array[float] = _holes()
	for plank: int in 34:
		var x: float = left + 0.3 + float(plank) * 0.68
		var low: float = 0.0
		for hole: float in holes:
			# The planks over a gap are broken off below.
			if absf(x - hole) < 0.62:
				low = 0.95
		_plank(kit, Vector3(x, low, back), 2.3 - low + 0.12 * sin(float(plank) * 2.1), 0.0)
	for plank: int in 34:
		var z: float = back + 0.4 + float(plank) * 0.68
		_plank(kit, Vector3(left, 0.0, z), 2.2 + 0.12 * sin(float(plank) * 1.7), PI * 0.5)
	kit.box(Vector3(3.0, 1.65, back - 0.1), Vector3(24.0, 0.16, 0.08), FENCE.darkened(0.3))
	for rail: float in [0.75, 1.65]:
		kit.box(Vector3(left - 0.1, rail, 2.0), Vector3(0.08, 0.16, 24.0), FENCE.darkened(0.3))


## A plank of weathered wood with a slanted top. Now and then one hangs crooked.
static func _plank(kit: MeshKit, at: Vector3, high: float, turn: float) -> void:
	var pick: float = absf(sin(at.x * 3.1 + at.z * 2.3))
	var crooked: float = 0.07 * (pick - 0.5) if pick < 0.93 else 0.16
	var way: Basis = Basis(Vector3.UP, turn) * Basis(Vector3.BACK, crooked)
	var tone: Color = FENCE.darkened(0.22 * pick)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(at + Vector3(0.0, high * 0.5, 0.0), Vector3(0.56, high, 0.09), tone, way)
	var top: Vector3 = at + way * Vector3(0.0, high, 0.0)
	kit.box(top, Vector3(0.4, 0.4, 0.088), tone, way * Basis(Vector3.BACK, PI * 0.25))


## Plants along the fence, with room for the gaps.
static func _beds(kit: MeshKit) -> void:
	var left: float = -HALF.x - 1.5
	var back: float = -HALF.y - 0.9
	kit.finish(MeshKit.Finish.STONE)
	kit.box(Vector3(left, 0.05, 1.0), Vector3(1.0, 0.1, 17.0), EARTH)
	for plant: int in 17:
		var at: Vector3 = Vector3(left + 0.22 * sin(float(plant) * 2.7), 0.0, -7.0 + float(plant))
		var high: float = 0.7 + 0.45 * absf(sin(float(plant) * 1.3))
		if plant % 3 == 1:
			_fern(kit, at, 0.9 + 0.3 * high)
		else:
			_flower(kit, at, high, PETALS[plant % 5])
	var holes: Array[float] = _holes()
	for plant: int in 16:
		var x: float = -HALF.x + 0.4 + float(plant) * 0.86
		var near: bool = false
		for hole: float in holes:
			near = near or absf(x - hole) < 1.1
		if near:
			continue
		var at: Vector3 = Vector3(x, 0.0, back)
		if plant % 3 == 0:
			_fern(kit, at, 0.9)
		else:
			_flower(kit, at, 0.6 + 0.2 * sin(float(plant)), PETALS[(plant * 2) % 5])


static func _fern(kit: MeshKit, at: Vector3, s: float) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	for leaf: int in 7:
		var a: float = TAU * float(leaf) / 7.0 + at.z
		var out: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var last: Vector3 = at
		for piece: int in 4:
			var t: float = float(piece + 1) / 4.0
			var next: Vector3 = (
				at + out * 0.62 * t * s + Vector3(0.0, (1.5 * t - 1.0 * t * t) * s, 0.0)
			)
			kit.rod(
				last,
				next,
				0.05 * s * (1.2 - t),
				0.05 * s * (1.0 - t) + 0.004,
				LEAF.lightened(0.05 * float(leaf % 3)),
				4
			)
			var side: Vector3 = out.cross(Vector3.UP) * 0.2 * s * (1.15 - t)
			kit.rod(next - side, next + side, 0.02 * s, 0.02 * s, LEAF.lightened(0.06), 4)
			last = next


static func _flower(kit: MeshKit, at: Vector3, high: float, color: Color) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	var head: Vector3 = at + Vector3(0.05 * sin(at.z * 3.0), high, 0.0)
	kit.rod(at, head, 0.035, 0.022, LEAF, 5)
	for leaf: float in [-1.0, 1.0]:
		var root: Vector3 = at + Vector3(0.0, high * 0.3, 0.0)
		kit.rod(root, root + Vector3(leaf * 0.26, 0.16, 0.08), 0.05, 0.004, LEAF.lightened(0.08), 5)
	var tilt: Basis = Basis(Vector3.RIGHT, 0.5) * Basis(Vector3.BACK, -0.4)
	for petal: int in 7:
		var angle: float = TAU * float(petal) / 7.0
		var way: Vector3 = tilt * Vector3(cos(angle), 0.16, sin(angle))
		kit.rod(head, head + way * 0.24, 0.05, 0.03, color, 5)
	kit.ball(head + tilt * Vector3(0.0, 0.04, 0.0), Vector3.ONE * 0.07, Color("5a4a26"), 8, 5)


## The lantern on its post at the bed: the light one sees over the fence.
static func _post(kit: MeshKit) -> void:
	var at: Vector3 = Vector3(-8.6, 0.0, 6.4)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(at + Vector3(0.0, 1.2, 0.0), Vector3(0.22, 2.4, 0.22), FENCE.darkened(0.35))
	kit.finish(MeshKit.Finish.TIN)
	var iron: Color = Color("34383a")
	kit.box(at + Vector3(0.0, 2.44, 0.0), Vector3(0.74, 0.1, 0.74), iron)
	kit.box(at + Vector3(0.0, 3.36, 0.0), Vector3(0.84, 0.1, 0.84), iron)
	kit.box(at + Vector3(0.0, 3.5, 0.0), Vector3(0.44, 0.2, 0.44), iron)
	for x: float in [-0.3, 0.3]:
		for z: float in [-0.3, 0.3]:
			kit.box(at + Vector3(x, 2.9, z), Vector3(0.06, 0.86, 0.06), iron)
	kit.finish(MeshKit.Finish.LAMP)
	kit.box(at + Vector3(0.0, 2.9, 0.0), Vector3(0.5, 0.82, 0.5), Color("ffb766"))


static func _mushrooms(kit: MeshKit, at: Vector3) -> void:
	kit.finish(MeshKit.Finish.WAX)
	for cap: int in 4:
		var spot: Vector3 = (
			at + Vector3(0.5 * sin(float(cap) * 2.2), 0.0, 0.4 * cos(float(cap) * 1.7))
		)
		var high: float = 0.3 + 0.16 * float(cap % 3)
		kit.rod(spot, spot + Vector3(0.0, high, 0.0), 0.08, 0.06, Color("a59c86"), 8)
		var hat: Array[Vector2] = [
			Vector2(0.05, 0.0), Vector2(0.26, 0.02), Vector2(0.2, 0.13), Vector2(0.0, 0.2)
		]
		kit.turned(spot + Vector3(0.0, high - 0.02, 0.0), hat, Color("6d4a35"), 14)


## On the grass: a watering can, a bucket with a trowel, a croquet ball and stepping stones.
static func _things(room: Node3D) -> void:
	var kit: MeshKit = MeshKit.new()
	var can: Vector3 = Vector3(8.6, 0.0, -5.4)
	kit.finish(MeshKit.Finish.TIN)
	kit.cylinder(can + Vector3(0.0, 0.6, 0.0), 0.7, 1.2, TIN, 22, 0.62)
	kit.rod(can + Vector3(0.0, 0.3, 0.6), can + Vector3(0.0, 1.35, 1.6), 0.15, 0.1, TIN, 10)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.rod(
		can + Vector3(0.0, 1.33, 1.58),
		can + Vector3(0.0, 1.5, 1.76),
		0.12,
		0.3,
		TIN.darkened(0.6),
		14
	)
	kit.finish(MeshKit.Finish.TIN)
	for piece: int in 9:
		var a: float = PI * float(piece) / 9.0
		var b: float = PI * float(piece + 1) / 9.0
		var from: Vector3 = can + Vector3(0.0, 1.15 + sin(a) * 0.5, -cos(a) * 0.5)
		kit.rod(
			from,
			can + Vector3(0.0, 1.15 + sin(b) * 0.5, -cos(b) * 0.5),
			0.06,
			0.06,
			TIN.darkened(0.15),
			6
		)
	var bucket: Vector3 = Vector3(8.0, 0.0, 1.2)
	kit.finish(MeshKit.Finish.STEEL)
	kit.cylinder(bucket + Vector3(0.0, 0.42, 0.0), 0.42, 0.84, STEEL, 20, 0.56)
	kit.cylinder(bucket + Vector3(0.0, 0.82, 0.0), 0.59, 0.06, STEEL, 20)
	kit.finish(MeshKit.Finish.STONE)
	kit.ball(bucket + Vector3(0.0, 0.8, 0.0), Vector3(0.5, 0.16, 0.5), EARTH, 14, 6)
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(
		bucket + Vector3(0.16, 0.95, 0.0),
		bucket + Vector3(0.5, 1.75, 0.1),
		0.07,
		0.08,
		Color("7d5a3a"),
		8
	)
	kit.finish(MeshKit.Finish.WOOD)
	var ball: Vector3 = Vector3(7.8, 0.42, 4.2)
	kit.ball(ball, Vector3.ONE * 0.42, Color("8c7a5c"), 18, 11)
	kit.finish(MeshKit.Finish.TIN)
	kit.cylinder(
		ball,
		0.425,
		0.14,
		Color("7a3a30"),
		22,
		-1.0,
		Basis(Vector3(1.0, 0.0, 0.4).normalized(), 0.8)
	)
	FloorFinds.torch(kit, Vector3(7.7, 0.0, 7.2), 1.1, 0.6)
	FloorFinds.spool(kit, Vector3(7.6, 0.0, -1.6), 0.9, Color("3f5a6a"), 1.2)
	kit.finish(MeshKit.Finish.STONE)
	for stone: int in 5:
		var at: Vector3 = Vector3(
			-4.5 + float(stone) * 2.1, 0.03, 10.3 + 0.3 * sin(float(stone) * 2.0)
		)
		kit.cylinder(at, 0.66, 0.08, Color("77766f"), 9, 0.58)
	_mushrooms(kit, Vector3(-5.6, 0.0, 9.6))
	RoomDecor.add(room, kit.commit(), GameMaterials.prop(0.8, 0.05))
