class_name EnemyModels
extends RefCounted
## Bugs that are hit all the time would stay white with a full flash.
const FLASH_OF_KIND: PackedFloat32Array = [
	1.0,
	1.0,
	0.35,
	0.45,
	1.0,
	0.2,
	0.8,
	0.8,
	1.0,
	0.45,
	0.2,
	0.8,
	0.45,
	0.2,
	0.4,
	0.6,
	0.6,
	0.2,
	0.8,
	0.4,
	0.8,
	0.2
]
## Procedural meshes of the bugs and dust bunnies. Forward is +Z, the origin is on the
## floor. Legs carry the animation weight 1 / -1 and wings 2 for the enemy shader.

## Size multiplier of each kind when drawn (the queen and dustlings reuse other meshes).
const DRAW_SCALE: PackedFloat32Array = [
	1.45,
	1.4,
	1.3,
	1.35,
	1.4,
	1.75,
	0.8,
	1.4,
	1.15,
	1.35,
	1.6,
	1.2,
	1.4,
	1.5,
	1.5,
	1.45,
	1.1,
	1.5,
	1.2,
	1.35,
	1.5,
	1.45
]
## Height the kind is drawn at above the floor.
const DRAW_HEIGHT: PackedFloat32Array = [
	0.0,
	0.0,
	0.0,
	0.0,
	1.25,
	0.0,
	0.0,
	0.0,
	1.1,
	0.0,
	0.0,
	0.0,
	0.0,
	0.0,
	0.0,
	1.2,
	0.0,
	0.0,
	0.0,
	0.0,
	1.15,
	0.0
]
## Height of the health bar above the floor.
const BAR_HEIGHT: PackedFloat32Array = [
	0.62,
	0.7,
	1.0,
	0.8,
	1.95,
	2.1,
	0.65,
	0.65,
	1.6,
	1.05,
	2.0,
	0.6,
	0.75,
	1.8,
	0.95,
	1.85,
	1.3,
	1.8,
	0.65,
	0.85,
	1.8,
	2.1
]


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
		EnemyCatalog.Kind.ROACH:
			_roach(kit, 1.0, false)
		EnemyCatalog.Kind.FRUIT_FLY:
			_fruit_fly(kit)
		EnemyCatalog.Kind.SNAIL:
			_snail(kit, true)
		EnemyCatalog.Kind.ROACH_KING:
			_roach(kit, 2.5, true)
		EnemyCatalog.Kind.SILVERFISH:
			LateEnemyModels.silverfish(kit)
		EnemyCatalog.Kind.WOODLOUSE:
			LateEnemyModels.woodlouse(kit)
		EnemyCatalog.Kind.CENTIPEDE:
			LateEnemyModels.centipede(kit, true)
		EnemyCatalog.Kind.CENTI_PART:
			LateEnemyModels.centipede(kit, false)
		EnemyCatalog.Kind.FIREFLY:
			LateEnemyModels.firefly(kit)
		EnemyCatalog.Kind.LONGLEGS:
			LateEnemyModels.longlegs(kit)
		EnemyCatalog.Kind.STAG:
			LateEnemyModels.stag(kit)
		EnemyCatalog.Kind.EARWIG:
			GardenEnemyModels.earwig(kit)
		EnemyCatalog.Kind.CATERPILLAR:
			GardenEnemyModels.caterpillar(kit)
		EnemyCatalog.Kind.BUTTERFLY:
			GardenEnemyModels.butterfly(kit)
		EnemyCatalog.Kind.DUNG_BEETLE:
			GardenEnemyModels.dung_beetle(kit)
		_:
			_bunny(kit)
	return kit.commit()


static func rolled_woodlouse() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	LateEnemyModels.rolled(kit)
	return kit.commit()


## The snail after its shell broke.
static func bare_snail() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	_snail(kit, false)
	return kit.commit()


static func legs(kit: MeshKit, pairs: int, reach: float, y: float, span: float) -> void:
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
	legs(kit, 3, 0.2 * s, 0.07 * s, 0.11 * s)
	if crowned:
		kit.ball(
			Vector3(0.0, 0.2, -0.17) * s, Vector3(0.125, 0.07, 0.12) * s, Color("f3d9a4"), 10, 5
		)
		kit.cylinder(Vector3(0.0, 0.26, 0.17) * s, 0.07 * s, 0.05 * s, GameColors.GOLD, 10)
		for point: int in 5:
			var angle: float = TAU * float(point) / 5.0
			var at: Vector3 = Vector3(cos(angle) * 0.06, 0.31, 0.17 + sin(angle) * 0.06) * s
			kit.cylinder(at, 0.02 * s, 0.06 * s, GameColors.GOLD, 5, 0.0)


static func _spider(kit: MeshKit) -> void:
	var body: Color = GameColors.SPIDER
	kit.ball(Vector3(0.0, 0.2, -0.1), Vector3(0.17, 0.15, 0.19), body, 10, 6)
	kit.ball(Vector3(0.0, 0.3, -0.12), Vector3(0.06, 0.03, 0.08), Color("ff5a5a"), 6, 4)
	kit.ball(Vector3(0.0, 0.17, 0.11), Vector3(0.11, 0.1, 0.11), body.lightened(0.1), 10, 6)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.045, 0.21, 0.2), Vector3.ONE * 0.03, Color("ff4d4d"), 6, 4)
		kit.ball(Vector3(side * 0.09, 0.19, 0.17), Vector3.ONE * 0.018, Color("ff4d4d"), 5, 3)
	legs(kit, 4, 0.27, 0.11, 0.085)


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
	legs(kit, 3, 0.2, 0.06, 0.15)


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


