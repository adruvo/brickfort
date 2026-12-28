class_name SecondBossModels
extends RefCounted
## The bosses that take turns with the first ones after the ending, and the one of the cellar. About
## a cell and a half long before EnemyModels.DRAW_SCALE. Forward is +Z, see EnemyModels.


## A bed bug: flat like a coin, blood red through its skin, ring behind ring and covered in down.
static func bedbug(kit: MeshKit) -> void:
	var skin: Color = Color("6e2c1c")
	var dark: Color = Color("2a100b")
	kit.finish(MeshKit.Finish.WAX)
	for ring: int in 8:
		var t: float = float(ring) / 7.0
		var wide: float = 0.62 * sqrt(maxf(1.0 - pow(absf(t * 1.7 - 0.72), 2.2), 0.05))
		var at: Vector3 = Vector3(0.0, 0.2 - 0.03 * t, 0.12 - 0.86 * t)
		kit.ball(at, Vector3(wide, 0.15, 0.13), skin.darkened(0.14 * float(ring % 2)), 22, 8)
		kit.ball(
			at + Vector3(0.0, 0.105, 0.02),
			Vector3(wide * 0.5, 0.055, 0.06),
			dark.lightened(0.08),
			14,
			5
		)
	kit.finish(MeshKit.Finish.CLOTH)
	for hair: int in 44:
		var a: float = float(hair) * 2.4
		var far: float = 0.2 + 0.36 * fposmod(float(hair) * 0.618, 1.0)
		var root: Vector3 = Vector3(cos(a) * far, 0.3 - far * 0.16, -0.28 + sin(a) * far * 0.95)
		kit.rod(root, root + Vector3(cos(a) * 0.05, 0.07, -0.05), 0.008, 0.002, Color("b98a4e"), 3)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.23, 0.36), Vector3(0.4, 0.13, 0.15), skin.darkened(0.2), 18, 8)
	kit.ball(Vector3(0.0, 0.22, 0.54), Vector3(0.2, 0.12, 0.16), skin.darkened(0.3), 14, 8)
	InsectParts.eyes(kit, Vector3(0.2, 0.26, 0.55), Vector3(0.055, 0.055, 0.06))
	kit.rod(Vector3(0.0, 0.17, 0.66), Vector3(0.0, 0.06, 0.86), 0.045, 0.01, dark, 7)
	InsectParts.feelers(kit, Vector3(0.0, 0.25, 0.64), 0.42, 0.42, 0.12, 0.022, skin)
	InsectParts.legs(
		kit, 3, Vector3(0.0, 0.17, 0.24), 0.26, 0.82, 0.12, 0.042, skin.darkened(0.25), 0.8
	)


## A blowfly: a bottle of green metal with red eyes like cups and two sooty wings.
static func blowfly(kit: MeshKit) -> void:
	var metal: Color = Color("1f5a48")
	var dark: Color = Color("12181a")
	kit.finish(MeshKit.Finish.STEEL)
	kit.ball(Vector3(0.0, 0.42, -0.36), Vector3(0.37, 0.33, 0.42), metal, 22, 12)
	for ring: int in 3:
		var z: float = -0.24 - 0.17 * float(ring)
		var wide: float = 0.375 - 0.045 * float(ring * ring)
		kit.ball(Vector3(0.0, 0.42, z), Vector3(wide, wide * 0.9, 0.022), dark, 20, 9)
	kit.ball(Vector3(0.0, 0.47, 0.14), Vector3(0.33, 0.31, 0.3), metal.darkened(0.25), 20, 11)
	kit.finish(MeshKit.Finish.CLOTH)
	for hair: int in 34:
		var a: float = float(hair) * 2.4
		var far: float = 0.29 * sqrt(float(hair) / 34.0)
		var root: Vector3 = Vector3(cos(a) * far, 0.76 - far * 0.45, 0.12 + sin(a) * far)
		kit.rod(root, root + Vector3(cos(a) * 0.04, 0.12, -0.07), 0.01, 0.002, dark, 3)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.42, 0.47), Vector3(0.25, 0.21, 0.14), Color("9a9484"), 16, 9)
	InsectParts.eyes(kit, Vector3(0.17, 0.47, 0.5), Vector3(0.14, 0.18, 0.14), Color("5e1410"))
	kit.rod(Vector3(0.0, 0.32, 0.56), Vector3(0.0, 0.1, 0.62), 0.05, 0.035, dark, 8)
	kit.ball(Vector3(0.0, 0.08, 0.63), Vector3(0.08, 0.035, 0.07), dark, 10, 5)
	kit.finish(MeshKit.Finish.CLOTH)
	for side: float in [-1.0, 1.0]:
		kit.anim(2.0)
		var turn: Basis = Basis(Vector3.UP, side * 0.5) * Basis(Vector3.BACK, side * 0.12)
		var middle: Vector3 = Vector3(side * 0.38, 0.7, -0.34)
		kit.ball(middle, Vector3(0.23, 0.012, 0.5), Color("77807e"), 16, 4, turn)
		for vein: float in [-0.08, 0.02, 0.12]:
			var from: Vector3 = middle + turn * Vector3(vein * 0.3, 0.014, 0.42)
			kit.rod(from, middle + turn * Vector3(vein * 1.3, 0.014, -0.4), 0.008, 0.005, dark, 3)
		kit.anim(0.0)
	kit.finish(MeshKit.Finish.PLASTIC)
	InsectParts.legs(kit, 3, Vector3(0.0, 0.3, 0.14), 0.2, 0.62, 0.1, 0.032, dark, 0.8)


