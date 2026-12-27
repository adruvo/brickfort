class_name MeshKit
extends RefCounted
## Builds low-poly meshes from colored primitives into one surface. All art in the game
## is made with this: bricks, toys, bugs and the room. UV.x carries an animation weight for the
## bugs (0 body, 1 / -1 legs, 2 wings), UV2 the measure of the surface in meters with v along the
## grain, and the alpha of the color what a part is made of (Finish), see surface.gdshader.

enum Finish { PLASTIC, TIN, WOOD, CLOTH, LAMP, BRASS, STEEL, STONE, WAX }

const FINISH_ALPHA: PackedFloat32Array = [1.0, 0.8, 0.6, 0.4, 0.2, 0.9, 0.7, 0.5, 0.3]
## Weight of a hair or a feeler: it does not move, and its line is dark (ink.gdshader). A pale line
## would swallow it on a pale rug.
const THIN: float = 0.1

var _tool: SurfaceTool = SurfaceTool.new()
var _anim: float = 0.0
var _finish: float = 1.0
## Axis of the grain of the primitive that is built: 0 x, 1 y, 2 z.
var _grain: int = 1
## A piece of its own out of the texture for every primitive.
var _shift: float = 0.0


func _init() -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)


## Animation weight written to the following primitives.
func anim(weight: float) -> MeshKit:
	_anim = weight
	return self


## What the following primitives are made of.
func finish(kind: Finish) -> MeshKit:
	_finish = FINISH_ALPHA[kind]
	return self


func commit() -> ArrayMesh:
	return _tool.commit()


## The mesh bigger by these factors, measured from a height that stays where it is.
func commit_stretched(factors: Vector3, from_y: float) -> ArrayMesh:
	var bigger: SurfaceTool = SurfaceTool.new()
	var turn: Basis = Basis.from_scale(factors)
	var shift: Vector3 = Vector3(0.0, from_y * (1.0 - factors.y), 0.0)
	bigger.append_from(_tool.commit(), 0, Transform3D(turn, shift))
	return bigger.commit()


