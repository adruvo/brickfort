class_name GardenToyModels
extends RefCounted
## Meshes of the paint pot, the nesting doll and the hungry frog. See ToyModels for the rules.

const TIN: Color = Color("e9e4da")
const PINK: Color = Color("ff3f9a")
const RED: Color = Color("d9342b")
const CREAM: Color = Color("fff0d8")
const FROG: Color = Color("6cc644")
const BELLY: Color = Color("f4f2b8")
const DRIPS: Array[Color] = [Color("ff3f9a"), Color("35b6ff"), Color("ffc61a"), Color("4ccf6b")]


## A tin of paint with drips and a brush that points at the bugs.
static func paint(kit: MeshKit, level: int, branch: int) -> void:
	var y: float = 0.1 + float(level) * 0.03
	var wide: float = 0.26 + 0.025 * float(level)
	var gold: bool = branch == ToyCatalog.Branch.B
	var wet: Color = GameColors.GOLD if gold else PINK
	kit.cylinder(Vector3(0.0, y + 0.22, -0.06), wide, 0.44, TIN, 18)
	kit.cylinder(Vector3(0.0, y + 0.24, -0.06), wide + 0.008, 0.2, wet, 18)
	kit.cylinder(Vector3(0.0, y + 0.45, -0.06), wide + 0.03, 0.05, Color("b9b4c4"), 18)
	kit.cylinder(Vector3(0.0, y + 0.465, -0.06), wide - 0.02, 0.05, wet, 18)
	var drips: int = 4 + level * 2
	for drip: int in drips:
		var angle: float = TAU * float(drip) / float(drips)
		var long: float = 0.1 + 0.07 * absf(sin(float(drip) * 2.3))
		var tone: Color = wet
		if branch == ToyCatalog.Branch.A:
			tone = DRIPS[drip % 4]
		kit.ball(
			Vector3(
				cos(angle) * (wide + 0.015), y + 0.42 - long, sin(angle) * (wide + 0.015) - 0.06
			),
			Vector3(0.05, long, 0.035),
			tone,
			8,
			5
		)
	# The brush leans over the rim toward the bugs.
	var lean: Basis = Basis(Vector3.RIGHT, 0.75)
	var thick: float = 1.0 + 0.35 * float(level) * float(branch == ToyCatalog.Branch.A)
	var from: Vector3 = Vector3(0.0, y + 0.62, 0.1)
	kit.cylinder(from, 0.035, 0.4, GameColors.WOOD, 8, -1.0, lean)
	kit.box(from + lean * Vector3(0.0, 0.22, 0.0), Vector3(0.17 * thick, 0.1, 0.08), TIN, lean)
	kit.box(from + lean * Vector3(0.0, 0.34, 0.0), Vector3(0.17 * thick, 0.16, 0.07), wet, lean)
	if gold:
		for coin: int in 1 + level * 2:
			var angle: float = 2.4 + float(coin) * 1.1
			kit.cylinder(
				Vector3(cos(angle) * 0.3, y + 0.05 + 0.03 * float(coin % 2), sin(angle) * 0.3),
				0.08,
				0.04,
				GameColors.GOLD,
				12
			)


## A painted wooden doll. In branch B small sisters stand around her.
static func doll(kit: MeshKit, level: int, branch: int) -> void:
	var y: float = 0.1 + float(level) * 0.03
	var coat: Color = GameColors.TOYS[ToyCatalog.Toy.DOLL]
	if branch == ToyCatalog.Branch.A:
		coat = RED
	elif branch == ToyCatalog.Branch.B:
		coat = Color("2f9fd0")
	var size: float = 1.0 if branch != ToyCatalog.Branch.A else 1.08 + 0.05 * float(level)
	var middle: Vector3 = Vector3(0.0, y, 0.0)
	_one_doll(kit, middle, size, coat)
	if branch == ToyCatalog.Branch.A:
		# A golden crown of beads: the biggest of them all.
		for bead: int in 5 + level * 2:
			var angle: float = TAU * float(bead) / float(5 + level * 2)
			var at: Vector3 = Vector3(cos(angle) * 0.14, y + 0.83 * size, sin(angle) * 0.14)
			kit.ball(at, Vector3.ONE * 0.045, GameColors.GOLD, 8, 5)
	elif branch == ToyCatalog.Branch.B:
		for sister: int in 1 + level:
			var angle: float = 0.5 + float(sister) * 1.9
			var at: Vector3 = Vector3(sin(angle) * 0.31, y - 0.02, cos(angle) * 0.28)
			_one_doll(kit, at, 0.46 - 0.05 * float(sister), DRIPS[(sister + 2) % 4])


