class_name TinToys
extends RefCounted
## The tin toys of about 1930, pressed and printed: the soldier, the robot, the engine and the frog.
## Built for ToyModels, level and branch as there.


static func soldier(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var red: Color = ToyModels.hue(0)
	kit.finish(MeshKit.Finish.TIN)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.065, y, 0.02),
			Vector3(side * 0.06, y + 0.28, 0.0),
			0.05,
			0.055,
			Color("23262f"),
			10
		)
		kit.ball(
			Vector3(side * 0.065, y + 0.02, 0.045), Vector3(0.05, 0.03, 0.085), ToyModels.INK, 8, 4
		)
	var coat: Array[Vector2] = [
		Vector2(0.15, 0.0),
		Vector2(0.115, 0.12),
		Vector2(0.14, 0.28),
		Vector2(0.1, 0.33),
		Vector2(0.045, 0.35)
	]
	kit.turned(Vector3(0.0, y + 0.22, 0.0), coat, red, 14)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(
		Vector3(0.0, y + 0.42, 0.112),
		Vector3(0.035, 0.3, 0.03),
		Color("cfc4a8"),
		Basis(Vector3.BACK, 0.5)
	)
	kit.box(
		Vector3(0.0, y + 0.42, 0.112),
		Vector3(0.035, 0.3, 0.03),
		Color("cfc4a8"),
		Basis(Vector3.BACK, -0.5)
	)
	kit.finish(MeshKit.Finish.WOOD)
	kit.ball(Vector3(0.0, y + 0.63, 0.0), Vector3(0.075, 0.085, 0.08), Color("b08f74"), 12, 7)
	kit.finish(MeshKit.Finish.TIN)
	var hat: Array[Vector2] = [
		Vector2(0.092, 0.0),
		Vector2(0.098, 0.03),
		Vector2(0.088, 0.05),
		Vector2(0.1, 0.22),
		Vector2(0.0, 0.235)
	]
	kit.turned(Vector3(0.0, y + 0.665, 0.0), hat, ToyModels.INK, 14)
	kit.finish(MeshKit.Finish.BRASS)
	kit.cylinder(
		Vector3(0.0, y + 0.8, 0.09), 0.035, 0.02, ToyModels.BRASS, 8, -1.0, ToyModels.FORWARD
	)
	kit.cylinder(Vector3(0.0, y + 0.34, 0.0), 0.122, 0.03, ToyModels.BRASS, 14)
	for side: float in [-1.0, 1.0]:
		kit.ball(
			Vector3(side * 0.14, y + 0.51, 0.0), Vector3(0.05, 0.028, 0.05), ToyModels.BRASS, 8, 5
		)
	kit.finish(MeshKit.Finish.TIN)
	kit.rod(Vector3(0.14, y + 0.5, 0.0), Vector3(0.17, y + 0.4, 0.14), 0.036, 0.032, red, 8)
	kit.rod(Vector3(0.17, y + 0.4, 0.14), Vector3(0.12, y + 0.46, 0.24), 0.032, 0.026, red, 8)
	kit.rod(Vector3(-0.14, y + 0.5, 0.0), Vector3(-0.1, y + 0.38, 0.16), 0.036, 0.032, red, 8)
	kit.rod(Vector3(-0.1, y + 0.38, 0.16), Vector3(0.08, y + 0.46, 0.34), 0.032, 0.026, red, 8)
	_gun(kit, y, level, branch)