## The giant pill bug: seven grey plates like the roof of a tank and a fringe of legs.
static func isopod(kit: MeshKit) -> void:
	var tone: Color = Color("5c6468")
	kit.finish(MeshKit.Finish.STONE)
	for plate: int in 9:
		var t: float = float(plate) / 8.0
		var wide: float = 0.34 + 0.24 * sin((0.14 + 0.72 * t) * PI)
		var at: Vector3 = Vector3(0.0, 0.12, lerpf(0.48, -0.66, t))
		var lean: Basis = Basis(Vector3.RIGHT, lerpf(0.4, -0.45, t))
		kit.ball(
			at,
			Vector3(wide, wide * 0.92, 0.125),
			tone.darkened(0.16 * float(plate % 2)),
			22,
			10,
			lean
		)
		kit.ball(
			at + lean * Vector3(0.0, 0.0, 0.055),
			Vector3(wide * 1.01, wide * 0.93, 0.022),
			Color("a89468").darkened(0.25),
			20,
			8,
			lean
		)
		for side: float in [-1.0, 1.0]:
			kit.rod(
				at + Vector3(side * wide * 0.88, 0.06, 0.0),
				at + Vector3(side * (wide + 0.09), -0.07, -0.05),
				0.075,
				0.012,
				tone.darkened(0.25),
				6
			)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.24, 0.62), Vector3(0.28, 0.18, 0.13), tone.darkened(0.4), 16, 8)
	InsectParts.eyes(kit, Vector3(0.22, 0.31, 0.66), Vector3(0.075, 0.055, 0.05), Color("b8892e"))
	InsectParts.feelers(kit, Vector3(0.0, 0.22, 0.72), 0.55, 0.5, 0.16, 0.034, tone.darkened(0.3))
	InsectParts.legs(
		kit, 6, Vector3(0.0, 0.12, -0.06), 0.42, 0.66, 0.02, 0.034, tone.lightened(0.12), 0.4
	)


## The same one as a ball that rolls about its middle.
static func rolled(kit: MeshKit) -> void:
	var tone: Color = Color("5c6468")
	kit.finish(MeshKit.Finish.STONE)
	for plate: int in 11:
		var turn: Basis = Basis(Vector3.RIGHT, TAU * float(plate) / 11.0)
		var at: Vector3 = Vector3(0.0, 0.24, 0.0) + turn * Vector3(0.0, 0.2, 0.0)
		kit.ball(at, Vector3(0.44, 0.25, 0.15), tone.darkened(0.2 * float(plate % 2)), 18, 8, turn)
	kit.finish(MeshKit.Finish.PLASTIC)


