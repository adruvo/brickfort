class_name BrassToys
extends RefCounted
## Brass and tin plate: the garden syringe, the cannon, the reading glass, the top and the drum.
## Built for ToyModels, level and branch as there.


## A brass garden syringe on a fork.
static func syringe(kit: MeshKit, y: float, level: int, branch: int) -> void:
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(
		Vector3(0.0, y, 0.0),
		Vector3(0.0, y + 0.24, 0.0),
		0.05,
		0.035,
		ToyModels.STEEL.darkened(0.3),
		8
	)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(0.0, y + 0.2, 0.0),
			Vector3(side * 0.12, y + 0.38, 0.0),
			0.022,
			0.018,
			ToyModels.STEEL,
			6
		)
	if branch == ToyCatalog.Branch.B:
		var arms: int = 2 + level
		kit.finish(MeshKit.Finish.BRASS)
		kit.turned(
			Vector3(0.0, y + 0.22, 0.0),
			(
				[
					Vector2(0.06, 0.0),
					Vector2(0.11, 0.1),
					Vector2(0.11, 0.2),
					Vector2(0.04, 0.3),
					Vector2(0.0, 0.32)
				]
				as Array[Vector2]
			),
			ToyModels.BRASS,
			14
		)
		for arm: int in arms:
			var spin: Basis = Basis(Vector3.UP, TAU * float(arm) / float(arms))
			var from: Vector3 = Vector3(0.0, y + 0.4, 0.0)
			kit.rod(from, from + spin * Vector3(0.0, 0.05, 0.36), 0.03, 0.024, ToyModels.BRASS, 8)
			kit.rod(
				from + spin * Vector3(0.0, 0.05, 0.36),
				from + spin * Vector3(0.1, 0.09, 0.4),
				0.024,
				0.04,
				ToyModels.BRASS,
				8
			)
		return
	var ahead: Basis = ToyModels.FORWARD
	var axis: Vector3 = Vector3(0.0, y + 0.4, 0.0)
	kit.finish(MeshKit.Finish.BRASS)
	var barrel: Array[Vector2] = [
		Vector2(0.0, -0.26),
		Vector2(0.115, -0.26),
		Vector2(0.115, -0.22),
		Vector2(0.095, -0.2),
		Vector2(0.095, 0.16),
		Vector2(0.11, 0.18),
		Vector2(0.11, 0.22),
		Vector2(0.045, 0.28),
		Vector2(0.032, 0.44),
		Vector2(0.045, 0.46),
		Vector2(0.0, 0.46)
	]
	kit.turned(axis, barrel, ToyModels.BRASS, 16, ahead)
	kit.finish(MeshKit.Finish.TIN)
	kit.cylinder(axis + Vector3(0.0, 0.0, -0.02), 0.099, 0.2, ToyModels.hue(2), 16, -1.0, ahead)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(
		axis + Vector3(0.0, 0.0, -0.26),
		axis + Vector3(0.0, 0.0, -0.42),
		0.016,
		0.016,
		ToyModels.STEEL,
		6
	)
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(
		axis + Vector3(-0.09, 0.0, -0.43),
		axis + Vector3(0.09, 0.0, -0.43),
		0.028,
		0.028,
		Color("5a3a22"),
		8
	)
	if branch == ToyCatalog.Branch.A:
		kit.finish(MeshKit.Finish.WAX)
		for spike: int in 4 + level * 2:
			var a: float = TAU * float(spike) / float(4 + level * 2)
			var root: Vector3 = (
				axis + Vector3(cos(a) * 0.09, sin(a) * 0.09, 0.02 + 0.07 * float(spike % 3))
			)
			kit.rod(
				root,
				root + Vector3(cos(a), sin(a) + 0.4, 0.5) * (0.12 + 0.03 * float(level)),
				0.034,
				0.0,
				Color("a9c3cf"),
				5
			)