static func _gun(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var from: Vector3 = Vector3(0.13, y + 0.44, 0.02)
	if branch == ToyCatalog.Branch.B:
		var barrels: int = 3 + level
		kit.finish(MeshKit.Finish.STEEL)
		for barrel: int in barrels:
			var a: float = TAU * float(barrel) / float(barrels)
			var off: Vector3 = Vector3(cos(a), sin(a), 0.0) * 0.065
			kit.rod(
				from + off, from + off + Vector3(0.0, 0.02, 0.6), 0.034, 0.032, ToyModels.STEEL, 8
			)
		kit.finish(MeshKit.Finish.BRASS)
		for ring: float in [0.12, 0.44]:
			kit.cylinder(
				from + Vector3(0.0, 0.01, ring),
				0.115,
				0.035,
				ToyModels.BRASS,
				14,
				-1.0,
				ToyModels.FORWARD
			)
		return
	var long: float = 0.62 if branch != ToyCatalog.Branch.A else 0.95 + 0.16 * float(level)
	var tip: Vector3 = from + Vector3(0.0, 0.06, long)
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(
		from + Vector3(0.0, -0.05, -0.14),
		from + Vector3(0.0, 0.02, 0.2),
		0.04,
		0.03,
		Color("5a3a22"),
		6
	)
	kit.rod(from + Vector3(0.0, 0.02, 0.2), from.lerp(tip, 0.7), 0.028, 0.022, Color("5a3a22"), 6)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(
		from + Vector3(0.0, 0.045, 0.1),
		tip + Vector3(0.0, 0.01, 0.0),
		0.017,
		0.015,
		ToyModels.STEEL,
		8
	)
	if branch == ToyCatalog.Branch.A:
		kit.finish(MeshKit.Finish.BRASS)
		kit.rod(
			from + Vector3(0.0, 0.11, 0.08),
			from + Vector3(0.0, 0.13, 0.4),
			0.026,
			0.032,
			ToyModels.BRASS,
			10
		)
		kit.finish(MeshKit.Finish.CLOTH)
		for fold: int in 3:
			var x: float = (float(fold) - 1.0) * 0.09
			kit.box(
				Vector3(x, y + 0.34, -0.15 - 0.02 * float(fold % 2)),
				Vector3(0.1, 0.44, 0.03),
				Color("35473c"),
				Basis(Vector3.RIGHT, 0.2)
			)
	else:
		kit.rod(tip, tip + Vector3(0.0, 0.0, 0.13), 0.009, 0.002, ToyModels.STEEL, 4)


static func robot(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var body: Color = ToyModels.hue(1)
	kit.finish(MeshKit.Finish.TIN)
	for side: float in [-1.0, 1.0]:
		kit.box(
			Vector3(side * 0.09, y + 0.09, 0.01), Vector3(0.115, 0.18, 0.17), body.darkened(0.35)
		)
		kit.box(Vector3(side * 0.09, y + 0.03, 0.04), Vector3(0.13, 0.06, 0.24), ToyModels.INK)
		kit.rod(
			Vector3(side * 0.2, y + 0.5, 0.0),
			Vector3(side * 0.24, y + 0.36, 0.06),
			0.045,
			0.04,
			body.darkened(0.2),
			8
		)
		kit.rod(
			Vector3(side * 0.24, y + 0.36, 0.06),
			Vector3(side * 0.21, y + 0.36, 0.26),
			0.04,
			0.036,
			body.darkened(0.2),
			8
		)
	kit.bevel_box(Vector3(0.0, y + 0.37, 0.0), Vector3(0.34, 0.38, 0.24), 0.03, body)
	kit.bevel_box(Vector3(0.0, y + 0.68, 0.0), Vector3(0.24, 0.2, 0.2), 0.04, body.lightened(0.08))
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-1.0, 1.0]:
		for prong: float in [-0.03, 0.03]:
			kit.rod(
				Vector3(side * 0.21 + prong, y + 0.36, 0.26),
				Vector3(side * 0.21 + prong * 0.6, y + 0.36, 0.34),
				0.014,
				0.01,
				ToyModels.STEEL,
				5
			)
	kit.cylinder(Vector3(0.0, y + 0.57, 0.0), 0.07, 0.06, ToyModels.STEEL, 12)
	kit.finish(MeshKit.Finish.BRASS)
	kit.cylinder(
		Vector3(0.0, y + 0.39, 0.125), 0.09, 0.025, ToyModels.BRASS, 18, -1.0, ToyModels.FORWARD
	)
	for rivet: int in 8:
		var at: Vector3 = Vector3(
			-0.145 + 0.29 * float(rivet % 2), y + 0.23 + 0.09 * float(rivet / 2), 0.122
		)
		kit.ball(at, Vector3.ONE * 0.012, ToyModels.BRASS, 5, 3)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(
		Vector3(0.0, y + 0.39, 0.135), 0.074, 0.02, Color("cfc2a0"), 18, -1.0, ToyModels.FORWARD
	)
	kit.box(
		Vector3(0.015, y + 0.41, 0.148),
		Vector3(0.012, 0.075, 0.006),
		ToyModels.INK,
		Basis(Vector3.BACK, -0.6)
	)
	# One slit with a glowing wire instead of eyes.
	kit.box(Vector3(0.0, y + 0.69, 0.095), Vector3(0.17, 0.045, 0.02), ToyModels.INK)
	kit.finish(MeshKit.Finish.LAMP)
	kit.box(Vector3(0.0, y + 0.69, 0.104), Vector3(0.13, 0.014, 0.01), Color("ff8a3c"))
	if branch == ToyCatalog.Branch.A:
		for turn: int in 4:
			var spin: Basis = Basis(Vector3.UP, float(turn) * PI * 0.5)
			var at: Vector3 = spin * Vector3(0.0, 0.0, 0.27) + Vector3(0.0, y + 0.86, 0.0)
			kit.finish(MeshKit.Finish.BRASS)
			kit.cylinder(at, 0.07, 0.14, ToyModels.BRASS, 12, 0.085, spin * ToyModels.FORWARD)
			kit.finish(MeshKit.Finish.LAMP)
			kit.ball(
				at + spin * Vector3(0.0, 0.0, 0.065), Vector3.ONE * 0.055, Color("ff9a4c"), 10, 6
			)
		kit.finish(MeshKit.Finish.STEEL)
		kit.cylinder(Vector3(0.0, y + 0.84, 0.0), 0.22, 0.05, ToyModels.STEEL, 18)
		kit.cylinder(
			Vector3(0.0, y + 0.92, 0.0), 0.08, 0.1 + 0.06 * float(level), ToyModels.STEEL, 12, 0.03
		)
	elif branch == ToyCatalog.Branch.B:
		kit.finish(MeshKit.Finish.BRASS)
		for loop: int in 4 + level:
			kit.cylinder(
				Vector3(0.0, y + 0.82 + float(loop) * 0.055, 0.0),
				0.115 - float(loop) * 0.01,
				0.028,
				Color("a8623a"),
				14
			)
		kit.finish(MeshKit.Finish.LAMP)
		kit.ball(
			Vector3(0.0, y + 0.88 + float(4 + level) * 0.055, 0.0),
			Vector3.ONE * (0.06 + 0.012 * float(level)),
			Color("5d7f9e"),
			12,
			7
		)
	else:
		kit.finish(MeshKit.Finish.STEEL)
		kit.rod(
			Vector3(0.06, y + 0.78, 0.0),
			Vector3(0.09, y + 0.98, -0.02),
			0.01,
			0.006,
			ToyModels.STEEL,
			4
		)
	ToyModels.key(kit, Vector3(0.0, y + 0.4, -0.12), 1.0)


static func engine(kit: MeshKit, y: float, level: int, branch: int) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	for sleeper: int in 5:
		kit.box(
			Vector3(0.0, y + 0.015, -0.28 + float(sleeper) * 0.14),
			Vector3(0.4, 0.03, 0.055),
			Color("3f2c20")
		)
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-0.13, 0.13]:
		kit.box(Vector3(side, y + 0.045, 0.0), Vector3(0.025, 0.035, 0.68), ToyModels.STEEL)
	var s: float = 0.95 + 0.06 * float(level)
	var at: Vector3 = Vector3(0.0, y + 0.06, 0.0)
	locomotive(kit, at, s, level, branch)
	ToyModels.key(kit, at + Vector3(0.0, 0.32, -0.29) * s, 0.8)


