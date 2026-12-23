class_name CrawlerModels
extends RefCounted
## The bugs of the first rooms that walk: ants, spiders, beetles, roaches, the snail and the knot of
## dust. Forward is +Z, the origin is on the floor, see EnemyModels.


static func ant(kit: MeshKit, s: float, queen: bool) -> void:
	var dark: Color = Color("2a1512")
	var red: Color = Color("55251a")
	var long: float = 1.35 if queen else 1.0
	# The abdomen in three overlapping rings, then the waist, the thorax and a broad head.
	for ring: int in 4:
		var t: float = float(ring) / 3.0
		var wide: float = (0.075 + 0.05 * sin((t * 0.75 + 0.2) * PI)) * s
		kit.ball(
			Vector3(0.0, 0.14 * s, (-0.1 - 0.17 * long * t) * s),
			Vector3(wide, wide * 0.92, 0.085 * s * long),
			dark.lightened(0.05 * float(ring % 2)),
			12,
			6
		)
	kit.ball(Vector3(0.0, 0.125, -0.045) * s, Vector3(0.028, 0.042, 0.028) * s, red, 8, 5)
	kit.ball(Vector3(0.0, 0.135, 0.03) * s, Vector3(0.052, 0.055, 0.075) * s, red, 10, 5)
	kit.ball(
		Vector3(0.0, 0.145, 0.105) * s, Vector3(0.05, 0.055, 0.055) * s, red.lightened(0.06), 10, 5
	)
	kit.ball(Vector3(0.0, 0.14, 0.2) * s, Vector3(0.088, 0.07, 0.082) * s, red.darkened(0.2), 12, 6)
	for side: float in [-1.0, 1.0]:
		kit.finish(MeshKit.Finish.LAMP)
		kit.ball(
			Vector3(side * 0.074, 0.158, 0.215) * s,
			Vector3(0.018, 0.024, 0.026) * s,
			InsectParts.EYE,
			6,
			4
		)
		kit.finish(MeshKit.Finish.PLASTIC)
		kit.rod(
			Vector3(side * 0.05, 0.12, 0.265) * s,
			Vector3(side * 0.012, 0.112, 0.335) * s,
			0.02 * s,
			0.006 * s,
			dark,
			5
		)
	InsectParts.feelers(
		kit, Vector3(0.0, 0.18, 0.26) * s, 0.2 * s, 0.13 * s, 0.075 * s, 0.009 * s, red
	)
	InsectParts.legs(
		kit, 3, Vector3(0.0, 0.12, 0.05) * s, 0.055 * s, 0.27 * s, 0.09 * s, 0.013 * s, dark, 0.8
	)


static func spider(kit: MeshKit) -> void:
	var dark: Color = Color("26222b")
	var pale: Color = Color("6a5c55")
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, 0.17, -0.15), Vector3(0.15, 0.135, 0.19), dark, 14, 8)
	# The pale leaf on its back.
	for mark: int in 4:
		var t: float = float(mark) / 3.0
		kit.ball(
			Vector3(0.0, 0.275 - 0.03 * absf(t - 0.4) * 3.0, -0.06 - 0.17 * t),
			Vector3(0.062 - 0.03 * t, 0.03, 0.035),
			pale,
			8,
			4
		)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.14, 0.07), Vector3(0.09, 0.07, 0.11), dark.lightened(0.08), 12, 6)
	kit.ball(Vector3(0.0, 0.15, 0.15), Vector3(0.055, 0.05, 0.045), dark, 10, 5)
	kit.finish(MeshKit.Finish.LAMP)
	for eye: Vector2 in [Vector2(0.018, 0.182), Vector2(0.04, 0.172), Vector2(0.03, 0.155)]:
		for side: float in [-1.0, 1.0]:
			kit.ball(
				Vector3(side * eye.x, eye.y, 0.185), Vector3.ONE * 0.012, InsectParts.EYE, 5, 3
			)
	kit.finish(MeshKit.Finish.PLASTIC)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.02, 0.13, 0.18),
			Vector3(side * 0.018, 0.06, 0.21),
			0.018,
			0.008,
			dark,
			5
		)
		kit.rod(
			Vector3(side * 0.045, 0.13, 0.15),
			Vector3(side * 0.06, 0.12, 0.25),
			0.012,
			0.012,
			pale,
			4
		)
	InsectParts.legs(
		kit, 4, Vector3(0.0, 0.135, 0.06), 0.065, 0.4, 0.17, 0.016, dark.lightened(0.1), 1.05
	)


