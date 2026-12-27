class_name ShotModels
extends RefCounted
## Meshes of what the toys throw and leave behind: gliders, marbles, jam, clay, trains and flames.

const JAM: Color = Color("3b2350")
## Spread flat on the floor it lets light through: dark bugs stand out from it.
const JAM_FLAT: Color = Color("8e5c78")


static func glider() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	WoodToys.glider(kit, Vector3.ZERO, 1.05, Basis.IDENTITY, ToyModels.hue(3), false)
	return kit.commit()


static func bomber() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	WoodToys.glider(kit, Vector3.ZERO, 1.8, Basis.IDENTITY, ToyModels.hue(0), true)
	return kit.commit()


## An iron ball with a worn band of brass.
static func marble() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STEEL)
	kit.ball(Vector3.ZERO, Vector3.ONE * 0.13, Color("9aa3ad"), 12, 7)
	kit.finish(MeshKit.Finish.BRASS)
	kit.cylinder(Vector3.ZERO, 0.133, 0.035, ToyModels.BRASS, 14)
	return kit.commit()


static func jam_ball() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.WAX)
	kit.ball(Vector3.ZERO, Vector3.ONE * 0.16, JAM.lightened(0.12), 12, 7)
	kit.ball(Vector3(0.0, 0.02, -0.14), Vector3(0.09, 0.08, 0.14), JAM.lightened(0.05), 8, 5)
	return kit.commit()


## A flat blob of dark blackberry jam with radius one.
static func puddle() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.WAX)
	kit.cylinder(Vector3.ZERO, 0.86, 0.012, JAM_FLAT, 24, 0.84)
	for drop: int in 7:
		var angle: float = TAU * float(drop) / 7.0
		var out: float = 0.72 + 0.12 * float(drop % 2)
		var at: Vector3 = Vector3(cos(angle) * out, 0.0, sin(angle) * out)
		var wide: float = 0.24 + 0.05 * float(drop % 3)
		kit.cylinder(at, wide, 0.012, JAM_FLAT, 18, wide * 0.92)
	kit.cylinder(Vector3(-0.2, 0.006, -0.25), 0.3, 0.008, JAM_FLAT.lightened(0.12), 14, 0.24)
	return kit.commit()


## A lump of clay on the floor, with a paper cracker in it when it goes off with a bang.
static func lump(cracker: bool) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STONE)
	var clay: Color = ToyModels.hue(8)
	kit.ball(Vector3(0.0, 0.05, 0.0), Vector3(0.3, 0.13, 0.27), clay, 12, 6)
	kit.ball(Vector3(0.17, 0.04, 0.13), Vector3(0.15, 0.09, 0.14), clay.darkened(0.12), 8, 5)
	kit.ball(Vector3(-0.16, 0.05, -0.12), Vector3(0.16, 0.1, 0.15), clay.lightened(0.08), 8, 5)
	if cracker:
		kit.finish(MeshKit.Finish.CLOTH)
		kit.cylinder(Vector3(0.0, 0.2, 0.0), 0.07, 0.24, ToyModels.hue(0), 10)
		kit.rod(Vector3(0.0, 0.32, 0.0), Vector3(0.05, 0.42, 0.0), 0.012, 0.01, ToyModels.INK, 5)
		kit.finish(MeshKit.Finish.LAMP)
		kit.ball(Vector3(0.05, 0.44, 0.0), Vector3.ONE * 0.035, Color("ff9a4a"), 8, 5)
	return kit.commit()


static func flame() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	for tongue: int in 5:
		var angle: float = TAU * float(tongue) / 5.0
		var out: float = 0.0 if tongue == 0 else 0.13
		var high: float = 0.44 if tongue == 0 else 0.26
		var tone: Color = Color("c8571c") if tongue % 2 == 0 else Color("d98a30")
		var foot: Vector3 = Vector3(cos(angle) * out, 0.02, sin(angle) * out)
		var shape: Array[Vector2] = [
			Vector2(0.0, 0.0),
			Vector2(0.09, high * 0.2),
			Vector2(0.07, high * 0.5),
			Vector2(0.0, high)
		]
		kit.turned(foot, shape, tone, 7)
	return kit.commit()


## The train on the way. branch 1 is the freight train, 2 the express.
static func train(branch: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	TinToys.locomotive(kit, Vector3(0.0, 0.0, 0.12), 1.15, 0, branch)
	for wagon: int in 1 if branch == 0 else 2:
		_wagon(kit, Vector3(0.0, 0.0, -0.58 - float(wagon) * 0.46), branch, wagon)
	return kit.commit()


static func _wagon(kit: MeshKit, at: Vector3, branch: int, wagon: int) -> void:
	var tone: Color = ToyModels.hue(6) if wagon == 0 else ToyModels.hue(2)
	if branch == ToyCatalog.Branch.B:
		tone = ToyModels.hue(6)
	kit.finish(MeshKit.Finish.TIN)
	kit.box(at + Vector3(0.0, 0.2, 0.0), Vector3(0.32, 0.18, 0.38), tone)
	kit.box(at + Vector3(0.0, 0.11, 0.0), Vector3(0.28, 0.03, 0.42), ToyModels.INK)
	var sideways: Basis = Basis(Vector3.BACK, PI * 0.5)
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-1.0, 1.0]:
		for wheel: float in [-0.11, 0.11]:
			var hub: Vector3 = at + Vector3(side * 0.17, 0.08, wheel)
			kit.cylinder(hub, 0.08, 0.04, Color("5d2620"), 12, -1.0, sideways)
	if branch == ToyCatalog.Branch.A:
		kit.finish(MeshKit.Finish.WOOD)
		for crate: int in 2:
			var tilt: Basis = Basis(Vector3.UP, 0.12 * float(crate) - 0.05)
			var spot: Vector3 = at + Vector3(0.0, 0.37, -0.08 + float(crate) * 0.17)
			kit.box(spot, Vector3(0.24, 0.17, 0.15), Color("8a6a44"), tilt)
	elif branch == ToyCatalog.Branch.B:
		kit.box(at + Vector3(0.0, 0.32, 0.0), Vector3(0.3, 0.08, 0.36), Color("b9ae98"))
		kit.box(at + Vector3(0.0, 0.38, 0.0), Vector3(0.34, 0.03, 0.4), ToyModels.INK)
	else:
		# A load of coal.
		kit.finish(MeshKit.Finish.STONE)
		for coal: int in 7:
			var a: float = float(coal) * 2.4
			var spot: Vector3 = at + Vector3(cos(a) * 0.08, 0.29, sin(a) * 0.11)
			kit.ball(spot, Vector3(0.06, 0.045, 0.055), Color("232124"), 6, 4)