static func wheel(kit: MeshKit, at: Vector3, radius: float, wood: Color) -> void:
	var side: Basis = Basis(Vector3.BACK, PI * 0.5)
	kit.finish(MeshKit.Finish.WOOD)
	for piece: int in 14:
		var a: float = TAU * float(piece) / 14.0
		var b: float = TAU * float(piece + 1) / 14.0
		kit.rod(
			at + Vector3(0.0, sin(a), cos(a)) * radius,
			at + Vector3(0.0, sin(b), cos(b)) * radius,
			radius * 0.15,
			radius * 0.15,
			wood,
			5
		)
	for spoke: int in 6:
		var a: float = TAU * float(spoke) / 6.0
		kit.rod(
			at, at + Vector3(0.0, sin(a), cos(a)) * radius, radius * 0.09, radius * 0.07, wood, 4
		)
	kit.finish(MeshKit.Finish.STEEL)
	kit.cylinder(at, radius * 0.22, radius * 0.5, Color("4a4a4d"), 8, -1.0, side)


static func cannon(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var wood: Color = Color("5a3d2a")
	for side: float in [-1.0, 1.0]:
		wheel(kit, Vector3(side * 0.21, y + 0.17, 0.02), 0.16, wood)
		kit.finish(MeshKit.Finish.WOOD)
		kit.box(
			Vector3(side * 0.12, y + 0.22, -0.08),
			Vector3(0.05, 0.13, 0.46),
			wood.lightened(0.05),
			Basis(Vector3.RIGHT, -0.25)
		)
	var tilt: Basis = Basis(Vector3.RIGHT, PI * 0.5 - 0.5)
	var at: Vector3 = Vector3(0.0, y + 0.34, 0.03)
	kit.finish(MeshKit.Finish.BRASS)
	var barrel: Array[Vector2] = [
		Vector2(0.0, -0.34),
		Vector2(0.04, -0.33),
		Vector2(0.035, -0.29),
		Vector2(0.115, -0.26),
		Vector2(0.13, -0.2),
		Vector2(0.12, -0.18),
		Vector2(0.115, 0.05),
		Vector2(0.13, 0.07),
		Vector2(0.1, 0.1),
		Vector2(0.09, 0.3),
		Vector2(0.125, 0.33),
		Vector2(0.12, 0.37),
		Vector2(0.075, 0.37),
		Vector2(0.07, 0.2)
	]
	kit.turned(at, barrel, ToyModels.BRASS, 18, tilt)
	kit.finish(MeshKit.Finish.TIN)
	kit.cylinder(
		at + tilt * Vector3(0.0, -0.07, 0.0), 0.121, 0.12, ToyModels.hue(4), 18, 0.119, tilt
	)
	if branch == ToyCatalog.Branch.A:
		kit.finish(MeshKit.Finish.STEEL)
		for loop: int in 4 + level:
			kit.cylinder(
				at + tilt * Vector3(0.0, -0.14 + 0.08 * float(loop), 0.0),
				0.15,
				0.022,
				ToyModels.STEEL,
				16,
				-1.0,
				tilt
			)
		kit.finish(MeshKit.Finish.PLASTIC)
		for ball: int in 2 + level:
			kit.ball(
				Vector3((float(ball) - 0.5 - 0.5 * float(level)) * 0.15, y + 0.08, -0.31),
				Vector3.ONE * 0.075,
				ToyModels.hue(0),
				12,
				7
			)
	elif branch == ToyCatalog.Branch.B:
		kit.finish(MeshKit.Finish.WAX)
		var high: float = 0.24 + 0.06 * float(level)
		var jar: Vector3 = Vector3(0.0, y + 0.42, -0.2)
		kit.turned(
			jar,
			(
				[
					Vector2(0.11, 0.0),
					Vector2(0.13, 0.03),
					Vector2(0.13, high * 0.8),
					Vector2(0.09, high)
				]
				as Array[Vector2]
			),
			Color("5e1420"),
			14
		)
		kit.finish(MeshKit.Finish.TIN)
		kit.cylinder(jar + Vector3(0.0, high + 0.02, 0.0), 0.105, 0.05, ToyModels.STEEL, 14)


static func lens(kit: MeshKit, y: float, level: int, branch: int) -> void:
	kit.finish(MeshKit.Finish.BRASS)
	kit.turned(
		Vector3(0.0, y, 0.0),
		(
			[
				Vector2(0.17, 0.0),
				Vector2(0.15, 0.03),
				Vector2(0.05, 0.06),
				Vector2(0.035, 0.14),
				Vector2(0.05, 0.18),
				Vector2(0.03, 0.22),
				Vector2(0.026, 0.36)
			]
			as Array[Vector2]
		),
		ToyModels.BRASS,
		14
	)
	var size: float = 0.27 + 0.035 * float(level)
	var tilt: Basis = Basis(Vector3.RIGHT, 0.35)
	var middle: Vector3 = Vector3(0.0, y + 0.4 + size, 0.05)
	for piece: int in 24:
		var a: float = TAU * float(piece) / 24.0
		var b: float = TAU * float(piece + 1) / 24.0
		kit.rod(
			middle + tilt * Vector3(cos(a), sin(a), 0.0) * size,
			middle + tilt * Vector3(cos(b), sin(b), 0.0) * size,
			0.034,
			0.034,
			ToyModels.BRASS,
			6
		)
	kit.finish(MeshKit.Finish.STEEL)
	kit.ball(
		middle,
		Vector3(size * 0.96, size * 0.96, 0.035),
		Color("55707f") if branch != ToyCatalog.Branch.B else Color("a8683a"),
		20,
		10,
		tilt
	)
	if branch == ToyCatalog.Branch.A:
		kit.finish(MeshKit.Finish.WAX)
		for wedge: int in 3 + level:
			var way: Basis = (
				tilt * Basis(Vector3.BACK, (float(wedge) - 0.5 * float(2 + level)) * 0.45)
			)
			kit.cylinder(
				middle + way * Vector3(0.0, size + 0.11, 0.0),
				0.07,
				0.19,
				Color("8fa9b4"),
				3,
				0.015,
				way
			)
	elif branch == ToyCatalog.Branch.B:
		kit.finish(MeshKit.Finish.BRASS)
		for ray: int in 5 + level * 2:
			var way: Basis = tilt * Basis(Vector3.BACK, TAU * float(ray) / float(5 + level * 2))
			var root: Vector3 = middle + way * Vector3(0.0, size, 0.0)
			kit.rod(
				root,
				root + way * Vector3(0.0, 0.16 + 0.04 * float(ray % 2), 0.0),
				0.05,
				0.0,
				ToyModels.BRASS,
				4
			)


static func top(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var wide: float = 0.3 + (0.07 * float(level) if branch == ToyCatalog.Branch.A else 0.0)
	var hue: Color = ToyModels.hue(5)
	var pale: Color = Color("b9ae98")
	kit.finish(MeshKit.Finish.TIN)
	var steps: Array[Vector2] = [
		Vector2(0.015, 0.0),
		Vector2(0.03, 0.05),
		Vector2(wide * 0.55, 0.14),
		Vector2(wide * 0.92, 0.25),
		Vector2(wide, 0.31),
		Vector2(wide * 0.95, 0.37),
		Vector2(wide * 0.7, 0.45),
		Vector2(wide * 0.4, 0.51),
		Vector2(0.05, 0.56)
	]
	for ring: int in steps.size() - 1:
		var tone: Color = [Color("33302f"), hue, pale, hue, hue.darkened(0.35), pale, hue, pale][ring]
		kit.turned(Vector3(0.0, y, 0.0), [steps[ring], steps[ring + 1]] as Array[Vector2], tone, 24)
	# Printed rays on the shoulder show the spin.
	for ray: int in 8:
		var spin: Basis = Basis(Vector3.UP, TAU * float(ray) / 8.0)
		kit.rod(
			Vector3(0.0, y + 0.385, 0.0) + spin * Vector3(0.0, 0.0, wide * 0.93),
			Vector3(0.0, y + 0.515, 0.0) + spin * Vector3(0.0, 0.0, wide * 0.38),
			0.016,
			0.01,
			Color("2b2523"),
			4
		)
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(
		Vector3(0.0, y + 0.55, 0.0), Vector3(0.0, y + 0.8, 0.0), 0.022, 0.018, ToyModels.BRASS, 8
	)
	kit.finish(MeshKit.Finish.WOOD)
	kit.ball(Vector3(0.0, y + 0.82, 0.0), Vector3(0.05, 0.06, 0.05), Color("4d3020"), 10, 6)
	for mark: int in 4:
		var spin: Basis = Basis(Vector3.UP, TAU * float(mark) / 4.0)
		var at: Vector3 = spin * Vector3(0.0, 0.0, wide) + Vector3(0.0, y + 0.31, 0.0)
		if branch == ToyCatalog.Branch.B:
			kit.finish(MeshKit.Finish.STEEL)
			kit.rod(
				at,
				at + spin * Vector3(0.1, 0.0, 0.17 + 0.06 * float(level)),
				0.045,
				0.0,
				ToyModels.STEEL,
				4
			)
		elif branch == ToyCatalog.Branch.A:
			kit.finish(MeshKit.Finish.BRASS)
			kit.ball(at, Vector3.ONE * (0.07 + 0.015 * float(level)), ToyModels.BRASS, 10, 6)


static func drum(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var big: bool = branch == ToyCatalog.Branch.A
	var radius: float = 0.26 + (0.03 + 0.03 * float(level) if big else 0.0)
	var high: float = 0.3 + (0.07 * float(level) if big else 0.0)
	kit.finish(MeshKit.Finish.TIN)
	kit.cylinder(
		Vector3(0.0, y + high * 0.5, 0.0),
		radius,
		high,
		ToyModels.hue(0) if big else ToyModels.hue(6),
		24
	)
	kit.finish(MeshKit.Finish.WOOD)
	for rim: float in [0.03, high]:
		kit.cylinder(Vector3(0.0, y + rim, 0.0), radius + 0.022, 0.055, Color("4a3022"), 24)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(Vector3(0.0, y + high + 0.03, 0.0), radius - 0.005, 0.014, Color("b8ab92"), 24)
	for cord: int in 14:
		var a: float = TAU * float(cord) / 14.0
		var b: float = TAU * (float(cord) + 0.5) / 14.0
		var c: float = TAU * float(cord + 1) / 14.0
		var out: float = radius + 0.012
		var low: Vector3 = Vector3(sin(b) * out, y + 0.05, cos(b) * out)
		kit.rod(
			Vector3(sin(a) * out, y + high - 0.02, cos(a) * out),
			low,
			0.008,
			0.008,
			Color("b9ab88"),
			4
		)
		kit.rod(
			low,
			Vector3(sin(c) * out, y + high - 0.02, cos(c) * out),
			0.008,
			0.008,
			Color("b9ab88"),
			4
		)
	kit.finish(MeshKit.Finish.WOOD)
	for side: float in [-1.0, 1.0]:
		var tip: Vector3 = Vector3(side * 0.05, y + high + 0.07, 0.08)
		kit.rod(Vector3(side * 0.24, y + high + 0.24, -0.1), tip, 0.014, 0.02, Color("6b4a2e"), 6)
		kit.ball(tip, Vector3.ONE * (0.05 if big else 0.032), Color("6b4a2e"), 8, 5)
	if branch == ToyCatalog.Branch.B:
		kit.finish(MeshKit.Finish.BRASS)
		kit.rod(
			Vector3(0.0, y + high, -0.14),
			Vector3(0.0, y + high + 0.32 + 0.1 * float(level), -0.14),
			0.014,
			0.012,
			ToyModels.BRASS,
			6
		)
		for plate: int in 1 + level:
			kit.turned(
				Vector3(0.0, y + high + 0.22 + 0.11 * float(plate), -0.14),
				(
					[
						Vector2(0.23 - 0.03 * float(plate), 0.0),
						Vector2(0.06, 0.03),
						Vector2(0.0, 0.06)
					]
					as Array[Vector2]
				),
				ToyModels.BRASS,
				20
			)
