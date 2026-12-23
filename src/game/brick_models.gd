class_name BrickModels
extends RefCounted
## The pieces of the maze: worn building bricks and the enamel badges on the special ones.

## How round the edges of a brick are, and how big it is in its cell.
const BEVEL: float = 0.035
const WIDE: float = 0.965


## The color of a brick; its alpha is the number of the color, which brick.gdshader turns into the
## mark pressed into the studs: colors can be told apart without seeing them.
static func tint(index: int) -> Color:
	return Color(GameColors.brick(index), 0.1 * float(index))


## One grid cell of brick: a beveled block with four round studs. White, tinted per instance;
## brick.gdshader pulls the edges toward neighbours of the same color.
static func mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var height: float = RoomSpace.BRICK_HEIGHT
	kit.bevel_box(Vector3(0.0, height * 0.5, 0.0), Vector3(WIDE, height, WIDE), BEVEL, Color.WHITE)
	var stud_shape: Array[Vector2] = [
		Vector2(0.15, 0.0), Vector2(0.15, 0.085), Vector2(0.135, 0.1), Vector2(0.0, 0.1)
	]
	for x: float in [-0.24, 0.24]:
		for z: float in [-0.24, 0.24]:
			kit.turned(Vector3(x, height, z), stud_shape, Color.WHITE, 14)
	return kit.commit()


## The sign of a special place: an enamelled badge in a metal rim.
static func stud(kind: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var top: float = RoomSpace.BRICK_HEIGHT + 0.1
	var color: Color = GameColors.stud(kind)
	var metal: Color = Color("b8975a")
	kit.finish(MeshKit.Finish.BRASS)
	var rim: Array[Vector2] = [
		Vector2(0.43, 0.0), Vector2(0.43, 0.05), Vector2(0.39, 0.08), Vector2(0.35, 0.06)
	]
	kit.turned(Vector3(0.0, top, 0.0), rim, metal, 24)
	kit.finish(MeshKit.Finish.TIN)
	kit.cylinder(Vector3(0.0, top + 0.03, 0.0), 0.36, 0.06, color, 24)
	kit.finish(MeshKit.Finish.BRASS)
	var mark: Color = Color("d8c08a")
	var high: float = top + 0.07
	match kind:
		BrickCatalog.Stud.BOOST:
			for turn: int in 2:
				for side: float in [-1.0, 1.0]:
					var at: Vector3 = Vector3(side * 0.09, high, -0.09 + float(turn) * 0.17)
					kit.box(at, Vector3(0.25, 0.03, 0.055), mark, Basis(Vector3.UP, side * 0.75))
		BrickCatalog.Stud.SLOW:
			for turn: int in 3:
				var spin: Basis = Basis(Vector3.UP, float(turn) * PI / 3.0)
				kit.box(Vector3(0.0, high, 0.0), Vector3(0.5, 0.03, 0.045), mark, spin)
		_:
			kit.cylinder(Vector3(0.0, high, 0.0), 0.2, 0.05, mark, 18, 0.18)
			kit.box(Vector3(0.0, high + 0.03, 0.0), Vector3(0.05, 0.02, 0.2), color)
	return kit.commit()
