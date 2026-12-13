class_name EnemyModels
extends RefCounted
## Procedural meshes of the bugs and dust bunnies. Forward is +Z, the origin is on the
## floor. Legs carry the animation weight 1 / -1 and wings 2 for the enemy shader.

## Size multiplier of each kind when drawn (the queen and dustlings reuse other meshes).
const DRAW_SCALE: PackedFloat32Array = [1.45, 1.4, 1.3, 1.35, 1.4, 1.75, 0.8]
## Height the kind is drawn at above the floor.
const DRAW_HEIGHT: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0, 1.25, 0.0, 0.0]
## Height of the health bar above the floor.
const BAR_HEIGHT: PackedFloat32Array = [0.62, 0.7, 1.0, 0.8, 1.95, 2.1, 0.65]


static func mesh(kind: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	match kind:
		EnemyCatalog.Kind.ANT:
			_ant(kit, 1.0, false)
		EnemyCatalog.Kind.SPIDER:
			_spider(kit)
		EnemyCatalog.Kind.BEETLE:
			_beetle(kit)
		EnemyCatalog.Kind.WASP:
			_wasp(kit)
		EnemyCatalog.Kind.QUEEN:
			_ant(kit, 2.3, true)
		_:
			_bunny(kit)
	return kit.commit()


static func _legs(kit: MeshKit, pairs: int, reach: float, y: float, span: float) -> void:
	for pair: int in pairs:
		var z: float = (float(pair) - float(pairs - 1) * 0.5) * span
		for side: float in [-1.0, 1.0]:
			var group: float = 1.0 if (pair % 2 == 0) == (side > 0.0) else -1.0
			kit.anim(group)
			var tilt: Basis = Basis(Vector3.BACK, side * 0.6)
			kit.box(
				Vector3(side * reach * 0.62, y, z),
				Vector3(reach, 0.035, 0.04),
				GameColors.INK,
				tilt
			)
	kit.anim(0.0)


static func _ant(kit: MeshKit, scale: float, crowned: bool) -> void:
	var body: Color = GameColors.QUEEN if crowned else GameColors.ANT
	var head: Color = GameColors.ANT_HEAD
	var s: float = scale
	kit.ball(Vector3(0.0, 0.15, -0.17) * s, Vector3(0.12, 0.11, 0.17) * s, body, 10, 6)
	kit.ball(Vector3(0.0, 0.13, 0.02) * s, Vector3(0.075, 0.07, 0.09) * s, body.lightened(0.08))
	kit.ball(Vector3(0.0, 0.15, 0.17) * s, Vector3(0.095, 0.085, 0.095) * s, head, 10, 6)
	kit.ball(Vector3(0.05, 0.19, 0.23) * s, Vector3.ONE * 0.028 * s, Color.WHITE, 6, 4)
	kit.ball(Vector3(-0.05, 0.19, 0.23) * s, Vector3.ONE * 0.028 * s, Color.WHITE, 6, 4)
	kit.ball(Vector3(0.05, 0.19, 0.252) * s, Vector3.ONE * 0.014 * s, GameColors.INK, 5, 3)
	kit.ball(Vector3(-0.05, 0.19, 0.252) * s, Vector3.ONE * 0.014 * s, GameColors.INK, 5, 3)
	for side: float in [-1.0, 1.0]:
		var lean: Basis = Basis(Vector3.RIGHT, 0.9) * Basis(Vector3.BACK, side * 0.3)
		kit.box(Vector3(side * 0.05, 0.25, 0.27) * s, Vector3(0.015, 0.14, 0.015) * s, body, lean)
	_scaled_legs(kit, 3, 0.2 * s, 0.07 * s, 0.11 * s)
	if crowned:
		kit.ball(
			Vector3(0.0, 0.2, -0.17) * s, Vector3(0.125, 0.07, 0.12) * s, Color("f3d9a4"), 10, 5
		)
		kit.cylinder(Vector3(0.0, 0.26, 0.17) * s, 0.07 * s, 0.05 * s, GameColors.GOLD, 10)
		for point: int in 5:
			var angle: float = TAU * float(point) / 5.0
			var at: Vector3 = Vector3(cos(angle) * 0.06, 0.31, 0.17 + sin(angle) * 0.06) * s
			kit.cylinder(at, 0.02 * s, 0.06 * s, GameColors.GOLD, 5, 0.0)


static func _scaled_legs(kit: MeshKit, pairs: int, reach: float, y: float, span: float) -> void:
	_legs(kit, pairs, reach, y, span)


static func _spider(kit: MeshKit) -> void:
	var body: Color = GameColors.SPIDER
	kit.ball(Vector3(0.0, 0.2, -0.1), Vector3(0.17, 0.15, 0.19), body, 10, 6)
	kit.ball(Vector3(0.0, 0.3, -0.12), Vector3(0.06, 0.03, 0.08), Color("ff5a5a"), 6, 4)
	kit.ball(Vector3(0.0, 0.17, 0.11), Vector3(0.11, 0.1, 0.11), body.lightened(0.1), 10, 6)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.045, 0.21, 0.2), Vector3.ONE * 0.03, Color("ff4d4d"), 6, 4)
		kit.ball(Vector3(side * 0.09, 0.19, 0.17), Vector3.ONE * 0.018, Color("ff4d4d"), 5, 3)
	_legs(kit, 4, 0.27, 0.11, 0.085)


