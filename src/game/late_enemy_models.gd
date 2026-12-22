class_name LateEnemyModels
extends RefCounted
## Meshes of the bugs of the bathroom and the attic. Forward is +Z, the origin is on the
## floor, see EnemyModels.


## A drop of silver: one smooth body in one tone, two eyes and a forked tail. Plates, stripes and
## long feelers turned a row of them into a zip.
static func silverfish(kit: MeshKit) -> void:
	var tone: Color = GameColors.SILVERFISH
	kit.ball(Vector3(0.0, 0.1, 0.03), Vector3(0.13, 0.1, 0.16), tone, 12, 7)
	kit.ball(Vector3(0.0, 0.09, -0.12), Vector3(0.08, 0.065, 0.14), tone, 10, 6)
	kit.ball(Vector3(0.0, 0.17, 0.03), Vector3(0.06, 0.04, 0.09), tone.lightened(0.3), 8, 5)
	# Hardly darker rings: they show on the big picture and vanish in a crowd.
	for ring: int in 3:
		var wide: float = 0.118 - 0.018 * float(ring)
		var at: Vector3 = Vector3(0.0, 0.098, -0.03 - 0.06 * float(ring))
		kit.ball(at, Vector3(wide, wide * 0.84, 0.014), tone.darkened(0.16), 12, 6)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.06, 0.165, 0.14), Vector3.ONE * 0.04, Color.WHITE, 8, 5)
		kit.ball(Vector3(side * 0.064, 0.17, 0.17), Vector3.ONE * 0.02, GameColors.INK, 6, 4)
		var feeler: Basis = Basis(Vector3.UP, side * 0.7)
		kit.box(Vector3(side * 0.09, 0.09, 0.22), Vector3(0.012, 0.012, 0.1), tone, feeler)
		var bristle: Basis = Basis(Vector3.UP, side * -0.4)
		kit.box(Vector3(side * 0.035, 0.07, -0.27), Vector3(0.026, 0.026, 0.1), tone, bristle)


## A little tank: one short dome with a pale face in front of it. Seven striped plates used to tie a
## row of them into one ribbon; now two soft seams are left and every one ends in a gap.
static func woodlouse(kit: MeshKit) -> void:
	var tone: Color = GameColors.WOODLOUSE
	kit.ball(Vector3(0.0, 0.05, -0.05), Vector3(0.21, 0.23, 0.2), tone, 14, 8)
	for seam: int in 2:
		var z: float = -0.13 + 0.1 * float(seam)
		kit.ball(Vector3(0.0, 0.055, z), Vector3(0.196, 0.224, 0.016), tone.darkened(0.22), 14, 7)
	kit.ball(Vector3(0.0, 0.1, 0.15), Vector3(0.13, 0.1, 0.08), GameColors.WOODLOUSE_FACE, 12, 6)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.06, 0.17, 0.19), Vector3.ONE * 0.042, Color.WHITE, 8, 5)
		kit.ball(Vector3(side * 0.06, 0.175, 0.224), Vector3.ONE * 0.021, GameColors.INK, 6, 4)
	EnemyModels.legs(kit, 3, 0.17, 0.035, 0.1)


## The same woodlouse as a ball, it rolls about its middle.
static func rolled(kit: MeshKit) -> void:
	var tone: Color = GameColors.WOODLOUSE
	for plate: int in 9:
		var turn: Basis = Basis(Vector3.RIGHT, TAU * float(plate) / 9.0)
		kit.ball(
			Vector3(0.0, 0.24, 0.0) + turn * Vector3(0.0, 0.12, 0.0),
			Vector3(0.22, 0.13, 0.1),
			tone.lightened(0.18) if plate % 2 == 0 else tone.darkened(0.12),
			10,
			5,
			turn
		)


