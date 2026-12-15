class_name FxLayer
extends Node3D
## Short lived effects from pools: tracers, beams, water streams, splash rings, dust and
## pop bursts, and the projectiles in flight. Nothing is created while playing.

const STREAKS: int = 48
const RINGS: int = 24
const BURSTS: int = 14
const SHOTS: int = 64
const NUMBERS: int = 14
const NUMBER_SECONDS: float = 0.9
const ARC_HEIGHT: float = 1.7

var _streaks: Array[MeshInstance3D] = []
var _streak_life: PackedFloat32Array = PackedFloat32Array()
var _streak_total: PackedFloat32Array = PackedFloat32Array()
var _streak_materials: Array[ShaderMaterial] = []
var _next_streak: int = 0
var _rings: Array[MeshInstance3D] = []
var _ring_life: PackedFloat32Array = PackedFloat32Array()
var _ring_size: PackedFloat32Array = PackedFloat32Array()
var _ring_materials: Array[ShaderMaterial] = []
var _next_ring: int = 0
var _bursts: Array[CPUParticles3D] = []
var _next_burst: int = 0
var _numbers: Array[Label3D] = []
var _number_life: PackedFloat32Array = PackedFloat32Array()
var _next_number: int = 0
var _marbles: MultiMesh = MultiMesh.new()
var _planes: MultiMesh = MultiMesh.new()
var _bombers: MultiMesh = MultiMesh.new()
var _jam_balls: MultiMesh = MultiMesh.new()
var _puddles: MultiMesh = MultiMesh.new()
## A soft dark spot on the floor under every marble, jam ball and plane in flight: the eye
## reads the arc and where it will land.
var _shadows: MultiMesh = MultiMesh.new()


func _ready() -> void:
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(1.0, 1.0, 1.0)
	for index: int in STREAKS:
		var streak: MeshInstance3D = MeshInstance3D.new()
		var material: ShaderMaterial = GameMaterials.glow(Color.WHITE)
		streak.mesh = box
		streak.material_override = material
		streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		streak.visible = false
		add_child(streak)
		_streaks.append(streak)
		_streak_materials.append(material)
		_streak_life.append(0.0)
		_streak_total.append(1.0)
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	for index: int in RINGS:
		var ring: MeshInstance3D = MeshInstance3D.new()
		var material: ShaderMaterial = GameMaterials.ring(Color.WHITE, 0.25)
		ring.mesh = plane
		ring.material_override = material
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.visible = false
		add_child(ring)
		_rings.append(ring)
		_ring_materials.append(material)
		_ring_life.append(0.0)
		_ring_size.append(1.0)
	for index: int in BURSTS:
		var burst: CPUParticles3D = _make_burst()
		add_child(burst)
		_bursts.append(burst)
	var font: Font = ThemeDB.get_project_theme().get_font(&"font", &"StatLabel")
	for index: int in NUMBERS:
		var number: Label3D = Label3D.new()
		number.font = font
		number.font_size = 64
		number.outline_size = 22
		number.outline_modulate = Color("2a2238")
		number.pixel_size = 0.0085
		number.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		number.no_depth_test = true
		number.render_priority = 4
		number.outline_render_priority = 3
		number.visible = false
		add_child(number)
		_numbers.append(number)
		_number_life.append(0.0)
	_add_shots(_marbles, ToyModels.marble())
	_add_shots(_planes, ToyModels.paper_plane())
	_add_shots(_bombers, ToyModels.bomber())
	_add_shots(_jam_balls, ToyModels.jam_ball())
	_add_shots(_puddles, ToyModels.puddle())
	_add_shadows()


## A glowing line that fades: a tracer, a beam or a water jet.
func streak(from: Vector3, to: Vector3, color: Color, width: float, seconds: float) -> void:
	var index: int = _next_streak
	_next_streak = (_next_streak + 1) % STREAKS
	var node: MeshInstance3D = _streaks[index]
	var length: float = maxf(from.distance_to(to), 0.01)
	node.visible = true
	node.position = (from + to) * 0.5
	var up: Vector3 = Vector3.UP if absf((to - from).normalized().y) < 0.95 else Vector3.RIGHT
	node.basis = Basis.looking_at(to - from, up).scaled(Vector3(width, width, length))
	_streak_materials[index].set_shader_parameter("color", color)
	_streak_materials[index].set_shader_parameter("fade", 1.0)
	_streak_life[index] = seconds
	_streak_total[index] = seconds