static func beetle(kit: MeshKit) -> void:
	var shell: Color = Color("14302f")
	var dark: Color = Color("0f1216")
	# Wing cases with ribs, a gap between them, the neck shield and a small head.
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.045, 0.16, -0.08), Vector3(0.16, 0.15, 0.245), shell, 14, 8)
		for rib: int in 3:
			var out: float = 0.05 + 0.05 * float(rib)
			for part: int in 5:
				var a: float = lerpf(-0.95, 0.75, float(part) / 5.0)
				var b: float = lerpf(-0.95, 0.75, float(part + 1) / 5.0)
				kit.rod(
					on_back(side, out, a),
					on_back(side, out, b),
					0.011,
					0.011,
					shell.lightened(0.16),
					4
				)
	for part: int in 5:
		var a: Vector3 = on_back(1.0, 0.0, lerpf(-0.9, 0.7, float(part) / 5.0))
		var b: Vector3 = on_back(1.0, 0.0, lerpf(-0.9, 0.7, float(part + 1) / 5.0))
		kit.rod(Vector3(0.0, a.y - 0.006, a.z), Vector3(0.0, b.y - 0.006, b.z), 0.01, 0.01, dark, 4)
	kit.ball(Vector3(0.0, 0.15, 0.15), Vector3(0.165, 0.11, 0.095), shell.darkened(0.35), 14, 6)
	kit.ball(Vector3(0.0, 0.125, 0.245), Vector3(0.09, 0.065, 0.07), dark, 10, 5)
	kit.finish(MeshKit.Finish.LAMP)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.078, 0.14, 0.265), Vector3.ONE * 0.022, InsectParts.EYE, 6, 4)
	kit.finish(MeshKit.Finish.PLASTIC)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.04, 0.11, 0.3), Vector3(side * 0.012, 0.1, 0.36), 0.018, 0.005, dark, 5
		)
	InsectParts.feelers(kit, Vector3(0.0, 0.15, 0.29), 0.13, 0.16, 0.04, 0.009, dark.lightened(0.1))
	InsectParts.legs(
		kit, 3, Vector3(0.0, 0.1, 0.02), 0.13, 0.33, 0.07, 0.02, dark.lightened(0.08), 0.7
	)


static func on_back(side: float, out: float, along: float) -> Vector3:
	var slim: float = sqrt(maxf(1.0 - along * along, 0.0))
	var x: float = out * slim
	var up: float = sqrt(maxf(1.0 - pow(x / 0.16, 2.0) - along * along, 0.0))
	return Vector3(side * (0.045 + x), 0.16 + 0.151 * up, -0.08 + along * 0.245)


static func roach(kit: MeshKit, s: float) -> void:
	var body: Color = Color("4d2715")
	var dark: Color = body.darkened(0.45)
	var pale: Color = Color("8a5a34")
	kit.ball(Vector3(0.0, 0.085, -0.09) * s, Vector3(0.14, 0.055, 0.27) * s, dark, 14, 6)
	# Two long wings, one over the other.
	for side: float in [1.0, -1.0]:
		var turn: Basis = Basis(Vector3.UP, side * 0.07) * Basis(Vector3.BACK, side * -0.12)
		kit.ball(
			Vector3(side * 0.05, 0.115 + 0.006 * side, -0.1) * s,
			Vector3(0.105, 0.032, 0.285) * s,
			body if side > 0.0 else body.lightened(0.05),
			14,
			6,
			turn
		)
		for vein: int in 3:
			var out: float = side * (0.025 + 0.035 * float(vein))
			kit.rod(
				Vector3(out * 0.8, 0.148 - 0.006 * float(vein), 0.05) * s,
				Vector3(out * 1.2, 0.128 - 0.006 * float(vein), -0.3) * s,
				0.005 * s,
				0.004 * s,
				dark,
				4
			)
	# The shield with its two dark marks hides the head.
	kit.ball(Vector3(0.0, 0.125, 0.16) * s, Vector3(0.128, 0.042, 0.1) * s, pale, 16, 6)
	for side: float in [-1.0, 1.0]:
		kit.ball(
			Vector3(side * 0.045, 0.15, 0.155) * s, Vector3(0.036, 0.02, 0.055) * s, dark, 8, 4
		)
	kit.ball(Vector3(0.0, 0.09, 0.255) * s, Vector3(0.06, 0.045, 0.045) * s, dark, 10, 5)
	kit.finish(MeshKit.Finish.LAMP)
	for side: float in [-1.0, 1.0]:
		kit.ball(
			Vector3(side * 0.05, 0.1, 0.27) * s, Vector3.ONE * 0.017 * s, InsectParts.EYE, 6, 4
		)
	kit.finish(MeshKit.Finish.PLASTIC)
	InsectParts.feelers(
		kit, Vector3(0.0, 0.1, 0.29) * s, 0.27 * s, 0.17 * s, 0.05 * s, 0.007 * s, dark
	)
	InsectParts.legs(
		kit,
		3,
		Vector3(0.0, 0.075, 0.04) * s,
		0.1 * s,
		0.32 * s,
		0.06 * s,
		0.016 * s,
		body.darkened(0.2),
		0.9
	)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.05, 0.09, -0.34) * s,
			Vector3(side * 0.09, 0.1, -0.42) * s,
			0.01 * s,
			0.003 * s,
			dark,
			4
		)


