class_name GardenEnemyModels
extends RefCounted
## Meshes of the bugs of the garden. Forward is +Z, the origin is on the floor, see
## EnemyModels.


## Long and flat, with a big pair of pincers at the end.
static func earwig(kit: MeshKit) -> void:
	var tone: Color = GameColors.EARWIG
	kit.ball(Vector3(0.0, 0.09, -0.08), Vector3(0.055, 0.06, 0.2), tone.darkened(0.6), 8, 5)
	for part: int in 4:
		var t: float = float(part) / 3.0
		var size: float = lerpf(0.12, 0.085, t)
		kit.ball(
			Vector3(0.0, 0.11, 0.05 - t * 0.29),
			Vector3(size, 0.085, 0.042),
			tone.lightened(0.14) if part % 2 == 0 else tone.darkened(0.25),
			10,
			6
		)
	kit.ball(Vector3(0.0, 0.14, 0.19), Vector3(0.12, 0.1, 0.1), Color("e8853c"), 12, 7)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.06, 0.19, 0.26), Vector3.ONE * 0.034, Color.WHITE, 8, 5)
		kit.ball(Vector3(side * 0.06, 0.19, 0.288), Vector3.ONE * 0.017, GameColors.INK, 6, 4)
		var feeler: Basis = Basis(Vector3.UP, side * 0.5)
		kit.box(Vector3(side * 0.1, 0.18, 0.38), Vector3(0.016, 0.016, 0.22), tone, feeler)
		# The pincers: out and in again.
		for piece: int in 5:
			var t: float = float(piece) / 4.0
			var out: float = side * (0.03 + 0.11 * sin(t * PI))
			var at: Vector3 = Vector3(out, 0.12, -0.27 - t * 0.17)
			kit.ball(at, Vector3.ONE * lerpf(0.042, 0.02, t), Color("ffb347"), 8, 5)
	EnemyModels.legs(kit, 3, 0.18, 0.06, 0.11)


## Five green cushions on stubby feet.
static func caterpillar(kit: MeshKit) -> void:
	var tone: Color = GameColors.CATERPILLAR
	for part: int in 5:
		var t: float = float(part)
		var hump: float = 0.035 * sin(t * 1.6 + 0.6)
		var at: Vector3 = Vector3(0.0, 0.17 + hump, 0.12 - t * 0.135)
		kit.ball(
			at, Vector3(0.17, 0.16, 0.115), tone if part % 2 == 0 else tone.lightened(0.22), 12, 7
		)
		kit.ball(at + Vector3(0.0, 0.14, 0.0), Vector3(0.05, 0.04, 0.05), Color("ffd23e"), 8, 4)
		for side: float in [-1.0, 1.0]:
			kit.anim(side if part % 2 == 0 else -side)
			kit.ball(
				Vector3(side * 0.12, 0.035, at.z),
				Vector3(0.045, 0.045, 0.04),
				Color("e0604a"),
				6,
				4
			)
			kit.anim(0.0)
	kit.ball(Vector3(0.0, 0.23, 0.28), Vector3(0.17, 0.165, 0.14), tone.lightened(0.1), 12, 7)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.075, 0.28, 0.39), Vector3.ONE * 0.052, Color.WHITE, 8, 5)
		kit.ball(Vector3(side * 0.075, 0.28, 0.432), Vector3.ONE * 0.026, GameColors.INK, 6, 4)
		kit.ball(Vector3(side * 0.13, 0.19, 0.37), Vector3(0.04, 0.03, 0.03), Color("ff8fa8"), 6, 4)
		var horn: Basis = Basis(Vector3.BACK, side * -0.4)
		kit.cylinder(Vector3(side * 0.09, 0.43, 0.27), 0.015, 0.16, GameColors.INK, 6, -1.0, horn)
		kit.ball(Vector3(side * 0.12, 0.52, 0.27), Vector3.ONE * 0.035, Color("e0604a"), 8, 5)


