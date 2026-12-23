class_name FloorFinds
extends RefCounted
## Small old things that lie around the rug and are worth a second look. at is the middle of the
## foot, turn the way they lie.

const BRASS: Color = Color("a8853f")
const STEEL: Color = Color("8d9094")


## An alarm clock with two bells that stopped at ten to three.
static func clock(kit: MeshKit, at: Vector3, s: float, turn: float) -> void:
	var spin: Basis = Basis(Vector3.UP, turn)
	var face: Basis = spin * ToyModels.FORWARD
	var middle: Vector3 = at + Vector3(0.0, 0.62, 0.0) * s
	kit.finish(MeshKit.Finish.TIN)
	kit.cylinder(middle, 0.52 * s, 0.34 * s, Color("3d5148"), 26, -1.0, face)
	kit.finish(MeshKit.Finish.BRASS)
	kit.cylinder(
		middle + spin * Vector3(0.0, 0.0, 0.17) * s, 0.54 * s, 0.06 * s, BRASS, 26, -1.0, face
	)
	for side: float in [-1.0, 1.0]:
		var bell: Vector3 = middle + spin * Vector3(side * 0.27, 0.5, 0.0) * s
		var lean: Basis = spin * Basis(Vector3.BACK, -side * 0.45)
		kit.ball(bell, Vector3(0.21, 0.15, 0.21) * s, BRASS, 14, 6, lean)
		var foot: Vector3 = spin * Vector3(side * 0.3, -0.42, 0.0) * s
		kit.rod(middle + foot, middle + foot * 1.42, 0.05 * s, 0.035 * s, BRASS, 7)
	kit.rod(
		middle + Vector3(0.0, 0.5, 0.0) * s,
		middle + Vector3(0.0, 0.76, 0.0) * s,
		0.03 * s,
		0.05 * s,
		BRASS,
		6
	)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(
		middle + spin * Vector3(0.0, 0.0, 0.19) * s,
		0.45 * s,
		0.04 * s,
		Color("c9bf9f"),
		26,
		-1.0,
		face
	)
	for hour: int in 12:
		var a: float = TAU * float(hour) / 12.0
		var mark: Vector3 = middle + spin * Vector3(sin(a) * 0.38, cos(a) * 0.38, 0.215) * s
		kit.box(mark, Vector3(0.03, 0.08, 0.01) * s, ToyModels.INK, spin * Basis(Vector3.BACK, -a))
	for hand: Vector2 in [Vector2(-1.08, 0.2), Vector2(-1.62, 0.3)]:
		var way: Vector3 = spin * Vector3(sin(hand.x), cos(hand.x), 0.0)
		var root: Vector3 = middle + spin * Vector3(0.0, 0.0, 0.23) * s
		kit.rod(root, root + way * hand.y * s, 0.022 * s, 0.012 * s, ToyModels.INK, 5)


## A dented torch that was left on: its cone of light is painted by the small light of the room.
static func torch(kit: MeshKit, at: Vector3, s: float, turn: float) -> void:
	var way: Vector3 = Basis(Vector3.UP, turn) * Vector3.BACK
	var lie: Vector3 = at + Vector3(0.0, 0.2, 0.0) * s
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(lie - way * 0.75 * s, lie + way * 0.5 * s, 0.16 * s, 0.16 * s, STEEL, 14)
	for band: float in [-0.7, -0.62, 0.3, 0.38]:
		kit.rod(
			lie + way * band * s, lie + way * (band + 0.04) * s, 0.178 * s, 0.178 * s, STEEL, 14
		)
	kit.rod(lie + way * 0.5 * s, lie + way * 0.8 * s, 0.16 * s, 0.28 * s, STEEL, 16)
	kit.finish(MeshKit.Finish.TIN)
	kit.box(
		lie + Vector3(0.0, 0.17, 0.0) * s,
		Vector3(0.09, 0.05, 0.2) * s,
		Color("6b2a26"),
		Basis(Vector3.UP, turn)
	)
	kit.finish(MeshKit.Finish.LAMP)
	kit.rod(lie + way * 0.79 * s, lie + way * 0.81 * s, 0.24 * s, 0.24 * s, Color("ffd9a0"), 16)


## Dominoes, some still standing in a row.
static func dominoes(kit: MeshKit, at: Vector3, step: Vector3, count: int) -> void:
	var turn: float = atan2(step.x, step.z)
	for tile: int in count:
		var fallen: float = 1.25 if tile > count - 3 else 0.0
		var lean: Basis = Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, fallen)
		var middle: Vector3 = at + step * float(tile) + lean * Vector3(0.0, 0.34, 0.0)
		kit.finish(MeshKit.Finish.PLASTIC)
		kit.box(middle, Vector3(0.34, 0.68, 0.11), Color("26221f"), lean)
		kit.finish(MeshKit.Finish.WAX)
		kit.box(
			middle + lean * Vector3(0.0, 0.0, 0.058),
			Vector3(0.28, 0.02, 0.01),
			Color("bcb08c"),
			lean
		)
		for pip: int in 2 + tile % 4:
			var side: float = -1.0 if pip % 2 == 0 else 1.0
			var spot: Vector3 = Vector3(side * 0.08, 0.2 - 0.12 * float(pip), 0.058)
			kit.box(middle + lean * spot, Vector3(0.05, 0.05, 0.01), Color("bcb08c"), lean)


