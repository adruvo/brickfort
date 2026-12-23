class_name RoomProps
extends RefCounted
## Household things that stand around in the rooms, all turned, bent from rods or boxed. at is
## always the middle of the foot.


static func bottle(kit: MeshKit, at: Vector3, s: float, glass: Color, label: Color) -> void:
	kit.finish(MeshKit.Finish.WAX)
	kit.turned(
		at,
		(
			[
				Vector2(0.34, 0.0) * s,
				Vector2(0.36, 0.05) * s,
				Vector2(0.36, 1.05) * s,
				Vector2(0.28, 1.25) * s,
				Vector2(0.12, 1.42) * s,
				Vector2(0.11, 1.8) * s,
				Vector2(0.14, 1.82) * s,
				Vector2(0.14, 1.92) * s,
				Vector2(0.0, 1.92) * s
			]
			as Array[Vector2]
		),
		glass,
		18
	)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(at + Vector3(0.0, 0.6, 0.0) * s, 0.37 * s, 0.5 * s, label, 18)
	kit.finish(MeshKit.Finish.WOOD)
	kit.cylinder(at + Vector3(0.0, 1.97, 0.0) * s, 0.09 * s, 0.16 * s, Color("8a6844"), 10)


static func candle(kit: MeshKit, at: Vector3, high: float, wide: float) -> void:
	kit.finish(MeshKit.Finish.BRASS)
	kit.turned(
		at,
		(
			[
				Vector2(wide * 2.4, 0.0),
				Vector2(wide * 2.6, 0.06),
				Vector2(wide * 1.5, 0.05),
				Vector2(wide * 1.3, 0.16)
			]
			as Array[Vector2]
		),
		Color("a5803c"),
		18
	)
	kit.finish(MeshKit.Finish.WAX)
	var wax: Color = Color("cfbd96")
	kit.turned(
		at + Vector3(0.0, 0.05, 0.0),
		(
			[
				Vector2(wide * 1.05, 0.0),
				Vector2(wide, high * 0.5),
				Vector2(wide * 0.96, high),
				Vector2(wide * 0.6, high - 0.05),
				Vector2(0.0, high - 0.06)
			]
			as Array[Vector2]
		),
		wax,
		14
	)
	for drip: int in 6:
		var a: float = float(drip) * 1.3 + high
		var long: float = high * (0.25 + 0.13 * float((drip * 3) % 5))
		var from: Vector3 = at + Vector3(cos(a) * wide * 0.97, high + 0.03, sin(a) * wide * 0.97)
		kit.rod(from, from - Vector3(0.0, long, 0.0), wide * 0.2, wide * 0.15, wax, 6)
		kit.ball(from - Vector3(0.0, long, 0.0), Vector3.ONE * wide * 0.21, wax, 6, 4)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.rod(
		at + Vector3(0.0, high - 0.02, 0.0),
		at + Vector3(0.01, high + 0.13, 0.0),
		0.014,
		0.012,
		Color("120c08"),
		4
	)
	kit.finish(MeshKit.Finish.LAMP)
	kit.turned(
		at + Vector3(0.0, high + 0.09, 0.0),
		(
			[
				Vector2(0.0, 0.0),
				Vector2(0.055, 0.07),
				Vector2(0.05, 0.15),
				Vector2(0.022, 0.29),
				Vector2(0.0, 0.4)
			]
			as Array[Vector2]
		),
		Color("ffc070"),
		9
	)


static func mug(
	kit: MeshKit, at: Vector3, s: float, color: Color, inside: Color, turn: float = 0.0
) -> void:
	kit.finish(MeshKit.Finish.TIN)
	kit.turned(
		at,
		(
			[
				Vector2(0.42, 0.0) * s,
				Vector2(0.46, 0.05) * s,
				Vector2(0.46, 0.95) * s,
				Vector2(0.48, 1.0) * s,
				Vector2(0.43, 1.0) * s,
				Vector2(0.42, 0.7) * s
			]
			as Array[Vector2]
		),
		color,
		20
	)
	kit.finish(MeshKit.Finish.WAX)
	kit.cylinder(at + Vector3(0.0, 0.8, 0.0) * s, 0.42 * s, 0.02, inside, 20)
	kit.finish(MeshKit.Finish.TIN)
	var spin: Basis = Basis(Vector3.UP, turn)
	for piece: int in 8:
		var a: float = lerpf(-1.4, 1.4, float(piece) / 8.0)
		var b: float = lerpf(-1.4, 1.4, float(piece + 1) / 8.0)
		var middle: Vector3 = at + spin * Vector3(0.44, 0.5, 0.0) * s
		kit.rod(
			middle + spin * Vector3(cos(a) * 0.3, sin(a) * 0.3, 0.0) * s,
			middle + spin * Vector3(cos(b) * 0.3, sin(b) * 0.3, 0.0) * s,
			0.06 * s,
			0.06 * s,
			color,
			6
		)