## Parts look like the body of the head, so the whole row reads as one animal.
static func centipede(kit: MeshKit, head: bool) -> void:
	var tone: Color = GameColors.CENTIPEDE
	kit.ball(Vector3(0.0, 0.24, 0.0), Vector3(0.34, 0.24, 0.3), tone, 14, 8)
	kit.ball(Vector3(0.0, 0.28, 0.0), Vector3(0.28, 0.23, 0.13), Color("ffb347"), 12, 7)
	EnemyModels.legs(kit, 2, 0.44, 0.1, 0.26)
	if not head:
		return
	kit.ball(Vector3(0.0, 0.34, 0.32), Vector3(0.4, 0.34, 0.34), tone.lightened(0.08), 16, 9)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.17, 0.5, 0.54), Vector3.ONE * 0.12, Color.WHITE, 12, 7)
		kit.ball(Vector3(side * 0.17, 0.5, 0.63), Vector3.ONE * 0.06, GameColors.INK, 8, 5)
		var brow: Basis = Basis(Vector3.BACK, side * 0.4)
		kit.box(Vector3(side * 0.18, 0.63, 0.58), Vector3(0.22, 0.05, 0.08), GameColors.INK, brow)
		var jaw: Basis = Basis(Vector3.UP, side * -0.5) * Basis(Vector3.RIGHT, PI * 0.5)
		kit.cylinder(Vector3(side * 0.15, 0.2, 0.68), 0.06, 0.26, GameColors.INK, 8, 0.0, jaw)
		kit.box(
			Vector3(side * 0.26, 0.72, 0.62),
			Vector3(0.035, 0.035, 0.62),
			tone.darkened(0.3),
			Basis(Vector3.UP, side * 0.5) * Basis(Vector3.RIGHT, -0.6)
		)
	crown(kit, Vector3(0.0, 0.7, 0.26), 0.15)


static func firefly(kit: MeshKit) -> void:
	kit.ball(Vector3(0.0, 0.0, -0.16), Vector3(0.12, 0.115, 0.17), GameColors.FIREFLY, 12, 7)
	kit.ball(Vector3(0.0, 0.0, -0.25), Vector3(0.085, 0.08, 0.1), Color("ffffd0"), 10, 6)
	kit.ball(Vector3(0.0, 0.03, 0.04), Vector3(0.1, 0.09, 0.12), Color("4a3550"), 10, 6)
	kit.ball(Vector3(0.0, 0.04, 0.17), Vector3(0.085, 0.08, 0.08), Color("e0604a"), 10, 6)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.05, 0.08, 0.23), Vector3.ONE * 0.034, Color.WHITE, 8, 5)
		kit.ball(Vector3(side * 0.05, 0.08, 0.258), Vector3.ONE * 0.017, GameColors.INK, 6, 4)
	kit.anim(2.0)
	for side: float in [-1.0, 1.0]:
		var wing: Basis = Basis(Vector3.UP, side * -0.4)
		kit.box(Vector3(side * 0.18, 0.12, -0.02), Vector3(0.3, 0.01, 0.13), Color("fff4d8"), wing)
	kit.anim(0.0)


