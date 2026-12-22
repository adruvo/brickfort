class_name FxLayer
extends Node3D
## Short lived effects from pools: shots with a shape per toy, hits, splash rings, dust and
## pop bursts, and the projectiles in flight. Nothing is created while playing.

## How a shot looks (streak.gdshader) and how it lands (flash.gdshader).
enum Shape { DART, LASER, WATER, BLOB, LIGHTNING, TONGUE }
enum Hit { STAR, SPLASH, SPLAT, SPARKS, CLOUD }

const STREAKS: int = 48
const HITS: int = 28
const RINGS: int = 24
const BURSTS: int = 14
## Pops have pools of their own: in a crowd the hits of every toy would take the pieces and
## the puff of a pop before they were seen.
const POPS: int = 16
## Paper confetti: few emitters, each throws one whole cloud of cards.
const CONFETTI: int = 6
const CONFETTI_SECONDS: float = 2.0
const SHOTS: int = 64
const NUMBERS: int = 14
const NUMBER_SECONDS: float = 0.9
const ARC_HEIGHT: float = 1.7
## Small hits come at most this often in one cell. At triple speed thirty toys shoot into the same
## corner: every hit drawn, it would only flicker.
const HIT_REST: float = 0.14
const SMALL_HIT: float = 1.0
## Hits let the bug under them shine through.
const HIT_ALPHA: float = 0.72
const RING_FILL: float = 0.07

## Where the camera looks from, and whether the rug is shown on a phone (RoomView).
var eye: Vector3 = Vector3.UP
var portrait: bool = false

var _streaks: Array[MeshInstance3D] = []
var _streak_life: PackedFloat32Array = PackedFloat32Array()
var _streak_total: PackedFloat32Array = PackedFloat32Array()
var _streak_materials: Array[ShaderMaterial] = []
var _next_streak: int = 0
var _hits: Array[MeshInstance3D] = []
var _hit_life: PackedFloat32Array = PackedFloat32Array()
var _hit_total: PackedFloat32Array = PackedFloat32Array()
var _hit_materials: Array[ShaderMaterial] = []
var _next_hit: int = 0
## Seconds since the start, and when each cell may show the next small hit.
var _now: float = 0.0
var _hit_free: PackedFloat32Array = PackedFloat32Array()
var _rings: Array[MeshInstance3D] = []
var _ring_life: PackedFloat32Array = PackedFloat32Array()
var _ring_size: PackedFloat32Array = PackedFloat32Array()
var _ring_materials: Array[ShaderMaterial] = []
var _next_ring: int = 0
var _bursts: Array[CPUParticles3D] = []
var _next_burst: int = 0
var _next_pop: int = 0
var _confetti: Array[CPUParticles3D] = []
var _next_confetti: int = 0
## Effects that wait for a beat (the second drum of a boss): seconds left and what to do.
var _later_left: PackedFloat32Array = PackedFloat32Array()
var _later_calls: Array[Callable] = []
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
	_hit_free.resize(TdGrid.SIZE)
	var ribbon: PlaneMesh = PlaneMesh.new()
	ribbon.size = Vector2(1.0, 1.0)
	for index: int in STREAKS:
		var streak: MeshInstance3D = MeshInstance3D.new()
		var material: ShaderMaterial = GameMaterials.streak()
		streak.mesh = ribbon
		streak.material_override = material
		streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		streak.visible = false
		add_child(streak)
		_streaks.append(streak)
		_streak_materials.append(material)
		_streak_life.append(0.0)
		_streak_total.append(1.0)
	var card_mesh: QuadMesh = QuadMesh.new()
	card_mesh.size = Vector2(2.0, 2.0)
	for index: int in HITS + POPS:
		var flash: MeshInstance3D = MeshInstance3D.new()
		var material: ShaderMaterial = GameMaterials.flash()
		flash.mesh = card_mesh
		flash.material_override = material
		flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flash.visible = false
		add_child(flash)
		_hits.append(flash)
		_hit_materials.append(material)
		_hit_life.append(0.0)
		_hit_total.append(1.0)
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	for index: int in RINGS:
		var ring: MeshInstance3D = MeshInstance3D.new()
		var material: ShaderMaterial = GameMaterials.ring(Color.WHITE, RING_FILL)
		ring.mesh = plane
		ring.material_override = material
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.visible = false
		add_child(ring)
		_rings.append(ring)
		_ring_materials.append(material)
		_ring_life.append(0.0)
		_ring_size.append(1.0)
	for index: int in BURSTS + POPS:
		var burst: CPUParticles3D = _make_burst()
		add_child(burst)
		_bursts.append(burst)
	var card: Mesh = _paper_card()
	for index: int in CONFETTI:
		var emitter: CPUParticles3D = _make_confetti(card)
		add_child(emitter)
		_confetti.append(emitter)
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