## A pawn or a king of a wooden set.
static func chessman(kit: MeshKit, at: Vector3, s: float, king: bool, wood: Color) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	var high: float = 1.5 if king else 0.95
	var shape: Array[Vector2] = [
		Vector2(0.3, 0.0) * s,
		Vector2(0.3, 0.09) * s,
		Vector2(0.24, 0.14) * s,
		Vector2(0.13, 0.3) * s,
		Vector2(0.1, high * 0.66) * s,
		Vector2(0.2, high * 0.7) * s,
		Vector2(0.1, high * 0.76) * s,
	]
	kit.turned(at, shape, wood, 16)
	if not king:
		kit.ball(at + Vector3(0.0, high * 0.86, 0.0) * s, Vector3.ONE * 0.17 * s, wood, 12, 8)
		return
	var head: Array[Vector2] = [
		Vector2(0.1, 0.0) * s,
		Vector2(0.18, 0.24) * s,
		Vector2(0.2, 0.28) * s,
		Vector2(0.0, 0.36) * s
	]
	kit.turned(at + Vector3(0.0, high * 0.74, 0.0) * s, head, wood, 14)
	var top: Vector3 = at + Vector3(0.0, high, 0.0) * s
	kit.box(top + Vector3(0.0, 0.06, 0.0) * s, Vector3(0.05, 0.22, 0.05) * s, wood)
	kit.box(top + Vector3(0.0, 0.08, 0.0) * s, Vector3(0.15, 0.05, 0.05) * s, wood)


## Two old keys on a ring.
static func keys(kit: MeshKit, at: Vector3, s: float) -> void:
	kit.finish(MeshKit.Finish.BRASS)
	for piece: int in 14:
		var a: float = TAU * float(piece) / 14.0
		var b: float = TAU * float(piece + 1) / 14.0
		var from: Vector3 = at + Vector3(cos(a) * 0.28, 0.05, sin(a) * 0.28) * s
		var to: Vector3 = at + Vector3(cos(b) * 0.28, 0.05, sin(b) * 0.28) * s
		kit.rod(from, to, 0.03 * s, 0.03 * s, BRASS, 5)
	for key: int in 2:
		var way: Vector3 = Vector3.RIGHT.rotated(Vector3.UP, 0.5 + 0.8 * float(key))
		var bow: Vector3 = at + way * 0.42 * s + Vector3(0.0, 0.06, 0.0) * s
		kit.cylinder(bow, 0.17 * s, 0.06 * s, BRASS, 12)
		kit.rod(bow, bow + way * 0.95 * s, 0.045 * s, 0.04 * s, BRASS, 6)
		var side: Vector3 = way.cross(Vector3.UP)
		for tooth: float in [0.72, 0.88]:
			var root: Vector3 = bow + way * tooth * s
			kit.rod(root, root + side * 0.18 * s, 0.035 * s, 0.035 * s, BRASS, 5)


## A spool of thread that rolled away.
static func spool(kit: MeshKit, at: Vector3, s: float, thread: Color, turn: float) -> void:
	var way: Vector3 = Vector3.RIGHT.rotated(Vector3.UP, turn)
	var middle: Vector3 = at + Vector3(0.0, 0.3, 0.0) * s
	kit.finish(MeshKit.Finish.WOOD)
	for side: float in [-1.0, 1.0]:
		var end: Vector3 = middle + way * side * 0.34 * s
		kit.rod(end, end + way * side * 0.1 * s, 0.3 * s, 0.27 * s, Color("8a6844"), 16)
	kit.finish(MeshKit.Finish.CLOTH)
	for wind: int in 7:
		var from: Vector3 = middle + way * (-0.32 + 0.092 * float(wind)) * s
		kit.rod(from, from + way * 0.085 * s, 0.2 * s, 0.215 * s, thread, 14)
	var last: Vector3 = middle + Vector3(0.0, -0.2, 0.0) * s
	for piece: int in 9:
		var t: float = float(piece + 1) * 0.22
		var next: Vector3 = at + Vector3(sin(t * 3.0) * 0.4, 0.02, t) * s
		kit.rod(last, next, 0.016 * s, 0.016 * s, thread, 4)
		last = next