## A round pale body on eight stilts. The legs stand steep and are light with dark socks: spread
## wide and black they made one tangle of the whole row.
static func longlegs(kit: MeshKit) -> void:
	var tone: Color = GameColors.LONGLEGS
	var high: float = 0.74
	kit.ball(Vector3(0.0, high, -0.03), Vector3(0.21, 0.18, 0.24), tone, 14, 8)
	kit.ball(
		Vector3(0.0, high + 0.07, -0.08),
		Vector3(0.15, 0.135, 0.17),
		GameColors.LONGLEGS_BACK,
		12,
		7
	)
	for side: float in [-1.0, 1.0]:
		var eye: Vector3 = Vector3(side * 0.08, high + 0.06, 0.18)
		kit.ball(eye, Vector3.ONE * 0.06, Color.WHITE, 8, 5)
		kit.ball(eye + Vector3(0.0, 0.0, 0.05), Vector3.ONE * 0.028, GameColors.INK, 6, 4)
		for leg: int in 4:
			var z: float = (float(leg) - 1.5) * 0.13
			kit.anim(1.0 if (leg % 2 == 0) == (side > 0.0) else -1.0)
			var hip: Vector3 = Vector3(side * 0.15, high, z * 0.8)
			var knee: Vector3 = Vector3(side * 0.31, high + 0.12, z * 1.2)
			var sock: Vector3 = Vector3(side * 0.35, 0.2, z * 1.5)
			var foot: Vector3 = Vector3(side * 0.36, 0.02, z * 1.6)
			limb(kit, hip, knee, 0.024, tone.darkened(0.2))
			limb(kit, knee, sock, 0.02, tone.darkened(0.2))
			limb(kit, sock, foot, 0.026, GameColors.LONGLEGS_BACK)
	kit.anim(0.0)


## A thin round stick from one point to another.
static func limb(kit: MeshKit, from: Vector3, to: Vector3, radius: float, tone: Color) -> void:
	var turn: Basis = Basis(Quaternion(Vector3.UP, (to - from).normalized()))
	kit.cylinder((from + to) * 0.5, radius, from.distance_to(to), tone, 6, radius, turn)


static func stag(kit: MeshKit) -> void:
	var shell: Color = GameColors.STAG
	var gloss: Color = shell.lightened(0.22)
	kit.ball(Vector3(0.0, 0.36, -0.22), Vector3(0.46, 0.36, 0.6), shell, 16, 9)
	kit.box(Vector3(0.0, 0.71, -0.26), Vector3(0.03, 0.04, 0.8), shell.darkened(0.5))
	kit.ball(Vector3(0.0, 0.36, 0.36), Vector3(0.4, 0.29, 0.24), shell.lightened(0.1), 14, 8)
	kit.ball(Vector3(0.0, 0.34, 0.6), Vector3(0.29, 0.23, 0.2), shell.darkened(0.15), 12, 7)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.2, 0.56, -0.3), Vector3(0.13, 0.1, 0.28), gloss, 10, 6)
		kit.ball(Vector3(side * 0.15, 0.47, 0.72), Vector3.ONE * 0.07, Color("ffd23e"), 10, 6)
		kit.ball(Vector3(side * 0.15, 0.48, 0.775), Vector3.ONE * 0.034, GameColors.INK, 6, 4)
		_antler(kit, side)
	EnemyModels.legs(kit, 3, 0.62, 0.15, 0.34)
	crown(kit, Vector3(0.0, 0.68, 0.34), 0.17)


## An antler out of short pieces, with two prongs.
static func _antler(kit: MeshKit, side: float) -> void:
	var horn: Color = Color("c9803c")
	for piece: int in 6:
		var t: float = float(piece) / 5.0
		var out: float = side * (0.13 + 0.26 * sin(t * PI * 0.85))
		var at: Vector3 = Vector3(out, 0.34 + t * 0.16, 0.76 + t * 0.62)
		kit.ball(at, Vector3.ONE * lerpf(0.085, 0.045, t), horn, 10, 6)
		if piece == 2 or piece == 4:
			var prong: Basis = Basis(Vector3.BACK, side * 1.4)
			var tip: Vector3 = at + Vector3(-side * 0.1, 0.03, 0.02)
			kit.cylinder(tip, 0.045, 0.2, horn.lightened(0.15), 8, 0.0, prong)


static func crown(kit: MeshKit, at: Vector3, radius: float) -> void:
	kit.cylinder(at, radius, 0.1, GameColors.GOLD, 10)
	for point: int in 5:
		var angle: float = TAU * float(point) / 5.0
		var out: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * radius * 0.88
		kit.cylinder(at + out + Vector3.UP * 0.1, 0.045, 0.14, GameColors.GOLD, 5, 0.0)