## A shot on its way: a flat ribbon that faces the camera. The shape says which toy it was.
func streak(
	from: Vector3,
	to: Vector3,
	color: Color,
	width: float,
	seconds: float,
	shape: Shape = Shape.DART
) -> void:
	var index: int = _next_streak
	_next_streak = (_next_streak + 1) % STREAKS
	var node: MeshInstance3D = _streaks[index]
	var length: float = maxf(from.distance_to(to), 0.01)
	node.visible = true
	node.position = (from + to) * 0.5
	var way: Vector3 = (to - from) / length
	var side: Vector3 = way.cross(eye).normalized()
	if portrait:
		width *= 1.3
	node.basis = Basis(side * width, side.cross(-way), -way * length)
	var material: ShaderMaterial = _streak_materials[index]
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("alpha", color.a)
	material.set_shader_parameter("fade", 1.0)
	material.set_shader_parameter("style", shape)
	material.set_shader_parameter("span", length / width)
	_streak_life[index] = seconds
	_streak_total[index] = seconds


## A ring on the floor that grows to radius and fades.
func ring(at: Vector3, radius: float, color: Color, seconds: float = 0.35) -> void:
	_ring_in(_next_ring, at, radius, color, seconds)
	_next_ring = (_next_ring + 1) % RINGS


## Where a shot lands: a small card with the shape of the hit.
func hit(at: Vector3, radius: float, color: Color, kind: Hit, seconds: float = 0.2) -> void:
	var cell: Vector2i = RoomSpace.cell_of_world(at)
	if radius < SMALL_HIT and TdGrid.in_bounds(cell):
		var place: int = TdGrid.index_of(cell)
		if _hit_free[place] > _now:
			return
		_hit_free[place] = _now + HIT_REST
	_hit_in(_next_hit, at, radius, Color(color, color.a * HIT_ALPHA), kind, seconds)
	_next_hit = (_next_hit + 1) % HITS


func _hit_in(
	index: int, at: Vector3, radius: float, color: Color, kind: Hit, seconds: float
) -> void:
	var node: MeshInstance3D = _hits[index]
	node.visible = true
	node.position = at
	node.scale = Vector3.ONE * radius * (1.25 if portrait else 1.0)
	var material: ShaderMaterial = _hit_materials[index]
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("style", kind)
	material.set_shader_parameter("turn", float(index) * 0.77)
	material.set_shader_parameter("fade", 1.0)
	_hit_life[index] = seconds
	_hit_total[index] = seconds


## A bug that pops: bits of its color fly off and a cloud bursts where it stood. From pools of
## their own, so the hits around it cannot take them away.
func pop(at: Vector3, color: Color, bits: int, size: float, puff: float, puff_color: Color) -> void:
	_hit_in(HITS + _next_pop, at, puff, puff_color, Hit.CLOUD, 0.34)
	_burst_in(BURSTS + _next_pop, at, color, bits, 2.6, size)
	_next_pop = (_next_pop + 1) % POPS


func _ring_in(index: int, at: Vector3, radius: float, color: Color, seconds: float) -> void:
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


## A puff of small pieces: dust when a brick lands, bits when a bug pops. Size scales the
## pieces (dust of a boss is bigger).
func burst(
	at: Vector3, color: Color, amount: int = 10, speed: float = 2.2, size: float = 1.0
) -> void:
	_burst_in(_next_burst, at, color, amount, speed, size)
	_next_burst = (_next_burst + 1) % BURSTS


func _burst_in(
	index: int, at: Vector3, color: Color, amount: int, speed: float, size: float
) -> void:
	if Juice.reduced_motion:
		amount = mini(amount, 4)
	var emitter: CPUParticles3D = _bursts[index]
	emitter.position = at
	emitter.amount = maxi(amount, 1)
	emitter.color = color
	emitter.initial_velocity_min = speed * 0.5
	emitter.initial_velocity_max = speed
	emitter.scale_amount_min = 0.5 * size
	emitter.scale_amount_max = size
	emitter.restart()
	emitter.emitting = true


