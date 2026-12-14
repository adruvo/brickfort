class_name LateToyModels
extends RefCounted
## Meshes of the modelling clay, the magnifying glass and the toy train, and of what they
## leave on the way. See ToyModels for the rules.

const CLAY_TONES: Array[Color] = [
	Color("5cc46a"), Color("ff8fa8"), Color("53b9ff"), Color("ffc61a"), Color("9d5bd6")
]
const RAINBOW: Array[Color] = [
	Color("ff5a5a"), Color("ffc61a"), Color("5cc46a"), Color("53b9ff"), Color("b06be0")
]
const STEEL: Color = Color("cfd6df")
const RED: Color = Color("e5383b")
const SPARK: Color = Color("ffd23e")


## A little clay man: belly, head, round ears, big hands with a lump ready to throw.
static func clay(kit: MeshKit, level: int, branch: int) -> void:
	var y: float = 0.1 + float(level) * 0.03
	var green: Color = GameColors.TOYS[ToyCatalog.Toy.CLAY]
	kit.ball(Vector3(0.0, y + 0.2, 0.0), Vector3(0.24, 0.22, 0.2), green, 12, 7)
	kit.ball(Vector3(0.0, y + 0.52, 0.02), Vector3(0.2, 0.19, 0.18), green.lightened(0.1), 12, 7)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.11, y + 0.04, 0.08), Vector3(0.1, 0.07, 0.14), green, 8, 5)
		kit.ball(Vector3(side * 0.2, y + 0.62, 0.0), Vector3.ONE * 0.08, CLAY_TONES[1], 8, 5)
		kit.ball(Vector3(side * 0.075, y + 0.57, 0.17), Vector3.ONE * 0.052, Color.WHITE, 8, 5)
		kit.ball(Vector3(side * 0.075, y + 0.57, 0.21), Vector3.ONE * 0.027, GameColors.INK, 6, 4)
		kit.ball(Vector3(side * 0.26, y + 0.28, 0.12), Vector3(0.08, 0.08, 0.16), green, 8, 5)
	kit.ball(Vector3(0.0, y + 0.46, 0.19), Vector3(0.07, 0.025, 0.03), GameColors.INK, 8, 4)
	kit.ball(Vector3(0.0, y + 0.23, 0.16), Vector3(0.14, 0.12, 0.07), CLAY_TONES[3], 10, 5)
	if branch == ToyCatalog.Branch.A:
		_clay_crown(kit, y, level)
	elif branch == ToyCatalog.Branch.B:
		_crackers(kit, y, 2 + level)
	else:
		kit.ball(Vector3(0.26, y + 0.36, 0.26), Vector3.ONE * 0.1, CLAY_TONES[2], 10, 6)


## Sticky clay: lumps of every color on the head and around the feet.
static func _clay_crown(kit: MeshKit, y: float, level: int) -> void:
	var lumps: int = 4 + level * 2
	var size: float = 0.065 + 0.012 * float(level)
	for lump: int in lumps:
		var angle: float = TAU * float(lump) / float(lumps)
		var out: Vector3 = Vector3(cos(angle), 0.0, sin(angle))
		kit.ball(
			out * 0.14 + Vector3.UP * (y + 0.7), Vector3.ONE * size, CLAY_TONES[lump % 5], 8, 5
		)
		kit.ball(
			out * 0.27 + Vector3.UP * (y + 0.06),
			Vector3(0.07, 0.1, 0.07),
			CLAY_TONES[(lump + 1) % 5],
			8,
			5
		)


## Cracker clay: a fan of red sticks on the back.
static func _crackers(kit: MeshKit, y: float, sticks: int) -> void:
	for stick: int in sticks:
		var x: float = (float(stick) - float(sticks - 1) * 0.5) * 0.17
		var lean: Basis = Basis(Vector3.BACK, -x * 1.2)
		kit.cylinder(Vector3(x, y + 0.62, -0.18), 0.06, 0.42, RED, 10, -1.0, lean)
		kit.cylinder(Vector3(x, y + 0.5, -0.18), 0.064, 0.05, Color.WHITE, 10, -1.0, lean)
		kit.ball(Vector3(x * 1.35, y + 0.88, -0.18), Vector3.ONE * 0.045, SPARK, 6, 4)


