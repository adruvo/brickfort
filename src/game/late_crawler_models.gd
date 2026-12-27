class_name LateCrawlerModels
extends RefCounted
## The bugs of the bathroom, the attic and the garden that walk. Forward is +Z, the origin is on
## the floor, see EnemyModels.


## A drop of tarnished silver: scales in close rings that hardly differ, three bristles behind.
## Strong stripes and long feelers turned a row of them into a zip.
static func silverfish(kit: MeshKit) -> void:
	var tone: Color = Color("8d99a6")
	kit.finish(MeshKit.Finish.STEEL)
	for ring: int in 8:
		var t: float = float(ring) / 7.0
		var wide: float = lerpf(0.115, 0.03, pow(t, 1.25))
		var at: Vector3 = Vector3(0.0, 0.035 + wide * 0.55, 0.1 - 0.34 * t)
		var shade: Color = tone.darkened(0.12 * float(ring % 2) + 0.1 * t)
		kit.ball(at, Vector3(wide, wide * 0.72, 0.052), shade, 12, 6)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.09, 0.17), Vector3(0.082, 0.06, 0.06), tone.darkened(0.4), 12, 6)
	InsectParts.eyes(kit, Vector3(0.06, 0.105, 0.195), Vector3(0.016, 0.018, 0.018))
	InsectParts.feelers(kit, Vector3(0.0, 0.09, 0.21), 0.2, 0.15, 0.03, 0.007, tone.darkened(0.3))
	InsectParts.legs(
		kit, 3, Vector3(0.0, 0.05, 0.06), 0.06, 0.17, 0.02, 0.009, tone.darkened(0.45), 0.6
	)
	for bristle: float in [-1.0, 0.0, 1.0]:
		var tail: Vector3 = Vector3(0.0, 0.05, -0.26)
		var tip: Vector3 = tail + Vector3(bristle * 0.12, 0.01, -0.17 + 0.05 * absf(bristle))
		kit.anim(MeshKit.THIN)
		kit.rod(tail, tip, 0.009, 0.002, tone.darkened(0.3), 4)
		kit.anim(0.0)


## Seven overlapping plates in one slate grey and a skirt of short legs. The plates differ only a
## little: striped ones used to tie a row of them into one ribbon.
static func woodlouse(kit: MeshKit) -> void:
	var tone: Color = Color("5d6672")
	for plate: int in 7:
		var t: float = float(plate) / 6.0
		var wide: float = 0.13 + 0.075 * sin((0.18 + 0.66 * t) * PI)
		var z: float = lerpf(0.13, -0.23, t)
		var shade: Color = tone.darkened(0.14 * float(plate % 2))
		var lean: Basis = Basis(Vector3.RIGHT, lerpf(0.35, -0.4, t))
		kit.ball(Vector3(0.0, 0.055, z), Vector3(wide, wide * 0.98, 0.055), shade, 14, 7, lean)
	kit.ball(Vector3(0.0, 0.075, 0.18), Vector3(0.1, 0.07, 0.05), tone.darkened(0.35), 12, 6)
	InsectParts.eyes(kit, Vector3(0.078, 0.095, 0.2), Vector3(0.018, 0.018, 0.018))
	InsectParts.feelers(kit, Vector3(0.0, 0.07, 0.22), 0.13, 0.15, 0.04, 0.012, tone.darkened(0.4))
	InsectParts.legs(
		kit, 5, Vector3(0.0, 0.05, -0.05), 0.14, 0.24, 0.0, 0.012, tone.lightened(0.15), 0.5
	)
	for side: float in [-1.0, 1.0]:
		var tail: Vector3 = Vector3(side * 0.03, 0.05, -0.27)
		kit.rod(tail, tail + Vector3(side * 0.03, -0.01, -0.06), 0.014, 0.006, tone, 5)


