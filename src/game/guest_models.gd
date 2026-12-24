class_name GuestModels
extends RefCounted
## The bugs that come only with a card of the evening (CardCatalog): four that a special card is
## about and four guests. Real insects too, but each one has a thing or a shape that no other bug
## has, so it is found in a crowd at once. Forward is +Z, see EnemyModels.

const BRASS: Color = Color("a8843c")
const VELVET: Color = Color("5a4230")


## The deathwatch beetle, who knocks in old wood at night, with a tin drum on his back.
static func drummer(kit: MeshKit) -> void:
	var tone: Color = Color("3c2a20")
	kit.ball(Vector3(0.0, 0.13, -0.08), Vector3(0.12, 0.1, 0.19), tone, 14, 8)
	kit.ball(Vector3(0.0, 0.16, 0.13), Vector3(0.115, 0.09, 0.09), tone.darkened(0.25), 14, 7)
	kit.ball(Vector3(0.0, 0.11, 0.22), Vector3(0.07, 0.06, 0.05), tone.darkened(0.45), 10, 6)
	InsectParts.eyes(kit, Vector3(0.058, 0.125, 0.235), Vector3(0.017, 0.019, 0.019))
	InsectParts.feelers(kit, Vector3(0.0, 0.13, 0.25), 0.13, 0.12, 0.04, 0.01, tone)
	InsectParts.legs(kit, 3, Vector3(0.0, 0.1, 0.02), 0.11, 0.25, 0.05, 0.016, tone, 0.7)
	# The drum: worn red tin, brass hoops, a skin gone yellow and the cord in a zigzag.
	var middle: Vector3 = Vector3(0.0, 0.33, -0.07)
	kit.finish(MeshKit.Finish.STEEL)
	kit.cylinder(middle, 0.17, 0.17, Color("7a2620"), 18)
	kit.finish(MeshKit.Finish.BRASS)
	for hoop: float in [-0.08, 0.08]:
		kit.cylinder(middle + Vector3(0.0, hoop, 0.0), 0.182, 0.03, BRASS, 18)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(middle + Vector3(0.0, 0.098, 0.0), 0.16, 0.012, Color("c9bd98"), 18)
	for cord: int in 10:
		var a: float = TAU * float(cord) / 10.0
		var b: float = TAU * (float(cord) + 0.5) / 10.0
		var up: float = 0.07 if cord % 2 == 0 else -0.07
		kit.rod(
			middle + Vector3(cos(a) * 0.176, up, sin(a) * 0.176),
			middle + Vector3(cos(b) * 0.176, -up, sin(b) * 0.176),
			0.008,
			0.008,
			Color("c9bd98"),
			4
		)
	kit.finish(MeshKit.Finish.WOOD)
	for side: float in [-1.0, 1.0]:
		# His front feet hold the sticks and beat with every step.
		kit.anim(side)
		var hand: Vector3 = Vector3(side * 0.17, 0.33, 0.16)
		kit.rod(hand, Vector3(side * 0.05, 0.46, -0.02), 0.012, 0.012, Color("a9855a"), 5)
		kit.ball(Vector3(side * 0.05, 0.46, -0.02), Vector3.ONE * 0.024, Color("a9855a"), 6, 4)
		kit.finish(MeshKit.Finish.PLASTIC)
		kit.rod(Vector3(side * 0.09, 0.15, 0.17), hand, 0.018, 0.014, tone, 5)
		kit.finish(MeshKit.Finish.WOOD)
	kit.anim(0.0)
	kit.finish(MeshKit.Finish.PLASTIC)