static func _bunny(kit: MeshKit) -> void:
	var fluff: Color = GameColors.BUNNY
	kit.ball(Vector3(0.0, 0.27, 0.0), Vector3(0.3, 0.26, 0.3), fluff, 10, 6)
	var puffs: Array[Vector3] = [
		Vector3(0.2, 0.2, 0.12),
		Vector3(-0.21, 0.22, 0.08),
		Vector3(0.14, 0.4, -0.12),
		Vector3(-0.12, 0.42, -0.08),
		Vector3(0.0, 0.18, -0.24),
		Vector3(0.18, 0.3, -0.2),
		Vector3(-0.2, 0.3, -0.18),
	]
	for index: int in puffs.size():
		var tone: Color = fluff.darkened(0.06) if index % 2 == 0 else fluff.lightened(0.1)
		kit.ball(puffs[index], Vector3.ONE * 0.15, tone, 8, 5)
	for side: float in [-1.0, 1.0]:
		var lean: Basis = Basis(Vector3.BACK, -side * 0.25)
		kit.ball(Vector3(side * 0.1, 0.58, 0.0), Vector3(0.05, 0.16, 0.04), fluff.lightened(0.1))
		kit.ball(
			Vector3(side * 0.1, 0.56, 0.02), Vector3(0.025, 0.1, 0.03), Color("f0a7b5"), 6, 4, lean
		)
		kit.ball(Vector3(side * 0.1, 0.33, 0.25), Vector3.ONE * 0.07, Color.WHITE, 8, 5)
		kit.ball(Vector3(side * 0.1, 0.33, 0.305), Vector3.ONE * 0.035, GameColors.INK, 6, 4)
	kit.ball(Vector3(0.0, 0.25, 0.3), Vector3(0.035, 0.025, 0.03), Color("f0a7b5"), 6, 4)


static func _beetle(kit: MeshKit) -> void:
	var shell: Color = GameColors.BEETLE
	kit.ball(Vector3(0.0, 0.17, -0.04), Vector3(0.23, 0.17, 0.27), shell, 12, 6)
	kit.box(Vector3(0.0, 0.335, -0.06), Vector3(0.014, 0.02, 0.36), shell.darkened(0.45))
	kit.ball(Vector3(0.0, 0.14, 0.22), Vector3(0.13, 0.1, 0.1), GameColors.INK, 10, 5)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.07, 0.17, 0.29), Vector3.ONE * 0.03, Color.WHITE, 6, 4)
		kit.ball(Vector3(side * 0.1, 0.24, -0.02), Vector3(0.05, 0.02, 0.06), shell.lightened(0.35))
	kit.cylinder(
		Vector3(0.0, 0.2, 0.33), 0.022, 0.12, GameColors.INK, 6, 0.0, Basis(Vector3.RIGHT, 1.1)
	)
	_legs(kit, 3, 0.2, 0.06, 0.15)


static func _wasp(kit: MeshKit) -> void:
	var yellow: Color = GameColors.WASP
	var stripes: Array[float] = [-0.2, -0.1, 0.0]
	for index: int in stripes.size():
		var color: Color = yellow if index % 2 == 0 else GameColors.INK
		var size: float = 0.1 + float(index) * 0.02
		kit.ball(Vector3(0.0, 0.0, stripes[index]), Vector3(size, size, 0.075), color, 10, 5)
	kit.cylinder(
		Vector3(0.0, 0.0, -0.29),
		0.035,
		0.12,
		GameColors.INK,
		6,
		0.0,
		Basis(Vector3.RIGHT, -PI * 0.5)
	)
	kit.ball(Vector3(0.0, 0.02, 0.1), Vector3(0.09, 0.085, 0.08), GameColors.INK, 10, 5)
	kit.ball(Vector3(0.0, 0.03, 0.2), Vector3(0.08, 0.075, 0.07), yellow, 10, 5)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.045, 0.06, 0.25), Vector3.ONE * 0.03, GameColors.INK, 6, 4)
	kit.anim(2.0)
	for side: float in [-1.0, 1.0]:
		var wing: Basis = Basis(Vector3.UP, side * 0.5)
		kit.box(Vector3(side * 0.17, 0.1, 0.02), Vector3(0.3, 0.008, 0.13), Color("e8f6ff"), wing)
	kit.anim(0.0)
