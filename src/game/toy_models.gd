class_name ToyModels
extends RefCounted
## Procedural meshes of the toys. Each toy is a base that stays put and a head that turns
## toward its target. Forward is +Z, the origin is at the feet. The variant is a column of
## ToyCatalog (bought, A one, A two, B one, B two): both branches change the silhouette, the
## second step makes it richer.

const SIDES: int = 12

const FORWARD: Basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
## Colors of the stand: gold for branch A, blue steel for branch B.
const BRANCH_A: Color = Color("ffcf3a")
const BRANCH_B: Color = Color("53d3ff")
## What a toy is made of, plastic when it is not named here.
const FINISH: Dictionary[int, MeshKit.Finish] = {
	ToyCatalog.Toy.SOLDIER: MeshKit.Finish.TIN,
	ToyCatalog.Toy.ROBOT: MeshKit.Finish.TIN,
	ToyCatalog.Toy.PLANE: MeshKit.Finish.WOOD,
	ToyCatalog.Toy.DRUM: MeshKit.Finish.TIN,
	ToyCatalog.Toy.TRAIN: MeshKit.Finish.TIN,
	ToyCatalog.Toy.PAINT: MeshKit.Finish.TIN,
	ToyCatalog.Toy.LENS: MeshKit.Finish.WOOD,
	ToyCatalog.Toy.DOLL: MeshKit.Finish.WOOD,
}