## A ground beetle, slim and black like a coat at night, with long jaws and a sack of webbing.
static func thief(kit: MeshKit) -> void:
	var tone: Color = Color("17151f")
	for side: float in [-1.0, 1.0]:
		var case: Vector3 = Vector3(side * 0.045, 0.12, -0.12)
		kit.ball(case, Vector3(0.075, 0.075, 0.19), Color("2a2140"), 14, 7)
		# Two orange bars across every wing case, the mark of the sexton beetle.
		for bar: float in [-0.19, -0.03]:
			kit.ball(
				Vector3(side * 0.05, 0.135, bar),
				Vector3(0.07, 0.066, 0.026),
				Color("b2541c"),
				10,
				5
			)
	kit.ball(Vector3(0.0, 0.13, 0.1), Vector3(0.09, 0.06, 0.07), tone, 12, 6)
	kit.ball(Vector3(0.0, 0.12, 0.19), Vector3(0.062, 0.05, 0.06), tone.lightened(0.05), 10, 6)
	InsectParts.eyes(kit, Vector3(0.055, 0.14, 0.205), Vector3(0.017, 0.02, 0.02))
	for side: float in [-1.0, 1.0]:
		var jaw: Vector3 = Vector3(side * 0.035, 0.11, 0.23)
		var bow: Vector3 = Vector3(side * 0.075, 0.11, 0.31)
		kit.rod(jaw, bow, 0.017, 0.013, tone.lightened(0.12), 5)
		kit.rod(bow, Vector3(side * 0.012, 0.11, 0.37), 0.013, 0.004, tone.lightened(0.12), 5)
	InsectParts.feelers(kit, Vector3(0.0, 0.14, 0.23), 0.2, 0.2, 0.05, 0.009, tone.lightened(0.2))
	InsectParts.legs(kit, 3, Vector3(0.0, 0.1, 0.02), 0.11, 0.34, 0.09, 0.014, tone, 0.8)


## A clothes moth: straw coloured, narrow, with fringes. Small, but pale among dark toys.
static func moth(kit: MeshKit) -> void:
	var straw: Color = Color("b7a57c")
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, 0.0, 0.0), Vector3(0.05, 0.05, 0.13), straw.darkened(0.25), 10, 6)
	kit.ball(Vector3(0.0, 0.025, 0.12), Vector3(0.06, 0.055, 0.05), Color("8a5a30"), 10, 6)
	InsectParts.eyes(kit, Vector3(0.045, 0.02, 0.145), Vector3(0.016, 0.018, 0.018))
	InsectParts.feelers(kit, Vector3(0.0, 0.04, 0.15), 0.2, 0.13, 0.05, 0.007, straw)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.anim(2.0)
	for side: float in [-1.0, 1.0]:
		_wing(kit, Vector3(side * 0.03, 0.04, 0.05), side, -0.35, Vector2(0.17, 0.062), straw)
		_wing(
			kit,
			Vector3(side * 0.03, 0.03, -0.03),
			side,
			-0.85,
			Vector2(0.14, 0.055),
			straw.darkened(0.2)
		)
	kit.anim(0.0)
	kit.finish(MeshKit.Finish.PLASTIC)


static func _wing(
	kit: MeshKit, root: Vector3, side: float, turn: float, size: Vector2, color: Color
) -> void:
	var way: Basis = Basis(Vector3.UP, side * -turn)
	var at: Vector3 = root + way * Vector3(side * size.x, 0.0, 0.0)
	kit.ball(at, Vector3(size.x, 0.007, size.y), color, 12, 4, way)
	kit.ball(
		at + way * Vector3(side * size.x * 0.45, 0.004, 0.0),
		Vector3(0.022, 0.006, 0.018),
		color.darkened(0.55),
		6,
		4
	)


