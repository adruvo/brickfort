class_name LateModels
extends RefCounted
## The bugs that come only after the ending, and the strider of the cellar (LateCatalog). Real ones,
## each with an outline no other bug has. Forward is +Z, the origin is on the floor, see
## EnemyModels.


## A black slug, wet and long: a keel of folds, a saddle, two pairs of horns and slime behind it.
static func slug(kit: MeshKit) -> void:
	var skin: Color = Color("3a3330")
	kit.finish(MeshKit.Finish.WAX)
	for ring: int in 13:
		var t: float = float(ring) / 12.0
		var wide: float = 0.125 * sqrt(maxf(1.0 - pow(absf(t * 1.75 - 0.72), 2.4), 0.02))
		var at: Vector3 = Vector3(0.025 * sin(t * 5.0), 0.02 + wide * 0.7, 0.24 - 0.62 * t)
		kit.anim(0.3 if ring % 2 == 0 else -0.3)
		var tone: Color = skin.lightened(0.05 * float(ring % 2))
		kit.ball(at, Vector3(wide, wide * 0.95, 0.05), tone, 14, 8)
		kit.ball(
			at - Vector3(0.0, wide * 0.5, 0.0),
			Vector3(wide * 1.12, 0.035, 0.05),
			Color("a5672f"),
			12,
			5
		)
	kit.anim(0.0)
	kit.ball(Vector3(0.01, 0.15, 0.08), Vector3(0.112, 0.085, 0.14), skin.lightened(0.1), 16, 9)
	for side: float in [-1.0, 1.0]:
		var root: Vector3 = Vector3(side * 0.05, 0.13, 0.25)
		var tip: Vector3 = root + Vector3(side * 0.05, 0.14, 0.09)
		kit.rod(root, tip, 0.02, 0.012, skin.lightened(0.16), 6)
		kit.rod(
			root - Vector3(0.0, 0.06, 0.0),
			root + Vector3(side * 0.03, -0.05, 0.08),
			0.014,
			0.008,
			skin,
			5
		)
		kit.finish(MeshKit.Finish.LAMP)
		kit.ball(tip, Vector3.ONE * 0.02, InsectParts.EYE, 7, 5)
		kit.finish(MeshKit.Finish.WAX)
	kit.ball(Vector3(0.0, 0.006, -0.42), Vector3(0.08, 0.006, 0.16), Color("9fa79a"), 12, 4)
	kit.finish(MeshKit.Finish.PLASTIC)


## A click beetle: a long narrow boat of bronze with combs for feelers and a spine at its neck.
static func click_beetle(kit: MeshKit) -> void:
	var bronze: Color = Color("6a4c26")
	var dark: Color = Color("1c1510")
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.032, 0.1, -0.12), Vector3(0.062, 0.06, 0.25), bronze, 14, 8)
		for rib: int in 2:
			var x: float = side * (0.035 + 0.03 * float(rib))
			kit.rod(
				Vector3(x, 0.155 - 0.014 * float(rib), 0.02),
				Vector3(x * 0.5, 0.13, -0.32),
				0.006,
				0.004,
				dark,
				4
			)
	kit.ball(Vector3(0.0, 0.115, 0.13), Vector3(0.09, 0.062, 0.095), bronze.darkened(0.3), 14, 8)
	for side: float in [-1.0, 1.0]:
		# The sharp corners of the neck plate, the mark of the family.
		kit.rod(
			Vector3(side * 0.07, 0.1, 0.09),
			Vector3(side * 0.115, 0.09, -0.01),
			0.026,
			0.004,
			bronze.darkened(0.3),
			5
		)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.105, 0.225), Vector3(0.06, 0.045, 0.045), dark, 10, 6)
	InsectParts.eyes(kit, Vector3(0.05, 0.115, 0.24), Vector3(0.017, 0.019, 0.019))
	for side: float in [-1.0, 1.0]:
		var last: Vector3 = Vector3(side * 0.04, 0.11, 0.25)
		for tooth: int in 6:
			var next: Vector3 = last + Vector3(side * 0.035, 0.008, 0.026)
			kit.rod(last, next, 0.009, 0.008, dark, 4)
			kit.rod(next, next + Vector3(side * -0.004, 0.0, 0.055), 0.007, 0.003, dark, 4)
			last = next
	InsectParts.legs(kit, 3, Vector3(0.0, 0.07, 0.03), 0.12, 0.22, 0.04, 0.013, dark, 0.8)


