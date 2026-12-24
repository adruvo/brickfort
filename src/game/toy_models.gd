class_name ToyModels
extends RefCounted
## Procedural meshes of the toys: figures of about 1930 out of tin, wood and brass, used and without
## faces. Each toy is a base that stays put and a head that turns toward its target. Forward is
## +Z, the origin is at the feet. The variant is a column of ToyCatalog (bought, A one, A two, B
## one, B two): both branches change the silhouette, the second step makes it richer.

const FORWARD: Basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
const INK: Color = Color("1a1719")
const BRASS: Color = Color("c09a4e")
const STEEL: Color = Color("8f959c")
## Colors of the rings on the stand: brass for branch A, steel for branch B.
const BRANCH_A: Color = Color("c9a14e")
const BRANCH_B: Color = Color("9fb0bd")

## Edges of the board a toy stands on: from the usual height nobody sees more than an outline, so
## round, square and six-sided boards already tell half of the toys apart.
const EDGES: PackedInt32Array = [24, 4, 6, 4, 4, 24, 8, 4, 6, 24, 4, 24, 24, 6]
## The tile under a toy.
const TILE: float = 0.93
const TILE_FACE: Color = Color("1d1b20")
const TILE_EDGE: Color = Color("a8977a")
## How much bigger than its drawing a toy stands on the board, across, up and along: a soldier is
## tall and thin, a drum wide and low, an engine long.
const SIZES: Array[Vector3] = [
	Vector3(1.34, 1.5, 1.34),
	Vector3(1.24, 1.26, 1.24),
	Vector3(1.38, 1.3, 1.38),
	Vector3(1.42, 1.36, 1.42),
	Vector3(1.42, 1.34, 1.42),
	Vector3(1.2, 1.28, 1.2),
	Vector3(1.22, 0.94, 1.22),
	Vector3(1.14, 1.26, 1.14),
	Vector3(1.3, 1.24, 1.3),
	Vector3(1.24, 1.34, 1.24),
	Vector3(1.2, 1.24, 1.44),
	Vector3(1.02, 1.42, 1.02),
	Vector3(1.24, 1.32, 1.24),
	Vector3(1.32, 1.12, 1.32),
]


## A smooth dark tile with a pale edge covers the studs under a toy: the calm place that says from
## far away that one stands here. Under a toy that took in others (TdJoin) the edge is brass, with
## a rivet in a corner for each of them.
static func tile(joined: int = 0) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.BRASS if joined > 0 else MeshKit.Finish.CLOTH)
	var rim: float = 0.17 if joined > 0 else 0.07
	kit.box(
		Vector3(0.0, -0.035, 0.0), Vector3(TILE, 0.05, TILE), BRANCH_A if joined > 0 else TILE_EDGE
	)
	for corner: int in joined:
		var side: Vector2 = Vector2.ONE.rotated(float(corner + 1) * PI * 0.5)
		var at: Vector2 = side * (TILE * 0.5 - 0.09)
		kit.cylinder(Vector3(at.x, 0.01, at.y), 0.085, 0.07, Color("e8c67c"), 12)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(Vector3(0.0, -0.02, 0.0), Vector3(TILE - rim, 0.05, TILE - rim), TILE_FACE)
	return kit.commit()


## A thin board with a plate in the color of the toy and one ring for every upgrade. It is small:
## the toy is what has to be seen.
static func base(toy: int, variant: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var level: int = ToyCatalog.level_of(variant)
	var second: bool = ToyCatalog.branch_of(variant) == ToyCatalog.Branch.B
	var edges: int = EDGES[toy]
	# The corners of a square reach further than its sides.
	var wide: float = 0.33 if edges > 6 else (0.36 if edges == 6 else 0.43)
	kit.finish(MeshKit.Finish.WOOD)
	var disc: Array[Vector2] = [
		Vector2(wide, 0.0), Vector2(wide - 0.015, 0.075), Vector2(0.0, 0.075)
	]
	kit.turned(Vector3.ZERO, disc, Color("2b2220"), edges)
	kit.finish(MeshKit.Finish.STEEL if second else MeshKit.Finish.BRASS)
	for band: int in level:
		var y: float = 0.09 + float(band) * 0.035
		var ring: float = wide - 0.02 - float(band) * 0.03
		kit.cylinder(Vector3(0.0, y, 0.0), ring, 0.03, BRANCH_B if second else BRANCH_A, edges)
	kit.finish(MeshKit.Finish.TIN)
	var top: float = 0.085 + float(level) * 0.035
	var plate: float = wide - 0.055 - float(level) * 0.022
	kit.cylinder(Vector3(0.0, top, 0.0), plate, 0.03, hue(toy), edges)
	return kit.commit()


static func head(toy: int, variant: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var level: int = ToyCatalog.level_of(variant)
	var branch: int = ToyCatalog.branch_of(variant)
	var y: float = 0.1 + float(level) * 0.03
	match toy:
		ToyCatalog.Toy.SOLDIER:
			TinToys.soldier(kit, y, level, branch)
		ToyCatalog.Toy.ROBOT:
			TinToys.robot(kit, y, level, branch)
		ToyCatalog.Toy.WATER:
			BrassToys.syringe(kit, y, level, branch)
		ToyCatalog.Toy.PLANE:
			WoodToys.launcher(kit, y, level, branch)
		ToyCatalog.Toy.MARBLE:
			BrassToys.cannon(kit, y, level, branch)
		ToyCatalog.Toy.TOP:
			BrassToys.top(kit, y, level, branch)
		ToyCatalog.Toy.DRUM:
			BrassToys.drum(kit, y, level, branch)
		ToyCatalog.Toy.JACK:
			WoodToys.jack(kit, y, level, branch)
		ToyCatalog.Toy.CLAY:
			WoodToys.golem(kit, y, level, branch)
		ToyCatalog.Toy.LENS:
			BrassToys.lens(kit, y, level, branch)
		ToyCatalog.Toy.TRAIN:
			TinToys.engine(kit, y, level, branch)
		ToyCatalog.Toy.PAINT:
			WoodToys.paint(kit, y, level, branch)
		ToyCatalog.Toy.DOLL:
			WoodToys.dolls(kit, y, level, branch)
		_:
			TinToys.frog(kit, y, level, branch)
	return kit.commit_stretched(SIZES[toy], y)


static func hue(toy: int) -> Color:
	return GameColors.TOYS[toy]


## The key every wind-up toy has in its back.
static func key(kit: MeshKit, at: Vector3, size: float) -> void:
	kit.finish(MeshKit.Finish.BRASS)
	var end: Vector3 = at + Vector3(0.0, 0.0, -0.13) * size
	kit.rod(at, end, 0.022 * size, 0.022 * size, BRASS, 6)
	for side: float in [-1.0, 1.0]:
		var wing: Vector3 = end + Vector3(side * 0.055, 0.0, 0.0) * size
		kit.cylinder(wing, 0.06 * size, 0.022 * size, BRASS, 12, -1.0, FORWARD)
