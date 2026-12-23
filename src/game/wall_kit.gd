class_name WallKit
extends RefCounted
## Builds a big wall and what hangs on it. Everything is given in wall space: x runs along the wall
## to the right, y up, z out into the room. at is the foot of the middle of the wall.

const HIGH: float = 22.0
const SPAN: float = 64.0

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


## The wall itself: its paper, tiles or boards (wall.gdshader).
func paper(parent: Node3D, look: Dictionary) -> void:
	var material: ShaderMaterial = GameMaterials.lit(GameMaterials.WALL, look)
	card(parent, Vector3(0.0, HIGH * 0.5, 0.0), Vector2(SPAN, HIGH), material)


func box(center: Vector3, size: Vector3, color: Color, lean: float = 0.0) -> void:
	kit.box(to_room(center), size, color, turn * Basis(Vector3.BACK, lean))


func ball(center: Vector3, radii: Vector3, color: Color) -> void:
	kit.ball(to_room(center), radii, color, 14, 8, turn)


## A disc or a rod that points out of the wall.
func peg(center: Vector3, radius: float, depth: float, color: Color, sides: int = 24) -> void:
	kit.cylinder(to_room(center), radius, depth, color, sides, -1.0, turn * ToyModels.FORWARD)


func rod(from: Vector3, to: Vector3, radius: float, color: Color) -> void:
	kit.rod(to_room(from), to_room(to), radius, radius, color, 8)


## A big flat card on the wall with a material of its own.
func card(parent: Node3D, center: Vector3, size: Vector2, material: Material) -> void:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = size
	var instance: MeshInstance3D = RoomDecor.add(parent, quad, material, false)
	instance.transform = Transform3D(turn, to_room(center))


## A sash window with six panes in a deep frame with a sill. view: what sky.gdshader has to know.
func window(parent: Node3D, middle: Vector2, size: Vector2, wood: Color, view: Dictionary) -> void:
	var sky: ShaderMaterial = GameMaterials.lit(GameMaterials.SKY, view)
	sky.set_shader_parameter("shape", Vector2(size.x / size.y, 1.0))
	card(parent, Vector3(middle.x, middle.y, 0.05), size, sky)
	kit.finish(MeshKit.Finish.WOOD)
	var half: Vector2 = size * 0.5
	for side: float in [-1.0, 1.0]:
		var post: Vector3 = Vector3(middle.x + side * (half.x + 0.2), middle.y, 0.22)
		box(post, Vector3(0.44, size.y + 0.84, 0.46), wood)
		var rail: Vector3 = Vector3(middle.x, middle.y + side * (half.y + 0.2), 0.22)
		box(rail, Vector3(size.x + 0.84, 0.44, 0.46), wood)
		var bar: Vector3 = Vector3(middle.x + side * size.x / 6.0, middle.y, 0.12)
		box(bar, Vector3(0.12, size.y, 0.14), wood)
	box(Vector3(middle.x, middle.y, 0.16), Vector3(size.x, 0.26, 0.2), wood)
	var sill: Vector3 = Vector3(middle.x, middle.y - half.y - 0.5, 0.6)
	box(sill, Vector3(size.x + 1.6, 0.2, 1.2), wood.lightened(0.06))


## A round window with a cross of bars in a deep wooden frame.
func porthole(
	parent: Node3D, middle: Vector3, radius: float, wood: Color, view: Dictionary
) -> void:
	var sky: ShaderMaterial = GameMaterials.lit(GameMaterials.SKY, view)
	sky.set_shader_parameter("disc", true)
	card(parent, middle + Vector3(0.0, 0.0, 0.04), Vector2.ONE * radius * 2.0, sky)
	kit.finish(MeshKit.Finish.WOOD)
	var pieces: int = 32
	var out: float = radius + 0.12
	for piece: int in pieces:
		var angle: float = TAU * float(piece) / float(pieces)
		var spot: Vector3 = middle + Vector3(cos(angle) * out, sin(angle) * out, 0.16)
		box(spot, Vector3(0.42, TAU * out / float(pieces) * 1.12, 0.46), wood, angle)
	box(middle + Vector3(0.0, 0.0, 0.1), Vector3(0.2, radius * 2.0, 0.12), wood)
	box(middle + Vector3(0.0, 0.0, 0.1), Vector3(radius * 2.0, 0.2, 0.12), wood)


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
		return color.darkened(0.3 * (1.0 - deep) + 0.1 * v)
	kit.sheet(50, 22, turn * Vector3.BACK, shape, paint)
	var tie: Vector3 = top + Vector3(side * wide * 0.31, -high * 0.62, 0.05)
	box(tie, Vector3(wide * 0.4, 0.2, 0.5), color.darkened(0.3))


## A picture under a deep frame with a pale mount.
func frame(middle: Vector2, size: Vector2, wood: Color, paper_tone: Color) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	var half: Vector2 = size * 0.5 + Vector2.ONE * 0.13
	for side: float in [-1.0, 1.0]:
		var post: Vector3 = Vector3(middle.x + side * half.x, middle.y, 0.16)
		box(post, Vector3(0.26, size.y + 0.52, 0.32), wood)
		var rail: Vector3 = Vector3(middle.x, middle.y + side * half.y, 0.16)
		box(rail, Vector3(size.x + 0.52, 0.26, 0.32), wood)
	kit.finish(MeshKit.Finish.CLOTH)
	box(Vector3(middle.x, middle.y, 0.06), Vector3(size.x, size.y, 0.06), paper_tone)


func shelf(middle: Vector3, length: float, depth: float, wood: Color) -> void:
	kit.finish(MeshKit.Finish.WOOD)
	box(middle + Vector3(0.0, 0.0, depth * 0.5), Vector3(length, 0.2, depth), wood)
	for side: float in [-0.4, 0.4]:
		var post: Vector3 = middle + Vector3(side * length, -0.4, depth * 0.3)
		box(post, Vector3(0.16, 0.65, depth * 0.55), wood.darkened(0.15))


## A row of worn books on a shelf, the last one leaning.
func books(foot: Vector3, colors: Array[Color], count: int) -> void:
	var x: float = 0.0
	for book: int in count:
		var thick: float = 0.26 + 0.14 * float((book * 7) % 3)
		var high: float = 1.35 + 0.22 * float((book * 5) % 4)
		var lean: float = 0.2 if book == count - 1 else 0.0
		var color: Color = colors[book % colors.size()]
		x += thick * 0.5 + (0.22 if lean > 0.0 else 0.0)
		kit.finish(MeshKit.Finish.CLOTH)
		box(foot + Vector3(x, high * 0.5, 0.65), Vector3(thick, high, 1.1), color, lean)
		kit.finish(MeshKit.Finish.BRASS)
		for band: float in [0.18, 0.76]:
			var line: Vector3 = foot + Vector3(x, high * band, 1.21)
			box(line, Vector3(thick * 0.86, 0.05, 0.02), Color("a5803c"), lean)
		x += thick * 0.5 + 0.03


## Puts everything built so far into the room. scale: how wide the grain of these things is.
func finish_into(parent: Node3D, scale: float = 0.4) -> void:
	RoomDecor.add(parent, kit.commit(), GameMaterials.prop(scale, 0.25), false)
