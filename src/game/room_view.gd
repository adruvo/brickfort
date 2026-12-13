class_name RoomView
extends Node3D
## The 3D toy room: scenery, camera, light and the layers that draw a TdSim. The camera
## is fixed and tilted; fit() frames the rug inside the part of the screen the HUD
## leaves free, in portrait and in landscape.

const FOV: float = 30.0
const PITCH: float = deg_to_rad(57.0)
const SHAKE_SCALE: float = 0.006
## Bugs worth less pop without a number, a line of ants would drown the rug in them.
const NUMBER_FROM_COINS: float = 6.0

var bricks: BrickLayer = BrickLayer.new()
var toys: ToyLayer = ToyLayer.new()
var enemies: EnemyLayer = EnemyLayer.new()
var fx: FxLayer = FxLayer.new()
var path: PathLayer = PathLayer.new(Color("5a3a22"), 0.5)
var preview: PathLayer = PathLayer.new(Color("1d6fe0"), 0.95)
var camera: Camera3D = Camera3D.new()

var _sim: TdSim
var _yaw: float = 0.0
var _target: Vector3 = Vector3.ZERO
var _distance: float = 30.0
var _aspect: float = 1.0
var _sun: DirectionalLight3D = DirectionalLight3D.new()


func _ready() -> void:
	RoomDecor.build(self)
	for layer: Node3D in [path, preview, bricks, toys, enemies, fx]:
		add_child(layer)
	preview.position.y = 0.01
	camera.fov = FOV
	camera.near = 1.0
	camera.far = 140.0
	add_child(camera)
	camera.make_current()
	_sun.rotation = Vector3(deg_to_rad(-40.0), deg_to_rad(-128.0), 0.0)
	_sun.light_color = Color("fff0d6")
	_sun.light_energy = 0.95
	_sun.shadow_enabled = true
	_sun.shadow_blur = 1.6
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 60.0
	add_child(_sun)
	var world: WorldEnvironment = WorldEnvironment.new()
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("2a2238")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("aab4d8")
	environment.ambient_light_energy = 0.5
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_white = 2.2
	world.environment = environment
	add_child(world)
	add_child(_dust_motes())
	_apply_camera()


func bind(sim: TdSim) -> void:
	_sim = sim
	bricks.sync(sim.grid, false)
	toys.sync(sim.combat, false)
	show_current_path()


## Redraws bricks and toys after the sim changed. New bricks get a dust puff.
## Returns how many brick cells and toys are new, as Vector2i(bricks, toys).
func refresh() -> Vector2i:
	var fresh: Array[Vector2i] = bricks.sync(_sim.grid)
	for cell: Vector2i in fresh:
		fx.burst(RoomSpace.cell_center(cell, 0.1), Color("e9dcc0"), 7, 2.0)
	var changed: Array[Vector2i] = toys.sync(_sim.combat)
	for cell: Vector2i in changed:
		fx.burst(RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT + 0.3), GameColors.GOLD, 8, 2.6)
	show_current_path()
	return Vector2i(fresh.size(), changed.size())


func show_current_path() -> void:
	var entries: Array[int] = []
	for entry: int in TdGrid.ENTRIES.size():
		if _sim.entry_active(entry):
			entries.append(entry)
	path.show_paths(_sim.grid, _sim.grid.dist, entries)


## Path the bugs would take with these extra bricks. Empty list hides the preview.
func show_preview_path(cells: Array[Vector2i]) -> void:
	if cells.is_empty():
		preview.hide_paths()
		return
	var entries: Array[int] = []
	for entry: int in TdGrid.ENTRIES.size():
		if _sim.entry_active(entry):
			entries.append(entry)
	preview.show_paths(_sim.grid, _sim.grid.field_with(cells), entries)


