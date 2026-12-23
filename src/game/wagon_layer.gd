class_name WagonLayer
extends Node3D
## The garden: the hand cart with the toy box, the places it rolls to and an arrow over the
## next one. Empty in the rooms where the toy box stands still.

const ROLL_SECONDS: float = 1.1
const RED: Color = Color("8a352b")
const WOOD: Color = Color("6b4a30")
const BRASS: Color = Color("b08d45")
const NEXT: Color = Color("e0b356")
const SOON: Color = Color("e07a3a")
const PLACE: Color = Color("bfb79f")

var _stops: Array[Vector2i] = []
var _wagon: Node3D = Node3D.new()
var _arrow: MeshInstance3D = MeshInstance3D.new()
var _ring: MeshInstance3D = MeshInstance3D.new()
var _ring_material: ShaderMaterial = GameMaterials.ring(NEXT, 0.3)
var _from: Vector3 = Vector3.ZERO
var _to: Vector3 = Vector3.ZERO
## 0 to 1 while the wagon rolls, 1 when it stands.
var _way: float = 1.0
var _kicked: float = 0.0
var _soon: bool = false
var _time: float = 0.0


func _ready() -> void:
	add_child(_wagon)
	RoomDecor.add(_wagon, wagon_mesh(), GameMaterials.surface())
	_arrow.mesh = _arrow_mesh()
	_arrow.material_override = GameMaterials.surface()
	_arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_arrow)
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	_ring.mesh = plane
	_ring.material_override = _ring_material
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)
	visible = false


## Puts the wagon where the toy box of the grid stands. soon: it rolls on after this wave.
func sync(grid: TdGrid, soon: bool, animate: bool = true) -> void:
	visible = not grid.stops.is_empty()
	if not visible:
		return
	_soon = soon
	if grid.stops != _stops:
		_stops = grid.stops.duplicate()
		var places: MeshInstance3D = RoomDecor.add(self, _places(_stops), GameMaterials.surface())
		places.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var target: Vector3 = RoomSpace.cell_center(grid.goal)
	if target != _to:
		_from = _wagon.position if animate else target
		_to = target
		_way = 0.0 if animate and not Juice.reduced_motion else 1.0
	_kicked = 0.0
	var next: Vector3 = RoomSpace.cell_center(grid.next_stop())
	_arrow.position = next
	_ring.position = next + Vector3(0.0, 0.045, 0.0)
	_ring_material.set_shader_parameter("color", SOON if soon else NEXT)


## The dung beetle kicked it: it rocks until it rolls.
func kick() -> void:
	_kicked = 1.0


## Where the wagon is now, above the floor.
func middle() -> Vector3:
	return _wagon.position + Vector3(0.0, 0.6, 0.0)


func update(delta: float) -> void:
	if not visible:
		return
	_time += delta
	_way = minf(_way + delta / ROLL_SECONDS, 1.0)
	var t: float = smoothstep(0.0, 1.0, _way)
	var rolling: float = sin(_way * PI)
	_wagon.position = (
		_from.lerp(_to, t) + Vector3(0.0, absf(sin(_time * 11.0)) * 0.04 * rolling, 0.0)
	)
	var way: Vector3 = _to - _from
	if _way < 1.0 and way.length() > 0.1:
		_wagon.rotation.y = lerp_angle(atan2(way.x, way.z), 0.0, smoothstep(0.8, 1.0, _way))
	else:
		_wagon.rotation.y = 0.0
	if _kicked > 0.0 and not Juice.reduced_motion:
		_wagon.rotation.z = sin(_time * 8.0) * 0.05
	else:
		_wagon.rotation.z = 0.0
	var pace: float = 4.0 if _soon or _kicked > 0.0 else 2.6
	var beat: float = 0.0 if Juice.reduced_motion else sin(_time * pace)
	_arrow.position.y = 0.35 + beat * 0.12
	_ring.scale = Vector3.ONE * (0.62 + 0.05 * beat)


## A square of white stones on every place the wagon stops at.
static func _places(stops: Array[Vector2i]) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	for stop: Vector2i in stops:
		var at: Vector3 = RoomSpace.cell_center(stop)
		for side: float in [-1.0, 1.0]:
			for step: float in [-0.36, -0.12, 0.12, 0.36]:
				var stone: Vector3 = Vector3(0.12, 0.05, 0.1)
				kit.ball(at + Vector3(step, 0.02, side * 0.46), stone, PLACE, 8, 4)
				kit.ball(at + Vector3(side * 0.46, 0.02, step), stone, PLACE.darkened(0.06), 8, 4)
	return kit.commit()