## The same woodlouse as a ball, it rolls about its middle.
static func rolled(kit: MeshKit) -> void:
	var tone: Color = Color("5d6672")
	for plate: int in 9:
		var turn: Basis = Basis(Vector3.RIGHT, TAU * float(plate) / 9.0)
		var at: Vector3 = Vector3(0.0, 0.24, 0.0) + turn * Vector3(0.0, 0.12, 0.0)
		var shade: Color = tone.lightened(0.1) if plate % 2 == 0 else tone.darkened(0.2)
		kit.ball(at, Vector3(0.22, 0.13, 0.1), shade, 12, 6, turn)


## One link of the centipede: a dark red plate over amber sides, two pairs of long hooked legs. All
## links are alike, so the whole row reads as one animal.
static func centipede(kit: MeshKit, head: bool) -> void:
	var tone: Color = Color("6e2a18")
	var amber: Color = Color("b06a26")
	kit.ball(Vector3(0.0, 0.2, 0.0), Vector3(0.32, 0.15, 0.33), amber.darkened(0.35), 14, 7)
	for plate: float in [-0.14, 0.15]:
		kit.ball(Vector3(0.0, 0.25, plate), Vector3(0.33, 0.13, 0.2), tone, 16, 8)
		kit.ball(
			Vector3(0.0, 0.262, plate - 0.13), Vector3(0.3, 0.115, 0.05), tone.darkened(0.45), 14, 6
		)
	InsectParts.legs(kit, 2, Vector3(0.0, 0.2, 0.0), 0.15, 0.72, 0.2, 0.034, amber, 0.35)
	if not head:
		return
	kit.ball(Vector3(0.0, 0.27, 0.4), Vector3(0.36, 0.17, 0.27), tone.lightened(0.05), 18, 9)
	kit.ball(Vector3(0.0, 0.33, 0.4), Vector3(0.05, 0.12, 0.23), tone.darkened(0.3), 8, 6)
	InsectParts.eyes(kit, Vector3(0.26, 0.33, 0.5), Vector3(0.05, 0.05, 0.06))
	# The two poison claws close in front of the head.
	for side: float in [-1.0, 1.0]:
		var root: Vector3 = Vector3(side * 0.26, 0.16, 0.5)
		var elbow: Vector3 = Vector3(side * 0.33, 0.13, 0.76)
		kit.rod(root, elbow, 0.1, 0.075, amber, 9)
		kit.rod(elbow, Vector3(side * 0.05, 0.1, 0.98), 0.075, 0.012, Color("1c0f0a"), 8)
	InsectParts.feelers(kit, Vector3(0.0, 0.36, 0.6), 0.95, 0.6, 0.26, 0.034, amber)


## A pea on eight long bent wires. They stand steep: spread wide they made one tangle of a row.
static func longlegs(kit: MeshKit) -> void:
	var tone: Color = Color("8f7f63")
	var dark: Color = Color("3a3028")
	var high: float = 0.62
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, high, -0.05), Vector3(0.15, 0.13, 0.19), tone, 14, 8)
	kit.ball(Vector3(0.0, high + 0.05, -0.06), Vector3(0.075, 0.095, 0.17), dark, 10, 6)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, high - 0.01, 0.13), Vector3(0.1, 0.075, 0.08), tone.darkened(0.3), 12, 6)
	InsectParts.eyes(kit, Vector3(0.03, high + 0.07, 0.15), Vector3(0.024, 0.026, 0.026))
	for side: float in [-1.0, 1.0]:
		var jaw: Vector3 = Vector3(side * 0.04, high - 0.04, 0.19)
		kit.rod(jaw, jaw + Vector3(side * 0.02, -0.06, 0.07), 0.016, 0.006, dark, 5)
		for leg: int in 4:
			var z: float = (float(leg) - 1.5) * 0.09
			var group: float = 1.0 if (leg % 2 == 0) == (side > 0.0) else -1.0
			var hip: Vector3 = Vector3(side * 0.1, high, z)
			var knee: Vector3 = Vector3(side * 0.26, high + 0.34, z * 2.4)
			var ankle: Vector3 = Vector3(side * 0.4, 0.22, z * 4.0)
			kit.anim(0.7 * group)
			kit.rod(hip, knee, 0.017, 0.014, tone.darkened(0.2), 5)
			kit.anim(group)
			kit.rod(knee, ankle, 0.014, 0.01, tone.darkened(0.35), 5)
			kit.rod(ankle, Vector3(side * 0.43, 0.01, z * 4.4), 0.01, 0.006, dark, 4)
			kit.ball(knee, Vector3.ONE * 0.022, dark, 6, 4)
	kit.anim(0.0)


