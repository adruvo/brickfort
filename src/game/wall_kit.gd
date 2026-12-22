class_name WallKit
extends RefCounted
## Builds what hangs on a big wall. Everything is given in wall space: x runs along the wall to
## the right, y up, z out into the room. at is the foot of the middle of the wall.

const CREAM: Color = Color("fbf3e2")
const OAK: Color = Color("a8713f")

var kit: MeshKit = MeshKit.new()
var at: Vector3
var turn: Basis


## left: the wall on the -x side of the room that faces +x, otherwise the back wall.
static func create(left: bool, foot: Vector3) -> WallKit:
	var wall: WallKit = WallKit.new()
	wall.at = foot
	wall.turn = Basis(Vector3.UP, PI * 0.5) if left else Basis.IDENTITY
	return wall


func to_room(point: Vector3) -> Vector3:
	return at + turn * point


func box(center: Vector3, size: Vector3, color: Color, lean: float = 0.0) -> void:
	kit.box(to_room(center), size, color, turn * Basis(Vector3.BACK, lean))


func ball(center: Vector3, radii: Vector3, color: Color) -> void:
	kit.ball(to_room(center), radii, color, 14, 8, turn)


## A disc or a rod that points out of the wall.
func peg(center: Vector3, radius: float, depth: float, color: Color, sides: int = 24) -> void:
	kit.cylinder(to_room(center), radius, depth, color, sides, -1.0, turn * ToyModels.FORWARD)


func pole(
	center: Vector3,
	radius: float,
	height: float,
	color: Color,
	top: float = -1.0,
	lean: float = 0.0
) -> void:
	kit.cylinder(to_room(center), radius, height, color, 14, top, turn * Basis(Vector3.BACK, lean))


## A big flat card on the wall with a material of its own.
func card(parent: Node3D, center: Vector3, size: Vector2, material: Material) -> MeshInstance3D:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = size
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = quad
	instance.material_override = material
	instance.transform = Transform3D(turn, to_room(center))
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance


## A window of cross bars in a deep frame with a sill. The view behind it is a card.
func window(parent: Node3D, middle: Vector2, size: Vector2, sky: ShaderMaterial) -> void:
	sky.set_shader_parameter("shape", Vector2(size.x / size.y, 1.0))
	card(parent, Vector3(middle.x, middle.y, 0.04), size, sky)
	var half: Vector2 = size * 0.5
	kit.finish(MeshKit.Finish.PLASTIC)
	for side: float in [-1.0, 1.0]:
		box(
			Vector3(middle.x + side * (half.x + 0.16), middle.y, 0.2),
			Vector3(0.36, size.y + 0.7, 0.44),
			CREAM
		)
		box(
			Vector3(middle.x, middle.y + side * (half.y + 0.16), 0.2),
			Vector3(size.x + 0.7, 0.36, 0.44),
			CREAM
		)
	box(Vector3(middle.x, middle.y, 0.14), Vector3(0.24, size.y, 0.16), CREAM)
	box(Vector3(middle.x, middle.y + size.y * 0.1, 0.14), Vector3(size.x, 0.24, 0.16), CREAM)
	box(Vector3(middle.x, middle.y - half.y - 0.42, 0.55), Vector3(size.x + 1.5, 0.26, 1.1), CREAM)


## A round window with a cross of bars in a deep wooden frame.
func porthole(
	parent: Node3D, middle: Vector3, radius: float, wood: Color, sky: ShaderMaterial
) -> void:
	sky.set_shader_parameter("disc", true)
	card(parent, middle + Vector3(0.0, 0.0, 0.04), Vector2.ONE * radius * 2.0, sky)
	kit.finish(MeshKit.Finish.WOOD)
	var pieces: int = 32
	for piece: int in pieces:
		var angle: float = TAU * float(piece) / float(pieces)
		var out: float = radius + 0.12
		box(
			middle + Vector3(cos(angle) * out, sin(angle) * out, 0.16),
			Vector3(0.42, TAU * out / float(pieces) * 1.12, 0.46),
			wood,
			angle
		)
	box(middle + Vector3(0.0, 0.0, 0.1), Vector3(0.2, radius * 2.0, 0.12), wood)
	box(middle + Vector3(0.0, 0.0, 0.1), Vector3(radius * 2.0, 0.2, 0.12), wood)
	kit.finish(MeshKit.Finish.PLASTIC)