## Visual side of one sim event.
func play_event(events: TdEvents, index: int) -> void:
	var a: float = events.value(index, 0)
	var x: float = events.value(index, 1)
	var y: float = events.value(index, 2)
	var d: float = events.value(index, 3)
	match events.kind_at(index):
		TdEvents.Kind.FIRE:
			_play_fire(int(a), x, y, d > 0.5)
		TdEvents.Kind.IMPACT:
			var marble: bool = int(a) == TdCombat.Shot.MARBLE
			var color: Color = Color("9db8ff") if marble else Color("fff3c4")
			fx.ring(RoomSpace.world(x, y, 0.06 if marble else 1.3), d, color)
			fx.burst(RoomSpace.world(x, y, 0.2 if marble else 1.3), color, 6, 2.4)
		TdEvents.Kind.DIED:
			var kind: int = int(a)
			var height: float = EnemyModels.DRAW_HEIGHT[kind] + 0.2
			var bits: int = 22 if EnemyCatalog.is_boss(kind) else 6
			fx.burst(RoomSpace.world(x, y, height), _enemy_color(kind), bits, 2.6)
			if d >= NUMBER_FROM_COINS:
				var coins: String = "+%d" % roundi(d * _sim.mods.coin_mult)
				var at: Vector3 = RoomSpace.world(x, y, height + 0.7)
				fx.number(at, coins, GameColors.GOLD, EnemyCatalog.is_boss(kind))
		TdEvents.Kind.LEAKED:
			fx.ring(RoomSpace.world(x, y, 0.7), 1.3, Color("ff5a5a"), 0.45)
			fx.number(RoomSpace.world(x, y, 1.5), "-%d" % int(d), Color("ff6b6b"), true)
		TdEvents.Kind.STUD_COINS:
			fx.burst(RoomSpace.world(x, y, RoomSpace.BRICK_HEIGHT + 0.4), GameColors.GOLD, 5, 2.2)
			fx.number(RoomSpace.world(x, y, 1.3), "+%d" % int(d), GameColors.GOLD)


func frame(alpha: float, delta: float, shake: Vector2 = Vector2.ZERO) -> void:
	toys.update(_sim.combat, delta)
	enemies.update(_sim.enemies, alpha, delta)
	fx.update(_sim.combat, alpha, delta)
	camera.h_offset = shake.x * SHAKE_SCALE
	camera.v_offset = shake.y * SHAKE_SCALE


## Frames the rug inside free (fractions of the screen, 0 to 1). In landscape the room
## is seen from the side so the long axis of the rug runs across the screen.
func fit(free: Rect2, aspect: float, sideways: bool, zoom: float = 1.0) -> void:
	_aspect = aspect
	_yaw = PI * 0.5 if sideways else 0.0
	_target = Vector3.ZERO
	_distance = 30.0
	for pass_index: int in 10:
		_apply_camera()
		var box: Rect2 = _projected_bounds()
		var grow: float = maxf(box.size.x / free.size.x, box.size.y / free.size.y)
		_distance *= lerpf(1.0, grow, 0.9)
		_apply_camera()
		box = _projected_bounds()
		var offset: Vector2 = box.get_center() - free.get_center()
		var span: float = 2.0 * _distance * tan(deg_to_rad(FOV) * 0.5)
		var right: Vector3 = camera.global_basis.x
		var ahead: Vector3 = Vector3(-camera.global_basis.z.x, 0.0, -camera.global_basis.z.z)
		_target += right * offset.x * span * _aspect
		_target += ahead.normalized() * -offset.y * span / sin(PITCH)
	_distance /= zoom
	_sun.directional_shadow_max_distance = _distance + 14.0
	_apply_camera()


## Where a world point lands on the screen, as fractions (0 to 1).
func screen_fraction(point: Vector3) -> Vector2:
	var local: Vector3 = camera.global_transform.affine_inverse() * point
	var depth: float = maxf(-local.z, 0.001)
	var half: float = tan(deg_to_rad(FOV) * 0.5)
	return Vector2(
		0.5 + local.x / depth / (half * _aspect) * 0.5, 0.5 - local.y / depth / half * 0.5
	)


## The cell under a screen point. Brick tops win over the floor behind them.
## Returns (-1, -1) outside the rug.
func pick_cell(fraction: Vector2, brick_tops: bool = true) -> Vector2i:
	var half: float = tan(deg_to_rad(FOV) * 0.5)
	var local: Vector3 = Vector3(
		(fraction.x - 0.5) * 2.0 * half * _aspect, (0.5 - fraction.y) * 2.0 * half, -1.0
	)
	var origin: Vector3 = camera.global_position
	var direction: Vector3 = (camera.global_basis * local).normalized()
	if direction.y >= -0.001:
		return Vector2i(-1, -1)
	var heights: Array[float] = [0.0]
	if brick_tops:
		heights.push_front(RoomSpace.BRICK_HEIGHT)
	for height: float in heights:
		var point: Vector3 = origin + direction * ((height - origin.y) / direction.y)
		var cell: Vector2i = RoomSpace.cell_of_world(point)
		if not TdGrid.in_bounds(cell):
			continue
		if height == 0.0 or (_sim != null and _sim.grid.is_brick(cell)):
			return cell
	return Vector2i(-1, -1)