static func lens(kit: MeshKit, level: int, branch: int) -> void:
	var y: float = 0.1 + float(level) * 0.03
	var brass: Color = GameColors.TOYS[ToyCatalog.Toy.LENS]
	kit.cylinder(Vector3(0.0, y + 0.18, 0.0), 0.05, 0.36, Color("8a4f2c"), 10)
	kit.ball(Vector3(0.0, y + 0.36, 0.0), Vector3.ONE * 0.075, brass, 10, 6)
	var size: float = 0.27 + 0.035 * float(level)
	var tilt: Basis = Basis(Vector3.RIGHT, 0.35)
	var middle: Vector3 = Vector3(0.0, y + 0.42 + size, 0.06)
	for piece: int in 18:
		var angle: float = TAU * float(piece) / 18.0
		kit.box(
			middle + tilt * Vector3(cos(angle) * size, sin(angle) * size, 0.0),
			Vector3(0.075, 0.115, 0.12),
			brass if piece % 3 != 0 else brass.lightened(0.3),
			tilt * Basis(Vector3.BACK, angle)
		)
	var glass: Color = Color("ffb35c") if branch == ToyCatalog.Branch.B else Color("bfeaff")
	kit.ball(middle, Vector3(size * 0.93, size * 0.93, 0.05), glass, 18, 8, tilt)
	kit.ball(
		middle + tilt * Vector3(-size * 0.35, size * 0.35, 0.05),
		Vector3(size * 0.25, size * 0.16, 0.02),
		Color.WHITE,
		8,
		4,
		tilt
	)
	if branch == ToyCatalog.Branch.A:
		_prism(kit, middle, tilt, size, 3 + level)
	elif branch == ToyCatalog.Branch.B:
		_flames(kit, middle, tilt, size, 3 + level * 2)


## Glass wedges in rainbow colors around the rim.
static func _prism(kit: MeshKit, middle: Vector3, tilt: Basis, size: float, wedges: int) -> void:
	for wedge: int in wedges:
		var way: Basis = tilt * Basis(Vector3.BACK, (float(wedge) - float(wedges - 1) * 0.5) * 0.5)
		var at: Vector3 = middle + way * Vector3(0.0, size + 0.14, 0.0)
		kit.cylinder(at, 0.075, 0.2, RAINBOW[wedge % 5], 3, 0.02, way)


## Flames that lick over the rim.
static func _flames(kit: MeshKit, middle: Vector3, tilt: Basis, size: float, count: int) -> void:
	for tongue: int in count:
		var way: Basis = tilt * Basis(Vector3.BACK, (float(tongue) - float(count - 1) * 0.5) * 0.38)
		var tall: float = 0.24 if tongue % 2 == 0 else 0.16
		var tone: Color = Color("ff6a2a") if tongue % 2 == 0 else Color("ffc61a")
		var at: Vector3 = middle + way * Vector3(0.0, size + tall * 0.5, 0.0)
		kit.cylinder(at, 0.07, tall, tone, 6, 0.0, way)


## The depot on the brick: a signal, a piece of track and the train waiting on it.
static func depot(kit: MeshKit, level: int, branch: int) -> void:
	var y: float = 0.1 + float(level) * 0.03
	for sleeper: int in 5:
		var at: Vector3 = Vector3(0.0, y + 0.02, -0.28 + float(sleeper) * 0.14)
		kit.box(at, Vector3(0.42, 0.03, 0.06), GameColors.WOOD)
	for side: float in [-0.13, 0.13]:
		kit.box(Vector3(side, y + 0.05, 0.0), Vector3(0.035, 0.035, 0.68), STEEL)
	_engine(kit, Vector3(0.0, y + 0.05, 0.02), 0.86 + 0.06 * float(level), branch)
	kit.cylinder(Vector3(0.3, y + 0.32, -0.2), 0.022, 0.64, Color.WHITE, 8)
	var arm: Color = ToyModels.BRANCH_B if branch == ToyCatalog.Branch.B else RED
	kit.box(Vector3(0.22, y + 0.6, -0.2), Vector3(0.22, 0.07, 0.03), arm)
	for lamp: int in level:
		var at: Vector3 = Vector3(0.3, y + 0.7 + float(lamp) * 0.1, -0.2)
		kit.ball(at, Vector3.ONE * 0.05, SPARK, 8, 5)