## A curtain that hangs in folds from a rod and is tied back to one side (side -1 or 1).
func curtain(
	top: Vector3, wide: float, high: float, side: float, color: Color, trim: Color
) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	var shape: Callable = func(u: float, v: float) -> Vector3:
		var tie: float = 0.62
		var tight: float = 1.0 - 0.62 * sin(clampf(v / tie, 0.0, 1.0) * PI * 0.5)
		if v > tie:
			tight = lerpf(0.38, 0.62, smoothstep(tie, 1.0, v))
		var x: float = side * wide * (0.5 - (1.0 - u) * tight)
		var fold: float = sin(u * TAU * 5.0) * 0.2 * (0.5 + 0.5 * tight)
		var hem: float = 0.12 * sin(u * TAU * 5.0 + 0.8) * v
		return to_room(top + Vector3(x, -high * v + hem, fold))
	var paint: Callable = func(u: float, v: float) -> Color:
		if v > 0.93:
			return trim
		var deep: float = 0.5 + 0.5 * sin(u * TAU * 5.0 + 0.4)
		return color.darkened(0.26 * (1.0 - deep) + 0.1 * v)
	kit.sheet(50, 22, turn * Vector3.BACK, shape, paint)
	kit.finish(MeshKit.Finish.PLASTIC)
	box(
		top + Vector3(side * wide * 0.31, -high * 0.62, 0.05),
		Vector3(wide * 0.4, 0.2, 0.5),
		color.darkened(0.3)
	)


func rod(middle: Vector3, length: float, color: Color) -> void:
	kit.finish(MeshKit.Finish.TIN)
	pole(middle, 0.13, length, color, -1.0, PI * 0.5)
	for side: float in [-1.0, 1.0]:
		ball(middle + Vector3(side * length * 0.5, 0.0, 0.0), Vector3.ONE * 0.28, color)
	kit.finish(MeshKit.Finish.PLASTIC)


func frame(middle: Vector2, size: Vector2, wood: Color, paper: Color) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	box(Vector3(middle.x, middle.y, 0.1), Vector3(size.x + 0.44, size.y + 0.44, 0.2), wood)
	kit.finish(MeshKit.Finish.CLOTH)
	box(Vector3(middle.x, middle.y, 0.2), Vector3(size.x, size.y, 0.06), paper)
	kit.finish(MeshKit.Finish.PLASTIC)


func shelf(middle: Vector3, length: float, depth: float, wood: Color) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	box(middle + Vector3(0.0, 0.0, depth * 0.5), Vector3(length, 0.24, depth), wood)
	for side: float in [-0.4, 0.4]:
		box(
			middle + Vector3(side * length, -0.45, depth * 0.3),
			Vector3(0.2, 0.7, depth * 0.55),
			wood.darkened(0.15)
		)
	kit.finish(MeshKit.Finish.PLASTIC)


## A row of books on a shelf, the last one leaning.
func books(foot: Vector3, colors: Array[Color], count: int) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	var x: float = 0.0
	for book: int in count:
		var thick: float = 0.3 + 0.14 * float((book * 7) % 3)
		var high: float = 1.5 + 0.25 * float((book * 5) % 4)
		var lean: float = 0.22 if book == count - 1 else 0.0
		var color: Color = colors[book % colors.size()]
		x += thick * 0.5 + (0.22 if lean > 0.0 else 0.0)
		box(foot + Vector3(x, high * 0.5, 0.65), Vector3(thick, high, 1.1), color, lean)
		box(
			foot + Vector3(x, high * 0.7, 1.21),
			Vector3(thick * 0.7, 0.16, 0.02),
			color.lightened(0.5),
			lean
		)
		x += thick * 0.5 + 0.03
	kit.finish(MeshKit.Finish.PLASTIC)