## The bombardier: rust red neck, steel blue wing cases cut off short, and the nozzle behind.
static func bombardier(kit: MeshKit) -> void:
	var rust: Color = Color("a8481c")
	var blue: Color = Color("22384a")
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.06, 0.125, -0.11), Vector3(0.105, 0.09, 0.17), blue, 16, 8)
		for rib: int in 3:
			var x: float = side * (0.03 + 0.045 * float(rib))
			kit.rod(
				Vector3(x, 0.212 - 0.02 * float(rib), -0.01),
				Vector3(x, 0.19 - 0.02 * float(rib), -0.23),
				0.007,
				0.007,
				blue.lightened(0.18),
				4
			)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.1, -0.28), Vector3(0.12, 0.07, 0.07), rust.darkened(0.25), 14, 7)
	kit.cylinder(
		Vector3(0.0, 0.11, -0.36), 0.034, 0.08, Color("1a1210"), 10, 0.045, ToyModels.FORWARD
	)
	kit.ball(Vector3(0.0, 0.12, 0.1), Vector3(0.075, 0.062, 0.08), rust, 14, 8)
	kit.ball(Vector3(0.0, 0.12, 0.2), Vector3(0.066, 0.052, 0.058), rust.lightened(0.06), 12, 7)
	InsectParts.eyes(kit, Vector3(0.058, 0.135, 0.215), Vector3(0.018, 0.021, 0.021))
	InsectParts.feelers(kit, Vector3(0.0, 0.13, 0.25), 0.22, 0.2, 0.06, 0.01, rust)
	InsectParts.legs(
		kit, 3, Vector3(0.0, 0.09, 0.04), 0.13, 0.32, 0.08, 0.016, rust.darkened(0.1), 0.8
	)


## The shield bug: a flat five cornered shield with an edge of checks, wider than it is long.
static func shieldbug(kit: MeshKit) -> void:
	var tone: Color = Color("4c5a34")
	var dark: Color = Color("1e2216")
	kit.finish(MeshKit.Finish.TIN)
	for layer: int in 3:
		var t: float = float(layer) / 2.0
		var size: Vector3 = Vector3(0.27, 0.045, 0.24) * lerpf(1.0, 0.74, t)
		kit.ball(
			Vector3(0.0, 0.1 + 0.035 * t, -0.06),
			size,
			tone.darkened(0.18 - 0.09 * float(layer)),
			18,
			6
		)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.12, 0.13, 0.1),
			Vector3(side * 0.3, 0.13, 0.08),
			0.07,
			0.014,
			tone.darkened(0.1),
			7
		)
		for check: int in 6:
			var a: float = lerpf(0.15, 1.35, float(check) / 5.0)
			var at: Vector3 = Vector3(side * cos(a) * 0.26, 0.105, -0.06 - sin(a) * 0.23)
			kit.ball(
				at, Vector3(0.026, 0.02, 0.026), Color("b59a5a") if check % 2 == 0 else dark, 7, 5
			)
	# The triangle on the back.
	for row: int in 6:
		var t: float = float(row) / 5.0
		kit.box(
			Vector3(0.0, 0.176 - 0.012 * t, 0.08 - 0.2 * t),
			Vector3(0.22 * (1.0 - t) + 0.02, 0.02, 0.045),
			tone.lightened(0.1)
		)
	kit.ball(Vector3(0.0, 0.162, -0.14), Vector3(0.03, 0.018, 0.03), Color("b5522a"), 8, 5)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.115, 0.19), Vector3(0.075, 0.045, 0.06), tone.darkened(0.2), 12, 6)
	InsectParts.eyes(kit, Vector3(0.07, 0.125, 0.19), Vector3(0.018, 0.02, 0.02))
	InsectParts.feelers(kit, Vector3(0.0, 0.12, 0.23), 0.2, 0.22, 0.03, 0.01, dark)
	InsectParts.legs(kit, 3, Vector3(0.0, 0.07, -0.02), 0.13, 0.36, 0.05, 0.015, dark, 0.7)