## The train on the way. branch 1 is the freight train, 2 the express.
static func train(branch: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	_engine(kit, Vector3(0.0, 0.0, 0.12), 1.15, branch)
	for wagon: int in 1 if branch == 0 else 2:
		_wagon(kit, Vector3(0.0, 0.0, -0.58 - float(wagon) * 0.46), branch, wagon)
	return kit.commit()


static func _wagon(kit: MeshKit, at: Vector3, branch: int, wagon: int) -> void:
	var tone: Color = Color("2f7fe6") if wagon == 0 else Color("3dba5c")
	if branch == ToyCatalog.Branch.B:
		tone = Color("53d3ff")
	kit.box(at + Vector3(0.0, 0.2, 0.0), Vector3(0.32, 0.18, 0.38), tone)
	for side: float in [-1.0, 1.0]:
		for wheel: float in [-0.11, 0.11]:
			_wheel(kit, at + Vector3(side * 0.17, 0.08, wheel), 0.08)
	if branch == ToyCatalog.Branch.A:
		for crate: int in 2:
			kit.box(
				at + Vector3(0.0, 0.37, -0.08 + float(crate) * 0.17),
				Vector3(0.24, 0.17, 0.15),
				GameColors.WOOD.darkened(0.15 * float(crate))
			)
	elif branch == ToyCatalog.Branch.B:
		kit.box(at + Vector3(0.0, 0.32, 0.0), Vector3(0.3, 0.1, 0.36), Color.WHITE)
	else:
		kit.ball(at + Vector3(0.0, 0.32, 0.0), Vector3(0.12, 0.1, 0.14), Color("ffc61a"), 8, 5)


static func _engine(kit: MeshKit, at: Vector3, s: float, branch: int) -> void:
	if branch == ToyCatalog.Branch.B:
		_express(kit, at, s)
	else:
		_steam_engine(kit, at, s, branch)
	for side: float in [-1.0, 1.0]:
		for wheel: float in [-0.16, 0.02, 0.2]:
			_wheel(kit, at + Vector3(side * 0.165, 0.09, wheel) * s, 0.09 * s)


## A smooth blue nose.
static func _express(kit: MeshKit, at: Vector3, s: float) -> void:
	var blue: Color = Color("2f7fe6")
	kit.box(at + Vector3(0.0, 0.22, -0.08) * s, Vector3(0.32, 0.28, 0.42) * s, blue)
	kit.ball(at + Vector3(0.0, 0.2, 0.14) * s, Vector3(0.16, 0.15, 0.24) * s, blue, 12, 7)
	kit.box(at + Vector3(0.0, 0.31, 0.1) * s, Vector3(0.24, 0.1, 0.16) * s, GameColors.INK)
	kit.box(at + Vector3(0.0, 0.17, -0.08) * s, Vector3(0.335, 0.05, 0.43) * s, Color.WHITE)
	kit.ball(at + Vector3(0.0, 0.17, 0.37) * s, Vector3.ONE * 0.035 * s, GameColors.GOLD, 6, 4)


static func _steam_engine(kit: MeshKit, at: Vector3, s: float, branch: int) -> void:
	var red: Color = GameColors.TOYS[ToyCatalog.Toy.TRAIN]
	var body: Color = red if branch == 0 else GameColors.INK
	var ahead: Basis = ToyModels.FORWARD
	kit.cylinder(at + Vector3(0.0, 0.24, 0.1) * s, 0.13 * s, 0.36 * s, body, 12, -1.0, ahead)
	kit.cylinder(
		at + Vector3(0.0, 0.24, 0.29) * s, 0.135 * s, 0.04 * s, GameColors.GOLD, 12, -1.0, ahead
	)
	kit.box(at + Vector3(0.0, 0.31, -0.16) * s, Vector3(0.3, 0.36, 0.2) * s, red)
	kit.box(at + Vector3(0.0, 0.51, -0.16) * s, Vector3(0.36, 0.05, 0.27) * s, GameColors.INK)
	kit.box(at + Vector3(0.0, 0.38, -0.05) * s, Vector3(0.2, 0.12, 0.03) * s, Color("bfeaff"))
	kit.cylinder(at + Vector3(0.0, 0.43, 0.2) * s, 0.04 * s, 0.16 * s, GameColors.INK, 10, 0.07 * s)
	kit.box(at + Vector3(0.0, 0.09, 0.33) * s, Vector3(0.3, 0.1, 0.08) * s, GameColors.GOLD)


static func _wheel(kit: MeshKit, at: Vector3, radius: float) -> void:
	var sideways: Basis = Basis(Vector3.BACK, PI * 0.5)
	kit.cylinder(at, radius, 0.05, GameColors.INK, 12, -1.0, sideways)
	kit.cylinder(at, radius * 0.5, 0.065, GameColors.GOLD, 8, -1.0, sideways)


## A lump of clay on the floor, with a fuse when it goes off with a bang.
static func lump(cracker: bool) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var tone: Color = Color("ff6a3c") if cracker else GameColors.TOYS[ToyCatalog.Toy.CLAY]
	kit.ball(Vector3(0.0, 0.05, 0.0), Vector3(0.3, 0.13, 0.27), tone, 12, 6)
	kit.ball(Vector3(0.17, 0.04, 0.13), Vector3(0.15, 0.09, 0.14), tone.darkened(0.12), 8, 5)
	kit.ball(Vector3(-0.16, 0.05, -0.12), Vector3(0.16, 0.1, 0.15), tone.lightened(0.14), 8, 5)
	if cracker:
		kit.cylinder(Vector3(0.0, 0.22, 0.0), 0.02, 0.14, GameColors.INK, 6)
		kit.ball(Vector3(0.0, 0.31, 0.0), Vector3.ONE * 0.05, SPARK, 8, 5)
	return kit.commit()


static func flame() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	for tongue: int in 5:
		var angle: float = TAU * float(tongue) / 5.0
		var out: float = 0.0 if tongue == 0 else 0.15
		var at: Vector3 = Vector3(cos(angle) * out, 0.2, sin(angle) * out)
		var tone: Color = Color("ff7a2a") if tongue % 2 == 0 else Color("ffb52a")
		kit.cylinder(at, 0.1, 0.42 if tongue == 0 else 0.26, tone, 6, 0.0)
	return kit.commit()
