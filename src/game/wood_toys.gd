class_name WoodToys
extends RefCounted
## Wood, paper and clay: the gliders, the box with the spring, the clay figure, the paint and the
## nested dolls. Built for ToyModels, level and branch as there.


## A launcher with gliders of balsa and tissue. Low, and never wider than its own cell: its wings
## once lay over the toys beside and behind it.
static func launcher(kit: MeshKit, y: float, level: int, branch: int) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	var wood: Color = Color("6d4c33")
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.13, y, -0.2),
			Vector3(side * 0.05, y + 0.22, 0.02),
			0.022,
			0.02,
			wood,
			6
		)
		kit.rod(
			Vector3(side * 0.13, y, 0.2), Vector3(side * 0.05, y + 0.2, 0.0), 0.022, 0.02, wood, 6
		)
	var ramp: Basis = Basis(Vector3.RIGHT, -0.42)
	kit.box(Vector3(0.0, y + 0.21, 0.02), Vector3(0.1, 0.03, 0.66), wood.lightened(0.12), ramp)
	kit.finish(MeshKit.Finish.STEEL)
	kit.cylinder(
		Vector3(0.0, y + 0.13, -0.22),
		0.05,
		0.16,
		ToyModels.STEEL,
		10,
		-1.0,
		Basis(Vector3.BACK, PI * 0.5)
	)
	var count: int = 1
	var size: float = 0.92
	var paper: Color = ToyModels.hue(3)
	if branch == ToyCatalog.Branch.A:
		count = ToyCatalog.extra(
			ToyCatalog.Toy.PLANE, ToyCatalog.variant(level, ToyCatalog.Branch.A)
		)
		size = 0.78
	elif branch == ToyCatalog.Branch.B:
		size = 0.98 + 0.05 * float(level)
		paper = ToyModels.hue(0)
	for plane: int in count:
		# One behind the other on the ramp, like cards in a hand.
		var back: float = float(plane) - float(count - 1) * 0.5
		glider(
			kit,
			Vector3(0.0, y + 0.29 + 0.055 * float(plane), 0.05 - 0.13 * back),
			size,
			ramp,
			paper,
			branch == ToyCatalog.Branch.B
		)


static func glider(
	kit: MeshKit, at: Vector3, s: float, turn: Basis, paper: Color, bomb: bool
) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(
		at + turn * Vector3(0.0, 0.0, -0.26) * s,
		at + turn * Vector3(0.0, 0.0, 0.22) * s,
		0.014 * s,
		0.026 * s,
		Color("7a5836"),
		6
	)
	kit.finish(MeshKit.Finish.CLOTH)
	for side: float in [-1.0, 1.0]:
		var lift: Basis = turn * Basis(Vector3.BACK, side * 0.16)
		for part: int in 3:
			var out: float = side * (0.06 + 0.095 * float(part))
			kit.box(
				at + lift * Vector3(out, 0.022, 0.06) * s,
				Vector3(0.09, 0.012, 0.15 - 0.022 * float(part)) * s,
				paper.darkened(0.07 * float(part % 2)),
				lift
			)
		kit.box(
			at + turn * Vector3(side * 0.06, 0.012, -0.23) * s,
			Vector3(0.11, 0.01, 0.07) * s,
			paper,
			turn
		)
	kit.box(
		at + turn * Vector3(0.0, 0.06, -0.23) * s,
		Vector3(0.012, 0.1, 0.075) * s,
		paper.darkened(0.1),
		turn
	)
	kit.finish(MeshKit.Finish.BRASS)
	kit.ball(
		at + turn * Vector3(0.0, 0.0, 0.225) * s, Vector3.ONE * 0.032 * s, ToyModels.BRASS, 8, 5
	)
	if bomb:
		kit.finish(MeshKit.Finish.STEEL)
		kit.ball(
			at + turn * Vector3(0.0, -0.07, 0.05) * s,
			Vector3(0.055, 0.055, 0.1) * s,
			Color("3a3b40"),
			10,
			6
		)


