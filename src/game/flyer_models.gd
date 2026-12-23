class_name FlyerModels
extends RefCounted
## The bugs that fly: the wasp, the fruit fly, the firefly and the moth. Forward is +Z, the origin
## is the middle of the body: EnemyModels.DRAW_HEIGHT lifts them. Wings carry the weight 2.


static func wasp(kit: MeshKit) -> void:
	var ink: Color = Color("15110f")
	var yellow: Color = Color("c08a26")
	for ring: int in 6:
		var t: float = float(ring) / 5.0
		var wide: float = 0.098 * sin((0.22 + 0.72 * t) * PI) + 0.012
		kit.ball(
			Vector3(0.0, -0.02 - 0.05 * t, -0.1 - 0.23 * t),
			Vector3(wide, wide * 0.95, 0.036),
			yellow if ring % 2 == 0 else ink,
			12,
			6
		)
	kit.rod(Vector3(0.0, -0.075, -0.34), Vector3(0.0, -0.1, -0.44), 0.016, 0.002, ink, 5)
	kit.rod(Vector3(0.0, 0.0, -0.09), Vector3(0.0, 0.01, -0.03), 0.018, 0.022, ink, 6)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, 0.02, 0.05), Vector3(0.08, 0.082, 0.1), ink, 12, 6)
	kit.finish(MeshKit.Finish.PLASTIC)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.05, 0.075, 0.09),
			Vector3(side * 0.045, 0.08, 0.0),
			0.014,
			0.01,
			yellow,
			5
		)
	kit.ball(Vector3(0.0, 0.0, 0.175), Vector3(0.078, 0.07, 0.045), yellow.darkened(0.1), 12, 6)
	for side: float in [-1.0, 1.0]:
		kit.ball(
			Vector3(side * 0.055, 0.012, 0.185), Vector3(0.03, 0.05, 0.036), InsectParts.EYE, 8, 5
		)
		kit.anim(0.0)
		for pair: int in 3:
			var hip: Vector3 = Vector3(side * 0.04, -0.05, 0.1 - 0.055 * float(pair))
			var knee: Vector3 = hip + Vector3(side * 0.09, -0.03, 0.03 - 0.06 * float(pair))
			kit.rod(hip, knee, 0.013, 0.01, ink, 4)
			kit.rod(
				knee,
				knee + Vector3(side * 0.01, -0.13, -0.05),
				0.01,
				0.004,
				yellow.darkened(0.2),
				4
			)
	InsectParts.feelers(kit, Vector3(0.0, 0.05, 0.205), 0.12, 0.1, 0.05, 0.009, ink)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.anim(2.0)
	var film: Color = Color("8d9bb0")
	for side: float in [-1.0, 1.0]:
		for wing: int in 2:
			var turn: Basis = Basis(Vector3.UP, side * (0.62 + 0.4 * float(wing)))
			var long: float = 0.2 - 0.055 * float(wing)
			var root: Vector3 = Vector3(side * 0.05, 0.085, 0.05 - 0.05 * float(wing))
			kit.ball(
				root + turn * Vector3(side * long, 0.0, 0.0),
				Vector3(long, 0.005, 0.05 + 0.008 * float(wing)),
				film,
				12,
				4,
				turn
			)
			kit.rod(
				root + turn * Vector3(0.0, 0.004, 0.03),
				root + turn * Vector3(side * long * 1.8, 0.004, 0.022),
				0.007,
				0.004,
				ink.lightened(0.15),
				4
			)
	kit.anim(0.0)
	kit.finish(MeshKit.Finish.PLASTIC)