## A cloud of paper cards in these colors that flies up, flutters and sinks slowly.
## Speed is how high it goes (about half of it in units).
func confetti(at: Vector3, colors: Array[Color], amount: int, speed: float) -> void:
	if Juice.reduced_motion:
		amount = maxi(amount / 3, 4)
	var emitter: CPUParticles3D = _confetti[_next_confetti]
	_next_confetti = (_next_confetti + 1) % CONFETTI
	var ramp: Gradient = Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.offsets = PackedFloat32Array()
	ramp.colors = PackedColorArray()
	for index: int in colors.size():
		ramp.add_point(float(index) / float(colors.size()), colors[index])
	emitter.color_initial_ramp = ramp
	emitter.position = at
	emitter.amount = maxi(amount, 1)
	emitter.initial_velocity_min = speed * 0.6
	emitter.initial_velocity_max = speed
	emitter.restart()
	emitter.emitting = true


## Does this after a moment, for effects on the beat of a sound.
func later(seconds: float, action: Callable) -> void:
	_later_left.append(seconds)
	_later_calls.append(action)


func update(combat: TdCombat, alpha: float, delta: float) -> void:
	_now += delta
	for index: int in range(_later_left.size() - 1, -1, -1):
		_later_left[index] -= delta
		if _later_left[index] <= 0.0:
			var action: Callable = _later_calls[index]
			_later_left.remove_at(index)
			_later_calls.remove_at(index)
			action.call()
	for index: int in STREAKS:
		if _streak_life[index] <= 0.0:
			continue
		_streak_life[index] -= delta
		if _streak_life[index] <= 0.0:
			_streaks[index].visible = false
		else:
			var fade: float = _streak_life[index] / _streak_total[index]
			_streak_materials[index].set_shader_parameter("fade", fade)
	for index: int in _hits.size():
		if _hit_life[index] <= 0.0:
			continue
		_hit_life[index] -= delta
		_hits[index].visible = _hit_life[index] > 0.0
		_hit_materials[index].set_shader_parameter("fade", _hit_life[index] / _hit_total[index])
	for index: int in _rings.size():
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


func _make_confetti(card: Mesh) -> CPUParticles3D:
	var emitter: CPUParticles3D = CPUParticles3D.new()
	emitter.emitting = false
	emitter.one_shot = true
	emitter.explosiveness = 0.92
	emitter.lifetime = CONFETTI_SECONDS
	emitter.amount = 40
	emitter.mesh = card
	emitter.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	emitter.emission_sphere_radius = 0.35
	emitter.direction = Vector3.UP
	emitter.spread = 38.0
	emitter.gravity = Vector3(0.0, -4.5, 0.0)
	# Air holds paper: the cards slow down quickly and then sink slowly.
	emitter.damping_min = 2.6
	emitter.damping_max = 3.4
	emitter.particle_flag_rotate_y = true
	emitter.angle_min = 0.0
	emitter.angle_max = 360.0
	emitter.angular_velocity_min = -540.0
	emitter.angular_velocity_max = 540.0
	emitter.scale_amount_min = 0.8
	emitter.scale_amount_max = 1.3
	var curve: Curve = Curve.new()
	curve.add_point(Vector2(0.0, 0.4))
	curve.add_point(Vector2(0.08, 1.0))
	curve.add_point(Vector2(0.75, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	emitter.scale_amount_curve = curve
	emitter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return emitter


## A small card tilted half way up, so it flashes wide and thin while it turns.
static func _paper_card() -> Mesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half: Vector2 = Vector2(0.135, 0.08)
	var tilt: Basis = Basis(Vector3.RIGHT, deg_to_rad(50.0))
	var corners: Array[Vector3] = [
		tilt * Vector3(-half.x, 0.0, -half.y),
		tilt * Vector3(half.x, 0.0, -half.y),
		tilt * Vector3(half.x, 0.0, half.y),
		tilt * Vector3(-half.x, 0.0, half.y),
	]
	tool.set_normal(tilt * Vector3.UP)
	for index: int in [0, 1, 2, 0, 2, 3]:
		tool.add_vertex(corners[index])
	var mesh: ArrayMesh = tool.commit()
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 0.55
	material.emission_enabled = true
	material.emission = Color(0.25, 0.25, 0.25)
	mesh.surface_set_material(0, material)
	return mesh