## The house longhorn: narrow and dusty black, with feelers in joints longer than itself.
static func longhorn(kit: MeshKit) -> void:
	var tone: Color = Color("2e2a2a")
	var dust: Color = Color("8f8878")
	kit.finish(MeshKit.Finish.WOOD)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.13, 0.34, -0.36), Vector3(0.24, 0.23, 0.62), tone, 20, 10)
		for patch: int in 5:
			var at: Vector3 = Vector3(
				side * (0.12 + 0.05 * float(patch % 2)),
				0.555 - 0.02 * float(patch),
				0.02 - 0.2 * float(patch)
			)
			kit.ball(at, Vector3(0.09, 0.03, 0.05), dust, 9, 5)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, 0.38, 0.34), Vector3(0.27, 0.22, 0.21), dust.darkened(0.35), 18, 10)
	kit.finish(MeshKit.Finish.PLASTIC)
	for side: float in [-1.0, 1.0]:
		# Two shining warts on the neck, and the thorns beside it.
		kit.ball(Vector3(side * 0.11, 0.57, 0.36), Vector3.ONE * 0.055, Color("0d0b0c"), 10, 6)
		kit.rod(
			Vector3(side * 0.22, 0.38, 0.34), Vector3(side * 0.38, 0.4, 0.31), 0.07, 0.008, tone, 7
		)
	kit.ball(Vector3(0.0, 0.34, 0.6), Vector3(0.2, 0.2, 0.17), tone.darkened(0.2), 16, 9)
	InsectParts.eyes(kit, Vector3(0.18, 0.4, 0.62), Vector3(0.06, 0.09, 0.07))
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.1, 0.22, 0.72),
			Vector3(side * 0.02, 0.17, 0.92),
			0.07,
			0.01,
			Color("0f0c0c"),
			7
		)
		var last: Vector3 = Vector3(side * 0.12, 0.5, 0.66)
		for joint: int in 10:
			var t: float = float(joint + 1) / 10.0
			var next: Vector3 = Vector3(
				side * (0.12 + 0.95 * sin(t * 2.0)),
				0.5 + 0.34 * sin(t * PI),
				0.66 + 0.75 * sin(t * 2.7) - 0.95 * t * t
			)
			kit.rod(
				last, next, 0.034 * (1.2 - t), 0.034 * (1.05 - t) + 0.006, tone.lightened(0.1), 6
			)
			kit.ball(next, Vector3.ONE * (0.045 * (1.25 - t)), dust.darkened(0.2), 7, 5)
			last = next
	InsectParts.legs(
		kit, 3, Vector3(0.0, 0.26, 0.2), 0.32, 0.92, 0.2, 0.045, tone.lightened(0.06), 0.8
	)


## The mole cricket: velvet brown, the shell of a crab in front and two shovels with teeth.
static func mole_cricket(kit: MeshKit) -> void:
	var fur: Color = Color("5a4028")
	var dark: Color = Color("241810")
	kit.finish(MeshKit.Finish.CLOTH)
	for ring: int in 7:
		var t: float = float(ring) / 6.0
		var wide: float = 0.27 - 0.07 * t
		kit.ball(
			Vector3(0.0, 0.28 - 0.04 * t, 0.0 - 0.78 * t),
			Vector3(wide, wide * 0.8, 0.1),
			fur.darkened(0.12 * float(ring % 2) + 0.06),
			18,
			9
		)
	kit.ball(Vector3(0.0, 0.36, 0.3), Vector3(0.34, 0.28, 0.36), fur, 20, 11)
	kit.finish(MeshKit.Finish.PLASTIC)
	for side: float in [-1.0, 1.0]:
		var wing: Basis = Basis(Vector3.UP, side * 0.12)
		kit.ball(
			Vector3(side * 0.12, 0.49, -0.2),
			Vector3(0.15, 0.03, 0.27),
			Color("8a6a3a"),
			14,
			5,
			wing
		)
		kit.rod(
			Vector3(side * 0.12, 0.26, -0.8),
			Vector3(side * 0.36, 0.2, -1.3),
			0.03,
			0.006,
			fur.darkened(0.3),
			6
		)
	kit.ball(Vector3(0.0, 0.31, 0.65), Vector3(0.2, 0.17, 0.18), dark.lightened(0.08), 16, 9)
	InsectParts.eyes(kit, Vector3(0.16, 0.38, 0.72), Vector3(0.05, 0.05, 0.05))
	InsectParts.feelers(kit, Vector3(0.0, 0.33, 0.8), 0.5, 0.34, 0.1, 0.022, fur)
	for side: float in [-1.0, 1.0]:
		kit.anim(0.6 * side)
		var elbow: Vector3 = Vector3(side * 0.47, 0.32, 0.56)
		kit.rod(Vector3(side * 0.24, 0.28, 0.4), elbow, 0.13, 0.15, fur.darkened(0.12), 10)
		var palm: Vector3 = Vector3(side * 0.46, 0.22, 0.78)
		kit.ball(palm, Vector3(0.09, 0.16, 0.19), Color("7a4a22"), 14, 8)
		for tooth: int in 4:
			var root: Vector3 = palm + Vector3(side * 0.02, 0.12 - 0.085 * float(tooth), 0.1)
			kit.rod(root, root + Vector3(side * 0.05, -0.01, 0.17), 0.045, 0.008, dark, 6)
		kit.anim(0.0)
	InsectParts.legs(
		kit, 2, Vector3(0.0, 0.24, -0.08), 0.18, 0.66, 0.16, 0.05, fur.darkened(0.2), 0.7
	)