## Points down at the next place: a brass hand of a clock.
static func _arrow_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.LAMP)
	kit.cylinder(Vector3(0.0, 0.2, 0.0), 0.01, 0.4, SOON, 4, 0.26)
	kit.cylinder(Vector3(0.0, 0.62, 0.0), 0.05, 0.44, NEXT, 8)
	kit.cylinder(Vector3(0.0, 0.42, 0.0), 0.12, 0.05, NEXT, 8)
	return kit.commit()


## A winged cup of brass: the prize over the box.
static func trophy_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.WOOD)
	kit.cylinder(Vector3(0.0, 0.05, 0.0), 0.2, 0.1, Color("2b211b"), 18, 0.17)
	kit.finish(MeshKit.Finish.BRASS)
	var cup: Array[Vector2] = [
		Vector2(0.14, 0.0),
		Vector2(0.04, 0.07),
		Vector2(0.04, 0.2),
		Vector2(0.17, 0.32),
		Vector2(0.23, 0.55),
		Vector2(0.2, 0.55),
		Vector2(0.0, 0.36),
	]
	kit.turned(Vector3(0.0, 0.1, 0.0), cup, Color("cfa24c"), 20)
	for side: float in [-1.0, 1.0]:
		for piece: int in 6:
			var a: float = lerpf(-1.3, 1.5, float(piece) / 6.0)
			var b: float = lerpf(-1.3, 1.5, float(piece + 1) / 6.0)
			var hub: Vector3 = Vector3(side * 0.2, 0.5, 0.0)
			var from: Vector3 = hub + Vector3(side * cos(a) * 0.13, sin(a) * 0.13, 0.0)
			var to: Vector3 = hub + Vector3(side * cos(b) * 0.13, sin(b) * 0.13, 0.0)
			kit.rod(from, to, 0.018, 0.018, Color("cfa24c"), 5)
	return kit.commit()


## A hand cart of painted boards with iron tyres, and the old toys in it.
static func wagon_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	for x: float in [-1.0, 1.0]:
		for z: float in [-0.3, 0.3]:
			BrassToys.wheel(kit, Vector3(x * 0.47, 0.18, z), 0.18, WOOD)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(Vector3(0.0, 0.25, 0.0), Vector3(0.84, 0.08, 1.0), RED.darkened(0.4))
	for x: float in [-1.0, 1.0]:
		for row: int in 2:
			var y: float = 0.34 + 0.145 * float(row)
			kit.box(Vector3(x * 0.4, y, 0.0), Vector3(0.06, 0.13, 1.0), RED)
			kit.box(Vector3(0.0, y, x * 0.47), Vector3(0.84, 0.13, 0.06), RED)
	kit.finish(MeshKit.Finish.BRASS)
	for x: float in [-0.4, 0.4]:
		for z: float in [-0.47, 0.47]:
			kit.box(Vector3(x, 0.41, z), Vector3(0.12, 0.32, 0.12), BRASS)
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(Vector3(0.0, 0.28, 0.48), Vector3(0.0, 0.5, 0.95), 0.03, 0.03, Color("6a6c6f"), 7)
	kit.finish(MeshKit.Finish.WOOD)
	kit.rod(Vector3(-0.16, 0.5, 0.95), Vector3(0.16, 0.5, 0.95), 0.035, 0.035, WOOD, 7)
	kit.box(Vector3(0.18, 0.58, -0.22), Vector3.ONE * 0.26, Color("a08355"), Basis(Vector3.UP, 0.5))
	kit.finish(MeshKit.Finish.TIN)
	kit.ball(Vector3(-0.16, 0.6, 0.16), Vector3.ONE * 0.2, GameColors.TOYS[1], 14, 8)
	kit.ball(Vector3(0.17, 0.6, 0.2), Vector3.ONE * 0.17, GameColors.TOYS[0], 14, 8)
	kit.finish(MeshKit.Finish.BRASS)
	kit.rod(Vector3(-0.24, 0.5, -0.3), Vector3(-0.05, 0.86, -0.18), 0.04, 0.09, BRASS, 10)
	return kit.commit()
