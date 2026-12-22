class_name WagonLayer
extends Node3D
## The garden: the red wagon with the toy box, the places it rolls to and an arrow over the
## next one. Empty in the rooms where the toy box stands still.

const ROLL_SECONDS: float = 1.1
const RED: Color = Color("d9342b")
const NEXT: Color = Color("ffd23e")
const SOON: Color = Color("ff7a2a")
const PLACE: Color = Color("fff6df")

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
	RoomDecor.add(_wagon, wagon_mesh(), GameMaterials.plastic())
	_arrow.mesh = _arrow_mesh()
	_arrow.material_override = GameMaterials.plastic()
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
		var places: MeshInstance3D = RoomDecor.add(self, _places(_stops), GameMaterials.matte())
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


## Points down at the next place.
static func _arrow_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.cylinder(Vector3(0.0, 0.2, 0.0), 0.02, 0.4, SOON, 14, 0.34)
	kit.cylinder(Vector3(0.0, 0.65, 0.0), 0.15, 0.5, NEXT, 14)
	kit.cylinder(Vector3(0.0, 0.43, 0.0), 0.16, 0.06, Color.WHITE, 14)
	return kit.commit()


## A five-pointed golden star on a short stick.
static func trophy_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.cylinder(Vector3(0.0, 0.2, 0.0), 0.025, 0.4, GameColors.WOOD, 6)
	for point: int in 5:
		var way: Basis = Basis(Vector3.BACK, TAU * float(point) / 5.0)
		var at: Vector3 = Vector3(0.0, 0.62, 0.0) + way * Vector3(0.0, 0.16, 0.0)
		kit.cylinder(at, 0.11, 0.26, GameColors.GOLD, 4, 0.0, way)
	kit.ball(Vector3(0.0, 0.62, 0.0), Vector3(0.14, 0.14, 0.09), GameColors.GOLD, 10, 6)
	return kit.commit()


static func wagon_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	var sideways: Basis = Basis(Vector3.BACK, PI * 0.5)
	for x: float in [-1.0, 1.0]:
		for z: float in [-0.3, 0.3]:
			kit.cylinder(Vector3(x * 0.44, 0.17, z), 0.17, 0.1, GameColors.INK, 14, -1.0, sideways)
			kit.cylinder(Vector3(x * 0.46, 0.17, z), 0.09, 0.1, Color.WHITE, 10, -1.0, sideways)
	kit.box(Vector3(0.0, 0.25, 0.0), Vector3(0.84, 0.08, 1.0), RED.darkened(0.25))
	for x: float in [-1.0, 1.0]:
		kit.box(Vector3(x * 0.4, 0.4, 0.0), Vector3(0.07, 0.28, 1.0), RED)
		kit.box(Vector3(0.0, 0.4, x * 0.47), Vector3(0.84, 0.28, 0.07), RED)
		kit.box(Vector3(x * 0.4, 0.55, 0.0), Vector3(0.1, 0.05, 1.04), GameColors.GOLD)
		kit.box(Vector3(0.0, 0.55, x * 0.47), Vector3(0.88, 0.05, 0.1), GameColors.GOLD)
	kit.cylinder(
		Vector3(0.0, 0.36, 0.68), 0.03, 0.5, GameColors.INK, 8, -1.0, Basis(Vector3.RIGHT, 1.1)
	)
	kit.box(Vector3(0.0, 0.48, 0.9), Vector3(0.3, 0.06, 0.06), GameColors.INK)
	# The toys in it.
	kit.ball(Vector3(-0.16, 0.6, 0.16), Vector3.ONE * 0.2, Color("2f7fe6"), 12, 7)
	kit.box(Vector3(0.18, 0.58, -0.24), Vector3.ONE * 0.26, Color("3dba5c"), Basis(Vector3.UP, 0.5))
	kit.ball(Vector3(0.16, 0.62, 0.2), Vector3.ONE * 0.18, Color("ffc61a"), 12, 7)
	# The teddy looks over the edge.
	var fur: Color = Color("b9814e")
	kit.ball(Vector3(-0.12, 0.68, -0.2), Vector3.ONE * 0.21, fur, 12, 7)
	for x: float in [-1.0, 1.0]:
		kit.ball(Vector3(-0.12 + x * 0.16, 0.86, -0.22), Vector3.ONE * 0.08, fur, 8, 5)
		kit.ball(Vector3(-0.12 + x * 0.08, 0.72, -0.02), Vector3.ONE * 0.03, GameColors.INK, 6, 4)
	kit.ball(Vector3(-0.12, 0.64, -0.02), Vector3(0.09, 0.07, 0.06), fur.lightened(0.3), 8, 5)
	return kit.commit()