## A closed book that lies: leather, pages, raised bands on its back.
static func tome(kit: MeshKit, at: Vector3, size: Vector3, turn: float, color: Color) -> void:
	var spin: Basis = Basis(Vector3.UP, turn)
	kit.finish(MeshKit.Finish.CLOTH)
	for cover: float in [0.06, 0.94]:
		kit.box(
			at + Vector3(0.0, size.y * cover, 0.0),
			Vector3(size.x, size.y * 0.12, size.z),
			color,
			spin
		)
	kit.box(
		at + spin * Vector3(-size.x * 0.03, 0.0, 0.0) + Vector3(0.0, size.y * 0.5, 0.0),
		Vector3(size.x * 0.92, size.y * 0.78, size.z * 0.94),
		Color("b5a17a"),
		spin
	)
	kit.box(
		at + spin * Vector3(size.x * 0.49, 0.0, 0.0) + Vector3(0.0, size.y * 0.5, 0.0),
		Vector3(size.x * 0.05, size.y, size.z),
		color.darkened(0.12),
		spin
	)
	kit.finish(MeshKit.Finish.BRASS)
	for band: float in [-0.32, 0.32]:
		kit.box(
			at + spin * Vector3(size.x * 0.5, 0.0, size.z * band) + Vector3(0.0, size.y * 0.5, 0.0),
			Vector3(size.x * 0.05, size.y * 1.03, size.z * 0.05),
			Color("a5803c"),
			spin
		)


static func die(
	kit: MeshKit, at: Vector3, s: float, turn: Basis, color: Color, pips: Color
) -> void:
	kit.finish(MeshKit.Finish.WAX)
	kit.box(at, Vector3.ONE * s, color, turn)
	kit.finish(MeshKit.Finish.CLOTH)
	var sides: Array[Basis] = [
		Basis.IDENTITY,
		Basis(Vector3.RIGHT, PI * 0.5),
		Basis(Vector3.BACK, PI * 0.5),
		Basis(Vector3.BACK, -PI * 0.5),
		Basis(Vector3.RIGHT, -PI * 0.5)
	]
	var spots: Array[Array] = [
		[Vector2(-1, -1), Vector2(1, 1), Vector2.ZERO],
		[Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1)],
		[Vector2(-1, -1), Vector2(1, 1)],
		[Vector2.ZERO],
		[
			Vector2(-1, 0),
			Vector2(1, 0),
			Vector2(-1, -1),
			Vector2(1, 1),
			Vector2(-1, 1),
			Vector2(1, -1)
		]
	]
	for side: int in sides.size():
		for spot: Vector2 in spots[side]:
			var way: Basis = turn * sides[side]
			kit.cylinder(
				at + way * Vector3(spot.x * 0.26 * s, s * 0.5, spot.y * 0.26 * s),
				s * 0.09,
				s * 0.02,
				pips,
				8,
				-1.0,
				way
			)