## The mole cricket: brown velvet and two shovels as wide as its head.
static func mole(kit: MeshKit) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	for ring: int in 6:
		var t: float = float(ring) / 5.0
		var wide: float = lerpf(0.15, 0.085, t)
		var shade: Color = VELVET.darkened(0.14 * float(ring % 2))
		kit.ball(
			Vector3(0.0, 0.14, -0.06 - 0.32 * t), Vector3(wide, wide * 0.8, 0.055), shade, 12, 7
		)
	kit.ball(Vector3(0.0, 0.17, 0.13), Vector3(0.17, 0.14, 0.18), VELVET.lightened(0.06), 16, 9)
	kit.ball(Vector3(0.0, 0.14, 0.32), Vector3(0.1, 0.085, 0.09), VELVET.darkened(0.3), 12, 7)
	InsectParts.eyes(kit, Vector3(0.075, 0.17, 0.36), Vector3(0.02, 0.022, 0.022))
	InsectParts.feelers(kit, Vector3(0.0, 0.15, 0.4), 0.16, 0.13, 0.04, 0.011, VELVET)
	InsectParts.legs(
		kit, 2, Vector3(0.0, 0.12, -0.1), 0.1, 0.34, 0.1, 0.022, VELVET.darkened(0.2), 0.8
	)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.13, 0.13, 0.2),
			Vector3(side * 0.27, 0.15, 0.27),
			0.06,
			0.055,
			VELVET,
			8
		)
		kit.anim(side * 0.8)
		var palm: Vector3 = Vector3(side * 0.29, 0.13, 0.37)
		var lean: Basis = Basis(Vector3.UP, side * -0.25)
		kit.ball(palm, Vector3(0.085, 0.05, 0.12), VELVET.lightened(0.16), 12, 6, lean)
		for claw: int in 4:
			var root: Vector3 = palm + lean * Vector3(0.05 * (float(claw) - 1.5), 0.0, 0.09)
			var tip: Vector3 = root + lean * Vector3(0.022 * (float(claw) - 1.5), -0.03, 0.09)
			kit.rod(root, tip, 0.02, 0.004, Color("1d1410"), 5)
		kit.anim(0.0)
	for tail: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(tail * 0.04, 0.15, -0.4),
			Vector3(tail * 0.1, 0.16, -0.56),
			0.013,
			0.004,
			VELVET,
			4
		)


## The longhorn beetle with feelers like two bent picks and a ring of keys on his back.
static func locksmith(kit: MeshKit) -> void:
	var shell: Color = Color("39434c")
	var dark: Color = Color("14171a")
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.07, 0.21, -0.16), Vector3(0.13, 0.13, 0.33), shell, 16, 9)
		for spot: int in 3:
			var at: Vector3 = Vector3(
				side * 0.13, 0.315 - 0.016 * float(spot), 0.0 - 0.16 * float(spot)
			)
			kit.ball(at, Vector3(0.036, 0.014, 0.044), dark, 8, 4)
	kit.ball(Vector3(0.0, 0.21, 0.19), Vector3(0.14, 0.12, 0.12), dark.lightened(0.08), 14, 8)
	kit.ball(Vector3(0.0, 0.19, 0.33), Vector3(0.105, 0.09, 0.085), dark, 12, 7)
	InsectParts.eyes(kit, Vector3(0.09, 0.22, 0.36), Vector3(0.026, 0.032, 0.028))
	for side: float in [-1.0, 1.0]:
		var last: Vector3 = Vector3(side * 0.06, 0.26, 0.38)
		for piece: int in 7:
			var t: float = float(piece + 1) / 7.0
			var next: Vector3 = Vector3(
				side * (0.06 + 0.42 * sin(t * 1.9)),
				0.26 + 0.16 * sin(t * PI),
				0.38 + 0.3 * sin(t * 3.0) - 0.42 * t * t
			)
			var tone: Color = Color("8d99a6") if piece % 2 == 0 else dark
			kit.rod(last, next, 0.018, 0.015, tone, 5)
			last = next
	InsectParts.legs(kit, 3, Vector3(0.0, 0.17, 0.05), 0.17, 0.5, 0.12, 0.026, dark, 0.75)
	kit.finish(MeshKit.Finish.BRASS)
	var middle: Vector3 = Vector3(0.0, 0.4, -0.12)
	for part: int in 14:
		var a: float = TAU * float(part) / 14.0
		var b: float = TAU * float(part + 1) / 14.0
		kit.rod(
			middle + Vector3(cos(a), 0.0, sin(a)) * 0.13,
			middle + Vector3(cos(b), 0.0, sin(b)) * 0.13,
			0.016,
			0.016,
			BRASS,
			5
		)
	for key: int in 3:
		var turn: Basis = Basis(Vector3.UP, 1.1 * (float(key) - 1.0) + PI)
		var root: Vector3 = middle + turn * Vector3(0.0, -0.01, 0.13)
		var end: Vector3 = middle + turn * Vector3(0.0, -0.05, 0.4)
		var tone: Color = BRASS.darkened(0.12 * float(key))
		kit.rod(root, end, 0.022, 0.018, tone, 6)
		kit.ball(root, Vector3(0.05, 0.016, 0.05), tone, 10, 4)
		var side: Vector3 = turn * Vector3(0.055, 0.0, 0.0)
		kit.rod(end, end + side, 0.018, 0.018, tone, 5)
		kit.rod(end.lerp(root, 0.25), end.lerp(root, 0.25) + side * 0.8, 0.018, 0.018, tone, 5)
	kit.finish(MeshKit.Finish.PLASTIC)