static func butterfly(kit: MeshKit) -> void:
	var tone: Color = GameColors.BUTTERFLY
	kit.ball(Vector3(0.0, 0.0, 0.0), Vector3(0.055, 0.055, 0.2), GameColors.INK, 10, 6)
	kit.ball(Vector3(0.0, 0.03, 0.2), Vector3.ONE * 0.075, Color("5a3550"), 10, 6)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.04, 0.06, 0.26), Vector3.ONE * 0.026, Color.WHITE, 6, 4)
		var feeler: Basis = Basis(Vector3.UP, side * 0.4)
		kit.box(
			Vector3(side * 0.06, 0.08, 0.35), Vector3(0.012, 0.012, 0.18), GameColors.INK, feeler
		)
	kit.anim(2.0)
	for side: float in [-1.0, 1.0]:
		var front: Basis = Basis(Vector3.UP, side * 0.35)
		var back: Basis = Basis(Vector3.UP, side * -0.4)
		kit.ball(
			Vector3(side * 0.2, 0.04, 0.1), Vector3(0.21, 0.012, 0.16), GameColors.INK, 14, 4, front
		)
		kit.ball(Vector3(side * 0.2, 0.05, 0.1), Vector3(0.17, 0.014, 0.12), tone, 14, 4, front)
		kit.ball(
			Vector3(side * 0.16, 0.035, -0.13),
			Vector3(0.15, 0.012, 0.13),
			GameColors.INK,
			12,
			4,
			back
		)
		kit.ball(
			Vector3(side * 0.16, 0.045, -0.13),
			Vector3(0.11, 0.014, 0.095),
			Color("ffd23e"),
			12,
			4,
			back
		)
		kit.ball(Vector3(side * 0.27, 0.06, 0.12), Vector3(0.045, 0.014, 0.045), Color.WHITE, 8, 4)
	kit.anim(0.0)


## The boss rolls his ball in front of him.
static func dung_beetle(kit: MeshKit) -> void:
	var shell: Color = GameColors.DUNG_BEETLE
	kit.ball(Vector3(0.0, 0.4, -0.34), Vector3(0.48, 0.4, 0.52), shell, 16, 9)
	kit.box(Vector3(0.0, 0.79, -0.36), Vector3(0.03, 0.04, 0.66), shell.darkened(0.5))
	for side: float in [-1.0, 1.0]:
		kit.ball(
			Vector3(side * 0.22, 0.62, -0.42),
			Vector3(0.14, 0.12, 0.26),
			shell.lightened(0.3),
			10,
			6
		)
	kit.ball(Vector3(0.0, 0.42, 0.14), Vector3(0.42, 0.33, 0.24), shell.lightened(0.12), 14, 8)
	kit.ball(Vector3(0.0, 0.46, 0.36), Vector3(0.3, 0.24, 0.2), shell.darkened(0.1), 12, 7)
	# The shovel on the head has teeth.
	for tooth: int in 5:
		var x: float = (float(tooth) - 2.0) * 0.12
		kit.cylinder(Vector3(x, 0.66, 0.46 - absf(x) * 0.3), 0.06, 0.2, Color("ffb347"), 6, 0.0)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.16, 0.56, 0.5), Vector3.ONE * 0.1, Color.WHITE, 10, 6)
		kit.ball(Vector3(side * 0.16, 0.56, 0.575), Vector3.ONE * 0.05, GameColors.INK, 8, 5)
		var brow: Basis = Basis(Vector3.BACK, side * 0.4)
		kit.box(Vector3(side * 0.17, 0.68, 0.52), Vector3(0.2, 0.045, 0.08), GameColors.INK, brow)
		# Arms on the ball.
		LateEnemyModels.limb(
			kit,
			Vector3(side * 0.3, 0.4, 0.2),
			Vector3(side * 0.36, 0.62, 0.74),
			0.06,
			GameColors.INK
		)
	kit.ball(Vector3(0.0, 0.46, 0.98), Vector3.ONE * 0.46, Color("9a6a3c"), 16, 10)
	for clod: int in 9:
		var angle: float = TAU * float(clod) / 9.0
		var out: Vector3 = Vector3(
			cos(angle) * 0.4, 0.46 + 0.22 * sin(angle * 2.0), sin(angle) * 0.4
		)
		kit.ball(
			out + Vector3(0.0, 0.0, 0.98),
			Vector3.ONE * 0.13,
			Color("7d5230").lightened(0.06 * float(clod % 3)),
			8,
			5
		)
	EnemyModels.legs(kit, 3, 0.64, 0.16, 0.3)
	LateEnemyModels.crown(kit, Vector3(0.0, 0.82, 0.06), 0.19)