## Long flat body, wing covers with a seam and very long feelers.
static func _roach(kit: MeshKit, s: float, king: bool) -> void:
	var body: Color = GameColors.ROACH_KING if king else GameColors.ROACH
	kit.ball(Vector3(0.0, 0.12, -0.08) * s, Vector3(0.15, 0.085, 0.28) * s, body, 12, 6)
	kit.ball(
		Vector3(0.0, 0.14, 0.16) * s, Vector3(0.13, 0.08, 0.11) * s, body.lightened(0.22), 12, 6
	)
	kit.ball(Vector3(0.0, 0.11, 0.28) * s, Vector3(0.08, 0.06, 0.06) * s, body.darkened(0.3), 8, 5)
	kit.box(Vector3(0.0, 0.205, -0.1) * s, Vector3(0.012, 0.012, 0.4) * s, body.darkened(0.5))
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.05, 0.14, 0.32) * s, Vector3.ONE * 0.026 * s, Color.WHITE, 6, 4)
		kit.ball(
			Vector3(side * 0.05, 0.145, 0.342) * s, Vector3.ONE * 0.014 * s, GameColors.INK, 5, 3
		)
		# Only the king has long feelers: in a row they reach into the bug in front.
		var feeler: Basis = Basis(Vector3.UP, side * 0.45) * Basis(Vector3.RIGHT, -0.35)
		var long: float = 0.34 if king else 0.12
		kit.box(
			Vector3(side * 0.12, 0.2, 0.44 if king else 0.34) * s,
			Vector3(0.014, 0.014, long) * s,
			body,
			feeler
		)
		kit.box(
			Vector3(side * 0.07, 0.185, -0.16) * s,
			Vector3(0.03, 0.012, 0.22) * s,
			body.lightened(0.3)
		)
	legs(kit, 3, 0.24 * s, 0.06 * s, 0.13 * s)
	if not king:
		return
	# The king: a crown, a red cape and a golden belly band.
	kit.cylinder(Vector3(0.0, 0.23, 0.2) * s, 0.085 * s, 0.05 * s, GameColors.GOLD, 10)
	for point: int in 5:
		var angle: float = TAU * float(point) / 5.0
		var at: Vector3 = Vector3(cos(angle) * 0.075, 0.28, 0.2 + sin(angle) * 0.075) * s
		kit.cylinder(at, 0.024 * s, 0.07 * s, GameColors.GOLD, 5, 0.0)
	kit.box(
		Vector3(0.0, 0.215, -0.16) * s,
		Vector3(0.24, 0.015, 0.34) * s,
		Color("d9342b"),
		Basis(Vector3.RIGHT, -0.12)
	)
	kit.box(Vector3(0.0, 0.2, -0.335) * s, Vector3(0.26, 0.02, 0.05) * s, Color.WHITE)


static func _fruit_fly(kit: MeshKit) -> void:
	var red: Color = GameColors.FRUIT_FLY
	kit.ball(Vector3(0.0, 0.0, -0.06), Vector3(0.075, 0.07, 0.11), Color("f0a030"), 8, 5)
	kit.ball(Vector3(0.0, 0.02, 0.07), Vector3(0.075, 0.07, 0.07), Color("b86a20"), 8, 5)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * 0.055, 0.04, 0.12), Vector3.ONE * 0.055, red, 8, 5)
	kit.anim(2.0)
	for side: float in [-1.0, 1.0]:
		var wing: Basis = Basis(Vector3.UP, side * -0.5)
		kit.box(Vector3(side * 0.13, 0.08, -0.05), Vector3(0.18, 0.008, 0.1), Color.WHITE, wing)
	kit.anim(0.0)


static func _snail(kit: MeshKit, with_shell: bool) -> void:
	var skin: Color = GameColors.SNAIL
	kit.ball(Vector3(0.0, 0.07, 0.0), Vector3(0.11, 0.075, 0.36), skin, 10, 5)
	kit.ball(Vector3(0.0, 0.17, 0.27), Vector3(0.1, 0.13, 0.1), skin, 10, 6)
	for side: float in [-1.0, 1.0]:
		kit.cylinder(Vector3(side * 0.055, 0.34, 0.3), 0.018, 0.16, skin, 6)
		kit.ball(Vector3(side * 0.055, 0.43, 0.31), Vector3.ONE * 0.045, Color.WHITE, 8, 5)
		kit.ball(Vector3(side * 0.055, 0.435, 0.345), Vector3.ONE * 0.022, GameColors.INK, 6, 4)
	if not with_shell:
		kit.ball(Vector3(0.0, 0.15, -0.08), Vector3(0.1, 0.1, 0.15), skin.lightened(0.2), 10, 6)
		kit.box(
			Vector3(0.0, 0.24, -0.08),
			Vector3(0.18, 0.02, 0.05),
			Color.WHITE,
			Basis(Vector3.UP, 0.7)
		)
		kit.box(
			Vector3(0.0, 0.245, -0.08),
			Vector3(0.18, 0.02, 0.05),
			Color.WHITE,
			Basis(Vector3.UP, -0.7)
		)
		return
	# The shell: a fat disc on its edge with a spiral of lighter rings.
	var shell: Color = GameColors.SNAIL_SHELL
	var side_way: Basis = Basis(Vector3.BACK, PI * 0.5)
	kit.ball(Vector3(0.0, 0.32, -0.07), Vector3(0.19, 0.26, 0.26), shell, 14, 8)
	for ring: int in 3:
		var size: float = 0.2 - float(ring) * 0.065
		var tone: Color = Color("fff0d8") if ring % 2 == 0 else shell
		kit.cylinder(
			Vector3(0.0, 0.33, -0.07),
			size,
			0.33 + float(ring) * 0.04,
			tone,
			14,
			size * 0.9,
			side_way
		)