## A leather shoe, as long as a boat for an ant. It looks to +z.
static func shoe(kit: MeshKit, at: Vector3, s: float, turn: float, leather: Color) -> void:
	var spin: Basis = Basis(Vector3.UP, turn)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(
		at + spin * Vector3(0.0, 0.1, -0.85) * s, Vector3(0.75, 0.2, 0.7) * s, Color("231a14"), spin
	)
	kit.box(
		at + spin * Vector3(0.0, 0.14, 0.35) * s,
		Vector3(0.86, 0.09, 1.8) * s,
		Color("231a14"),
		spin
	)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(
		at + spin * Vector3(0.0, 0.32, 0.72) * s, Vector3(0.43, 0.32, 0.6) * s, leather, 18, 9, spin
	)
	kit.ball(
		at + spin * Vector3(0.0, 0.46, 0.0) * s, Vector3(0.38, 0.4, 0.75) * s, leather, 18, 9, spin
	)
	kit.ball(
		at + spin * Vector3(0.0, 0.5, -0.8) * s,
		Vector3(0.37, 0.5, 0.4) * s,
		leather.darkened(0.12),
		16,
		9,
		spin
	)
	kit.ball(
		at + spin * Vector3(0.0, 0.86, -0.68) * s,
		Vector3(0.28, 0.16, 0.44) * s,
		Color("0d0a08"),
		14,
		6,
		spin
	)
	kit.finish(MeshKit.Finish.WAX)
	for lace: int in 4:
		var row: Vector3 = Vector3(0.0, 0.83 - 0.055 * float(lace), -0.12 + 0.2 * float(lace)) * s
		var half: Vector3 = Vector3(0.19, -0.03, 0.05 if lace % 2 == 0 else -0.05) * s
		kit.rod(
			at + spin * (row - half * Vector3(1, -1, 1)),
			at + spin * (row + half),
			0.028 * s,
			0.028 * s,
			Color("b8a988"),
			5
		)


## Coins of a country that is no more.
static func coins(kit: MeshKit, at: Vector3, count: int) -> void:
	for coin: int in count:
		var a: float = float(coin) * 2.4
		var spot: Vector3 = at + Vector3(cos(a), 0.0, sin(a)) * 0.24 * sqrt(float(coin))
		var tone: Color = Color("9a6b3c") if coin % 3 == 0 else BRASS
		kit.finish(MeshKit.Finish.BRASS)
		kit.cylinder(
			spot + Vector3(0.0, 0.025 + 0.02 * float(coin % 2), 0.0), 0.24, 0.045, tone, 18
		)
		kit.cylinder(
			spot + Vector3(0.0, 0.05 + 0.02 * float(coin % 2), 0.0),
			0.17,
			0.012,
			tone.lightened(0.12),
			12
		)


## Playing cards that slid out of the pack.
static func cards(kit: MeshKit, at: Vector3, turn: float) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	for card: int in 5:
		var spin: Basis = Basis(Vector3.UP, turn + 0.34 * float(card))
		var spot: Vector3 = (
			at + spin * Vector3(0.0, 0.0, 0.55) + Vector3(0.0, 0.014 * float(card + 1), 0.0)
		)
		kit.box(spot, Vector3(0.8, 0.012, 1.2), Color("bdb391"), spin)
		var ink: Color = Color("6d1f1a") if card % 2 == 0 else ToyModels.INK
		var up: Vector3 = Vector3(0.0, 0.008, 0.0)
		kit.box(spot + up, Vector3(0.2, 0.004, 0.2), ink, spin * Basis(Vector3.UP, PI * 0.25))
		for corner: float in [-1.0, 1.0]:
			kit.box(
				spot + up + spin * Vector3(corner * 0.29, 0.0, corner * 0.46),
				Vector3(0.09, 0.004, 0.13),
				ink,
				spin
			)


## A pencil with bite marks.
static func pencil(kit: MeshKit, from: Vector3, to: Vector3, paint: Color) -> void:
	kit.finish(MeshKit.Finish.TIN)
	kit.rod(from.lerp(to, 0.12), from.lerp(to, 0.86), 0.075, 0.075, paint, 6)
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(from.lerp(to, 0.05), from.lerp(to, 0.13), 0.082, 0.082, BRASS, 8)
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(from.lerp(to, 0.86), from.lerp(to, 0.98), 0.075, 0.018, Color("b58f5e"), 6)
	kit.finish(MeshKit.Finish.STONE)
	kit.rod(from.lerp(to, 0.97), to, 0.022, 0.004, Color("1b1b1d"), 5)
	kit.finish(MeshKit.Finish.WAX)
	kit.rod(from, from.lerp(to, 0.06), 0.07, 0.075, Color("7d4a40"), 8)


## A spider's web in a corner: threads from the corner, and rounds between them.
static func web(kit: MeshKit, corner: Vector3, one: Vector3, two: Vector3) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	var tone: Color = Color("9aa0a8")
	var spokes: int = 6
	for spoke: int in spokes:
		var t: float = float(spoke) / float(spokes - 1)
		var way: Vector3 = one.lerp(two, t) * (1.0 - 0.18 * sin(t * PI))
		kit.rod(corner, corner + way, 0.012, 0.012, tone, 3)
		if spoke == spokes - 1:
			break
		var after: float = float(spoke + 1) / float(spokes - 1)
		var next: Vector3 = one.lerp(two, after) * (1.0 - 0.18 * sin(after * PI))
		for round_index: int in 5:
			var out: float = 0.25 + 0.16 * float(round_index)
			kit.rod(corner + way * out, corner + next * (out - 0.02), 0.008, 0.008, tone, 3)