## A ring on the floor that grows to radius and fades.
func ring(at: Vector3, radius: float, color: Color, seconds: float = 0.35) -> void:
	var index: int = _next_ring
	_next_ring = (_next_ring + 1) % RINGS
	var node: MeshInstance3D = _rings[index]
	node.visible = true
	node.position = at
	node.scale = Vector3.ONE * 0.1
	_ring_materials[index].set_shader_parameter("color", color)
	_ring_life[index] = seconds
	_ring_size[index] = radius
	node.set_meta(&"total", seconds)


## A number that floats up and fades: coins from a bug, toys lost from the box.
func number(at: Vector3, text: String, color: Color, big: bool = false) -> void:
	var index: int = _next_number
	_next_number = (_next_number + 1) % NUMBERS
	var label: Label3D = _numbers[index]
	label.text = text
	label.modulate = color
	label.position = at
	label.scale = Vector3.ONE * (1.7 if big else 1.0)
	label.visible = true
	_number_life[index] = NUMBER_SECONDS


## A puff of small pieces: dust when a brick lands, bits when a bug pops.
func burst(at: Vector3, color: Color, amount: int = 10, speed: float = 2.2) -> void:
	if Juice.reduced_motion:
		amount = mini(amount, 4)
	var emitter: CPUParticles3D = _bursts[_next_burst]
	_next_burst = (_next_burst + 1) % BURSTS
	emitter.position = at
	emitter.amount = maxi(amount, 1)
	emitter.color = color
	emitter.initial_velocity_min = speed * 0.5
	emitter.initial_velocity_max = speed
	emitter.restart()
	emitter.emitting = true


func update(combat: TdCombat, alpha: float, delta: float) -> void:
	for index: int in STREAKS:
		if _streak_life[index] <= 0.0:
			continue
		_streak_life[index] -= delta
		if _streak_life[index] <= 0.0:
			_streaks[index].visible = false
		else:
			var fade: float = _streak_life[index] / _streak_total[index]
			_streak_materials[index].set_shader_parameter("fade", fade)
	for index: int in RINGS:
		if _ring_life[index] <= 0.0:
			continue
		_ring_life[index] -= delta
		var node: MeshInstance3D = _rings[index]
		if _ring_life[index] <= 0.0:
			node.visible = false
			continue
		var total: float = node.get_meta(&"total", 0.35)
		var t: float = 1.0 - _ring_life[index] / total
		var size: float = _ring_size[index] * (1.0 - (1.0 - t) * (1.0 - t))
		node.scale = Vector3(size, 1.0, size)
		_ring_materials[index].set_shader_parameter("fade", 1.0 - t)
	for index: int in NUMBERS:
		if _number_life[index] <= 0.0:
			continue
		_number_life[index] -= delta
		var label: Label3D = _numbers[index]
		if _number_life[index] <= 0.0:
			label.visible = false
			continue
		label.position.y += delta * 1.1
		var left: float = minf(_number_life[index] / NUMBER_SECONDS * 2.0, 1.0)
		label.modulate.a = left
		label.outline_modulate.a = left
	_draw_shots(combat, alpha)
	_draw_puddles(combat.puddles)


