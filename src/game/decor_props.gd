class_name DecorProps
extends RefCounted
## Small things the rooms are dressed with, shared by the decor builders. Every prop stands on
## the floor at `at` and is turned by `turn` around the up axis. They stay low and off the rug,
## so they never hide a cell.

const PAPER: Color = Color("f7f0e0")
const WOOD: Color = Color("a0683e")
const INK: Color = Color("2a2238")


## A pile of books lying flat, each a little turned against the one below.
static func books(kit: MeshKit, at: Vector3, colors: Array[Color], turn: float) -> void:
	var height: float = 0.0
	for index: int in colors.size():
		var thick: float = 0.16 + 0.04 * float(index % 2)
		var spin: Basis = Basis(Vector3.UP, turn + 0.22 * sin(float(index) * 2.3))
		var size: Vector3 = Vector3(1.05 - 0.08 * float(index), thick, 0.78 - 0.04 * float(index))
		kit.box(at + Vector3(0.0, height + thick * 0.5, 0.0), size, colors[index], spin)
		# The pages show on the long side.
		kit.box(
			at + Vector3(0.0, height + thick * 0.5, 0.0) + spin * Vector3(0.03, 0.0, 0.0),
			Vector3(size.x - 0.04, thick * 0.7, size.z + 0.02),
			PAPER,
			spin
		)
		height += thick


## A pair of slippers with a pompom each.
static func slippers(kit: MeshKit, at: Vector3, color: Color, turn: float) -> void:
	for side: float in [-1.0, 1.0]:
		var spin: Basis = Basis(Vector3.UP, turn + side * 0.12)
		var foot: Vector3 = at + spin * Vector3(side * 0.32, 0.0, 0.0)
		kit.ball(foot + Vector3(0.0, 0.1, 0.0), Vector3(0.24, 0.11, 0.48), color, 12, 6, spin)
		kit.ball(
			foot + Vector3(0.0, 0.16, 0.0) + spin * Vector3(0.0, 0.0, 0.26),
			Vector3(0.2, 0.08, 0.2),
			color.darkened(0.15),
			10,
			5,
			spin
		)
		kit.ball(
			foot + Vector3(0.0, 0.26, 0.0) + spin * Vector3(0.0, 0.0, 0.34),
			Vector3.ONE * 0.1,
			Color.WHITE,
			8,
			5
		)


## A toy rocket lying on its side: body, nose, three fins and a round window.
static func rocket(kit: MeshKit, at: Vector3, color: Color, turn: float) -> void:
	var lie: Basis = Basis(Vector3.UP, turn) * Basis(Vector3.BACK, PI * 0.5)
	var center: Vector3 = at + Vector3(0.0, 0.3, 0.0)
	kit.cylinder(center, 0.28, 1.1, Color.WHITE, 14, -1.0, lie)
	kit.cylinder(center + lie * Vector3(0.0, 0.8, 0.0), 0.28, 0.5, color, 14, 0.02, lie)
	kit.cylinder(center + lie * Vector3(0.0, -0.62, 0.0), 0.2, 0.16, INK, 10, 0.26, lie)
	for fin: int in 3:
		var around: Basis = lie * Basis(Vector3.UP, TAU * float(fin) / 3.0 + 0.4)
		kit.box(center + around * Vector3(0.0, -0.4, 0.36), Vector3(0.05, 0.4, 0.26), color, around)
	kit.cylinder(
		center + lie * Vector3(0.0, 0.2, 0.0) + Vector3(0.0, 0.27, 0.0),
		0.12,
		0.04,
		Color("53d3ff"),
		12
	)


## A toy xylophone: a frame and bars in rainbow colors, a stick beside it.
static func xylophone(kit: MeshKit, at: Vector3, turn: float) -> void:
	var spin: Basis = Basis(Vector3.UP, turn)
	for side: float in [-1.0, 1.0]:
		kit.box(at + spin * Vector3(0.0, 0.12, side * 0.34), Vector3(1.6, 0.16, 0.1), WOOD, spin)
	var bars: Array[Color] = [
		Color("e5383b"),
		Color("ff8a1f"),
		Color("ffc61a"),
		Color("3dba5c"),
		Color("2f7fe6"),
		Color("9d5bd6")
	]
	for index: int in bars.size():
		var length: float = 0.95 - 0.07 * float(index)
		kit.box(
			at + spin * Vector3(-0.6 + 0.24 * float(index), 0.24, 0.0),
			Vector3(0.18, 0.06, length),
			bars[index],
			spin
		)
	var stick: Basis = spin * Basis(Vector3.UP, 0.6) * Basis(Vector3.BACK, PI * 0.5)
	kit.cylinder(at + spin * Vector3(0.2, 0.04, 0.75), 0.03, 0.8, WOOD, 6, -1.0, stick)
	kit.ball(
		at + spin * Vector3(0.2, 0.04, 0.75) + stick * Vector3(0.0, 0.42, 0.0),
		Vector3.ONE * 0.08,
		Color("e5383b"),
		8,
		5
	)


## A low round mat or a puddle of light: a flat disc just above the floor.
static func disc(kit: MeshKit, at: Vector3, radius: Vector2, color: Color) -> void:
	kit.ball(at + Vector3(0.0, 0.012, 0.0), Vector3(radius.x, 0.01, radius.y), color, 24, 3)


## A wooden spool with thread, lying or standing.
static func spool(kit: MeshKit, at: Vector3, thread: Color) -> void:
	kit.cylinder(at + Vector3(0.0, 0.04, 0.0), 0.3, 0.08, WOOD, 14)
	kit.cylinder(at + Vector3(0.0, 0.28, 0.0), 0.22, 0.4, thread, 14)
	kit.cylinder(at + Vector3(0.0, 0.52, 0.0), 0.3, 0.08, WOOD, 14)


## A small boat: hull, a cabin and a flag.
static func boat(kit: MeshKit, at: Vector3, color: Color, turn: float) -> void:
	var spin: Basis = Basis(Vector3.UP, turn)
	kit.box(at + Vector3(0.0, 0.16, 0.0), Vector3(1.2, 0.32, 0.5), color, spin)
	kit.box(at + Vector3(0.0, 0.05, 0.0), Vector3(1.0, 0.1, 0.42), color.darkened(0.3), spin)
	kit.box(at + spin * Vector3(-0.15, 0.45, 0.0), Vector3(0.45, 0.28, 0.36), Color.WHITE, spin)
	kit.cylinder(at + spin * Vector3(0.2, 0.7, 0.0), 0.03, 0.8, WOOD, 6)
	kit.box(at + spin * Vector3(0.36, 0.95, 0.0), Vector3(0.3, 0.22, 0.03), Color("ffc61a"), spin)


## A mushroom with white dots.
static func mushroom(kit: MeshKit, at: Vector3, size: float, cap: Color) -> void:
	kit.cylinder(at + Vector3(0.0, 0.2 * size, 0.0), 0.1 * size, 0.4 * size, PAPER, 8, 0.08 * size)
	kit.ball(at + Vector3(0.0, 0.42 * size, 0.0), Vector3(0.3, 0.18, 0.3) * size, cap, 12, 6)
	for dot: int in 4:
		var angle: float = TAU * float(dot) / 4.0 + 0.5
		kit.ball(
			at + Vector3(cos(angle) * 0.17 * size, 0.53 * size, sin(angle) * 0.17 * size),
			Vector3.ONE * 0.05 * size,
			Color.WHITE,
			6,
			4
		)