## A garden snail: a grained foot, a banded house that winds up to a point.
static func snail(kit: MeshKit, with_shell: bool) -> void:
	var skin: Color = Color("6d6358")
	kit.finish(MeshKit.Finish.WAX)
	for part: int in 7:
		var t: float = float(part) / 6.0
		var wide: float = 0.105 * sin((0.14 + 0.74 * t) * PI) + 0.012
		kit.ball(
			Vector3(0.0, 0.035 + 0.03 * smoothstep(0.55, 1.0, t), lerpf(-0.4, 0.26, t)),
			Vector3(wide, 0.045 + 0.02 * t, 0.095),
			skin.darkened(0.12 * float(part % 2)),
			10,
			5
		)
	kit.ball(Vector3(0.0, 0.12, 0.3), Vector3(0.07, 0.085, 0.085), skin, 10, 6)
	for side: float in [-1.0, 1.0]:
		var tip: Vector3 = Vector3(side * 0.085, 0.31, 0.42)
		kit.rod(Vector3(side * 0.035, 0.18, 0.33), tip, 0.02, 0.011, skin, 6)
		kit.rod(
			Vector3(side * 0.03, 0.09, 0.37),
			Vector3(side * 0.045, 0.05, 0.43),
			0.012,
			0.007,
			skin,
			5
		)
		kit.finish(MeshKit.Finish.LAMP)
		kit.ball(tip, Vector3.ONE * 0.018, InsectParts.EYE, 6, 4)
		kit.finish(MeshKit.Finish.WAX)
	if not with_shell:
		kit.ball(
			Vector3(0.0, 0.11, -0.08), Vector3(0.085, 0.075, 0.14), skin.lightened(0.12), 12, 6
		)
		kit.finish(MeshKit.Finish.PLASTIC)
		return
	kit.finish(MeshKit.Finish.WOOD)
	var light: Color = Color("9a7c56")
	var band: Color = Color("3f2a20")
	var middle: Vector3 = Vector3(0.0, 0.29, -0.1)
	for bead: int in 34:
		var turns: float = float(bead) / 33.0
		var angle: float = -0.9 + turns * TAU * 2.35
		var shrink: float = pow(1.0 - turns * 0.86, 1.25)
		var at: Vector3 = (
			middle
			+ Vector3(
				0.05 + 0.13 * turns, sin(angle) * 0.155 * shrink - 0.02, -cos(angle) * 0.17 * shrink
			)
		)
		var thick: float = 0.125 * shrink + 0.012
		kit.ball(
			at, Vector3(thick * 1.15, thick, thick), light.darkened(0.14 * float(bead % 3)), 10, 6
		)
		var out: Vector3 = Vector3(0.0, sin(angle), -cos(angle))
		kit.ball(
			at + out * thick * 0.62 + Vector3(thick * 0.35, 0.0, 0.0),
			Vector3.ONE * thick * 0.52,
			band,
			8,
			5
		)
	kit.finish(MeshKit.Finish.PLASTIC)


## A knot of dust and hair that crept out from under the bed. No ears, no eyes.
static func lint(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	var grey: Color = Color("6d6b72")
	kit.ball(Vector3(0.0, 0.22, 0.0), Vector3(0.24, 0.2, 0.25), grey, 12, 7)
	for puff: int in 11:
		var a: float = float(puff) * 2.4
		var up: float = 0.1 + 0.03 * float((puff * 5) % 9)
		var out: float = 0.2 * sqrt(1.0 - pow((up - 0.22) / 0.26, 2.0))
		kit.ball(
			Vector3(cos(a) * out, up, sin(a) * out),
			Vector3.ONE * (0.09 + 0.012 * float(puff % 4)),
			grey.darkened(0.06 * float(puff % 4)),
			8,
			5
		)
	# Hairs that stick out, some of them walk.
	for hair: int in 16:
		var a: float = float(hair) * 1.93
		var rise: float = -0.12 + 0.045 * float((hair * 7) % 11)
		var way: Vector3 = Vector3(cos(a), rise * 2.0, sin(a)).normalized()
		var root: Vector3 = Vector3(0.0, 0.22, 0.0) + way * 0.2
		var bend: Vector3 = root + way * 0.13 + Vector3(sin(a * 3.0), 0.6, cos(a * 2.0)) * 0.035
		kit.anim(0.6 if hair % 2 == 0 else -0.6)
		kit.rod(root, bend, 0.006, 0.005, Color("2b2725"), 3)
		kit.rod(bend, bend + way * 0.1 + Vector3(0.0, -0.04, 0.0), 0.005, 0.002, Color("2b2725"), 3)
	kit.anim(0.0)
	kit.finish(MeshKit.Finish.PLASTIC)