func box(center: Vector3, size: Vector3, color: Color, basis: Basis = Basis.IDENTITY) -> void:
	_grained(size.max_axis_index())
	var half: Vector3 = size * 0.5
	var axes: Array[Vector3] = [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	for axis: int in 3:
		for sign_value: float in [-1.0, 1.0]:
			var normal: Vector3 = axes[axis] * sign_value
			var side: Vector3 = axes[(axis + 1) % 3]
			var up: Vector3 = axes[(axis + 2) % 3]
			var a: Vector3 = (normal + side + up) * half
			var b: Vector3 = (normal - side + up) * half
			var c: Vector3 = (normal - side - up) * half
			var d: Vector3 = (normal + side - up) * half
			if sign_value > 0.0:
				_quad(center, basis, a, b, c, d, normal, color)
			else:
				_quad(center, basis, d, c, b, a, normal, color)


## Box whose top edges are cut at 45 degrees, for the plastic brick highlight.
func bevel_box(center: Vector3, size: Vector3, bevel: float, color: Color) -> void:
	_grained(size.max_axis_index())
	var half: Vector3 = size * 0.5
	var top: float = half.y
	var low: float = half.y - bevel
	var inner_x: float = half.x - bevel
	var inner_z: float = half.z - bevel
	var basis: Basis = Basis.IDENTITY
	_quad(
		center,
		basis,
		Vector3(-inner_x, top, -inner_z),
		Vector3(-inner_x, top, inner_z),
		Vector3(inner_x, top, inner_z),
		Vector3(inner_x, top, -inner_z),
		Vector3.UP,
		color
	)
	for turn: int in 4:
		var spin: Basis = Basis(Vector3.UP, float(turn) * PI * 0.5)
		var hx: float = half.x if turn % 2 == 0 else half.z
		var hz: float = half.z if turn % 2 == 0 else half.x
		var ix: float = hx - bevel
		var iz: float = hz - bevel
		var slope: Vector3 = Vector3(0.0, 0.7071, 0.7071)
		_quad(
			center,
			spin,
			Vector3(-ix, top, iz),
			Vector3(-hx, low, hz),
			Vector3(hx, low, hz),
			Vector3(ix, top, iz),
			slope,
			color
		)
		_quad(
			center,
			spin,
			Vector3(-hx, low, hz),
			Vector3(-hx, -half.y, hz),
			Vector3(hx, -half.y, hz),
			Vector3(hx, low, hz),
			Vector3.BACK,
			color
		)


## Cylinder or cone along the local Y axis. top_radius < 0 means the same as radius.
func cylinder(
	center: Vector3,
	radius: float,
	height: float,
	color: Color,
	sides: int = 10,
	top_radius: float = -1.0,
	basis: Basis = Basis.IDENTITY
) -> void:
	_grained(1)
	var top: float = radius if top_radius < 0.0 else top_radius
	var half: float = height * 0.5
	var slant: float = (radius - top) / maxf(height, 0.0001)
	for index: int in sides:
		var a0: float = TAU * float(index) / float(sides)
		var a1: float = TAU * float(index + 1) / float(sides)
		var d0: Vector3 = Vector3(cos(a0), 0.0, sin(a0))
		var d1: Vector3 = Vector3(cos(a1), 0.0, sin(a1))
		var n0: Vector3 = (d0 + Vector3.UP * slant).normalized()
		var n1: Vector3 = (d1 + Vector3.UP * slant).normalized()
		var b0: Vector3 = d0 * radius - Vector3.UP * half
		var b1: Vector3 = d1 * radius - Vector3.UP * half
		var t0: Vector3 = d0 * top + Vector3.UP * half
		var t1: Vector3 = d1 * top + Vector3.UP * half
		_tri(center, basis, t0, t1, b1, [n0, n1, n1], color)
		_tri(center, basis, t0, b1, b0, [n0, n1, n0], color)
		if top > 0.0001:
			var up: Vector3 = Vector3.UP
			_tri(center, basis, Vector3.UP * half, t1, t0, [up, up, up], color)
		var down: Vector3 = Vector3.DOWN
		_tri(center, basis, Vector3.DOWN * half, b0, b1, [down, down, down], color)


## Ellipsoid with smooth normals.
func ball(
	center: Vector3,
	radii: Vector3,
	color: Color,
	sides: int = 10,
	rings: int = 6,
	basis: Basis = Basis.IDENTITY
) -> void:
	_grained(radii.max_axis_index())
	for ring: int in rings:
		var v0: float = PI * float(ring) / float(rings)
		var v1: float = PI * float(ring + 1) / float(rings)
		for index: int in sides:
			var u0: float = TAU * float(index) / float(sides)
			var u1: float = TAU * float(index + 1) / float(sides)
			var p00: Vector3 = _on_sphere(u0, v0)
			var p10: Vector3 = _on_sphere(u1, v0)
			var p01: Vector3 = _on_sphere(u0, v1)
			var p11: Vector3 = _on_sphere(u1, v1)
			if ring > 0:
				_tri(center, basis, p00 * radii, p10 * radii, p11 * radii, [p00, p10, p11], color)
			if ring < rings - 1:
				_tri(center, basis, p00 * radii, p11 * radii, p01 * radii, [p00, p11, p01], color)


## A rod from one point to another.
func rod(
	from: Vector3, to: Vector3, thick: float, thin: float, color: Color, sides: int = 6
) -> void:
	var way: Vector3 = to - from
	var up: Vector3 = way.normalized()
	var side: Vector3 = up.cross(Vector3.RIGHT if absf(up.x) < 0.8 else Vector3.BACK).normalized()
	var turn: Basis = Basis(side, up, side.cross(up))
	cylinder((from + to) * 0.5, thick, way.length(), color, sides, thin, turn)


## Something turned on a lathe: profile gives radius and height from the foot to the top.
func turned(
	foot: Vector3,
	profile: Array[Vector2],
	color: Color,
	sides: int = 16,
	basis: Basis = Basis.IDENTITY
) -> void:
	_grained(1)
	for ring: int in profile.size() - 1:
		var low: Vector2 = profile[ring]
		var high: Vector2 = profile[ring + 1]
		var slope: Vector2 = Vector2(high.y - low.y, low.x - high.x).normalized()
		for index: int in sides:
			var a0: float = TAU * float(index) / float(sides)
			var a1: float = TAU * float(index + 1) / float(sides)
			var d0: Vector3 = Vector3(cos(a0), 0.0, sin(a0))
			var d1: Vector3 = Vector3(cos(a1), 0.0, sin(a1))
			var n0: Vector3 = d0 * slope.x + Vector3.UP * slope.y
			var n1: Vector3 = d1 * slope.x + Vector3.UP * slope.y
			var b0: Vector3 = d0 * low.x + Vector3.UP * low.y
			var b1: Vector3 = d1 * low.x + Vector3.UP * low.y
			var t0: Vector3 = d0 * high.x + Vector3.UP * high.y
			var t1: Vector3 = d1 * high.x + Vector3.UP * high.y
			if high.x > 0.0001:
				_tri(foot, basis, t0, t1, b1, [n0, n1, n1], color)
			if low.x > 0.0001:
				_tri(foot, basis, t0, b1, b0, [n0, n1, n0], color)


## A soft surface such as a curtain or a blanket: shape gives a point for u and v (0 to 1), paint
## its color. The side the normal of facing looks at is the front.
func sheet(columns: int, rows: int, facing: Vector3, shape: Callable, paint: Callable) -> void:
	_grained(1)
	var points: PackedVector3Array = PackedVector3Array()
	for row: int in rows + 1:
		for column: int in columns + 1:
			var at: Vector3 = shape.call(float(column) / float(columns), float(row) / float(rows))
			points.append(at)
	var wide: int = columns + 1
	var normals: PackedVector3Array = PackedVector3Array()
	for row: int in rows + 1:
		for column: int in columns + 1:
			var here: int = row * wide + column
			var left: Vector3 = points[here - 1 if column > 0 else here]
			var right: Vector3 = points[here + 1 if column < columns else here]
			var above: Vector3 = points[here - wide if row > 0 else here]
			var below: Vector3 = points[here + wide if row < rows else here]
			var normal: Vector3 = (right - left).cross(below - above).normalized()
			normals.append(normal if normal.dot(facing) >= 0.0 else -normal)
	for row: int in rows:
		for column: int in columns:
			var u: float = (float(column) + 0.5) / float(columns)
			var v: float = (float(row) + 0.5) / float(rows)
			var color: Color = paint.call(u, v)
			var a: int = row * wide + column
			var corners: PackedInt32Array = [a, a + 1, a + wide + 1, a, a + wide + 1, a + wide]
			var flat: Vector3 = (points[a + 1] - points[a]).cross(points[a + wide] - points[a])
			if flat.dot(normals[a]) < 0.0:
				corners = [a, a + wide + 1, a + 1, a, a + wide, a + wide + 1]
			for start: int in [0, 3]:
				var p: PackedInt32Array = corners.slice(start, start + 3)
				_tri(
					Vector3.ZERO,
					Basis.IDENTITY,
					points[p[0]],
					points[p[1]],
					points[p[2]],
					[normals[p[0]], normals[p[1]], normals[p[2]]],
					color
				)


static func _on_sphere(u: float, v: float) -> Vector3:
	return Vector3(sin(v) * cos(u), cos(v), sin(v) * sin(u))


func _quad(
	center: Vector3,
	basis: Basis,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	normal: Vector3,
	color: Color
) -> void:
	_tri(center, basis, a, b, c, [normal, normal, normal], color)
	_tri(center, basis, a, c, d, [normal, normal, normal], color)


func _grained(axis: int) -> void:
	_grain = axis
	_shift = fposmod(_shift + 0.377, 1.0)


func _tri(
	center: Vector3,
	basis: Basis,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	normals: Array[Vector3],
	color: Color
) -> void:
	var points: Array[Vector3] = [a, b, c]
	var painted: Color = Color(color, _finish)
	# The texture is laid on from the side the triangle looks at.
	var flat: int = (b - a).cross(c - a).abs().max_axis_index()
	var along: int = _grain if _grain != flat else (_grain + 1) % 3
	var across: int = 3 - along - flat
	# Godot's front faces are clockwise; the primitives above are written
	# counter-clockwise seen from outside, so the order is flipped here.
	for index: int in [0, 2, 1]:
		_tool.set_color(painted)
		_tool.set_uv(Vector2(_anim, 0.0))
		_tool.set_uv2(Vector2(points[index][across] + _shift, points[index][along] + _shift * 3.0))
		_tool.set_normal((basis * normals[index]).normalized())
		_tool.add_vertex(center + basis * points[index])
