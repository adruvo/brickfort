class_name RoomDressing
extends RefCounted
## The second layer of things around the rug, so each room tells its own story: a child's
## evening in the bedroom, a busy morning in the kitchen, bath time, an old attic and a summer
## afternoon in the garden. Everything stands off the rug (|x| > 7, |z| > 9) and stays low
## at the edges, so no cell is hidden. In landscape -x is the top of the screen, +x the bottom
## and +z the left; portrait shows only a little of it.

const BOOKS: Array[Color] = [Color("2f7fe6"), Color("e5383b"), Color("ffc61a"), Color("3dba5c")]
const OLD_BOOKS: Array[Color] = [Color("7a4a3a"), Color("4f6b5a"), Color("8c3b44"), Color("5a5577")]


static func add(parent: Node3D, room: int) -> void:
	var mesh: ArrayMesh = build(room)
	var instance: MeshInstance3D = RoomDecor.add(parent, mesh, GameMaterials.plastic())
	instance.name = "Dressing"


static func build(room: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	match room:
		RoomCatalog.Room.KITCHEN:
			_kitchen(kit)
		RoomCatalog.Room.BATHROOM:
			_bathroom(kit)
		RoomCatalog.Room.ATTIC:
			_attic(kit)
		RoomCatalog.Room.GARDEN:
			_garden(kit)
		_:
			_bedroom(kit)
	return kit.commit()


## Bedtime: slippers by the door, a pile of story books, a rocket and a xylophone on the
## floor, paper stars cut out for the ceiling.
static func _bedroom(kit: MeshKit) -> void:
	DecorProps.slippers(kit, Vector3(-7.25, 0.0, 1.4), Color("ff8fb8"), 1.5)
	DecorProps.books(kit, Vector3(-7.25, 0.0, -6.4), BOOKS, 0.4)
	DecorProps.rocket(kit, Vector3(-7.15, 0.0, 3.7), Color("e5383b"), PI * 0.5)
	DecorProps.xylophone(kit, Vector3(-3.4, 0.0, 10.0), 0.1)
	# Paper stars cut out for the ceiling, dropped on the floor.
	for star: int in 4:
		var at: Vector3 = Vector3(7.6 + 0.55 * float(star % 2), 0.02, -8.2 + 0.7 * float(star))
		kit.cylinder(at, 0.26, 0.02, Color("ffd84a"), 5)


## Morning rush: a cat bowl with biscuits, a shopping bag that fell over, a rolling pin and a
## stack of plates.
static func _kitchen(kit: MeshKit) -> void:
	var bowl: Vector3 = Vector3(-1.0, 0.0, 9.9)
	kit.cylinder(bowl + Vector3(0.0, 0.16, 0.0), 0.62, 0.32, Color("53b9ff"), 18, 0.75)
	kit.cylinder(bowl + Vector3(0.0, 0.33, 0.0), 0.55, 0.02, Color("8a5a36"), 18)
	for bit: int in 6:
		kit.ball(
			bowl + Vector3(0.9 + 0.2 * sin(float(bit) * 2.0), 0.06, -0.5 + 0.22 * float(bit)),
			Vector3(0.09, 0.05, 0.07),
			Color("a8693c"),
			6,
			4
		)
	var bag: Vector3 = Vector3(-7.4, 0.0, 3.8)
	var lie: Basis = Basis(Vector3.UP, 0.4) * Basis(Vector3.BACK, PI * 0.5)
	kit.box(bag + Vector3(0.0, 0.4, 0.0), Vector3(0.8, 1.4, 1.0), Color("e8d2a6"), lie)
	for carrot: int in 3:
		var turn: Basis = (
			Basis(Vector3.UP, 1.2 + 0.3 * float(carrot)) * Basis(Vector3.BACK, PI * 0.5)
		)
		var at: Vector3 = bag + Vector3(-0.9 - 0.3 * float(carrot), 0.14, 0.4 + 0.3 * float(carrot))
		kit.cylinder(at, 0.13, 0.75, Color("ff8a1f"), 8, 0.02, turn)
		kit.ball(
			at + turn * Vector3(0.0, -0.45, 0.0), Vector3(0.1, 0.16, 0.1), Color("3dba5c"), 6, 4
		)
	var pin: Basis = Basis(Vector3.UP, -0.3) * Basis(Vector3.RIGHT, PI * 0.5)
	kit.cylinder(Vector3(-7.3, 0.18, 7.0), 0.18, 1.3, Color("e3b47c"), 12, -1.0, pin)
	for end: float in [-0.9, 0.9]:
		kit.cylinder(
			Vector3(-7.3, 0.18, 7.0) + pin * Vector3(0.0, end, 0.0),
			0.07,
			0.5,
			DecorProps.WOOD,
			8,
			-1.0,
			pin
		)
	for plate: int in 4:
		kit.cylinder(
			Vector3(-7.4, 0.05 + 0.09 * float(plate), -3.5),
			0.62 - 0.02 * float(plate),
			0.07,
			Color.WHITE,
			18
		)
	kit.cylinder(Vector3(-7.4, 0.41, -3.5), 0.5, 0.02, Color("53b9ff"), 18)


## Bath time: a toy boat, a cup of toothbrushes, a puddle the splashing left and stacking cups.
static func _bathroom(kit: MeshKit) -> void:
	DecorProps.boat(kit, Vector3(-2.6, 0.0, 10.0), Color("e5383b"), 0.5)
	DecorProps.disc(kit, Vector3(1.2, 0.0, 10.0), Vector2(1.5, 0.8), Color("bfe8f7"))
	var cup: Vector3 = Vector3(7.6, 0.0, -4.0)
	kit.cylinder(cup + Vector3(0.0, 0.35, 0.0), 0.3, 0.7, Color("9d5bd6"), 14, 0.34)
	for brush: int in 2:
		var lean: Basis = Basis(Vector3.BACK, -0.25 + 0.5 * float(brush))
		kit.cylinder(cup + Vector3(0.0, 0.9, 0.0), 0.05, 0.9, BOOKS[brush], 6, -1.0, lean)
		kit.box(
			cup + lean * Vector3(0.0, 0.45, 0.0) + Vector3(0.0, 0.9, 0.0),
			Vector3(0.1, 0.22, 0.08),
			Color.WHITE,
			lean
		)
	var cups: Array[Color] = [Color("ff5fa2"), Color("ffc61a"), Color("3dba5c"), Color("53b9ff")]
	for index: int in cups.size():
		var size: float = 0.42 - 0.07 * float(index)
		kit.cylinder(
			Vector3(-5.2, size * 0.5 + 0.25 * float(index), 11.2),
			size,
			size,
			cups[index],
			14,
			size * 1.15
		)


## Forgotten things: a pile of old books, a tin drum, a spool of thread and a lamp without a
## bulb.
static func _attic(kit: MeshKit) -> void:
	DecorProps.books(kit, Vector3(-6.6, 0.0, 10.2), OLD_BOOKS, -0.3)
	var drum: Vector3 = Vector3(-3.4, 0.0, 11.3)
	kit.cylinder(drum + Vector3(0.0, 0.32, 0.0), 0.55, 0.64, Color("c9443c"), 16)
	for rim: float in [0.04, 0.6]:
		kit.cylinder(drum + Vector3(0.0, rim, 0.0), 0.58, 0.08, Color("e9c46a"), 16)
	kit.cylinder(drum + Vector3(0.0, 0.66, 0.0), 0.5, 0.02, Color("f2e6cf"), 16)
	DecorProps.spool(kit, Vector3(7.4, 0.0, -2.6), Color("4f86c6"))
	var lamp: Vector3 = Vector3(-7.4, 0.0, -1.5)
	kit.cylinder(lamp + Vector3(0.0, 0.06, 0.0), 0.38, 0.12, Color("6b5a48"), 14)
	kit.cylinder(lamp + Vector3(0.0, 0.7, 0.0), 0.05, 1.2, Color("b08d57"), 8)
	kit.cylinder(lamp + Vector3(0.0, 1.35, 0.0), 0.55, 0.5, Color("e8cfa0"), 16, 0.3)


## Summer: mushrooms by the stones, a pinwheel stuck in the lawn and a lost sandal.
static func _garden(kit: MeshKit) -> void:
	DecorProps.mushroom(kit, Vector3(-6.0, 0.0, 10.2), 1.2, Color("e5383b"))
	DecorProps.mushroom(kit, Vector3(-5.5, 0.0, 10.8), 0.8, Color("e5383b"))
	DecorProps.mushroom(kit, Vector3(-6.6, 0.0, 10.9), 0.7, Color("ff8a1f"))
	var wheel: Vector3 = Vector3(-7.6, 0.0, 3.5)
	kit.cylinder(wheel + Vector3(0.0, 0.6, 0.0), 0.04, 1.2, Color.WHITE, 6)
	var blades: Array[Color] = [Color("e5383b"), Color("ffc61a"), Color("2f7fe6"), Color("3dba5c")]
	for blade: int in 4:
		var turn: Basis = Basis(Vector3.RIGHT, TAU * float(blade) / 4.0 + 0.3)
		kit.box(
			wheel + Vector3(0.0, 1.25, 0.0) + turn * Vector3(0.0, 0.22, 0.0),
			Vector3(0.03, 0.44, 0.2),
			blades[blade],
			turn
		)
	kit.ball(wheel + Vector3(0.0, 1.25, 0.0), Vector3.ONE * 0.07, Color.WHITE, 8, 5)
	var sandal: Vector3 = Vector3(-1.35, 0.0, 10.6)
	var spin: Basis = Basis(Vector3.UP, 0.7)
	kit.ball(
		sandal + Vector3(0.0, 0.05, 0.0), Vector3(0.28, 0.05, 0.55), Color("53b9ff"), 12, 4, spin
	)
	kit.box(
		sandal + Vector3(0.0, 0.14, 0.0) + spin * Vector3(0.0, 0.0, 0.18),
		Vector3(0.5, 0.08, 0.1),
		Color("ffc61a"),
		spin
	)