## The garden spider: a great round body with the pale cross, legs in rings.
static func weaver(kit: MeshKit) -> void:
	var tone: Color = Color("6e4a2c")
	var pale: Color = Color("cfc2a0")
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, 0.36, -0.2), Vector3(0.3, 0.27, 0.34), tone, 20, 12)
	for spot: int in 5:
		var z: float = 0.03 - 0.1 * float(spot)
		var up: float = sqrt(maxf(1.0 - pow((z + 0.2) / 0.34, 2.0), 0.0)) * 0.27
		kit.ball(Vector3(0.0, 0.36 + up, z), Vector3(0.028, 0.016, 0.04), pale, 8, 4)
		if spot == 1:
			for side: float in [-1.0, 1.0]:
				kit.ball(
					Vector3(side * 0.09, 0.35 + up * 0.95, z),
					Vector3(0.045, 0.02, 0.024),
					pale,
					8,
					4
				)
	for side: float in [-1.0, 1.0]:
		for bar: int in 3:
			kit.ball(
				Vector3(
					side * (0.2 - 0.03 * float(bar)),
					0.5 - 0.03 * float(bar),
					-0.18 - 0.11 * float(bar)
				),
				Vector3(0.05, 0.035, 0.03),
				tone.darkened(0.45),
				8,
				5
			)
	kit.ball(Vector3(0.0, 0.27, 0.14), Vector3(0.14, 0.1, 0.17), tone.darkened(0.3), 14, 8)
	kit.finish(MeshKit.Finish.PLASTIC)
	InsectParts.eyes(kit, Vector3(0.035, 0.32, 0.28), Vector3(0.024, 0.024, 0.022))
	InsectParts.eyes(kit, Vector3(0.09, 0.3, 0.25), Vector3(0.017, 0.017, 0.017))
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.05, 0.23, 0.28), Vector3(side * 0.045, 0.12, 0.34), 0.03, 0.01, tone, 6
		)
		for leg: int in 4:
			var turn: float = 0.95 - 0.62 * float(leg)
			var way: Vector3 = Vector3(side * cos(turn), 0.0, sin(turn))
			var group: float = 1.0 if (leg % 2 == 0) == (side > 0.0) else -1.0
			var hip: Vector3 = Vector3(side * 0.1, 0.27, 0.16 - 0.06 * float(leg))
			var knee: Vector3 = hip + way * 0.32 + Vector3.UP * 0.24
			var ankle: Vector3 = hip + way * 0.56 - Vector3.UP * 0.1
			var foot: Vector3 = hip + way * 0.66 - Vector3.UP * 0.26
			kit.anim(0.7 * group)
			kit.rod(hip, knee, 0.034, 0.028, tone, 6)
			kit.anim(group)
			kit.rod(knee, ankle, 0.028, 0.02, pale.darkened(0.25), 6)
			kit.rod(ankle, foot, 0.02, 0.008, tone.darkened(0.4), 5)
	kit.anim(0.0)


