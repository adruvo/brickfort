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
	var tall: MeshInstance3D = RoomDecor.add(parent, build_tall(room), GameMaterials.plastic())
	tall.name = "DressingTall"
	tall.visible = false


## Shows the set that suits the orientation: portrait sees only two narrow strips beside the
## rug, wider at the far end, so it gets its own smaller things tucked into them.
static func orient(parent: Node3D, portrait: bool) -> void:
	var tall: Node3D = parent.get_node_or_null(^"DressingTall")
	if tall != null:
		tall.visible = portrait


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


## The portrait set: smaller things in the two strips beside the rug that a phone sees, more
## of them at the far end where the strips are wider. |x| stays above 6.7, so the rug and its
## border stay free.
static func build_tall(room: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	match room:
		RoomCatalog.Room.KITCHEN:
			_kitchen_tall(kit)
		RoomCatalog.Room.BATHROOM:
			_bathroom_tall(kit)
		RoomCatalog.Room.ATTIC:
			_attic_tall(kit)
		RoomCatalog.Room.GARDEN:
			_garden_tall(kit)
		_:
			_bedroom_tall(kit)
	return kit.commit()


static func _bedroom_tall(kit: MeshKit) -> void:
	DecorProps.block(kit, Vector3(-7.15, 0.0, -3.6), Color("e5383b"), 0.3)
	DecorProps.block(kit, Vector3(-7.2, 0.0, -2.9), Color("2f7fe6"), -0.2, 0.42)
	DecorProps.crayon(kit, Vector3(-7.0, 0.0, -0.4), Color("3dba5c"), 0.25)
	DecorProps.car(kit, Vector3(7.35, 0.0, -3.4), Color("ffc61a"), 0.4)
	DecorProps.ball(kit, Vector3(7.2, 0.0, -0.4), 0.3, Color("e5383b"), Color.WHITE)
	DecorProps.crayon(kit, Vector3(7.0, 0.0, 2.4), Color("9d5bd6"), -0.3)
	DecorProps.crayon(kit, Vector3(7.05, 0.0, 2.9), Color("ff8a1f"), 0.1)
	DecorProps.block(kit, Vector3(6.95, 0.0, 5.6), Color("3dba5c"), 0.6, 0.4)


static func _kitchen_tall(kit: MeshKit) -> void:
	for apple: int in 2:
		var at: Vector3 = Vector3(-7.1 - 0.1 * float(apple), 0.0, -5.6 + 0.6 * float(apple))
		kit.ball(at + Vector3(0.0, 0.24, 0.0), Vector3.ONE * 0.24, Color("e5383b"), 12, 7)
		kit.cylinder(at + Vector3(0.0, 0.5, 0.0), 0.025, 0.14, DecorProps.WOOD, 5)
	var spoon: Basis = Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, PI * 0.5)
	kit.cylinder(Vector3(-7.0, 0.05, 0.6), 0.04, 0.8, Color("c9ced6"), 6, -1.0, spoon)
	kit.ball(
		Vector3(-7.0, 0.06, 0.6) + spoon * Vector3(0.0, 0.5, 0.0),
		Vector3(0.14, 0.05, 0.2),
		Color("c9ced6"),
		10,
		5,
		Basis(Vector3.UP, 0.5)
	)
	kit.cylinder(Vector3(7.3, 0.3, -4.2), 0.26, 0.6, Color("ffc61a"), 14, 0.3)
	kit.cylinder(Vector3(7.3, 0.61, -4.2), 0.22, 0.02, Color("8a5a36"), 14)
	DecorProps.ball(kit, Vector3(7.15, 0.0, -1.0), 0.26, Color("ff8a1f"), Color("ff8a1f"))
	kit.cylinder(Vector3(7.05, 0.05, 2.6), 0.36, 0.1, Color("e3b47c"), 14)
	for chip: int in 3:
		kit.ball(
			Vector3(6.95 + 0.12 * float(chip), 0.11, 2.5 + 0.1 * float(chip % 2)),
			Vector3.ONE * 0.05,
			Color("5a3a22"),
			6,
			4
		)


static func _bathroom_tall(kit: MeshKit) -> void:
	kit.box(
		Vector3(-7.1, 0.1, -4.4), Vector3(0.5, 0.2, 0.8), Color("ff9ac4"), Basis(Vector3.UP, 0.3)
	)
	kit.box(Vector3(-7.05, 0.16, -1.0), Vector3(0.45, 0.32, 0.7), Color("ffd84a"))
	DecorProps.disc(kit, Vector3(-7.0, 0.0, 2.2), Vector2(0.45, 0.6), Color("bfe8f7"))
	kit.cylinder(Vector3(7.3, 0.45, -4.0), 0.24, 0.9, Color("53b9ff"), 12)
	kit.cylinder(Vector3(7.3, 0.98, -4.0), 0.1, 0.16, Color.WHITE, 10)
	DecorProps.ball(kit, Vector3(7.15, 0.0, -0.8), 0.28, Color("ff5fa2"), Color("ffc61a"))
	kit.box(Vector3(7.0, 0.04, 2.8), Vector3(0.6, 0.08, 0.9), Color.WHITE, Basis(Vector3.UP, -0.2))


static func _attic_tall(kit: MeshKit) -> void:
	DecorProps.block(kit, Vector3(-7.15, 0.0, -4.0), Color("8c3b44"), 0.4, 0.55)
	kit.cylinder(Vector3(-7.05, 0.3, -1.2), 0.12, 0.6, Color("f2e6cf"), 10)
	kit.cylinder(Vector3(-7.05, 0.04, -1.2), 0.24, 0.08, Color("b08d57"), 12)
	DecorProps.spool(kit, Vector3(7.25, 0.0, -4.4), Color("c9443c"))
	var buttons: Array[Color] = [Color("e9c46a"), Color("4f86c6"), Color("8c3b44")]
	for button: int in buttons.size():
		kit.cylinder(
			Vector3(7.0 + 0.2 * float(button % 2), 0.03, -1.0 + 0.4 * float(button)),
			0.13,
			0.05,
			buttons[button],
			10
		)
	var two: Array[Color] = [OLD_BOOKS[0], OLD_BOOKS[1]]
	DecorProps.books(kit, Vector3(7.05, 0.0, 2.6), two, 0.9)


static func _garden_tall(kit: MeshKit) -> void:
	DecorProps.mushroom(kit, Vector3(-7.1, 0.0, -4.6), 0.9, Color("e5383b"))
	DecorProps.mushroom(kit, Vector3(-7.2, 0.0, -4.0), 0.6, Color("ff8a1f"))
	for stone: int in 3:
		kit.ball(
			Vector3(-7.0, 0.06, -0.8 + 0.5 * float(stone)),
			Vector3(0.22, 0.12, 0.18),
			Color("c9c2b4").darkened(0.08 * float(stone)),
			8,
			5
		)
	DecorProps.mushroom(kit, Vector3(7.25, 0.0, -4.2), 1.0, Color("e5383b"))
	DecorProps.ball(kit, Vector3(7.15, 0.0, -0.6), 0.3, Color("2f7fe6"), Color.WHITE)
	for petal: int in 5:
		var angle: float = TAU * float(petal) / 5.0
		kit.ball(
			Vector3(7.0 + cos(angle) * 0.14, 0.05, 2.6 + sin(angle) * 0.14),
			Vector3(0.1, 0.03, 0.1),
			Color.WHITE,
			6,
			3
		)
	kit.ball(Vector3(7.0, 0.07, 2.6), Vector3.ONE * 0.07, Color("ffc61a"), 6, 4)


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