## The engine alone, also on its way over the rug (ShotModels.train).
static func locomotive(kit: MeshKit, at: Vector3, s: float, level: int, branch: int) -> void:
	var paint: Color = ToyModels.hue(10) if branch != ToyCatalog.Branch.B else ToyModels.hue(6)
	var ahead: Basis = ToyModels.FORWARD
	kit.finish(MeshKit.Finish.TIN)
	kit.box(at + Vector3(0.0, 0.12, 0.0) * s, Vector3(0.26, 0.05, 0.6) * s, ToyModels.INK)
	kit.turned(
		at + Vector3(0.0, 0.25, 0.0) * s,
		(
			[
				Vector2(0.115 * s, -0.1 * s),
				Vector2(0.115 * s, 0.26 * s),
				Vector2(0.09 * s, 0.29 * s),
				Vector2(0.0, 0.3 * s)
			]
			as Array[Vector2]
		),
		Color("26262a"),
		16,
		ahead
	)
	kit.box(at + Vector3(0.0, 0.3, -0.19) * s, Vector3(0.27, 0.32, 0.2) * s, paint)
	kit.box(at + Vector3(0.0, 0.48, -0.19) * s, Vector3(0.33, 0.035, 0.28) * s, ToyModels.INK)
	kit.finish(MeshKit.Finish.BRASS)
	for band: float in [0.0, 0.12, 0.24]:
		kit.cylinder(
			at + Vector3(0.0, 0.25, band) * s, 0.12 * s, 0.018 * s, ToyModels.BRASS, 16, -1.0, ahead
		)
	kit.turned(
		at + Vector3(0.0, 0.34, 0.19) * s,
		(
			[
				Vector2(0.032 * s, 0.0),
				Vector2(0.03 * s, 0.13 * s),
				Vector2(0.055 * s, 0.17 * s),
				Vector2(0.05 * s, 0.19 * s)
			]
			as Array[Vector2]
		),
		Color("2b2b2e"),
		12
	)
	kit.turned(
		at + Vector3(0.0, 0.35, 0.06) * s,
		(
			[Vector2(0.045 * s, 0.0), Vector2(0.04 * s, 0.05 * s), Vector2(0.0, 0.085 * s)]
			as Array[Vector2]
		),
		ToyModels.BRASS,
		12
	)
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-1.0, 1.0]:
		for wheel: float in [-0.19, 0.0, 0.17]:
			kit.cylinder(
				at + Vector3(side * 0.145, 0.075, wheel) * s,
				0.078 * s,
				0.03 * s,
				Color("5d2620"),
				14,
				-1.0,
				Basis(Vector3.BACK, PI * 0.5)
			)
			kit.cylinder(
				at + Vector3(side * 0.15, 0.075, wheel) * s,
				0.03 * s,
				0.045 * s,
				ToyModels.STEEL,
				8,
				-1.0,
				Basis(Vector3.BACK, PI * 0.5)
			)
		kit.box(
			at + Vector3(side * 0.18, 0.07, -0.01) * s,
			Vector3(0.014, 0.024, 0.4) * s,
			ToyModels.STEEL
		)
	kit.finish(MeshKit.Finish.LAMP)
	kit.ball(at + Vector3(0.0, 0.25, 0.3) * s, Vector3.ONE * 0.034 * s, Color("ffc98a"), 8, 5)
	if branch != 0:
		kit.finish(MeshKit.Finish.STEEL)
		for plate: int in level + 1:
			kit.rod(
				at + Vector3(-0.15, 0.1, 0.36 + 0.03 * float(plate)) * s,
				at + Vector3(0.15, 0.1, 0.36 + 0.03 * float(plate)) * s,
				0.03,
				0.03,
				ToyModels.STEEL,
				6
			)


