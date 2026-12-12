class_name ToyModels
extends RefCounted
## Procedural meshes of the five toys. Each toy is a base that stays put and a head that
## turns toward its target. Forward is +Z, the origin is at the feet.

const SIDES: int = 12


## Base mesh: a round stand, with one gold band per upgrade level.
static func base(toy: int, level: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var color: Color = GameColors.TOYS[toy].darkened(0.25)
	kit.cylinder(Vector3(0.0, 0.05, 0.0), 0.36, 0.1, color, 16, 0.32)
	for band: int in level:
		var y: float = 0.115 + float(band) * 0.035
		kit.cylinder(Vector3(0.0, y, 0.0), 0.3 - float(band) * 0.04, 0.03, GameColors.GOLD, 16)
	return kit.commit()


static func head(toy: int, level: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	match toy:
		ToyCatalog.Toy.SOLDIER:
			_soldier(kit, level)
		ToyCatalog.Toy.ROBOT:
			_robot(kit, level)
		ToyCatalog.Toy.WATER:
			_water(kit, level)
		ToyCatalog.Toy.PLANE:
			_plane_launcher(kit, level)
		_:
			_cannon(kit, level)
	return kit.commit()


## The paper plane projectile, nose toward +Z.
static func paper_plane() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	_paper_plane(kit, Vector3.ZERO, 1.0)
	return kit.commit()


static func marble() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.ball(Vector3.ZERO, Vector3.ONE * 0.13, Color("4a6cf0"), 10, 6)
	kit.ball(Vector3(0.04, 0.05, 0.04), Vector3.ONE * 0.06, Color("bfe0ff"), 6, 4)
	return kit.commit()


static func _soldier(kit: MeshKit, level: int) -> void:
	var red: Color = GameColors.TOYS[0]
	var blue: Color = Color("27408f")
	var y: float = 0.1 + float(level) * 0.03
	kit.cylinder(Vector3(-0.07, y + 0.13, 0.0), 0.055, 0.26, blue, 8)
	kit.cylinder(Vector3(0.07, y + 0.13, 0.0), 0.055, 0.26, blue, 8)
	kit.cylinder(Vector3(0.0, y + 0.4, 0.0), 0.15, 0.3, red, SIDES, 0.12)
	kit.box(Vector3(0.0, y + 0.4, 0.125), Vector3(0.05, 0.3, 0.03), Color.WHITE)
	kit.box(Vector3(0.0, y + 0.3, 0.0), Vector3(0.31, 0.04, 0.31), GameColors.INK)
	kit.ball(Vector3(0.0, y + 0.64, 0.0), Vector3.ONE * 0.11, GameColors.SKIN, 10, 6)
	kit.cylinder(Vector3(0.0, y + 0.8, 0.0), 0.1, 0.22, GameColors.INK, SIDES, 0.115)
	kit.cylinder(Vector3(0.0, y + 0.7, 0.0), 0.125, 0.03, GameColors.INK, SIDES)
	kit.box(Vector3(0.0, y + 0.84, 0.1), Vector3(0.06, 0.06, 0.02), GameColors.GOLD)
	kit.cylinder(Vector3(0.0, y + 0.925, 0.0), 0.085, 0.03, red, SIDES)
	kit.ball(Vector3(-0.15, y + 0.53, 0.0), Vector3.ONE * 0.065, GameColors.GOLD, 8, 5)
	kit.ball(Vector3(0.15, y + 0.53, 0.0), Vector3.ONE * 0.065, GameColors.GOLD, 8, 5)
	kit.box(Vector3(0.04, y + 0.66, 0.1), Vector3(0.025, 0.025, 0.02), GameColors.INK)
	kit.box(Vector3(-0.04, y + 0.66, 0.1), Vector3(0.025, 0.025, 0.02), GameColors.INK)
	# Arms and the rifle, aimed forward.
	kit.box(Vector3(0.17, y + 0.44, 0.08), Vector3(0.06, 0.07, 0.24), red)
	kit.box(Vector3(-0.17, y + 0.42, 0.02), Vector3(0.06, 0.2, 0.07), red)
	kit.box(Vector3(0.17, y + 0.47, 0.3), Vector3(0.035, 0.045, 0.46), Color("5b3a1e"))
	kit.cylinder(
		Vector3(0.17, y + 0.48, 0.56),
		0.016,
		0.14,
		Color("8d95a6"),
		6,
		-1.0,
		Basis(Vector3.RIGHT, PI * 0.5)
	)


static func _robot(kit: MeshKit, level: int) -> void:
	var teal: Color = GameColors.TOYS[1]
	var grey: Color = Color("c9d2de")
	var y: float = 0.1 + float(level) * 0.03
	kit.box(Vector3(-0.1, y + 0.08, 0.0), Vector3(0.11, 0.16, 0.2), GameColors.INK)
	kit.box(Vector3(0.1, y + 0.08, 0.0), Vector3(0.11, 0.16, 0.2), GameColors.INK)
	kit.box(Vector3(0.0, y + 0.36, 0.0), Vector3(0.36, 0.38, 0.26), teal)
	kit.box(Vector3(0.0, y + 0.38, 0.135), Vector3(0.2, 0.16, 0.02), grey)
	kit.box(Vector3(-0.05, y + 0.4, 0.15), Vector3(0.05, 0.05, 0.02), Color("ff4d4d"))
	kit.box(Vector3(0.05, y + 0.4, 0.15), Vector3(0.05, 0.05, 0.02), Color("ffd23e"))
	kit.box(Vector3(0.0, y + 0.7, 0.0), Vector3(0.28, 0.22, 0.22), grey)
	kit.box(Vector3(0.0, y + 0.71, 0.115), Vector3(0.22, 0.08, 0.02), GameColors.INK)
	kit.box(Vector3(0.0, y + 0.71, 0.125), Vector3(0.16, 0.04, 0.02), Color("ff3b3b"))
	kit.cylinder(Vector3(0.0, y + 0.87, 0.0), 0.012, 0.12, GameColors.INK, 6)
	kit.ball(Vector3(0.0, y + 0.95, 0.0), Vector3.ONE * 0.04, Color("ff3b3b"), 8, 5)
	kit.box(Vector3(0.23, y + 0.4, 0.06), Vector3(0.08, 0.09, 0.3), grey)
	kit.box(Vector3(-0.23, y + 0.4, 0.06), Vector3(0.08, 0.09, 0.3), grey)
	kit.box(Vector3(0.23, y + 0.4, 0.23), Vector3(0.11, 0.11, 0.06), GameColors.INK)
	kit.box(Vector3(-0.23, y + 0.4, 0.23), Vector3(0.11, 0.11, 0.06), GameColors.INK)


static func _water(kit: MeshKit, level: int) -> void:
	var green: Color = GameColors.TOYS[2]
	var orange: Color = Color("ff8a1f")
	var y: float = 0.1 + float(level) * 0.03
	kit.cylinder(Vector3(0.0, y + 0.14, 0.0), 0.05, 0.28, GameColors.INK, 8)
	kit.box(Vector3(0.0, y + 0.36, 0.02), Vector3(0.14, 0.18, 0.44), green)
	kit.box(Vector3(0.0, y + 0.24, -0.12), Vector3(0.1, 0.2, 0.1), orange)
	kit.ball(Vector3(0.0, y + 0.54, -0.06), Vector3(0.13, 0.12, 0.17), Color("4fb4ff"), 10, 6)
	kit.cylinder(Vector3(0.0, y + 0.64, -0.06), 0.045, 0.05, orange, 8)
	var forward: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	kit.cylinder(Vector3(0.0, y + 0.38, 0.34), 0.05, 0.24, orange, 10, 0.035, forward)
	kit.cylinder(Vector3(0.0, y + 0.38, 0.47), 0.045, 0.03, GameColors.INK, 10, -1.0, forward)


static func _plane_launcher(kit: MeshKit, level: int) -> void:
	var wood: Color = GameColors.WOOD
	var y: float = 0.1 + float(level) * 0.03
	kit.box(Vector3(0.0, y + 0.06, 0.0), Vector3(0.34, 0.12, 0.5), wood)
	var ramp: Basis = Basis(Vector3.RIGHT, -0.5)
	kit.box(Vector3(0.0, y + 0.26, 0.04), Vector3(0.2, 0.04, 0.6), wood.lightened(0.15), ramp)
	kit.box(Vector3(-0.14, y + 0.2, -0.18), Vector3(0.04, 0.3, 0.04), Color("d9342b"))
	kit.box(Vector3(0.14, y + 0.2, -0.18), Vector3(0.04, 0.3, 0.04), Color("d9342b"))
	kit.box(Vector3(0.0, y + 0.33, -0.18), Vector3(0.3, 0.025, 0.025), Color("ffcf3a"))
	_paper_plane(kit, Vector3(0.0, y + 0.36, 0.06), 0.8, ramp)


static func _paper_plane(
	kit: MeshKit, at: Vector3, scale: float, basis: Basis = Basis.IDENTITY
) -> void:
	var white: Color = GameColors.TOYS[3]
	var left: Basis = basis * Basis(Vector3.BACK, 0.35)
	var right: Basis = basis * Basis(Vector3.BACK, -0.35)
	var wing: Vector3 = Vector3(0.2, 0.012, 0.46) * scale
	kit.box(at + basis * Vector3(-0.09, 0.03, 0.0) * scale, wing, white, left)
	kit.box(at + basis * Vector3(0.09, 0.03, 0.0) * scale, wing, white, right)
	kit.box(at, Vector3(0.025, 0.08, 0.46) * scale, white.darkened(0.12), basis)
	kit.box(
		at + basis * Vector3(0.0, 0.0, 0.25) * scale,
		Vector3(0.03, 0.03, 0.06) * scale,
		Color("d9342b"),
		basis
	)


static func _cannon(kit: MeshKit, level: int) -> void:
	var purple: Color = GameColors.TOYS[4]
	var y: float = 0.1 + float(level) * 0.03
	var side: Basis = Basis(Vector3.BACK, PI * 0.5)
	kit.cylinder(Vector3(-0.2, y + 0.16, -0.02), 0.16, 0.06, GameColors.GOLD, 12, -1.0, side)
	kit.cylinder(Vector3(0.2, y + 0.16, -0.02), 0.16, 0.06, GameColors.GOLD, 12, -1.0, side)
	kit.cylinder(Vector3(-0.24, y + 0.16, -0.02), 0.05, 0.03, Color("d9342b"), 8, -1.0, side)
	kit.cylinder(Vector3(0.24, y + 0.16, -0.02), 0.05, 0.03, Color("d9342b"), 8, -1.0, side)
	kit.box(Vector3(0.0, y + 0.14, -0.04), Vector3(0.3, 0.12, 0.36), GameColors.WOOD)
	var tilt: Basis = Basis(Vector3.RIGHT, PI * 0.5 - 0.55)
	kit.cylinder(Vector3(0.0, y + 0.36, 0.1), 0.13, 0.5, purple, 12, 0.11, tilt)
	kit.cylinder(
		Vector3(0.0, y + 0.36, 0.1) + tilt * Vector3(0.0, 0.25, 0.0),
		0.135,
		0.06,
		purple.darkened(0.3),
		12,
		-1.0,
		tilt
	)
	kit.ball(
		Vector3(0.0, y + 0.36, 0.1) + tilt * Vector3(0.0, -0.25, 0.0),
		Vector3.ONE * 0.13,
		purple,
		10,
		6
	)