func _draw_shots(combat: TdCombat, alpha: float) -> void:
	var marbles: int = 0
	var planes: int = 0
	var bombers: int = 0
	var jams: int = 0
	var shadows: int = 0
	for slot: int in combat.shot_count:
		var at: int = slot * TdCombat.STRIDE
		var data: PackedFloat32Array = combat.shot_data
		var x: float = lerpf(data[at + TdCombat.F_PREV_X], data[at + TdCombat.F_X], alpha)
		var y: float = lerpf(data[at + TdCombat.F_PREV_Y], data[at + TdCombat.F_Y], alpha)
		var dx: float = data[at + TdCombat.F_TO_X] - x
		var dy: float = data[at + TdCombat.F_TO_Y] - y
		var kind: int = combat.shot_kind[slot]
		if kind == TdCombat.Shot.MARBLE or kind == TdCombat.Shot.JAM:
			var t: float = data[at + TdCombat.F_PROGRESS]
			var height: float = 0.9 + sin(t * PI) * ARC_HEIGHT - t * 0.75
			var place: Transform3D = Transform3D(Basis.IDENTITY, RoomSpace.world(x, y, height))
			shadows = _shadow(shadows, x, y, 0.42 - height * 0.08)
			if kind == TdCombat.Shot.JAM and jams < SHOTS:
				_jam_balls.set_instance_transform(jams, place)
				jams += 1
			elif kind == TdCombat.Shot.MARBLE and marbles < SHOTS:
				_marbles.set_instance_transform(marbles, place)
				marbles += 1
			continue
		var basis: Basis = Basis(Vector3.UP, atan2(dx, dy))
		var place: Transform3D = Transform3D(basis, RoomSpace.world(x, y, 1.35))
		shadows = _shadow(shadows, x, y, 0.34)
		if kind == TdCombat.Shot.BOMBER and bombers < SHOTS:
			_bombers.set_instance_transform(bombers, place)
			bombers += 1
		elif kind == TdCombat.Shot.PLANE and planes < SHOTS:
			_planes.set_instance_transform(planes, place)
			planes += 1
	_marbles.visible_instance_count = marbles
	_planes.visible_instance_count = planes
	_bombers.visible_instance_count = bombers
	_jam_balls.visible_instance_count = jams
	_shadows.visible_instance_count = shadows


## Jam on the floor: grows quickly, dries up at the end.
func _draw_puddles(puddles: TdPuddles) -> void:
	for slot: int in puddles.count:
		var left: float = float(puddles.ticks[slot])
		var age: float = float(puddles.total[slot]) - left
		var size: float = puddles.radius[slot] * minf(age / 5.0, 1.0) * minf(left / 12.0, 1.0)
		var turn: Basis = Basis(Vector3.UP, float(puddles.total[slot] + slot * 2))
		_puddles.set_instance_transform(
			slot,
			Transform3D(
				turn.scaled(Vector3(size, 1.0, size)),
				RoomSpace.world(puddles.x[slot], puddles.y[slot], 0.035 + float(slot) * 0.0006)
			)
		)
	_puddles.visible_instance_count = puddles.count


func _add_shots(multi: MultiMesh, mesh: Mesh) -> void:
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = SHOTS
	for index: int in SHOTS:
		multi.set_instance_color(index, Color.WHITE)
	multi.visible_instance_count = 0
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = GameMaterials.plastic()
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)


func _shadow(count: int, x: float, y: float, size: float) -> int:
	if count >= SHOTS:
		return count
	var flat: Basis = Basis.IDENTITY.scaled(Vector3(size, 1.0, size))
	_shadows.set_instance_transform(count, Transform3D(flat, RoomSpace.world(x, y, 0.04)))
	return count + 1


func _add_shadows() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	_shadows.transform_format = MultiMesh.TRANSFORM_3D
	_shadows.mesh = plane
	_shadows.instance_count = SHOTS
	_shadows.visible_instance_count = 0
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = GameMaterials.BLOB
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = _shadows
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)


func _make_burst() -> CPUParticles3D:
	var burst_node: CPUParticles3D = CPUParticles3D.new()
	burst_node.emitting = false
	burst_node.one_shot = true
	burst_node.explosiveness = 1.0
	burst_node.lifetime = 0.5
	burst_node.amount = 10
	burst_node.direction = Vector3.UP
	burst_node.spread = 75.0
	burst_node.gravity = Vector3(0.0, -6.0, 0.0)
	burst_node.scale_amount_min = 0.5
	burst_node.scale_amount_max = 1.0
	var curve: Curve = Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	burst_node.scale_amount_curve = curve
	var ball: SphereMesh = SphereMesh.new()
	ball.radius = 0.06
	ball.height = 0.12
	ball.radial_segments = 6
	ball.rings = 3
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.9
	ball.material = material
	burst_node.mesh = ball
	burst_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return burst_node