## The box with the spring: under the hood is a turned head without a face.
static func jack(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var paint: Color = ToyModels.hue(7)
	kit.finish(MeshKit.Finish.WOOD)
	kit.bevel_box(
		Vector3(0.0, y + 0.17, 0.0), Vector3(0.44, 0.34, 0.44), 0.02, paint.darkened(0.15)
	)
	kit.box(
		Vector3(0.0, y + 0.45, -0.27),
		Vector3(0.44, 0.03, 0.4),
		paint.darkened(0.3),
		Basis(Vector3.RIGHT, -1.15)
	)
	kit.finish(MeshKit.Finish.BRASS)
	for x: float in [-0.21, 0.21]:
		for z: float in [-0.21, 0.21]:
			kit.box(Vector3(x, y + 0.17, z), Vector3(0.05, 0.355, 0.05), ToyModels.BRASS)
	kit.finish(MeshKit.Finish.CLOTH)
	for side: int in 4:
		var spin: Basis = Basis(Vector3.UP, float(side) * PI * 0.5)
		kit.box(
			spin * Vector3(0.0, 0.0, 0.222) + Vector3(0.0, y + 0.17, 0.0),
			Vector3(0.19, 0.19, 0.008),
			Color("c9b78e"),
			spin * Basis(Vector3.BACK, PI * 0.25)
		)
		kit.box(
			spin * Vector3(0.0, 0.0, 0.226) + Vector3(0.0, y + 0.17, 0.0),
			Vector3(0.1, 0.1, 0.008),
			ToyModels.hue(0),
			spin * Basis(Vector3.BACK, PI * 0.25)
		)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(
		Vector3(0.22, y + 0.2, 0.0), Vector3(0.3, y + 0.2, 0.0), 0.014, 0.014, ToyModels.STEEL, 5
	)
	kit.rod(
		Vector3(0.3, y + 0.2, 0.0), Vector3(0.3, y + 0.3, 0.03), 0.014, 0.014, ToyModels.STEEL, 5
	)
	var turns: int = 3 + level
	var points: int = turns * 8
	var top: float = y + 0.34 + 0.085 * float(turns)
	for point: int in points:
		var t0: float = float(point) / float(points)
		var t1: float = float(point + 1) / float(points)
		var a0: float = t0 * TAU * float(turns)
		var a1: float = t1 * TAU * float(turns)
		kit.rod(
			Vector3(cos(a0) * 0.09, lerpf(y + 0.32, top, t0), sin(a0) * 0.09),
			Vector3(cos(a1) * 0.09, lerpf(y + 0.32, top, t1), sin(a1) * 0.09),
			0.013,
			0.013,
			ToyModels.STEEL,
			4
		)
	var at: Vector3 = Vector3(0.0, top, 0.0)
	if branch == ToyCatalog.Branch.A:
		var size: float = 1.0 + 0.16 * float(level)
		kit.finish(MeshKit.Finish.CLOTH)
		kit.ball(
			at + Vector3(0.0, 0.14, 0.04) * size,
			Vector3(0.16, 0.14, 0.17) * size,
			ToyModels.hue(0).darkened(0.1),
			14,
			8
		)
		kit.ball(
			at + Vector3(-0.14, 0.1, 0.07) * size,
			Vector3(0.06, 0.065, 0.1) * size,
			ToyModels.hue(0),
			8,
			5
		)
		kit.cylinder(at + Vector3(0.0, 0.01, 0.0), 0.1 * size, 0.09 * size, Color("3a2a22"), 12)
		return
	kit.finish(MeshKit.Finish.WOOD)
	kit.ball(at + Vector3(0.0, 0.11, 0.0), Vector3(0.11, 0.13, 0.11), Color("b39a80"), 14, 8)
	kit.finish(MeshKit.Finish.CLOTH)
	for point: int in 6:
		var a: float = TAU * float(point) / 6.0
		var collar: Vector3 = at + Vector3(cos(a) * 0.05, 0.02, sin(a) * 0.05)
		kit.rod(
			collar,
			at + Vector3(cos(a) * 0.19, -0.05, sin(a) * 0.19),
			0.055,
			0.01,
			ToyModels.hue(0) if point % 2 == 0 else Color("8a7a5a"),
			5
		)
	kit.rod(
		at + Vector3(0.0, 0.18, 0.0),
		at + Vector3(0.0, 0.34, -0.05),
		0.1,
		0.045,
		ToyModels.hue(4),
		10
	)
	kit.rod(
		at + Vector3(0.0, 0.34, -0.05),
		at + Vector3(0.0, 0.36, -0.2),
		0.045,
		0.012,
		ToyModels.hue(4),
		8
	)
	kit.finish(MeshKit.Finish.BRASS)
	kit.ball(at + Vector3(0.0, 0.35, -0.21), Vector3.ONE * 0.03, ToyModels.BRASS, 8, 5)
	if branch == ToyCatalog.Branch.B:
		for popper: int in 2 + level * 2:
			var spin: Basis = Basis(Vector3.UP, TAU * float(popper) / float(2 + level * 2))
			var root: Vector3 = Vector3(0.0, y + 0.34, 0.0) + spin * Vector3(0.0, 0.0, 0.12)
			kit.rod(root, root + spin * Vector3(0.0, 0.17, 0.16), 0.022, 0.055, ToyModels.BRASS, 8)


## A rough figure pressed from clay, with thumb prints for eyes.
static func golem(kit: MeshKit, y: float, level: int, branch: int) -> void:
	kit.finish(MeshKit.Finish.STONE)
	var clay: Color = ToyModels.hue(8)
	# A heavy back that widens to the shoulders, pressed together by hand.
	for lump: int in 6:
		var a: float = float(lump) * 1.7
		var rise: float = float(lump) / 5.0
		kit.ball(
			Vector3(cos(a) * 0.05, y + 0.12 + 0.42 * rise, sin(a) * 0.04 - 0.02 * rise),
			Vector3(0.15 + 0.09 * rise, 0.12, 0.14 + 0.03 * rise),
			clay.darkened(0.06 * float(lump % 3)),
			9,
			5
		)
	# The head sits low between the shoulders: a wedge with a brow and one cut for the eyes.
	var head: Vector3 = Vector3(0.0, y + 0.64, 0.1)
	kit.ball(head, Vector3(0.095, 0.105, 0.1), clay.lightened(0.05), 9, 6)
	kit.ball(head + Vector3(0.0, 0.035, 0.07), Vector3(0.1, 0.028, 0.045), clay, 9, 5)
	kit.box(head + Vector3(0.0, 0.0, 0.086), Vector3(0.11, 0.02, 0.03), Color("120d0b"))
	for side: float in [-1.0, 1.0]:
		var elbow: Vector3 = Vector3(side * 0.31, y + 0.38, 0.02)
		kit.rod(Vector3(side * 0.2, y + 0.54, 0.0), elbow, 0.09, 0.075, clay, 8)
		kit.rod(elbow, Vector3(side * 0.29, y + 0.2, 0.13), 0.075, 0.085, clay.darkened(0.06), 8)
		kit.ball(
			Vector3(side * 0.28, y + 0.15, 0.15),
			Vector3(0.09, 0.075, 0.1),
			clay.darkened(0.1),
			8,
			5
		)
		kit.ball(
			Vector3(side * 0.1, y + 0.05, 0.05),
			Vector3(0.09, 0.07, 0.12),
			clay.darkened(0.14),
			8,
			5
		)
	if branch == ToyCatalog.Branch.A:
		for lump: int in 5 + level * 2:
			var a: float = TAU * float(lump) / float(5 + level * 2)
			kit.ball(
				Vector3(sin(a) * 0.3, y + 0.05, cos(a) * 0.3),
				Vector3(0.09, 0.07 + 0.01 * float(level), 0.09),
				clay.darkened(0.2),
				8,
				5
			)
			kit.ball(
				Vector3(sin(a) * 0.19, y + 0.6, cos(a) * 0.11 - 0.05),
				Vector3.ONE * 0.05,
				clay.darkened(0.15),
				8,
				5
			)
	elif branch == ToyCatalog.Branch.B:
		for stick: int in 2 + level:
			var x: float = (float(stick) - 0.5 * float(1 + level)) * 0.12
			kit.finish(MeshKit.Finish.CLOTH)
			kit.rod(
				Vector3(x, y + 0.36, -0.17),
				Vector3(x * 1.3, y + 0.78, -0.2),
				0.05,
				0.05,
				ToyModels.hue(0),
				10
			)
			kit.finish(MeshKit.Finish.LAMP)
			kit.ball(Vector3(x * 1.4, y + 0.86, -0.2), Vector3.ONE * 0.022, Color("ff9a4a"), 6, 4)


static func paint(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var wide: float = 0.24 + 0.022 * float(level)
	var wet: Color = ToyModels.hue(11) if branch != ToyCatalog.Branch.B else Color("a57c2c")
	kit.finish(MeshKit.Finish.STEEL)
	kit.turned(
		Vector3(0.0, y, -0.05),
		(
			[
				Vector2(wide, 0.0),
				Vector2(wide, 0.38),
				Vector2(wide + 0.018, 0.4),
				Vector2(wide, 0.42),
				Vector2(wide - 0.02, 0.4)
			]
			as Array[Vector2]
		),
		ToyModels.STEEL,
		22
	)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(Vector3(0.0, y + 0.2, -0.05), wide + 0.004, 0.22, Color("a49a84"), 22)
	kit.box(Vector3(0.0, y + 0.2, -0.05 + wide), Vector3(0.18, 0.1, 0.016), wet.darkened(0.2))
	kit.finish(MeshKit.Finish.WAX)
	kit.cylinder(Vector3(0.0, y + 0.395, -0.05), wide - 0.02, 0.02, wet, 22)
	for drip: int in 5 + level * 2:
		var a: float = TAU * float(drip) / float(5 + level * 2) + 0.4
		var long: float = 0.1 + 0.1 * absf(sin(float(drip) * 2.3))
		var from: Vector3 = Vector3(
			cos(a) * (wide + 0.012), y + 0.41, sin(a) * (wide + 0.012) - 0.05
		)
		kit.rod(from, from - Vector3(0.0, long, 0.0), 0.034, 0.02, wet, 6)
		kit.ball(from - Vector3(0.0, long, 0.0), Vector3.ONE * 0.026, wet, 6, 4)
	kit.finish(MeshKit.Finish.WOOD)
	var hand: Vector3 = Vector3(0.05, y + 0.42, 0.0)
	var end: Vector3 = Vector3(0.12, y + 0.85, 0.2)
	kit.rod(end, hand.lerp(end, 0.35), 0.018, 0.03, Color("6b4a2e"), 8)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(hand.lerp(end, 0.35), hand.lerp(end, 0.2), 0.042, 0.048, ToyModels.STEEL, 10)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.rod(hand.lerp(end, 0.2), hand, 0.05, 0.035, Color("332620"), 8)


## A nested figure, carved and painted: a hood, a shawl with a border, no cheeks and no smile.
static func dolls(kit: MeshKit, y: float, level: int, branch: int) -> void:
	var coat: Color = ToyModels.hue(12)
	if branch == ToyCatalog.Branch.A:
		coat = ToyModels.hue(0)
	elif branch == ToyCatalog.Branch.B:
		coat = ToyModels.hue(6)
	var size: float = 1.0 if branch != ToyCatalog.Branch.A else 1.1 + 0.05 * float(level)
	doll(kit, Vector3(0.0, y, 0.0), size, coat)
	if branch == ToyCatalog.Branch.A:
		kit.finish(MeshKit.Finish.BRASS)
		for bead: int in 6 + level * 2:
			var a: float = TAU * float(bead) / float(6 + level * 2)
			var root: Vector3 = Vector3(cos(a) * 0.13, y + 0.76 * size, sin(a) * 0.13)
			kit.rod(
				root,
				root + Vector3(cos(a) * 0.03, 0.1, sin(a) * 0.03),
				0.03,
				0.004,
				ToyModels.BRASS,
				5
			)
	elif branch == ToyCatalog.Branch.B:
		var coats: Array[Color] = [ToyModels.hue(2), ToyModels.hue(0), ToyModels.hue(9)]
		for sister: int in 1 + level:
			var a: float = 0.5 + float(sister) * 1.9
			doll(
				kit,
				Vector3(sin(a) * 0.3, y, cos(a) * 0.28),
				0.46 - 0.05 * float(sister),
				coats[sister % 3]
			)


static func doll(kit: MeshKit, at: Vector3, s: float, coat: Color) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	var shape: Array[Vector2] = [
		Vector2(0.15, 0.0),
		Vector2(0.2, 0.05),
		Vector2(0.235, 0.17),
		Vector2(0.23, 0.29),
		Vector2(0.19, 0.4),
		Vector2(0.145, 0.47),
		Vector2(0.15, 0.54),
		Vector2(0.165, 0.62),
		Vector2(0.155, 0.7),
		Vector2(0.11, 0.77),
		Vector2(0.05, 0.805),
		Vector2(0.0, 0.81)
	]
	for ring: int in shape.size() - 1:
		var tone: Color = coat
		if ring == 0 or ring == 4:
			tone = Color("2a211d")
		elif ring == 3:
			tone = Color("a99b80")
		kit.turned(at, [shape[ring] * s, shape[ring + 1] * s] as Array[Vector2], tone, 20)
	# A dark hollow under the hood with a pale oval in it.
	kit.ball(
		at + Vector3(0.0, 0.62, 0.075) * s, Vector3(0.115, 0.12, 0.1) * s, Color("2a211d"), 12, 7
	)
	kit.ball(
		at + Vector3(0.0, 0.615, 0.09) * s, Vector3(0.088, 0.095, 0.095) * s, Color("b7a288"), 12, 7
	)
	for side: float in [-1.0, 1.0]:
		kit.box(
			at + Vector3(side * 0.034, 0.63, 0.182) * s,
			Vector3(0.034, 0.007, 0.008) * s,
			Color("2a1a14"),
			Basis(Vector3.UP, side * 0.3)
		)
	kit.finish(MeshKit.Finish.BRASS)
	for petal: int in 8:
		var a: float = TAU * float(petal) / 8.0
		kit.ball(
			at + Vector3(cos(a) * 0.075, 0.2 + sin(a) * 0.075, 0.222) * s,
			Vector3(0.022, 0.022, 0.012) * s,
			ToyModels.BRASS,
			6,
			4
		)
	kit.ball(
		at + Vector3(0.0, 0.2, 0.228) * s, Vector3(0.03, 0.03, 0.014) * s, ToyModels.BRASS, 8, 5
	)