## One of the fire bugs: flat, red as sealing wax with a black mask. They are always two.
static func twin(kit: MeshKit) -> void:
	var red: Color = Color("9c2a1c")
	var ink: Color = Color("14100f")
	kit.ball(Vector3(0.0, 0.13, -0.09), Vector3(0.2, 0.09, 0.28), red, 18, 8)
	kit.ball(Vector3(0.0, 0.16, 0.0), Vector3(0.09, 0.075, 0.1), ink, 10, 6)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.095, 0.185, -0.13), Vector3(0.058, 0.035, 0.062), ink, 12, 5)
		kit.ball(Vector3(side * 0.12, 0.175, 0.03), Vector3(0.026, 0.022, 0.028), ink, 8, 4)
	kit.ball(Vector3(0.0, 0.17, -0.27), Vector3(0.1, 0.04, 0.1), ink, 12, 5)
	kit.ball(Vector3(0.0, 0.14, 0.17), Vector3(0.155, 0.08, 0.09), red, 16, 7)
	kit.ball(Vector3(0.0, 0.165, 0.17), Vector3(0.1, 0.07, 0.055), ink, 12, 6)
	kit.ball(Vector3(0.0, 0.13, 0.28), Vector3(0.075, 0.06, 0.065), ink, 12, 6)
	InsectParts.eyes(kit, Vector3(0.068, 0.145, 0.295), Vector3(0.022, 0.024, 0.024), red)
	InsectParts.feelers(kit, Vector3(0.0, 0.14, 0.33), 0.2, 0.17, 0.05, 0.014, ink)
	InsectParts.legs(kit, 3, Vector3(0.0, 0.1, 0.03), 0.13, 0.4, 0.1, 0.02, ink, 0.75)


## The hawk moth with the skull on her back, as wide as two cells.
static func lamp_moth(kit: MeshKit) -> void:
	var fur: Color = Color("3a2d26")
	var gold: Color = Color("a87a32")
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, 0.0, 0.1), Vector3(0.14, 0.13, 0.17), fur, 14, 8)
	for ring: int in 7:
		var t: float = float(ring) / 6.0
		var wide: float = lerpf(0.12, 0.03, t)
		var tone: Color = gold if ring % 2 == 0 else fur.darkened(0.4)
		kit.ball(
			Vector3(0.0, -0.02, -0.08 - 0.32 * t), Vector3(wide, wide * 0.9, 0.05), tone, 12, 6
		)
	kit.ball(Vector3(0.0, 0.0, 0.28), Vector3(0.08, 0.075, 0.07), fur.darkened(0.2), 12, 6)
	# The skull: a pale dome, a jaw and two holes.
	var bone: Color = Color("cbbd92")
	kit.ball(Vector3(0.0, 0.115, 0.11), Vector3(0.066, 0.03, 0.06), bone, 12, 6)
	kit.ball(Vector3(0.0, 0.105, 0.175), Vector3(0.036, 0.026, 0.035), bone, 10, 5)
	for side: float in [-1.0, 1.0]:
		kit.ball(
			Vector3(side * 0.026, 0.142, 0.125), Vector3(0.016, 0.01, 0.018), Color("100c0a"), 8, 4
		)
	InsectParts.eyes(kit, Vector3(0.066, 0.01, 0.3), Vector3(0.03, 0.034, 0.03), Color("5a2a14"))
	InsectParts.feelers(kit, Vector3(0.0, 0.05, 0.32), 0.22, 0.2, 0.06, 0.016, bone.darkened(0.3))
	kit.finish(MeshKit.Finish.CLOTH)
	kit.anim(2.0)
	for side: float in [-1.0, 1.0]:
		var fore: Basis = Basis(Vector3.UP, side * -0.12)
		var root: Vector3 = Vector3(side * 0.09, 0.05, 0.16)
		var at: Vector3 = root + fore * Vector3(side * 0.42, 0.0, 0.0)
		kit.ball(at, Vector3(0.44, 0.012, 0.16), Color("251d1a"), 18, 4, fore)
		for band: int in 3:
			kit.box(
				at + fore * Vector3(side * (0.02 + 0.13 * float(band)), 0.011, 0.0),
				Vector3(0.018, 0.006, 0.24 - 0.05 * float(band)),
				Color("8a7355").darkened(0.15 * float(band)),
				fore
			)
		var hind: Basis = Basis(Vector3.UP, side * 0.6)
		var low: Vector3 = Vector3(side * 0.08, 0.03, -0.02) + hind * Vector3(side * 0.24, 0.0, 0.0)
		kit.ball(low, Vector3(0.27, 0.011, 0.14), gold, 16, 4, hind)
		for band: float in [0.04, 0.15]:
			kit.box(
				low + hind * Vector3(side * band, 0.01, 0.0),
				Vector3(0.028, 0.006, 0.23 - 0.5 * band),
				Color("1c1512"),
				hind
			)
	kit.anim(0.0)
	kit.finish(MeshKit.Finish.PLASTIC)