static func _one_doll(kit: MeshKit, at: Vector3, s: float, coat: Color) -> void:
	kit.cylinder(at + Vector3(0.0, 0.03, 0.0) * s, 0.19 * s, 0.06 * s, coat.darkened(0.3), 16)
	kit.ball(at + Vector3(0.0, 0.27, 0.0) * s, Vector3(0.255, 0.27, 0.245) * s, coat, 16, 9)
	kit.ball(at + Vector3(0.0, 0.6, 0.0) * s, Vector3(0.19, 0.205, 0.185) * s, coat, 14, 8)
	kit.ball(
		at + Vector3(0.0, 0.6, 0.06) * s, Vector3(0.14, 0.15, 0.14) * s, GameColors.SKIN, 12, 7
	)
	kit.ball(
		at + Vector3(0.0, 0.69, 0.07) * s, Vector3(0.12, 0.07, 0.115) * s, Color("5b3a1e"), 10, 5
	)
	for side: float in [-1.0, 1.0]:
		kit.ball(
			at + Vector3(side * 0.055, 0.61, 0.185) * s,
			Vector3.ONE * 0.024 * s,
			GameColors.INK,
			6,
			4
		)
		kit.ball(
			at + Vector3(side * 0.085, 0.565, 0.165) * s,
			Vector3(0.028, 0.02, 0.016) * s,
			Color("ff8a8a"),
			6,
			4
		)
	kit.ball(
		at + Vector3(0.0, 0.54, 0.19) * s, Vector3(0.028, 0.014, 0.014) * s, Color("c22a3a"), 6, 4
	)
	# The apron with a flower.
	kit.ball(at + Vector3(0.0, 0.25, 0.1) * s, Vector3(0.17, 0.19, 0.16) * s, CREAM, 12, 7)
	for petal: int in 5:
		var angle: float = TAU * float(petal) / 5.0
		kit.ball(
			at + Vector3(cos(angle) * 0.06, 0.26 + sin(angle) * 0.06, 0.255) * s,
			Vector3.ONE * 0.035 * s,
			RED,
			6,
			4
		)
	kit.ball(at + Vector3(0.0, 0.26, 0.27) * s, Vector3.ONE * 0.03 * s, GameColors.GOLD, 6, 4)


## A tin frog that is all mouth.
static func frog(kit: MeshKit, level: int, branch: int) -> void:
	var y: float = 0.1 + float(level) * 0.03
	var fat: float = 1.0
	if branch == ToyCatalog.Branch.A:
		fat = 1.1 + 0.07 * float(level)
	kit.ball(Vector3(0.0, y + 0.2, -0.04), Vector3(0.29 * fat, 0.22, 0.27), FROG, 14, 8)
	kit.ball(Vector3(0.0, y + 0.17, 0.06), Vector3(0.22 * fat, 0.18, 0.21), BELLY, 12, 7)
	kit.ball(Vector3(0.0, y + 0.43, 0.05), Vector3(0.28, 0.14, 0.23), FROG.lightened(0.08), 14, 7)
	kit.ball(Vector3(0.0, y + 0.395, 0.09), Vector3(0.25, 0.035, 0.22), Color("7a1f3a"), 14, 5)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.16, y + 0.56, 0.02), Vector3.ONE * 0.12, FROG, 10, 6)
		kit.ball(Vector3(side * 0.165, y + 0.58, 0.08), Vector3.ONE * 0.085, Color.WHITE, 10, 6)
		kit.ball(Vector3(side * 0.165, y + 0.58, 0.145), Vector3.ONE * 0.042, GameColors.INK, 8, 5)
		kit.ball(
			Vector3(side * 0.27 * fat, y + 0.12, -0.1),
			Vector3(0.09, 0.13, 0.17),
			FROG.darkened(0.12),
			8,
			5
		)
		for toe: float in [-0.07, 0.0, 0.07]:
			kit.ball(
				Vector3(side * 0.24 + toe, y + 0.02, 0.22),
				Vector3(0.035, 0.025, 0.07),
				FROG.darkened(0.2),
				6,
				4
			)
	if branch == ToyCatalog.Branch.A:
		# The glutton ties on a napkin and holds a fork.
		kit.box(
			Vector3(0.0, y + 0.22, 0.27),
			Vector3(0.24, 0.24, 0.03),
			Color.WHITE,
			Basis(Vector3.BACK, PI * 0.25)
		)
		for spot: int in level:
			var at: Vector3 = Vector3(-0.04 + 0.08 * float(spot), y + 0.2, 0.29)
			kit.ball(at, Vector3(0.03, 0.03, 0.01), RED, 6, 4)
		kit.box(Vector3(0.36, y + 0.32, 0.1), Vector3(0.035, 0.46, 0.035), TIN)
		for prong: float in [-0.05, 0.0, 0.05]:
			kit.box(Vector3(0.36 + prong, y + 0.62, 0.1), Vector3(0.022, 0.16, 0.03), TIN)
	elif branch == ToyCatalog.Branch.B:
		# Tongues as long as party blowers.
		for tongue: int in level:
			var turn: Basis = Basis(Vector3.UP, (float(tongue) - float(level - 1) * 0.5) * 0.7)
			kit.box(
				Vector3(0.0, y + 0.4, 0.1) + turn * Vector3(0.0, 0.0, 0.28),
				Vector3(0.09, 0.03, 0.36),
				PINK,
				turn
			)
			kit.ball(
				Vector3(0.0, y + 0.42, 0.1) + turn * Vector3(0.0, 0.0, 0.48),
				Vector3.ONE * 0.07,
				PINK.lightened(0.2),
				8,
				5
			)