## The box the bugs are after: planks, metal corners, an open lid, and what is worth guarding.
static func chest(kit: MeshKit, at: Vector3, wood: Color, metal: Color) -> void:
	var wide: float = 1.9
	var deep: float = 1.25
	var high: float = 0.62
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(at + Vector3(0.0, 0.04, 0.0), Vector3(wide, 0.08, deep), wood.darkened(0.45))
	for row: int in 3:
		var y: float = high * (float(row) + 0.5) / 3.0
		var tone: Color = wood.darkened(0.08 * float(row % 2))
		var size: float = high / 3.0 - 0.014
		kit.box(at + Vector3(0.0, y, deep * 0.5), Vector3(wide, size, 0.1), tone)
		for side: float in [-1.0, 1.0]:
			kit.box(at + Vector3(side * wide * 0.5, y, 0.0), Vector3(0.1, size, deep), tone)
			if row < 2:
				kit.box(at + Vector3(side * 0.62, y, -deep * 0.5), Vector3(0.66, size, 0.1), tone)
	var metal_kind: MeshKit.Finish = MeshKit.Finish.BRASS if metal.s > 0.3 else MeshKit.Finish.STEEL
	kit.finish(metal_kind)
	for x: float in [-wide * 0.5, wide * 0.5]:
		for z: float in [-deep * 0.5, deep * 0.5]:
			kit.box(at + Vector3(x, high * 0.5, z), Vector3(0.15, high + 0.03, 0.15), metal)
	var lean: Basis = Basis(Vector3.RIGHT, 1.15)
	var hinge: Vector3 = at + Vector3(0.0, high, deep * 0.5 + 0.05)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(hinge + lean * Vector3(0.0, 0.0, 0.6), Vector3(wide + 0.1, 0.1, 1.2), wood, lean)
	kit.finish(metal_kind)
	for x: float in [-0.7, 0.7]:
		kit.box(hinge + lean * Vector3(x, 0.0, 0.6), Vector3(0.13, 0.125, 1.22), metal, lean)
	# Old toys look over the edge.
	kit.finish(MeshKit.Finish.TIN)
	kit.ball(at + Vector3(-0.5, 0.46, 0.2), Vector3.ONE * 0.3, GameColors.TOYS[0], 16, 9)
	kit.cylinder(at + Vector3(-0.5, 0.46, 0.2), 0.305, 0.09, Color("c2b48e"), 18)
	BrassToys.wheel(kit, at + Vector3(0.58, 0.5, 0.1), 0.24, Color("6b4a2e"))
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(
		at + Vector3(0.12, 0.48, 0.3),
		Vector3(0.34, 0.34, 0.34),
		Color("a08355"),
		Basis(Vector3.UP, 0.5)
	)
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(
		at + Vector3(0.1, 0.4, -0.1),
		at + Vector3(0.3, 0.86, -0.02),
		0.045,
		0.09,
		Color("b08a40"),
		10
	)


## A suitcase or a trunk with straps.
static func trunk(
	kit: MeshKit, at: Vector3, size: Vector3, color: Color, turn: float = 0.0
) -> void:
	var spin: Basis = Basis(Vector3.UP, turn)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(at + Vector3(0.0, size.y * 0.5, 0.0), size, color, spin)
	kit.box(
		at + Vector3(0.0, size.y * 0.72, 0.0),
		Vector3(size.x * 1.012, 0.05, size.z * 1.012),
		color.darkened(0.5),
		spin
	)
	for strap: float in [-0.3, 0.3]:
		kit.box(
			at + spin * Vector3(0.0, 0.0, size.z * strap) + Vector3(0.0, size.y * 0.5, 0.0),
			Vector3(size.x * 1.025, size.y * 1.025, size.z * 0.06),
			Color("3a2417"),
			spin
		)
	kit.finish(MeshKit.Finish.BRASS)
	for x: float in [-0.5, 0.5]:
		for y: float in [0.04, 0.96]:
			for z: float in [-0.5, 0.5]:
				kit.box(
					at + spin * Vector3(size.x * x, size.y * y, size.z * z),
					Vector3.ONE * minf(size.y * 0.16, 0.2),
					Color("9c7a3a"),
					spin
				)
	for lock: float in [-0.12, 0.12]:
		kit.box(
			at + spin * Vector3(size.x * 0.51, size.y * 0.72, size.z * lock),
			Vector3(0.06, 0.24, 0.2),
			Color("b08a40"),
			spin
		)