## The stag beetle: chestnut wing cases, a broad dark head and jaws like antlers.
static func stag(kit: MeshKit) -> void:
	var shell: Color = Color("4a1f17")
	var dark: Color = Color("15100f")
	_big_shell(kit, shell, dark, Vector3(0.44, 0.34, 0.62))
	kit.ball(Vector3(0.0, 0.33, 0.4), Vector3(0.42, 0.22, 0.22), dark.lightened(0.05), 18, 9)
	kit.ball(Vector3(0.0, 0.31, 0.66), Vector3(0.36, 0.18, 0.19), dark, 16, 8)
	kit.box(Vector3(0.0, 0.46, 0.62), Vector3(0.44, 0.05, 0.05), dark.lightened(0.08))
	InsectParts.eyes(kit, Vector3(0.31, 0.35, 0.74), Vector3(0.065, 0.065, 0.065))
	for side: float in [-1.0, 1.0]:
		var last: Vector3 = Vector3(side * 0.2, 0.3, 0.8)
		for piece: int in 7:
			var t: float = float(piece + 1) / 7.0
			var bow: float = 0.2 + 0.26 * sin(t * PI * 0.72) - 0.22 * t * t
			var next: Vector3 = Vector3(side * bow, 0.3 + 0.12 * t, 0.8 + 0.78 * t)
			var thick: float = lerpf(0.085, 0.03, t)
			kit.rod(last, next, thick * 1.1, thick, shell.lightened(0.04), 8)
			if piece == 2 or piece == 4:
				var prong: Vector3 = next + Vector3(-side * (0.2 - 0.02 * float(piece)), 0.02, 0.06)
				kit.rod(next, prong, thick * 0.9, 0.012, shell, 7)
			last = next
		kit.rod(last, last + Vector3(-side * 0.1, 0.02, 0.05), 0.03, 0.006, dark, 6)
		_club_feeler(kit, Vector3(side * 0.3, 0.33, 0.8), side, dark.lightened(0.12))
	InsectParts.legs(kit, 3, Vector3(0.0, 0.22, 0.1), 0.34, 0.92, 0.18, 0.05, dark, 0.7)


## Wing cases of a big beetle with fine ribs, a seam and a shoulder.
static func _big_shell(kit: MeshKit, shell: Color, dark: Color, size: Vector3) -> void:
	var middle: Vector3 = Vector3(0.0, size.y * 0.96, -0.26)
	for side: float in [-1.0, 1.0]:
		var half: Vector3 = Vector3(size.x * 0.78, size.y, size.z)
		kit.ball(middle + Vector3(side * size.x * 0.24, 0.0, 0.0), half, shell, 20, 11)
		for rib: int in 3:
			var last: Vector3 = Vector3.ZERO
			for part: int in 9:
				var along: float = lerpf(-0.93, 0.8, float(part) / 8.0)
				var slim: float = sqrt(1.0 - along * along)
				var out: float = (0.22 + 0.24 * float(rib)) * slim
				var up: float = sqrt(maxf(1.0 - out * out - along * along, 0.0))
				var spot: Vector3 = Vector3(
					side * out * half.x, up * half.y * 1.008, along * half.z
				)
				spot += middle + Vector3(side * size.x * 0.24, 0.0, 0.0)
				if part > 0:
					kit.rod(last, spot, 0.016, 0.016, shell.lightened(0.1), 4)
				last = spot
	# The seam between them, along the curve of the back.
	var before: Vector3 = Vector3.ZERO
	for part: int in 7:
		var along: float = lerpf(-0.9, 0.7, float(part) / 6.0)
		var up: float = sqrt(maxf(1.0 - 0.095 - along * along, 0.0))
		var spot: Vector3 = middle + Vector3(0.0, up * size.y, along * size.z)
		if part > 0:
			kit.rod(before, spot, 0.02, 0.02, dark, 4)
		before = spot