## The great diving beetle: a smooth olive hull with a yellow rim and two oars with fringes.
static func diver(kit: MeshKit) -> void:
	var hull: Color = Color("26301f")
	var rim: Color = Color("b08a34")
	kit.finish(MeshKit.Finish.STEEL)
	kit.ball(Vector3(0.0, 0.25, -0.18), Vector3(0.54, 0.1, 0.74), rim, 26, 7)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.12, 0.29, -0.24), Vector3(0.36, 0.24, 0.64), hull, 22, 11)
		for groove: int in 3:
			var x: float = side * (0.12 + 0.1 * float(groove))
			var high: float = 0.515 - 0.05 * float(groove * groove) * 0.5
			kit.rod(
				Vector3(x, high, 0.08),
				Vector3(x * 0.8, high - 0.06, -0.62),
				0.01,
				0.008,
				hull.lightened(0.16),
				4
			)
	kit.ball(Vector3(0.0, 0.29, 0.38), Vector3(0.42, 0.18, 0.19), hull.lightened(0.05), 20, 9)
	kit.ball(Vector3(0.0, 0.3, 0.5), Vector3(0.4, 0.12, 0.05), rim, 18, 6)
	kit.ball(Vector3(0.0, 0.26, 0.6), Vector3(0.26, 0.14, 0.16), hull.darkened(0.2), 16, 8)
	kit.finish(MeshKit.Finish.PLASTIC)
	InsectParts.eyes(kit, Vector3(0.22, 0.31, 0.64), Vector3(0.075, 0.075, 0.075))
	InsectParts.feelers(kit, Vector3(0.0, 0.3, 0.72), 0.34, 0.36, 0.06, 0.018, rim)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.08, 0.2, 0.74),
			Vector3(side * 0.02, 0.16, 0.88),
			0.05,
			0.008,
			Color("120e0a"),
			6
		)
		kit.anim(side)
		var knee: Vector3 = Vector3(side * 0.66, 0.24, -0.38)
		var foot: Vector3 = Vector3(side * 0.98, 0.06, -0.9)
		kit.rod(Vector3(side * 0.34, 0.2, -0.2), knee, 0.085, 0.065, rim.darkened(0.35), 8)
		kit.rod(knee, foot, 0.06, 0.02, rim.darkened(0.4), 7)
		for hair: int in 11:
			var root: Vector3 = knee.lerp(foot, 0.12 + 0.08 * float(hair))
			kit.rod(root, root + Vector3(side * 0.1, 0.0, 0.17), 0.009, 0.002, Color("8a7a48"), 3)
		kit.anim(0.0)
	InsectParts.legs(
		kit, 2, Vector3(0.0, 0.2, 0.28), 0.14, 0.6, 0.12, 0.038, rim.darkened(0.45), 0.9
	)


static func rolled_isopod() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	rolled(kit)
	return kit.commit()