## Four or two clear wings with a dark front edge. size is half the length and the width of one.
static func _wing(
	kit: MeshKit, root: Vector3, side: float, turn: float, size: Vector2, film: Color
) -> void:
	var way: Basis = Basis(Vector3.UP, side * turn)
	kit.finish(MeshKit.Finish.CLOTH)
	var middle: Vector3 = root + way * Vector3(side * size.x, 0.0, 0.0)
	kit.ball(middle, Vector3(size.x, 0.005, size.y), film, 14, 4, way)
	var edge: Vector3 = root + way * Vector3(side * size.x * 1.8, 0.004, size.y * 0.5)
	kit.rod(
		root + way * Vector3(0.0, 0.004, size.y * 0.6), edge, 0.007, 0.004, film.darkened(0.6), 4
	)
	kit.finish(MeshKit.Finish.PLASTIC)


## A fruit fly: an amber hunchback that is mostly two dark red eyes.
static func fruit_fly(kit: MeshKit) -> void:
	var amber: Color = Color("a06a2c")
	var dark: Color = Color("2b1a10")
	for ring: int in 5:
		var t: float = float(ring) / 4.0
		var wide: float = 0.1 * sin((0.35 + 0.55 * t) * PI) + 0.012
		var at: Vector3 = Vector3(0.0, -0.02 - 0.05 * t, -0.09 - 0.17 * t)
		kit.ball(at, Vector3(wide, wide * 0.95, 0.045), dark if ring % 2 == 1 else amber, 12, 6)
	kit.ball(Vector3(0.0, 0.03, 0.03), Vector3(0.095, 0.095, 0.105), amber, 12, 7)
	kit.ball(Vector3(0.0, 0.0, 0.15), Vector3(0.06, 0.065, 0.05), amber.lightened(0.1), 10, 6)
	InsectParts.eyes(kit, Vector3(0.066, 0.02, 0.16), Vector3(0.052, 0.07, 0.06), Color("5e1a12"))
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.02, 0.0, 0.2), Vector3(side * 0.035, 0.01, 0.25), 0.011, 0.004, dark, 4
		)
		for pair: int in 3:
			var hip: Vector3 = Vector3(side * 0.05, -0.05, 0.07 - 0.05 * float(pair))
			var knee: Vector3 = hip + Vector3(side * 0.09, -0.05, 0.04 - 0.05 * float(pair))
			kit.rod(hip, knee, 0.012, 0.01, amber.darkened(0.2), 4)
			kit.rod(knee, knee + Vector3(side * 0.0, -0.12, -0.03), 0.009, 0.004, dark, 4)
	kit.anim(2.0)
	for side: float in [-1.0, 1.0]:
		_wing(
			kit, Vector3(side * 0.05, 0.1, 0.0), side, 0.75, Vector2(0.19, 0.075), Color("a7b0b8")
		)
	kit.anim(0.0)


## A firefly: a flat black beetle whose last rings are a green lantern.
static func firefly(kit: MeshKit) -> void:
	var dark: Color = Color("1f1b1c")
	var glow: Color = Color("a9c84a")
	kit.finish(MeshKit.Finish.BRASS)
	for ring: int in 3:
		var wide: float = 0.095 - 0.018 * float(ring)
		var at: Vector3 = Vector3(0.0, -0.025, -0.17 - 0.06 * float(ring))
		kit.ball(at, Vector3(wide, wide * 0.8, 0.045), glow, 12, 6)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, -0.02, -0.03), Vector3(0.09, 0.06, 0.15), dark, 12, 6)
	for side: float in [-1.0, 1.0]:
		var open: Basis = Basis(Vector3.UP, side * -0.5) * Basis(Vector3.BACK, side * 0.35)
		var case: Vector3 = Vector3(side * 0.12, 0.07, -0.06)
		kit.ball(case, Vector3(0.055, 0.016, 0.17), dark.lightened(0.06), 10, 5, open)
	kit.ball(Vector3(0.0, 0.03, 0.12), Vector3(0.1, 0.03, 0.075), Color("9a4a22"), 14, 6)
	kit.ball(Vector3(0.0, 0.045, 0.125), Vector3(0.045, 0.025, 0.05), dark, 10, 5)
	kit.ball(Vector3(0.0, -0.005, 0.18), Vector3(0.055, 0.045, 0.045), dark, 10, 6)
	InsectParts.eyes(kit, Vector3(0.048, 0.005, 0.195), Vector3(0.026, 0.03, 0.026))
	InsectParts.feelers(kit, Vector3(0.0, 0.02, 0.21), 0.15, 0.11, 0.03, 0.009, dark.lightened(0.1))
	kit.anim(2.0)
	for side: float in [-1.0, 1.0]:
		_wing(kit, Vector3(side * 0.05, 0.05, 0.0), side, 0.25, Vector2(0.2, 0.08), Color("7f7a70"))
	kit.anim(0.0)