static func _club_feeler(kit: MeshKit, root: Vector3, side: float, color: Color) -> void:
	var elbow: Vector3 = root + Vector3(side * 0.26, 0.05, 0.1)
	var tip: Vector3 = elbow + Vector3(side * 0.02, 0.02, 0.2)
	kit.rod(root, elbow, 0.022, 0.018, color, 5)
	kit.rod(elbow, tip, 0.018, 0.018, color, 5)
	for leaf: int in 3:
		var at: Vector3 = tip - Vector3(0.0, 0.0, 0.05 * float(leaf))
		kit.rod(at, at + Vector3(-side * 0.09, 0.0, 0.03), 0.016, 0.012, color, 5)


## A chestnut body of many rings with the pincers behind it.
static func earwig(kit: MeshKit) -> void:
	var tone: Color = Color("6b2f1a")
	var pale: Color = Color("a87434")
	for ring: int in 7:
		var t: float = float(ring) / 6.0
		var wide: float = 0.072 + 0.03 * sin(t * PI)
		var at: Vector3 = Vector3(0.0, 0.1, -0.03 - 0.23 * t)
		kit.ball(
			at, Vector3(wide, wide * 0.72, 0.036), tone.darkened(0.16 * float(ring % 2)), 12, 6
		)
	for side: float in [-1.0, 1.0]:
		var case: Vector3 = Vector3(side * 0.036, 0.125, 0.03)
		kit.ball(case, Vector3(0.056, 0.04, 0.09), pale.darkened(0.2), 10, 6)
	kit.ball(Vector3(0.0, 0.115, 0.12), Vector3(0.082, 0.05, 0.05), pale, 12, 6)
	kit.ball(Vector3(0.0, 0.11, 0.195), Vector3(0.074, 0.056, 0.06), tone.darkened(0.25), 12, 6)
	InsectParts.eyes(kit, Vector3(0.064, 0.125, 0.205), Vector3(0.017, 0.02, 0.02))
	InsectParts.feelers(kit, Vector3(0.0, 0.12, 0.24), 0.19, 0.14, 0.05, 0.009, pale)
	InsectParts.legs(kit, 3, Vector3(0.0, 0.09, 0.04), 0.07, 0.24, 0.05, 0.013, pale, 0.8)
	for side: float in [-1.0, 1.0]:
		var last: Vector3 = Vector3(side * 0.035, 0.1, -0.29)
		for piece: int in 5:
			var t: float = float(piece + 1) / 5.0
			var out: float = side * (0.035 + 0.07 * sin(t * PI * 0.9))
			var next: Vector3 = Vector3(out, 0.1 + 0.02 * t, -0.29 - 0.2 * t)
			kit.rod(last, next, lerpf(0.026, 0.012, t), lerpf(0.022, 0.006, t), Color("8a4a1c"), 6)
			last = next