static func pot(kit: MeshKit, at: Vector3, s: float, color: Color, finish: MeshKit.Finish) -> void:
	kit.finish(finish)
	kit.turned(
		at,
		(
			[
				Vector2(0.6, 0.0) * s,
				Vector2(0.74, 0.08) * s,
				Vector2(0.76, 0.7) * s,
				Vector2(0.8, 0.74) * s
			]
			as Array[Vector2]
		),
		color,
		22
	)
	kit.turned(
		at + Vector3(0.0, 0.74, 0.0) * s,
		(
			[
				Vector2(0.79, 0.0) * s,
				Vector2(0.6, 0.12) * s,
				Vector2(0.1, 0.18) * s,
				Vector2(0.06, 0.24) * s,
				Vector2(0.11, 0.3) * s,
				Vector2(0.0, 0.34) * s
			]
			as Array[Vector2]
		),
		color.lightened(0.06),
		22
	)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			at + Vector3(-0.14, 0.52, side * 0.76) * s,
			at + Vector3(0.0, 0.54, side * 0.96) * s,
			0.04 * s,
			0.04 * s,
			color.darkened(0.2),
			6
		)
		kit.rod(
			at + Vector3(0.0, 0.54, side * 0.96) * s,
			at + Vector3(0.14, 0.52, side * 0.76) * s,
			0.04 * s,
			0.04 * s,
			color.darkened(0.2),
			6
		)


## An enamel shade on a chain, or on an arm from the wall.
static func lamp(kit: MeshKit, at: Vector3, s: float, shade: Color, up: float) -> void:
	kit.finish(MeshKit.Finish.TIN)
	kit.turned(
		at,
		(
			[
				Vector2(1.0, 0.0) * s,
				Vector2(0.95, 0.08) * s,
				Vector2(0.42, 0.45) * s,
				Vector2(0.2, 0.62) * s,
				Vector2(0.16, 0.85) * s,
				Vector2(0.0, 0.9) * s
			]
			as Array[Vector2]
		),
		shade,
		24
	)
	kit.turned(
		at, [Vector2(0.4, 0.42) * s, Vector2(0.98, 0.0) * s] as Array[Vector2], Color("d8c9a4"), 24
	)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(
		at + Vector3(0.0, 0.88, 0.0) * s,
		at + Vector3(0.0, up, 0.0),
		0.035,
		0.035,
		Color("3c3b3a"),
		6
	)
	kit.finish(MeshKit.Finish.LAMP)
	kit.ball(
		at + Vector3(0.0, 0.08, 0.0) * s, Vector3(0.22, 0.26, 0.22) * s, Color("ffd9a0"), 12, 8
	)


static func fruit(kit: MeshKit, at: Vector3, s: float, color: Color) -> void:
	kit.finish(MeshKit.Finish.WAX)
	kit.turned(
		at,
		(
			[
				Vector2(0.0, 0.0) * s,
				Vector2(0.28, 0.06) * s,
				Vector2(0.38, 0.28) * s,
				Vector2(0.33, 0.48) * s,
				Vector2(0.18, 0.7) * s,
				Vector2(0.13, 0.84) * s,
				Vector2(0.0, 0.92) * s
			]
			as Array[Vector2]
		),
		color,
		16
	)
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(
		at + Vector3(0.0, 0.88, 0.0) * s,
		at + Vector3(0.05, 1.12, 0.02) * s,
		0.022 * s,
		0.03 * s,
		Color("3c2a1b"),
		5
	)


## A row of cupboard doors with frames and knobs, seen from +x. foot is the middle of the front.
static func cupboards(
	kit: MeshKit, foot: Vector3, long: float, doors: int, paint: Color, top: Color, metal: Color
) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(foot + Vector3(-2.0, 1.4, 0.0), Vector3(4.0, 1.5, long), paint.darkened(0.25))
	kit.box(foot + Vector3(-1.9, 2.22, 0.0), Vector3(4.3, 0.18, long + 0.1), top)
	var wide: float = long / float(doors)
	for door: int in doors:
		var z: float = -long * 0.5 + (float(door) + 0.5) * wide
		kit.finish(MeshKit.Finish.WOOD)
		kit.box(foot + Vector3(0.03, 1.36, z), Vector3(0.08, 1.24, wide - 0.14), paint)
		for side: float in [-1.0, 1.0]:
			kit.box(
				foot + Vector3(0.09, 1.36, z + side * (wide * 0.5 - 0.23)),
				Vector3(0.07, 1.24, 0.28),
				paint.lightened(0.05)
			)
			kit.box(
				foot + Vector3(0.09, 1.36 + side * 0.5, z),
				Vector3(0.068, 0.24, wide - 0.4),
				paint.lightened(0.05)
			)
		kit.finish(MeshKit.Finish.BRASS if metal.s > 0.3 else MeshKit.Finish.STEEL)
		kit.rod(
			foot + Vector3(0.12, 1.66, z - 0.26),
			foot + Vector3(0.12, 1.66, z + 0.26),
			0.045,
			0.045,
			metal,
			8
		)