## The big moth that comes to the light: furred, with an eye on every wing.
static func moth(kit: MeshKit) -> void:
	var fur: Color = Color("8a7355")
	var dark: Color = Color("2c2018")
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, 0.0, 0.07), Vector3(0.085, 0.08, 0.12), fur, 12, 7)
	for ring: int in 5:
		var t: float = float(ring) / 4.0
		var wide: float = lerpf(0.07, 0.024, t)
		var tone: Color = fur.darkened(0.3) if ring % 2 == 0 else fur
		kit.ball(Vector3(0.0, -0.01, -0.07 - 0.2 * t), Vector3(wide, wide, 0.045), tone, 10, 6)
	kit.ball(Vector3(0.0, 0.0, 0.2), Vector3(0.055, 0.055, 0.05), fur.darkened(0.15), 10, 6)
	InsectParts.eyes(kit, Vector3(0.046, 0.005, 0.215), Vector3(0.028, 0.032, 0.03))
	# Feelers like combs.
	for side: float in [-1.0, 1.0]:
		var root: Vector3 = Vector3(side * 0.025, 0.04, 0.23)
		var tip: Vector3 = Vector3(side * 0.15, 0.09, 0.4)
		kit.rod(root, tip, 0.008, 0.004, dark, 4)
		for tooth: int in 5:
			var at: Vector3 = root.lerp(tip, 0.25 + 0.15 * float(tooth))
			kit.rod(at, at + Vector3(side * 0.05, 0.0, -0.03), 0.005, 0.002, dark, 3)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.anim(2.0)
	for side: float in [-1.0, 1.0]:
		_moth_wing(kit, Vector3(side * 0.05, 0.03, 0.09), side, 0.3, Vector2(0.24, 0.15), fur)
		_moth_wing(
			kit,
			Vector3(side * 0.05, 0.015, -0.05),
			side,
			-0.55,
			Vector2(0.17, 0.13),
			fur.darkened(0.12)
		)
	kit.anim(0.0)
	kit.finish(MeshKit.Finish.PLASTIC)


static func _moth_wing(
	kit: MeshKit, root: Vector3, side: float, turn: float, size: Vector2, color: Color
) -> void:
	var way: Basis = Basis(Vector3.UP, side * -turn)
	var at: Vector3 = root + way * Vector3(side * size.x, 0.0, 0.0)
	kit.ball(at, Vector3(size.x, 0.008, size.y), Color("3a2a1e"), 16, 4, way)
	kit.ball(
		at + way * Vector3(-side * 0.02, 0.004, 0.0),
		Vector3(size.x * 0.88, 0.009, size.y * 0.84),
		color,
		16,
		4,
		way
	)
	# A pale line across and the eye.
	kit.box(
		at + way * Vector3(side * size.x * 0.52, 0.01, 0.0),
		Vector3(0.018, 0.008, size.y * 1.15),
		Color("d8c8a0"),
		way
	)
	var eye: Vector3 = at + way * Vector3(side * size.x * 0.08, 0.008, 0.0)
	kit.ball(eye, Vector3(0.056, 0.009, 0.056), Color("d2b56a"), 12, 4)
	kit.ball(eye + Vector3(0.0, 0.004, 0.0), Vector3(0.038, 0.009, 0.038), Color("14100e"), 12, 4)
	kit.ball(
		eye + Vector3(0.012, 0.009, 0.012), Vector3(0.012, 0.007, 0.012), Color("aebccb"), 6, 4
	)