## A water strider: a black needle on four long oars, with a dent in the water under every foot.
static func strider(kit: MeshKit) -> void:
	var dark: Color = Color("20262a")
	kit.ball(Vector3(0.0, 0.17, -0.02), Vector3(0.042, 0.036, 0.23), dark, 12, 7)
	kit.finish(MeshKit.Finish.STEEL)
	kit.ball(Vector3(0.0, 0.192, -0.05), Vector3(0.026, 0.022, 0.17), Color("8b979c"), 10, 6)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.175, 0.2), Vector3(0.046, 0.04, 0.045), dark.lightened(0.05), 10, 6)
	InsectParts.eyes(kit, Vector3(0.044, 0.185, 0.21), Vector3(0.02, 0.022, 0.022), Color("5a1410"))
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.03, 0.16, 0.14), Vector3(side * 0.09, 0.08, 0.28), 0.014, 0.01, dark, 5
		)
		for oar: int in 2:
			var group: float = side if oar == 0 else -side
			var fore: float = 0.3 if oar == 0 else -0.42
			var hip: Vector3 = Vector3(side * 0.03, 0.16, 0.05 - 0.07 * float(oar))
			var knee: Vector3 = Vector3(side * 0.24, 0.24, fore * 0.35)
			var foot: Vector3 = Vector3(side * 0.44, 0.012, fore)
			kit.anim(0.6 * group)
			kit.rod(hip, knee, 0.015, 0.011, dark, 5)
			kit.anim(group)
			kit.rod(knee, foot, 0.011, 0.006, dark, 5)
			kit.ball(foot, Vector3(0.045, 0.006, 0.045), Color("8fa5ab"), 10, 4)
			kit.anim(0.0)


## The mantis: tall on four thin legs, a long neck, a three cornered head and the folded knives.
static func mantis(kit: MeshKit) -> void:
	var tone: Color = Color("6f6a35")
	var dark: Color = Color("2c2a18")
	kit.ball(Vector3(0.0, 0.24, -0.24), Vector3(0.09, 0.08, 0.27), tone.darkened(0.12), 14, 8)
	kit.finish(MeshKit.Finish.CLOTH)
	for side: float in [-1.0, 1.0]:
		var wing: Basis = Basis(Vector3.UP, side * 0.06) * Basis(Vector3.BACK, side * -0.35)
		kit.ball(
			Vector3(side * 0.045, 0.3, -0.26),
			Vector3(0.075, 0.022, 0.3),
			tone.lightened(0.05),
			12,
			6,
			wing
		)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.rod(Vector3(0.0, 0.27, -0.02), Vector3(0.0, 0.5, 0.2), 0.05, 0.036, tone, 9)
	# The head: a wedge with the eyes at its corners.
	var head: Vector3 = Vector3(0.0, 0.55, 0.24)
	kit.ball(head, Vector3(0.1, 0.05, 0.05), tone.lightened(0.08), 12, 7)
	kit.rod(head, head + Vector3(0.0, -0.075, 0.05), 0.05, 0.012, tone, 7)
	InsectParts.eyes(kit, Vector3(0.095, 0.57, 0.25), Vector3(0.036, 0.044, 0.036), Color("15150c"))
	InsectParts.feelers(kit, head + Vector3(0.0, 0.04, 0.03), 0.24, 0.16, 0.08, 0.007, dark)
	for side: float in [-1.0, 1.0]:
		var shoulder: Vector3 = Vector3(side * 0.04, 0.45, 0.17)
		var elbow: Vector3 = Vector3(side * 0.13, 0.27, 0.27)
		var wrist: Vector3 = Vector3(side * 0.11, 0.47, 0.42)
		var tip: Vector3 = Vector3(side * 0.08, 0.24, 0.47)
		kit.rod(shoulder, elbow, 0.03, 0.028, tone, 7)
		kit.rod(elbow, wrist, 0.042, 0.026, tone.lightened(0.05), 8)
		kit.rod(wrist, tip, 0.024, 0.004, dark, 6)
		for thorn: int in 4:
			var root: Vector3 = elbow.lerp(wrist, 0.25 + 0.2 * float(thorn))
			kit.rod(root, root + Vector3(0.0, -0.035, 0.045), 0.009, 0.002, dark, 4)
		for leg: int in 2:
			var z: float = -0.06 - 0.13 * float(leg)
			var group: float = side if leg == 0 else -side
			var out: Vector3 = Vector3(side * 0.42, 0.01, z + 0.16 - 0.36 * float(leg))
			InsectParts.leg(
				kit,
				Vector3(side * 0.05, 0.25, z),
				Vector3(side * 0.24, 0.4, z),
				out,
				0.016,
				tone.darkened(0.2),
				group
			)