## A sitting teddy bear.
func teddy(foot: Vector3, size: float, color: Color) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	var pale: Color = color.lightened(0.35)
	ball(foot + Vector3(0.0, 0.62, 0.0) * size, Vector3(0.52, 0.62, 0.46) * size, color)
	ball(foot + Vector3(0.0, 0.58, 0.3) * size, Vector3(0.34, 0.42, 0.22) * size, pale)
	ball(foot + Vector3(0.0, 1.5, 0.06) * size, Vector3(0.48, 0.44, 0.42) * size, color)
	ball(foot + Vector3(0.0, 1.4, 0.42) * size, Vector3(0.2, 0.16, 0.16) * size, pale)
	for side: float in [-1.0, 1.0]:
		ball(foot + Vector3(side * 0.38, 1.88, 0.0) * size, Vector3(0.19, 0.19, 0.12) * size, color)
		ball(foot + Vector3(side * 0.38, 1.88, 0.1) * size, Vector3(0.1, 0.1, 0.06) * size, pale)
		ball(foot + Vector3(side * 0.56, 0.8, 0.16) * size, Vector3(0.18, 0.4, 0.2) * size, color)
		ball(foot + Vector3(side * 0.4, 0.2, 0.52) * size, Vector3(0.22, 0.22, 0.4) * size, color)
		ball(foot + Vector3(side * 0.4, 0.22, 0.9) * size, Vector3(0.15, 0.15, 0.05) * size, pale)
	kit.finish(MeshKit.Finish.PLASTIC)
	for side: float in [-0.17, 0.17]:
		ball(foot + Vector3(side, 1.6, 0.44) * size, Vector3.ONE * 0.055 * size, GameColors.INK)
	ball(foot + Vector3(0.0, 1.47, 0.58) * size, Vector3(0.09, 0.06, 0.05) * size, GameColors.INK)


## A cord that sags between hooks, with flags or with lamps.
func bunting(from: Vector3, to: Vector3, bows: int, colors: Array[Color], lamps: bool) -> void:
	var beads: int = bows * 6
	for bead: int in beads:
		var t: float = (float(bead) + 0.5) / float(beads)
		var place: Vector3 = from.lerp(to, t)
		place.y -= absf(sin(t * PI * float(bows))) * 0.9
		var color: Color = colors[bead % colors.size()]
		kit.finish(MeshKit.Finish.CLOTH)
		var way: float = (to.x - from.x) / float(beads)
		box(place, Vector3(absf(way) * 1.02, 0.05, 0.05), Color("6b5a4a"))
		if lamps:
			kit.finish(MeshKit.Finish.LAMP)
			ball(place - Vector3(0.0, 0.24, 0.0), Vector3(0.17, 0.22, 0.17), color)
		elif bead % 2 == 0:
			kit.cylinder(
				to_room(place - Vector3(0.0, 0.4, 0.0)),
				0.0,
				0.76,
				color,
				3,
				0.42,
				turn * Basis(Vector3.UP, PI / 6.0)
			)
	kit.finish(MeshKit.Finish.PLASTIC)


## A clay pot with long leaves.
func plant(foot: Vector3, size: float, pot: Color, leaf: Color) -> void:
	pole(foot + Vector3(0.0, 0.35, 0.0) * size, 0.32 * size, 0.7 * size, pot, 0.46 * size)
	kit.finish(MeshKit.Finish.CLOTH)
	for index: int in 9:
		var lean: Basis = (
			turn * Basis(Vector3.UP, TAU * float(index) / 9.0) * Basis(Vector3.RIGHT, 0.45)
		)
		if index % 2 == 0:
			lean *= Basis(Vector3.RIGHT, 0.4)
		kit.ball(
			to_room(foot + Vector3(0.0, 0.7, 0.0) * size) + lean * Vector3(0.0, 0.7, 0.0) * size,
			Vector3(0.2, 0.78, 0.07) * size,
			leaf.lightened(0.09 * float(index % 3)),
			8,
			6,
			lean
		)
	kit.finish(MeshKit.Finish.PLASTIC)


func finish_into(parent: Node3D) -> void:
	var mesh: MeshInstance3D = RoomDecor.add(parent, kit.commit(), GameMaterials.plastic())
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