## A pressed tin frog with a seam, a hinge at the mouth and a key.
static func frog(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var skin: Color = ToyModels.hue(13)
	var fat: float = 1.0 + (0.1 + 0.06 * float(level) if branch == ToyCatalog.Branch.A else 0.0)
	var belly: Color = Color("a59a7c")
	kit.finish(MeshKit.Finish.TIN)
	kit.ball(Vector3(0.0, y + 0.2, -0.05), Vector3(0.25 * fat, 0.17, 0.27), skin, 16, 9)
	kit.ball(Vector3(0.0, y + 0.13, 0.0), Vector3(0.225 * fat, 0.12, 0.25), belly, 14, 7)
	kit.ball(Vector3(0.0, y + 0.31, 0.12), Vector3(0.2, 0.085, 0.2), skin.lightened(0.05), 16, 7)
	kit.ball(Vector3(0.0, y + 0.245, 0.13), Vector3(0.19, 0.03, 0.195), Color("2a1512"), 14, 5)
	for spot: int in 7:
		var a: float = float(spot) * 2.3
		kit.ball(
			Vector3(cos(a) * 0.13 * fat, y + 0.335 - 0.02 * float(spot % 2), -0.1 + sin(a) * 0.13),
			Vector3(0.04, 0.022, 0.035),
			skin.darkened(0.45),
			7,
			4
		)
	for side: float in [-1.0, 1.0]:
		kit.ball(
			Vector3(side * 0.115, y + 0.385, 0.12),
			Vector3(0.05, 0.045, 0.055),
			skin.darkened(0.15),
			10,
			6
		)
		kit.finish(MeshKit.Finish.BRASS)
		kit.ball(
			Vector3(side * 0.142, y + 0.392, 0.135),
			Vector3(0.03, 0.033, 0.036),
			ToyModels.BRASS,
			8,
			5
		)
		kit.finish(MeshKit.Finish.TIN)
		kit.ball(
			Vector3(side * 0.158, y + 0.392, 0.142),
			Vector3(0.018, 0.009, 0.022),
			ToyModels.INK,
			6,
			4
		)
		# Hind legs folded like springs.
		kit.rod(
			Vector3(side * 0.17 * fat, y + 0.18, -0.16),
			Vector3(side * 0.33 * fat, y + 0.2, 0.06),
			0.07,
			0.045,
			skin.darkened(0.12),
			8
		)
		kit.rod(
			Vector3(side * 0.33 * fat, y + 0.2, 0.06),
			Vector3(side * 0.27 * fat, y + 0.03, -0.18),
			0.042,
			0.03,
			skin.darkened(0.2),
			7
		)
		kit.box(
			Vector3(side * 0.31 * fat, y + 0.015, -0.08),
			Vector3(0.09, 0.02, 0.2),
			skin.darkened(0.3),
			Basis(Vector3.UP, side * 0.35)
		)
		kit.rod(
			Vector3(side * 0.16, y + 0.17, 0.13),
			Vector3(side * 0.2, y + 0.02, 0.21),
			0.038,
			0.028,
			skin.darkened(0.15),
			7
		)
		kit.box(Vector3(side * 0.2, y + 0.012, 0.25), Vector3(0.09, 0.02, 0.09), skin.darkened(0.3))
	if branch == ToyCatalog.Branch.B:
		kit.finish(MeshKit.Finish.STEEL)
		for tongue: int in level:
			var turn: Basis = Basis(Vector3.UP, (float(tongue) - 0.5 * float(level - 1)) * 0.6)
			kit.rod(
				Vector3(0.0, y + 0.25, 0.2),
				Vector3(0.0, y + 0.27, 0.12) + turn * Vector3(0.0, 0.0, 0.46),
				0.02,
				0.012,
				Color("8a3a34"),
				6
			)
	ToyModels.key(kit, Vector3(0.0, y + 0.26, -0.29), 1.05)