## A moth caterpillar: soft grey green rings with dark warts, bristles and a hard black head.
static func caterpillar(kit: MeshKit) -> void:
	var tone: Color = Color("66704a")
	var dark: Color = Color("1d1c17")
	for part: int in 7:
		var t: float = float(part)
		var at: Vector3 = Vector3(0.0, 0.145 + 0.035 * sin(t * 1.25 + 0.5), 0.15 - t * 0.105)
		var wide: float = 0.135 - 0.012 * absf(t - 2.6)
		kit.finish(MeshKit.Finish.WAX)
		var shade: Color = tone if part % 2 == 0 else tone.darkened(0.13)
		kit.ball(at, Vector3(wide, wide * 0.95, 0.085), shade, 14, 8)
		kit.ball(
			at + Vector3(0.0, wide * 0.8, 0.0), Vector3(0.03, 0.03, 0.06), Color("94803f"), 7, 5
		)
		for side: float in [-1.0, 1.0]:
			kit.finish(MeshKit.Finish.PLASTIC)
			var wart: Vector3 = at + Vector3(side * wide * 0.62, wide * 0.6, 0.0)
			kit.anim(MeshKit.THIN)
			kit.ball(wart, Vector3.ONE * 0.026, dark, 6, 4)
			kit.rod(wart, wart + Vector3(side * 0.07, 0.11, -0.02), 0.006, 0.002, dark, 3)
			kit.rod(wart, wart + Vector3(side * 0.11, 0.05, 0.03), 0.006, 0.002, dark, 3)
			kit.anim(0.0)
			kit.finish(MeshKit.Finish.WAX)
			kit.anim(side if part % 2 == 0 else -side)
			var foot: Vector3 = Vector3(side * wide * 0.62, 0.05, at.z)
			kit.cylinder(foot, 0.032, 0.1, tone.darkened(0.3), 7, 0.045)
			kit.anim(0.0)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.0, 0.165, 0.27), Vector3(0.105, 0.1, 0.085), dark, 14, 8)
	kit.box(Vector3(0.0, 0.2, 0.345), Vector3(0.012, 0.1, 0.02), Color("6a5a3a"))
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.05, 0.13, 0.345), Vector3(0.022, 0.03, 0.02), dark, 6, 4)


## The woodworm: a fat pale grub that never saw the light. Its skin lies in rings, the gut shows
## through as a dark line, the head is a hard brown cap with two black chisels, and it drags itself
## along on six legs that are much too small.
static func woodworm(kit: MeshKit) -> void:
	var skin: Color = Color("d6c7a2")
	var dark: Color = Color("1a0f0a")
	var rings: int = 11
	for ring: int in rings:
		var t: float = float(ring) / float(rings - 1)
		# Thick behind the head, a waist, and a swollen end.
		var wide: float = 0.15 - 0.045 * sin(t * PI) + 0.02 * smoothstep(0.7, 1.0, t)
		var bend: float = 0.06 * sin(t * 4.2 + 0.4)
		var at: Vector3 = Vector3(bend, 0.02 + wide * 0.95, 0.17 - 0.56 * t)
		kit.finish(MeshKit.Finish.WAX)
		# Every second ring swells with the crawl.
		kit.anim(0.38 if ring % 2 == 0 else -0.38)
		var shade: Color = skin.darkened(0.05 * float(ring % 2) + 0.1 * t)
		kit.ball(at, Vector3(wide, wide * 0.94, 0.046), shade, 16, 9)
		kit.ball(
			at + Vector3(0.0, wide * 0.2, 0.026),
			Vector3(wide * 0.93, wide * 0.8, 0.02),
			shade.darkened(0.34),
			14,
			7
		)
		kit.ball(
			at + Vector3(0.0, wide * 0.9, 0.0), Vector3(0.026, 0.012, 0.04), Color("7a5a3a"), 7, 5
		)
		for side: float in [-1.0, 1.0]:
			# Breathing holes.
			kit.ball(at + Vector3(side * wide * 0.95, -0.01, 0.0), Vector3.ONE * 0.013, dark, 6, 4)
			var root: Vector3 = at + Vector3(side * wide * 0.7, wide * 0.6, 0.0)
			kit.rod(
				root, root + Vector3(side * 0.07, 0.05, -0.02), 0.004, 0.001, Color("8a6a40"), 3
			)
	kit.anim(0.0)
	kit.finish(MeshKit.Finish.PLASTIC)
	kit.ball(Vector3(0.02, 0.15, 0.235), Vector3(0.135, 0.125, 0.075), Color("7c421c"), 18, 10)
	kit.ball(Vector3(0.02, 0.185, 0.225), Vector3(0.1, 0.1, 0.06), Color("96572a"), 14, 8)
	kit.ball(Vector3(0.02, 0.12, 0.3), Vector3(0.085, 0.05, 0.035), Color("4a2410"), 12, 6)
	for side: float in [-1.0, 1.0]:
		var hinge: Vector3 = Vector3(0.02 + side * 0.075, 0.105, 0.3)
		var bow: Vector3 = Vector3(0.02 + side * 0.085, 0.085, 0.375)
		kit.rod(hinge, bow, 0.036, 0.03, dark, 8)
		kit.rod(bow, Vector3(0.02 + side * 0.012, 0.075, 0.425), 0.03, 0.006, dark, 7)
		kit.rod(
			hinge + Vector3(0.0, 0.05, 0.0),
			hinge + Vector3(side * 0.05, 0.08, 0.04),
			0.01,
			0.004,
			dark,
			4
		)
	InsectParts.legs(kit, 3, Vector3(0.0, 0.06, 0.09), 0.1, 0.2, 0.01, 0.014, Color("6b3a1a"), 0.4)