## Base mesh: a round stand, with one band per upgrade step in the color of the branch.
static func base(toy: int, variant: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var color: Color = GameColors.TOYS[toy].darkened(0.1)
	var level: int = ToyCatalog.level_of(variant)
	var branch: int = ToyCatalog.branch_of(variant)
	var band_color: Color = BRANCH_B if branch == ToyCatalog.Branch.B else BRANCH_A
	# A pale foot under a disc in the color of the toy: the pale ring cuts it out of the bricks.
	kit.cylinder(Vector3(0.0, 0.035, 0.0), 0.4, 0.07, Color("f6ead2"), 20, 0.38)
	for band: int in level:
		var y: float = 0.09 + float(band) * 0.035
		kit.cylinder(Vector3(0.0, y, 0.0), 0.37 - float(band) * 0.035, 0.04, band_color, 20)
	var top: float = 0.085 + float(level) * 0.035
	kit.cylinder(Vector3(0.0, top, 0.0), 0.33 - float(level) * 0.025, 0.04, color, 20)
	return kit.commit()


static func head(toy: int, variant: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var level: int = ToyCatalog.level_of(variant)
	var branch: int = ToyCatalog.branch_of(variant)
	kit.finish(FINISH[toy] if FINISH.has(toy) else MeshKit.Finish.PLASTIC)
	match toy:
		ToyCatalog.Toy.SOLDIER:
			_soldier(kit, level, branch)
		ToyCatalog.Toy.ROBOT:
			_robot(kit, level, branch)
		ToyCatalog.Toy.WATER:
			_water(kit, level, branch)
		ToyCatalog.Toy.PLANE:
			_plane_launcher(kit, level, branch)
		ToyCatalog.Toy.MARBLE:
			_cannon(kit, level, branch)
		ToyCatalog.Toy.TOP:
			_spinning_top(kit, level, branch)
		ToyCatalog.Toy.DRUM:
			_drum(kit, level, branch)
		ToyCatalog.Toy.CLAY:
			LateToyModels.clay(kit, level, branch)
		ToyCatalog.Toy.LENS:
			LateToyModels.lens(kit, level, branch)
		ToyCatalog.Toy.TRAIN:
			LateToyModels.depot(kit, level, branch)
		ToyCatalog.Toy.PAINT:
			GardenToyModels.paint(kit, level, branch)
		ToyCatalog.Toy.DOLL:
			GardenToyModels.doll(kit, level, branch)
		ToyCatalog.Toy.FROG:
			GardenToyModels.frog(kit, level, branch)
		_:
			_jack(kit, level, branch)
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


static func bomber() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	_paper_plane(kit, Vector3.ZERO, 1.8, Basis.IDENTITY, Color("ff6b5e"))
	kit.ball(Vector3(0.0, -0.1, 0.0), Vector3(0.1, 0.1, 0.18), GameColors.INK, 10, 6)
	return kit.commit()


static func jam_ball() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.ball(Vector3.ZERO, Vector3.ONE * 0.16, Color("c2184b"), 10, 6)
	kit.ball(Vector3(0.05, 0.07, 0.05), Vector3.ONE * 0.06, Color("ff9ab5"), 6, 4)
	return kit.commit()


## A flat blob of jam with radius one.
static func puddle() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var jam: Color = Color("8f2348")
	kit.cylinder(Vector3.ZERO, 0.86, 0.03, jam, 18, 0.8)
	for drop: int in 7:
		var angle: float = TAU * float(drop) / 7.0
		var out: float = 0.72 + 0.12 * float(drop % 2)
		var at: Vector3 = Vector3(cos(angle) * out, 0.0, sin(angle) * out)
		kit.cylinder(at, 0.24 + 0.05 * float(drop % 3), 0.03, jam, 12, 0.2)
	kit.cylinder(Vector3(-0.2, 0.02, -0.25), 0.3, 0.02, jam.lightened(0.25), 12)
	return kit.commit()


static func _soldier(kit: MeshKit, level: int, branch: int) -> void:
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
	# Arms, aimed forward.
	kit.box(Vector3(0.17, y + 0.44, 0.08), Vector3(0.06, 0.07, 0.24), red)
	kit.box(Vector3(-0.17, y + 0.42, 0.02), Vector3(0.06, 0.2, 0.07), red)
	var wood: Color = Color("5b3a1e")
	var steel: Color = Color("8d95a6")
	if branch == ToyCatalog.Branch.A:
		# Sharpshooter: a very long rifle with a scope, a green hunting cape and a plume.
		var long: float = 0.78 + float(level) * 0.14
		kit.box(Vector3(0.17, y + 0.47, 0.16 + long * 0.35), Vector3(0.045, 0.055, long), wood)
		kit.cylinder(
			Vector3(0.17, y + 0.49, 0.2 + long * 0.85), 0.022, 0.3, steel, 6, -1.0, FORWARD
		)
		kit.cylinder(Vector3(0.17, y + 0.56, 0.3), 0.04, 0.26, GameColors.INK, 8, -1.0, FORWARD)
		kit.ball(Vector3(0.17, y + 0.56, 0.44), Vector3.ONE * 0.036, BRANCH_B, 8, 5)
		kit.box(
			Vector3(0.0, y + 0.36, -0.17),
			Vector3(0.36, 0.5, 0.05),
			Color("2f8f4e"),
			Basis(Vector3.RIGHT, 0.2)
		)
		for step: int in level:
			kit.ball(
				Vector3(0.1, y + 0.98 + float(step) * 0.08, -0.02),
				Vector3(0.045, 0.1, 0.045),
				Color("2f8f4e").lightened(0.15 * float(step)),
				8,
				5
			)
	elif branch == ToyCatalog.Branch.B:
		# Popgun: a bundle of fat barrels with corks and an ammunition belt.
		var barrels: int = 2 + level
		for barrel: int in barrels:
			var angle: float = TAU * float(barrel) / float(barrels)
			var off: Vector3 = Vector3(cos(angle), sin(angle), 0.0) * 0.075
			var at: Vector3 = Vector3(0.14, y + 0.46, 0.34) + off
			kit.cylinder(at, 0.06, 0.44, Color("ff8a1f"), 8, -1.0, FORWARD)
			kit.ball(at + Vector3(0.0, 0.0, 0.23), Vector3.ONE * 0.052, Color("d9a066"), 8, 5)
		for bead: int in 6:
			var t: float = float(bead) / 5.0
			kit.ball(
				Vector3(lerpf(-0.13, 0.13, t), y + lerpf(0.52, 0.3, t), 0.15),
				Vector3.ONE * 0.035,
				GameColors.GOLD,
				6,
				4
			)
	else:
		kit.box(Vector3(0.17, y + 0.47, 0.3), Vector3(0.035, 0.045, 0.46), wood)
		kit.cylinder(Vector3(0.17, y + 0.48, 0.56), 0.016, 0.14, steel, 6, -1.0, FORWARD)


static func _robot(kit: MeshKit, level: int, branch: int) -> void:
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
	if branch == ToyCatalog.Branch.A:
		# Cross beam: a lens on every side, carried by a red ring.
		kit.cylinder(Vector3(0.0, y + 0.55, 0.0), 0.3, 0.06, Color("d9342b"), 16)
		for turn: int in 4:
			var spin: Basis = Basis(Vector3.UP, float(turn) * PI * 0.5)
			var at: Vector3 = spin * Vector3(0.0, 0.0, 0.34) + Vector3(0.0, y + 0.55, 0.0)
			kit.box(at, Vector3(0.14, 0.14, 0.14), GameColors.INK, spin)
			kit.ball(
				at + spin * Vector3(0.0, 0.0, 0.08), Vector3.ONE * 0.065, Color("ff3b3b"), 8, 5
			)
		if level > 1:
			kit.cylinder(Vector3(0.0, y + 0.86, 0.0), 0.2, 0.05, Color("d9342b"), 12)
			kit.cylinder(Vector3(0.0, y + 0.96, 0.0), 0.1, 0.16, GameColors.GOLD, 10, 0.02)
	elif branch == ToyCatalog.Branch.B:
		# Shock beam: a coil with a glowing ball on the back, forks instead of hands.
		for loop: int in 3 + level:
			var size: float = 0.13 - float(loop) * 0.012
			kit.cylinder(
				Vector3(0.0, y + 0.86 + float(loop) * 0.07, 0.0), size, 0.035, Color("d98a3a"), 12
			)
		var top: float = y + 0.9 + float(3 + level) * 0.07
		kit.ball(Vector3(0.0, top, 0.0), Vector3.ONE * (0.1 + float(level) * 0.02), BRANCH_B, 12, 7)
		for side: float in [-0.23, 0.23]:
			for prong: float in [-0.05, 0.05]:
				kit.box(Vector3(side + prong, y + 0.4, 0.34), Vector3(0.025, 0.025, 0.18), BRANCH_B)


static func _water(kit: MeshKit, level: int, branch: int) -> void:
	var green: Color = GameColors.TOYS[2]
	var orange: Color = Color("ff8a1f")
	var y: float = 0.1 + float(level) * 0.03
	if branch == ToyCatalog.Branch.B:
		_sprinkler(kit, y, level)
		return
	var icy: bool = branch == ToyCatalog.Branch.A
	var body: Color = Color("e9f7ff") if icy else green
	var nozzle: Color = Color("2aa7e0") if icy else orange
	kit.cylinder(Vector3(0.0, y + 0.14, 0.0), 0.05, 0.28, GameColors.INK, 8)
	kit.box(Vector3(0.0, y + 0.36, 0.02), Vector3(0.14, 0.18, 0.44), body)
	kit.box(Vector3(0.0, y + 0.24, -0.12), Vector3(0.1, 0.2, 0.1), nozzle)
	kit.ball(Vector3(0.0, y + 0.54, -0.06), Vector3(0.13, 0.12, 0.17), Color("4fb4ff"), 10, 6)
	kit.cylinder(Vector3(0.0, y + 0.64, -0.06), 0.045, 0.05, nozzle, 8)
	kit.cylinder(Vector3(0.0, y + 0.38, 0.34), 0.05, 0.24, nozzle, 10, 0.035, FORWARD)
	kit.cylinder(Vector3(0.0, y + 0.38, 0.47), 0.045, 0.03, GameColors.INK, 10, -1.0, FORWARD)
	if not icy:
		return
	# Ice crystals grow out of the tank and the barrel.
	for spike: int in 3 + level * 2:
		var angle: float = TAU * float(spike) / float(3 + level * 2)
		var lean: Basis = Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, 0.55)
		kit.cylinder(
			Vector3(0.0, y + 0.6, -0.08) + lean * Vector3(0.0, 0.12 + float(level) * 0.03, 0.0),
			0.05,
			0.22 + float(level) * 0.06,
			Color("bfeaff"),
			5,
			0.0,
			lean
		)


## Water branch B: a garden sprinkler with turning arms.
static func _sprinkler(kit: MeshKit, y: float, level: int) -> void:
	var blue: Color = Color("2f7fe6")
	kit.cylinder(Vector3(0.0, y + 0.1, 0.0), 0.17, 0.2, GameColors.TOYS[2], 12, 0.12)
	kit.cylinder(Vector3(0.0, y + 0.32, 0.0), 0.06, 0.28, Color("c9d2de"), 8)
	kit.ball(Vector3(0.0, y + 0.5, 0.0), Vector3(0.14, 0.1, 0.14), Color("ff8a1f"), 12, 6)
	var arms: int = 2 + level
	for arm: int in arms:
		var spin: Basis = Basis(Vector3.UP, TAU * float(arm) / float(arms))
		kit.cylinder(
			spin * Vector3(0.0, 0.0, 0.22) + Vector3(0.0, y + 0.5, 0.0),
			0.035,
			0.3,
			blue,
			8,
			-1.0,
			spin * FORWARD
		)
		kit.cylinder(
			spin * Vector3(0.0, 0.05, 0.37) + Vector3(0.0, y + 0.5, 0.0),
			0.05,
			0.14,
			Color("ffcf3a"),
			8,
			0.07
		)
	if level > 1:
		kit.ball(Vector3(0.0, y + 0.68, 0.0), Vector3.ONE * 0.13, Color("4fb4ff"), 12, 7)


static func _plane_launcher(kit: MeshKit, level: int, branch: int) -> void:
	var wood: Color = GameColors.WOOD
	var y: float = 0.1 + float(level) * 0.03
	kit.box(Vector3(0.0, y + 0.06, 0.0), Vector3(0.34, 0.12, 0.5), wood)
	var ramp: Basis = Basis(Vector3.RIGHT, -0.5)
	kit.box(Vector3(0.0, y + 0.26, 0.04), Vector3(0.2, 0.04, 0.6), wood.lightened(0.15), ramp)
	kit.box(Vector3(-0.14, y + 0.2, -0.18), Vector3(0.04, 0.3, 0.04), Color("d9342b"))
	kit.box(Vector3(0.14, y + 0.2, -0.18), Vector3(0.04, 0.3, 0.04), Color("d9342b"))
	kit.box(Vector3(0.0, y + 0.33, -0.18), Vector3(0.3, 0.025, 0.025), Color("ffcf3a"))
	if branch == ToyCatalog.Branch.A:
		# Squadron: planes next to each other on a wide rack, a checkered flag.
		var planes: int = ToyCatalog.extra(
			ToyCatalog.Toy.PLANE, ToyCatalog.variant(level, ToyCatalog.Branch.A)
		)
		kit.box(
			Vector3(0.0, y + 0.3, -0.06), Vector3(0.22 * float(planes), 0.03, 0.12), Color("2f7fe6")
		)
		for plane: int in planes:
			var x: float = (float(plane) - float(planes - 1) * 0.5) * 0.24
			_paper_plane(kit, Vector3(x, y + 0.42, 0.04), 0.62, ramp)
		kit.box(Vector3(0.0, y + 0.6, -0.22), Vector3(0.02, 0.4, 0.02), GameColors.INK)
		kit.box(Vector3(0.09, y + 0.74, -0.22), Vector3(0.18, 0.12, 0.02), Color("2f7fe6"))
	elif branch == ToyCatalog.Branch.B:
		# Bomber: one huge plane of red paper with a load under it.
		var size: float = 1.2 + float(level) * 0.15
		_paper_plane(kit, Vector3(0.0, y + 0.46, 0.06), size, ramp, Color("ff6b5e"))
		for side: float in [-0.12, 0.12]:
			var at: Vector3 = Vector3(side, y + 0.34, 0.06)
			kit.ball(at, Vector3(0.075, 0.075, 0.12), GameColors.INK, 10, 6)
	else:
		_paper_plane(kit, Vector3(0.0, y + 0.36, 0.06), 0.8, ramp)


static func _paper_plane(
	kit: MeshKit,
	at: Vector3,
	scale: float,
	basis: Basis = Basis.IDENTITY,
	white: Color = GameColors.TOYS[3]
) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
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


static func _cannon(kit: MeshKit, level: int, branch: int) -> void:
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
	var muzzle: Vector3 = Vector3(0.0, y + 0.36, 0.1) + tilt * Vector3(0.0, 0.25, 0.0)
	if branch == ToyCatalog.Branch.A:
		# Bouncer: a rubber spring around the barrel and bouncy balls in a rack.
		for loop: int in 3 + level:
			var along: float = -0.2 + float(loop) * 0.1
			kit.cylinder(
				Vector3(0.0, y + 0.36, 0.1) + tilt * Vector3(0.0, along, 0.0),
				0.17,
				0.035,
				Color("5ef0a0") if loop % 2 == 0 else Color("ff7eb6"),
				12,
				-1.0,
				tilt
			)
		for ball: int in 1 + level:
			var x: float = (float(ball) - float(level) * 0.5) * 0.18
			kit.ball(Vector3(x, y + 0.26, -0.3), Vector3.ONE * 0.09, Color("ff7eb6"), 10, 6)
	elif branch == ToyCatalog.Branch.B:
		# Jam marbles: a jar with a checkered lid feeds the barrel, jam drips from it.
		var jam: Color = Color("c2184b")
		var high: float = 0.26 + float(level) * 0.06
		var jar: Vector3 = Vector3(0.0, y + 0.5 + high * 0.5, -0.16)
		kit.cylinder(jar, 0.15, high, jam, 12)
		kit.cylinder(jar + Vector3(0.0, high * 0.5 + 0.03, 0.0), 0.165, 0.06, Color.WHITE, 12)
		kit.cylinder(jar + Vector3(0.0, high * 0.5 + 0.07, 0.0), 0.1, 0.03, Color("ff8a9c"), 12)
		kit.cylinder(muzzle, 0.15, 0.05, jam, 12, -1.0, tilt)
		kit.ball(muzzle + Vector3(0.0, -0.12, 0.03), Vector3(0.04, 0.1, 0.04), jam, 8, 5)


static func _spinning_top(kit: MeshKit, level: int, branch: int) -> void:
	var pink: Color = GameColors.TOYS[5]
	var wide: float = 0.3 + (float(level) * 0.07 if branch == ToyCatalog.Branch.A else 0.0)
	var y: float = 0.1
	var second: Color = Color("fff3c4")
	if branch == ToyCatalog.Branch.B:
		second = Color("ff3b1f")
	kit.cylinder(Vector3(0.0, y + 0.11, 0.0), 0.02, 0.22, GameColors.INK, 10, wide * 0.7)
	kit.cylinder(Vector3(0.0, y + 0.27, 0.0), wide * 0.7, 0.1, second, 16, wide)
	kit.cylinder(Vector3(0.0, y + 0.36, 0.0), wide, 0.08, pink, 16)
	kit.cylinder(Vector3(0.0, y + 0.46, 0.0), wide, 0.12, second, 16, wide * 0.55)
	kit.cylinder(Vector3(0.0, y + 0.56, 0.0), wide * 0.55, 0.08, pink, 16, 0.06)
	kit.cylinder(Vector3(0.0, y + 0.7, 0.0), 0.035, 0.22, GameColors.WOOD, 8)
	kit.ball(Vector3(0.0, y + 0.82, 0.0), Vector3.ONE * 0.06, GameColors.GOLD, 8, 5)
	# Marks on the rim, so the spin can be seen.
	var marks: int = 4
	for mark: int in marks:
		var spin: Basis = Basis(Vector3.UP, TAU * float(mark) / float(marks))
		var at: Vector3 = spin * Vector3(0.0, 0.0, wide) + Vector3(0.0, y + 0.36, 0.0)
		if branch == ToyCatalog.Branch.B:
			# Frenzy: flames that stick out farther with every step.
			var long: float = 0.16 + float(level) * 0.06
			kit.cylinder(at, 0.08, long, Color("ffb01f"), 6, 0.0, spin * FORWARD)
		elif branch == ToyCatalog.Branch.A:
			# Giant: heavy weights on the rim.
			kit.ball(at, Vector3.ONE * (0.08 + float(level) * 0.015), GameColors.GOLD, 10, 6)
		else:
			kit.box(at, Vector3(0.1, 0.085, 0.03), Color.WHITE, spin)


static func _drum(kit: MeshKit, level: int, branch: int) -> void:
	var blue: Color = GameColors.TOYS[6]
	var y: float = 0.1
	var skin: Color = Color("fff8ea")
	var big: bool = branch == ToyCatalog.Branch.A
	var radius: float = 0.27 + (0.03 + float(level) * 0.03 if big else 0.0)
	var high: float = 0.3 + (float(level) * 0.07 if big else 0.0)
	var body: Color = Color("d9342b") if big else blue
	kit.cylinder(Vector3(0.0, y + high * 0.5, 0.0), radius, high, body, 16)
	kit.cylinder(Vector3(0.0, y + 0.03, 0.0), radius + 0.025, 0.05, GameColors.GOLD, 16)
	kit.cylinder(Vector3(0.0, y + high, 0.0), radius + 0.025, 0.05, GameColors.GOLD, 16)
	kit.cylinder(Vector3(0.0, y + high + 0.03, 0.0), radius - 0.01, 0.02, skin, 16)
	# Zigzag cords around the body.
	for cord: int in 10:
		var angle: float = TAU * float(cord) / 10.0
		var spin: Basis = Basis(Vector3.UP, angle)
		var tilt: Basis = Basis(Vector3.BACK, 0.5 if cord % 2 == 0 else -0.5)
		kit.box(
			spin * Vector3(0.0, 0.0, radius) + Vector3(0.0, y + high * 0.5, 0.0),
			Vector3(0.025, high * 1.0, 0.02),
			skin,
			spin * tilt
		)
	for side: float in [-1.0, 1.0]:
		var stick: Basis = Basis(Vector3.BACK, side * 0.9) * Basis(Vector3.RIGHT, 0.3)
		var hand: Vector3 = Vector3(side * 0.16, y + high + 0.16, 0.0)
		kit.cylinder(hand, 0.022, 0.34, GameColors.WOOD.lightened(0.2), 6, -1.0, stick)
		kit.ball(
			hand - stick * Vector3(0.0, 0.17, 0.0),
			Vector3.ONE * (0.07 if big else 0.045),
			Color("ff8a1f") if big else GameColors.WOOD,
			8,
			5
		)
	if branch == ToyCatalog.Branch.B:
		# Treasurer: golden cymbals on a stand and coins on the skin.
		kit.cylinder(Vector3(0.0, y + high + 0.2, -0.12), 0.018, 0.4, GameColors.INK, 6)
		for plate: int in 1 + level:
			var at: Vector3 = Vector3(0.0, y + high + 0.26 + float(plate) * 0.11, -0.12)
			kit.cylinder(at, 0.24 - float(plate) * 0.035, 0.04, GameColors.GOLD, 16, 0.05)
		for coin: int in 1 + level:
			kit.cylinder(
				Vector3(-0.1 + float(coin) * 0.1, y + high + 0.06, 0.14),
				0.06,
				0.03,
				Color("ffe27a"),
				10
			)


static func _jack(kit: MeshKit, level: int, branch: int) -> void:
	var orange: Color = GameColors.TOYS[7]
	var y: float = 0.1
	var purple: Color = Color("7a3fd0")
	kit.box(Vector3(0.0, y + 0.17, 0.0), Vector3(0.46, 0.34, 0.46), orange)
	for side: int in 4:
		var spin: Basis = Basis(Vector3.UP, float(side) * PI * 0.5)
		var star: Vector3 = spin * Vector3(0.0, 0.0, 0.235) + Vector3(0.0, y + 0.17, 0.0)
		kit.cylinder(star, 0.1, 0.02, purple, 5, -1.0, spin * FORWARD)
	# The lid hangs open at the back, the crank is on the side.
	kit.box(
		Vector3(0.0, y + 0.42, -0.3),
		Vector3(0.46, 0.04, 0.4),
		orange.darkened(0.15),
		Basis(Vector3.RIGHT, -1.1)
	)
	kit.box(Vector3(0.28, y + 0.2, 0.0), Vector3(0.12, 0.03, 0.03), GameColors.INK)
	kit.ball(Vector3(0.34, y + 0.26, 0.0), Vector3.ONE * 0.045, Color("e5383b"), 8, 5)
	var coils: int = 3 + level
	for coil: int in coils:
		kit.cylinder(
			Vector3(0.0, y + 0.38 + float(coil) * 0.07, 0.0),
			0.1 - float(coil % 2) * 0.02,
			0.03,
			Color("c9d2de"),
			10
		)
	var at: Vector3 = Vector3(0.0, y + 0.46 + float(coils) * 0.07, 0.0)
	if branch == ToyCatalog.Branch.A:
		# Boxing glove.
		var red: Color = Color("e5383b")
		var size: float = 1.0 + float(level) * 0.18
		kit.cylinder(at, 0.1 * size, 0.1, Color.WHITE, 10)
		kit.ball(at + Vector3(0.0, 0.14, 0.05) * size, Vector3(0.17, 0.15, 0.18) * size, red, 12, 7)
		kit.ball(at + Vector3(-0.15, 0.1, 0.08) * size, Vector3(0.07, 0.07, 0.1) * size, red, 8, 5)
		return
	# The clown, with a party hat and confetti poppers in branch B.
	kit.ball(at + Vector3(0.0, 0.08, 0.0), Vector3.ONE * 0.14, GameColors.SKIN, 12, 7)
	kit.ball(at + Vector3(0.0, 0.08, 0.14), Vector3.ONE * 0.045, Color("e5383b"), 8, 5)
	for side: float in [-1.0, 1.0]:
		kit.ball(at + Vector3(side * 0.14, 0.12, 0.0), Vector3.ONE * 0.08, Color("3dba5c"), 8, 5)
		kit.ball(at + Vector3(side * 0.055, 0.12, 0.12), Vector3.ONE * 0.025, GameColors.INK, 6, 4)
	kit.cylinder(at + Vector3(0.0, 0.27, 0.0), 0.11, 0.24, purple, 10, 0.0)
	kit.ball(at + Vector3(0.0, 0.4, 0.0), Vector3.ONE * 0.04, GameColors.GOLD, 8, 5)
	if branch == ToyCatalog.Branch.B:
		var colors: Array[Color] = [Color("ff5fa2"), Color("53d3ff"), Color("ffcf3a")]
		for popper: int in 2 + level * 2:
			var spin: Basis = Basis(Vector3.UP, TAU * float(popper) / float(2 + level * 2))
			var lean: Basis = spin * Basis(Vector3.RIGHT, 0.7)
			kit.cylinder(
				Vector3(0.0, y + 0.36, 0.0) + lean * Vector3(0.0, 0.26, 0.0),
				0.03,
				0.24,
				colors[popper % 3],
				8,
				0.09,
				lean
			)