func _apply_camera() -> void:
	var back: Vector3 = Vector3(sin(_yaw) * cos(PITCH), sin(PITCH), cos(_yaw) * cos(PITCH))
	camera.position = _target + back * _distance
	camera.look_at(_target, Vector3.UP)


func _projected_bounds() -> Rect2:
	var box: Rect2 = Rect2()
	var first: bool = true
	var half: Vector2 = RoomSpace.HALF + Vector2(0.55, 0.6)
	for x: float in [-half.x, half.x]:
		for z: float in [-half.y, half.y + 0.5]:
			for y: float in [0.0, 1.0]:
				var at: Vector2 = screen_fraction(Vector3(x, y, z))
				if first:
					box = Rect2(at, Vector2.ZERO)
					first = false
				else:
					box = box.expand(at)
	return box


func _play_fire(tower_index: int, x: float, y: float, crit: bool) -> void:
	if tower_index < 0 or tower_index >= _sim.combat.towers.size():
		return
	var tower: TdTower = _sim.combat.towers[tower_index]
	toys.fire(tower)
	var from: Vector3 = RoomSpace.cell_center(tower.cell, RoomSpace.BRICK_HEIGHT + 0.6)
	var to: Vector3 = RoomSpace.world(x, y, 0.2)
	var muzzle: Vector3 = from + (to - from).normalized() * 0.45
	match tower.toy:
		ToyCatalog.Toy.SOLDIER:
			var color: Color = Color("fff3a8") if not crit else Color("ff9d3c")
			fx.streak(muzzle, to, color, 0.05 if not crit else 0.09, 0.09)
		ToyCatalog.Toy.ROBOT:
			var reach: float = _sim.combat.reach_of(tower)
			var flat: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z).normalized()
			var end: Vector3 = Vector3(from.x, 0.25, from.z) + flat * reach
			fx.streak(muzzle + Vector3(0.0, 0.15, 0.0), end, Color("ff4d4d"), 0.2, 0.22)
			fx.streak(muzzle + Vector3(0.0, 0.15, 0.0), end, Color("ffd6d6"), 0.07, 0.22)
		ToyCatalog.Toy.WATER:
			fx.streak(muzzle - Vector3(0.0, 0.15, 0.0), to, Color("7fd0ff"), 0.08, 0.12)


func _enemy_color(kind: int) -> Color:
	match kind:
		EnemyCatalog.Kind.SPIDER:
			return GameColors.SPIDER.lightened(0.2)
		EnemyCatalog.Kind.BUNNY, EnemyCatalog.Kind.DUSTLING:
			return GameColors.BUNNY
		EnemyCatalog.Kind.BEETLE:
			return GameColors.BEETLE
		EnemyCatalog.Kind.WASP:
			return GameColors.WASP
	return GameColors.ANT_HEAD


func _dust_motes() -> CPUParticles3D:
	var motes: CPUParticles3D = CPUParticles3D.new()
	motes.amount = 46
	motes.lifetime = 9.0
	motes.preprocess = 9.0
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(6.0, 1.6, 8.0)
	motes.position = Vector3(0.0, 2.6, 0.0)
	motes.gravity = Vector3(0.05, -0.03, 0.04)
	motes.initial_velocity_min = 0.02
	motes.initial_velocity_max = 0.1
	motes.spread = 180.0
	motes.scale_amount_min = 0.5
	motes.scale_amount_max = 1.3
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, Color(1.0, 1.0, 1.0, 0.0))
	gradient.add_point(0.3, Color(1.0, 0.96, 0.82, 0.5))
	gradient.set_color(2, Color(1.0, 1.0, 1.0, 0.0))
	motes.color_ramp = gradient
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.09, 0.09)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.vertex_color_use_as_albedo = true
	var dot: GradientTexture2D = GradientTexture2D.new()
	var falloff: Gradient = Gradient.new()
	falloff.set_color(0, Color.WHITE)
	falloff.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	dot.gradient = falloff
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = 32
	dot.height = 32
	material.albedo_texture = dot
	quad.material = material
	motes.mesh = quad
	motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return motes