## The dung beetle behind the ball he pushes: a blue black shell and a shovel with teeth.
static func dung_beetle(kit: MeshKit) -> void:
	var shell: Color = Color("1b2740")
	var dark: Color = Color("0e1118")
	_big_shell(kit, shell, dark, Vector3(0.46, 0.38, 0.52))
	kit.ball(Vector3(0.0, 0.4, 0.2), Vector3(0.44, 0.32, 0.26), shell.darkened(0.25), 18, 9)
	kit.ball(Vector3(0.0, 0.36, 0.42), Vector3(0.3, 0.16, 0.18), dark, 14, 7)
	for tooth: int in 6:
		var a: float = lerpf(-1.1, 1.1, float(tooth) / 5.0)
		var root: Vector3 = Vector3(sin(a) * 0.26, 0.38, 0.42 + cos(a) * 0.14)
		kit.rod(root, root + Vector3(sin(a) * 0.1, 0.08, cos(a) * 0.1), 0.045, 0.012, dark, 6)
	InsectParts.eyes(kit, Vector3(0.24, 0.45, 0.44), Vector3(0.05, 0.05, 0.05))
	for side: float in [-1.0, 1.0]:
		var elbow: Vector3 = Vector3(side * 0.5, 0.62, 0.5)
		kit.rod(Vector3(side * 0.32, 0.34, 0.24), elbow, 0.06, 0.055, dark, 7)
		kit.rod(elbow, Vector3(side * 0.34, 0.74, 0.76), 0.05, 0.025, dark.lightened(0.05), 7)
	InsectParts.legs(kit, 3, Vector3(0.0, 0.26, -0.1), 0.3, 0.86, 0.18, 0.05, dark, 0.7)
	# The ball is rolled out of earth and straw.
	kit.finish(MeshKit.Finish.STONE)
	var ball: Vector3 = Vector3(0.0, 0.47, 0.98)
	var earth: Color = Color("6b4c30")
	kit.ball(ball, Vector3.ONE * 0.46, earth, 20, 12)
	for clod: int in 14:
		var up: float = 1.0 - 2.0 * (float(clod) + 0.5) / 14.0
		var a: float = float(clod) * 2.4
		var flat: float = sqrt(1.0 - up * up)
		var way: Vector3 = Vector3(cos(a) * flat, up, sin(a) * flat)
		var tone: Color = earth.darkened(0.08 * float(clod % 4))
		kit.ball(ball + way * 0.4, Vector3.ONE * (0.1 + 0.02 * float(clod % 3)), tone, 8, 5)
		if clod % 2 == 0:
			var side: Vector3 = way.cross(Vector3.UP).normalized() * 0.12
			kit.rod(
				ball + way * 0.48 - side, ball + way * 0.47 + side, 0.01, 0.01, Color("a58a52"), 4
			)
	kit.finish(MeshKit.Finish.PLASTIC)