static func gramophone(kit: MeshKit, at: Vector3, s: float) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.bevel_box(
		at + Vector3(0.0, 0.3, 0.0) * s, Vector3(1.3, 0.6, 1.3) * s, 0.06 * s, Color("5e3a20")
	)
	kit.box(at + Vector3(0.0, 0.04, 0.0) * s, Vector3(1.45, 0.1, 1.45) * s, Color("472b18"))
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.cylinder(at + Vector3(0.0, 0.64, 0.0) * s, 0.55 * s, 0.05 * s, Color("141212"), 26)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(at + Vector3(0.0, 0.67, 0.0) * s, 0.18 * s, 0.02 * s, Color("8e3b29"), 16)
	kit.finish(MeshKit.Finish.BRASS)
	var neck: Vector3 = at + Vector3(-0.55, 0.62, -0.35) * s
	kit.rod(neck, neck + Vector3(-0.05, 0.7, 0.0) * s, 0.06 * s, 0.07 * s, Color("b08a40"), 8)
	var mouth: Basis = Basis(Vector3.BACK, -0.95) * Basis(Vector3.RIGHT, 0.25)
	kit.turned(
		neck + Vector3(-0.05, 0.68, 0.0) * s,
		(
			[
				Vector2(0.07, 0.0) * s,
				Vector2(0.14, 0.4) * s,
				Vector2(0.32, 0.85) * s,
				Vector2(0.62, 1.15) * s,
				Vector2(0.95, 1.3) * s
			]
			as Array[Vector2]
		),
		Color("b08a40"),
		22,
		mouth
	)
	kit.turned(
		neck + Vector3(-0.05, 0.68, 0.0) * s,
		(
			[
				Vector2(0.93, 1.29) * s,
				Vector2(0.6, 1.13) * s,
				Vector2(0.3, 0.83) * s,
				Vector2(0.06, 0.1) * s
			]
			as Array[Vector2]
		),
		Color("7d5a26"),
		22,
		mouth
	)


static func grinder(kit: MeshKit, at: Vector3, s: float) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.bevel_box(
		at + Vector3(0.0, 0.4, 0.0) * s, Vector3(0.8, 0.8, 0.8) * s, 0.05 * s, Color("6b4427")
	)
	kit.box(at + Vector3(0.41, 0.3, 0.0) * s, Vector3(0.04, 0.34, 0.6) * s, Color("85562f"))
	kit.finish(MeshKit.Finish.BRASS)
	kit.ball(at + Vector3(0.46, 0.3, 0.0) * s, Vector3.ONE * 0.06 * s, Color("b08a40"), 8, 5)
	kit.turned(
		at + Vector3(0.0, 0.8, 0.0) * s,
		(
			[
				Vector2(0.14, 0.0) * s,
				Vector2(0.36, 0.26) * s,
				Vector2(0.4, 0.34) * s,
				Vector2(0.12, 0.42) * s,
				Vector2(0.06, 0.6) * s
			]
			as Array[Vector2]
		),
		Color("b08a40"),
		18
	)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(
		at + Vector3(0.0, 1.38, 0.0) * s,
		at + Vector3(0.2, 1.42, 0.75) * s,
		0.035 * s,
		0.03 * s,
		Color("77787a"),
		6
	)
	kit.finish(MeshKit.Finish.WOOD)
	kit.ball(
		at + Vector3(0.2, 1.54, 0.75) * s, Vector3(0.09, 0.12, 0.09) * s, Color("4a2c1a"), 8, 6
	)


## A brush for miniatures that lies or stands in a jar.
static func brush(kit: MeshKit, from: Vector3, to: Vector3, color: Color) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(from, from.lerp(to, 0.68), 0.03, 0.055, color, 8)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(from.lerp(to, 0.68), from.lerp(to, 0.84), 0.055, 0.045, Color("a9acae"), 8)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.rod(from.lerp(to, 0.84), to, 0.05, 0.004, Color("3b2417"), 8)