## The sexton beetle: heavy and black with two torn orange bands, clubs on its feelers, and the
## spade of a grave digger for a head.
static func sexton(kit: MeshKit) -> void:
	var dark: Color = Color("141216")
	var band: Color = Color("b8571a")
	kit.ball(Vector3(0.0, 0.13, -0.26), Vector3(0.15, 0.1, 0.14), dark.lightened(0.05), 14, 7)
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.075, 0.17, -0.1), Vector3(0.13, 0.115, 0.2), dark, 16, 8)
		for stripe: int in 2:
			var z: float = 0.0 - 0.17 * float(stripe)
			for tooth: int in 3:
				var x: float = side * (0.045 + 0.05 * float(tooth))
				var high: float = 0.275 - 0.02 * float(tooth * tooth)
				var long: float = 0.075 - 0.02 * float((tooth + stripe) % 2)
				kit.ball(Vector3(x, high, z), Vector3(0.034, 0.02, long), band, 9, 5)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, 0.18, 0.13), Vector3(0.155, 0.09, 0.09), dark.lightened(0.04), 16, 8)
	kit.ball(Vector3(0.0, 0.2, 0.05), Vector3(0.13, 0.06, 0.03), Color("8a7440"), 12, 5)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.16, 0.25), Vector3(0.095, 0.07, 0.075), dark, 12, 7)
	kit.box(Vector3(0.0, 0.12, 0.335), Vector3(0.13, 0.03, 0.07), dark.lightened(0.12))
	InsectParts.eyes(kit, Vector3(0.09, 0.18, 0.26), Vector3(0.022, 0.026, 0.026))
	for side: float in [-1.0, 1.0]:
		var elbow: Vector3 = Vector3(side * 0.17, 0.24, 0.34)
		kit.rod(Vector3(side * 0.06, 0.2, 0.3), elbow, 0.012, 0.01, dark, 5)
		kit.rod(elbow, elbow + Vector3(side * 0.05, 0.02, 0.07), 0.01, 0.012, dark, 5)
		kit.ball(elbow + Vector3(side * 0.07, 0.025, 0.1), Vector3(0.028, 0.026, 0.036), band, 8, 5)
	InsectParts.legs(kit, 3, Vector3(0.0, 0.12, 0.02), 0.17, 0.4, 0.09, 0.026, dark, 0.8)


## A heap of earth with a leg that sticks out: here somebody lies the sexton can raise.
static func grave() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STONE)
	var earth: Color = Color("40342a")
	kit.ball(Vector3(0.0, 0.0, 0.0), Vector3(0.2, 0.07, 0.16), earth, 14, 6)
	for clod: int in 7:
		var a: float = float(clod) * 0.9
		kit.ball(
			Vector3(cos(a) * 0.15, 0.035, sin(a) * 0.12),
			Vector3.ONE * (0.04 + 0.008 * float(clod % 3)),
			earth.lightened(0.06 * float(clod % 3)),
			7,
			5
		)
	kit.finish(MeshKit.Finish.PLASTIC)
	for side: float in [-1.0, 1.0]:
		var root: Vector3 = Vector3(side * 0.05, 0.05, 0.0)
		kit.rod(root, root + Vector3(side * 0.03, 0.13, 0.03), 0.014, 0.01, Color("15100e"), 5)
		kit.rod(
			root + Vector3(side * 0.03, 0.13, 0.03),
			root + Vector3(side * 0.1, 0.09, 0.05),
			0.01,
			0.004,
			Color("15100e"),
			5
		)
	return kit.commit()
