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


## A thin turned disc with a plate in the color of the toy and one ring for every upgrade.
static func base(toy: int, variant: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var level: int = ToyCatalog.level_of(variant)
	var second: bool = ToyCatalog.branch_of(variant) == ToyCatalog.Branch.B
	kit.finish(MeshKit.Finish.WOOD)
	var disc: Array[Vector2] = [Vector2(0.4, 0.0), Vector2(0.385, 0.075), Vector2(0.0, 0.075)]
	kit.turned(Vector3.ZERO, disc, Color("2b2220"), 24)
	kit.finish(MeshKit.Finish.STEEL if second else MeshKit.Finish.BRASS)
	for band: int in level:
		var y: float = 0.09 + float(band) * 0.035
		var wide: float = 0.375 - float(band) * 0.035
		kit.cylinder(Vector3(0.0, y, 0.0), wide, 0.03, BRANCH_B if second else BRANCH_A, 24)
	kit.finish(MeshKit.Finish.TIN)
	var top: float = 0.085 + float(level) * 0.035
	kit.cylinder(Vector3(0.0, top, 0.0), 0.335 - float(level) * 0.025, 0.03, hue(toy), 24)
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
	return kit.commit()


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
