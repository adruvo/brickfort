class_name HouseView
extends Node3D
## The house after dark, seen from the garden: one window per room. A lamp comes on behind one
## after the other, brighter and golden where the room was won on a high step, and the cart with
## the toys rolls home.

const WALL: Color = Color("5c5148")
const ROOF: Color = Color("3d3a3c")
const FRAME: Color = Color("8c8577")
const GRASS: Color = Color("36432f")
const STONE: Color = Color("6a675f")
const CURTAIN: Color = Color("5b4038")
const BARK: Color = Color("3a3029")
const WOOD: Color = Color("0b1012")
const DARK: Color = Color("0d1118")
const LIT: Color = Color("d99a4e")
const GOLDEN: Color = Color("ffc65a")
## Where the window of each room is, and its size. The garden has the lantern at the path.
const WINDOWS: Array[Rect2] = [
	Rect2(-1.9, 2.95, 1.1, 1.1),
	Rect2(-1.9, 0.95, 1.5, 1.1),
	Rect2(1.9, 2.95, 1.1, 1.1),
	Rect2(0.0, 4.45, 0.95, 0.95),
	Rect2(4.1, 1.55, 0.6, 0.7),
	Rect2(2.4, 0.34, 0.8, 0.34),
]
const ROLL_SECONDS: float = 7.5
const FIRST_LIGHT: float = 1.2
const NEXT_LIGHT: float = 0.9
## The camera comes this much closer while the wagon rolls home.
const DOLLY: float = 3.5

## Which rooms shine golden, by RoomCatalog.Room.
var golden: Array[bool] = [false, false, false, false, false, false]
## The window at the foot of the wall stays dark until somebody has been down there.
var cellar_lit: bool = false
## The wagon rolls home; without it the house stands alone.
var with_wagon: bool = true
var camera: Camera3D = Camera3D.new()

var _panes: Array[StandardMaterial3D] = []
var _lights: Array[OmniLight3D] = []
var _wagon: Node3D = Node3D.new()
var _time: float = 0.0
var _camera_from: Vector3 = Vector3.ZERO
var _camera_look: Vector3 = Vector3.ZERO


func _ready() -> void:
	GameMaterials.use(GameMaterials.NO_ROOM)
	var surface: ShaderMaterial = GameMaterials.surface()
	RoomDecor.add(self, _house(), surface)
	RoomDecor.add(self, _ground(), surface)
	RoomDecor.add(self, _trees(), surface)
	for room: int in RoomCatalog.COUNT:
		_add_window(room)
	RoomDecor.add(_wagon, WagonLayer.wagon_mesh(), surface)
	_wagon.scale = Vector3.ONE * 1.5
	_wagon.visible = with_wagon
	add_child(_wagon)
	var world: WorldEnvironment = WorldEnvironment.new()
	var night: Environment = Environment.new()
	night.background_mode = Environment.BG_COLOR
	night.background_color = Color("0c1220")
	night.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	night.ambient_light_color = Color("7f93bd")
	night.ambient_light_energy = 0.42
	night.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	night.tonemap_white = 2.5
	world.environment = night
	add_child(world)
	var moon: DirectionalLight3D = DirectionalLight3D.new()
	moon.rotation = Vector3(deg_to_rad(-34.0), deg_to_rad(-48.0), 0.0)
	moon.light_color = Color("a9bfe8")
	moon.light_energy = 1.1
	moon.shadow_enabled = true
	add_child(moon)
	var view: Dictionary = {
		"high": Color("0a1020"),
		"low": Color("2b3a55"),
		"land": Color("0b0f16"),
		"disc_tint": Color("dfe3da"),
		"disc_at": Vector2(0.33, 0.56),
		"disc_size": 0.03,
		"shape": Vector2(2.6, 1.0),
		"roofs": 0.0,
		"stars": 70.0,
	}
	var sky: QuadMesh = QuadMesh.new()
	sky.size = Vector2(104.0, 40.0)
	var back: MeshInstance3D = RoomDecor.add(
		self, sky, GameMaterials.lit(GameMaterials.SKY, view), false
	)
	back.position = Vector3(0.0, 13.0, -28.0)
	add_child(_fireflies())
	camera.fov = 34.0
	add_child(camera)
	camera.make_current()
	update(0.0)


## Moves the scene on. Everything is still with reduced motion, but the lights come on.
func update(delta: float) -> void:
	_time += delta
	for room: int in _panes.size():
		var since: float = _time - FIRST_LIGHT - NEXT_LIGHT * float(room)
		var lit: float = clampf(since * 2.5, 0.0, 1.0)
		if room == RoomCatalog.Room.CELLAR and not cellar_lit:
			lit = 0.0
		var tone: Color = GOLDEN if golden[room] else LIT
		_panes[room].albedo_color = DARK.lerp(tone, lit)
		_lights[room].light_energy = lit * (2.6 if golden[room] else 1.3)
	var still: bool = Juice.reduced_motion
	var closer: float = 0.0 if still else smoothstep(0.0, 1.0, _time / (ROLL_SECONDS + 3.0))
	camera.position = _camera_from.lerp(_camera_look, closer * DOLLY / 30.0)
	var way: float = 1.0 if still else smoothstep(0.0, 1.0, _time / ROLL_SECONDS)
	var from: Vector3 = Vector3(5.5, 0.0, 7.5)
	var turn: Vector3 = Vector3(1.6, 0.0, 5.0)
	var home: Vector3 = Vector3(1.1, 0.0, 2.2)
	var a: Vector3 = from.lerp(turn, way)
	var b: Vector3 = turn.lerp(home, way)
	var at: Vector3 = a.lerp(b, way)
	_wagon.position = at
	if way < 1.0 and not still:
		_wagon.position.y = absf(sin(_time * 5.0)) * 0.025
		var ahead: Vector3 = b - a
		_wagon.rotation.y = atan2(ahead.x, ahead.z)


## How many windows are lit by now.
func lit_count() -> int:
	var total: int = 0
	for room: int in RoomCatalog.COUNT if cellar_lit else RoomCatalog.HOUSE:
		total += 1 if _time > FIRST_LIGHT + NEXT_LIGHT * float(room) else 0
	return total


## Frames the house for the shape of the screen: portrait steps back.
func fit(aspect: float) -> void:
	var away: float = 25.0 if aspect >= 1.0 else 29.0
	var middle: Vector3 = Vector3(0.6, 0.6, 0.0) if aspect >= 1.0 else Vector3(0.7, 0.6, 0.0)
	_camera_from = middle + Vector3(1.5, 3.2, away)
	_camera_look = middle
	camera.position = _camera_from
	camera.look_at(middle, Vector3.UP)


func _add_window(room: int) -> void:
	var place: Rect2 = WINDOWS[room]
	var front: float = 1.03 if room != RoomCatalog.Room.GARDEN else 3.0
	var at: Vector3 = Vector3(place.position.x, place.position.y, front)
	var pane: StandardMaterial3D = _glow(DARK)
	if room == RoomCatalog.Room.GARDEN:
		var kit: MeshKit = MeshKit.new()
		kit.box(at, Vector3(0.42, 0.55, 0.42), Color.WHITE)
		RoomDecor.add(self, kit.commit(), pane, false)
	else:
		pane.albedo_texture = _lamp_light(room == RoomCatalog.Room.ATTIC)
		pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		var glass: QuadMesh = QuadMesh.new()
		glass.size = place.size
		RoomDecor.add(self, glass, pane, false).position = at + Vector3(0.0, 0.0, 0.03)
	_panes.append(pane)
	var light: OmniLight3D = OmniLight3D.new()
	light.position = at + Vector3(0.0, -0.1, 0.9)
	light.light_color = Color("ffb765")
	light.omni_range = 4.0
	light.light_energy = 0.0
	add_child(light)
	_lights.append(light)


## The light of a lamp on the back wall of a room: brightest in the middle. A round one ends in
## a circle.
static func _lamp_light(is_round: bool) -> GradientTexture2D:
	var fade: Gradient = Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.35, 0.96, 1.0])
	fade.colors = PackedColorArray(
		[Color.WHITE, Color(0.86, 0.74, 0.6), Color(0.42, 0.28, 0.2), Color(0.4, 0.26, 0.18)]
	)
	if is_round:
		fade.set_color(3, Color(0.4, 0.26, 0.18, 0.0))
	var light: GradientTexture2D = GradientTexture2D.new()
	light.gradient = fade
	light.fill = GradientTexture2D.FILL_RADIAL
	light.width = 128
	light.height = 128
	light.fill_from = Vector2(0.5, 0.5) if is_round else Vector2(0.56, 0.4)
	light.fill_to = Vector2(1.0, 0.5) if is_round else Vector2(1.2, 0.5)
	return light


## Fireflies over the lawn: small pale lights that drift and fade.
static func _fireflies() -> CPUParticles3D:
	var flies: CPUParticles3D = CPUParticles3D.new()
	flies.amount = 12
	flies.lifetime = 5.0
	flies.preprocess = 5.0
	flies.position = Vector3(1.0, 1.2, 4.0)
	flies.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flies.emission_box_extents = Vector3(7.0, 1.6, 3.0)
	flies.direction = Vector3.UP
	flies.spread = 180.0
	flies.gravity = Vector3.ZERO
	flies.initial_velocity_min = 0.08
	flies.initial_velocity_max = 0.3
	flies.scale_amount_min = 0.6
	flies.scale_amount_max = 1.2
	var curve: Curve = Curve.new()
	curve.add_point(Vector2(0.0, 0.0))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(0.7, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	flies.scale_amount_curve = curve
	var dot: SphereMesh = SphereMesh.new()
	dot.radius = 0.028
	dot.height = 0.056
	dot.radial_segments = 6
	dot.rings = 3
	dot.material = _glow(Color("c9d36a"))
	flies.mesh = dot
	flies.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if Juice.reduced_motion:
		flies.speed_scale = 0.2
	return flies


static func _glow(color: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	return material


## An old house of weathered boards on a stone foot, with a slate roof.
static func _house() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STONE)
	kit.box(Vector3(0.0, 0.2, 0.0), Vector3(6.6, 0.4, 2.2), STONE)
	kit.finish(MeshKit.Finish.WOOD)
	for row: int in 14:
		var tone: Color = WALL.darkened(0.05 * float((row * 7) % 4))
		var y: float = 0.4 + 0.26 * (float(row) + 0.5)
		kit.box(Vector3(0.0, y, 0.0), Vector3(6.4, 0.25, 2.0), tone)
		kit.box(Vector3(0.0, y - 0.1, 0.02), Vector3(6.42, 0.05, 2.03), tone.darkened(0.12))
	for row: int in 11:
		var wide: float = 5.9 - float(row) * 0.53
		var tone: Color = WALL.darkened(0.05 * float((row * 5) % 4))
		kit.box(Vector3(0.0, 4.17 + float(row) * 0.26, 0.0), Vector3(wide, 0.25, 1.96), tone)
	for side: float in [-1.0, 1.0]:
		kit.box(Vector3(side * 3.2, 2.2, 1.0), Vector3(0.18, 3.7, 0.12), FRAME)
		_roof(kit, side)
	kit.finish(MeshKit.Finish.STONE)
	kit.box(Vector3(-1.6, 6.6, -0.3), Vector3(0.7, 1.9, 0.7), Color("5f4740"))
	kit.box(Vector3(-1.6, 7.5, -0.3), Vector3(0.88, 0.16, 0.88), STONE)
	for pot: float in [-0.17, 0.17]:
		kit.cylinder(Vector3(-1.6 + pot, 7.72, -0.3), 0.12, 0.34, Color("6e4a38"), 9, 0.1)
	# The door with four panels, a brass knob and a worn step.
	kit.box(Vector3(1.1, 0.1, 1.5), Vector3(1.9, 0.2, 0.9), STONE)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(Vector3(1.1, 1.2, 1.02), Vector3(1.3, 2.0, 0.08), FRAME)
	kit.box(Vector3(1.1, 1.15, 1.07), Vector3(1.02, 1.86, 0.08), Color("2f3d3c"))
	for x: float in [-0.24, 0.24]:
		for y: float in [0.72, 1.6]:
			kit.box(Vector3(1.1 + x, y, 1.12), Vector3(0.36, 0.7, 0.03), Color("3a4a48"))
	kit.finish(MeshKit.Finish.BRASS)
	kit.ball(Vector3(1.5, 1.12, 1.16), Vector3.ONE * 0.055, GameColors.GOLD, 8, 5)
	kit.finish(MeshKit.Finish.WOOD)
	for room: int in RoomCatalog.COUNT:
		if room != RoomCatalog.Room.GARDEN:
			_frame(kit, room)
	return kit.commit()


## One side of the roof: rows of slates that overlap.
static func _roof(kit: MeshKit, side: float) -> void:
	var lean: Basis = Basis(Vector3.BACK, side * -0.79)
	var middle: Vector3 = Vector3(side * 1.82, 5.55, 0.1)
	kit.finish(MeshKit.Finish.WOOD)
	kit.box(middle, Vector3(5.3, 0.16, 2.9), ROOF.darkened(0.3), lean)
	kit.finish(MeshKit.Finish.STONE)
	for row: int in 12:
		for slate: int in 5:
			var along: float = side * (-2.42 + 0.44 * float(row))
			var z: float = -1.17 + 0.585 * float(slate) + (0.1 if row % 2 == 0 else -0.1)
			var tone: Color = ROOF.lightened(0.05 * float((row * 3 + slate * 5) % 4))
			var up: Vector3 = lean * Vector3(along, 0.13, 0.0)
			var tilt: Basis = lean * Basis(Vector3.BACK, side * 0.07)
			kit.box(middle + up + Vector3(0.0, 0.0, z), Vector3(0.5, 0.05, 0.57), tone, tilt)


## The frame, the bars and the sill of a window.
static func _frame(kit: MeshKit, room: int) -> void:
	var place: Rect2 = WINDOWS[room]
	var at: Vector3 = Vector3(place.position.x, place.position.y, 1.0)
	if room == RoomCatalog.Room.ATTIC:
		kit.cylinder(at, 0.58, 0.07, FRAME, 24, -1.0, ToyModels.FORWARD)
	else:
		kit.box(at, Vector3(place.size.x + 0.2, place.size.y + 0.2, 0.07), FRAME)
		var sill: Vector3 = at + Vector3(0.0, -place.size.y * 0.5 - 0.1, 0.12)
		kit.box(sill, Vector3(place.size.x + 0.4, 0.08, 0.26), FRAME)
		_curtains(kit, at, place.size)
	kit.box(at + Vector3(0.0, 0.0, 0.1), Vector3(0.05, place.size.y, 0.06), FRAME)
	kit.box(at + Vector3(0.0, 0.0, 0.1), Vector3(place.size.x, 0.05, 0.06), FRAME)


## Heavy curtains, drawn to the sides, in folds.
static func _curtains(kit: MeshKit, at: Vector3, size: Vector2) -> void:
	kit.finish(MeshKit.Finish.CLOTH)
	for side: float in [-1.0, 1.0]:
		for fold: int in 3:
			var x: float = side * (size.x * 0.5 - 0.05 - 0.07 * float(fold))
			var long: float = size.y - 0.05 * float(fold)
			var middle: Vector3 = at + Vector3(x, (size.y - long) * 0.5, 0.07)
			kit.cylinder(middle, 0.045, long, CURTAIN.darkened(0.14 * float(fold % 2)), 6)
	kit.finish(MeshKit.Finish.WOOD)


static func _ground() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.CLOTH)
	kit.box(Vector3(0.0, -0.1, 0.0), Vector3(90.0, 0.2, 60.0), GRASS)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for tuft: int in 260:
		var root: Vector3 = Vector3(rng.randf_range(-15.0, 15.0), 0.0, rng.randf_range(1.6, 11.0))
		var tone: Color = GRASS.lightened(rng.randf_range(0.0, 0.16))
		for blade: int in 5:
			var side: Vector3 = Vector3(rng.randf_range(-1.0, 1.0), 0.0, rng.randf_range(-1.0, 1.0))
			var tip: Vector3 = root + side * 0.17 + Vector3(0.0, rng.randf_range(0.12, 0.34), 0.0)
			kit.rod(root + side * 0.05, tip, 0.018, 0.003, tone, 3)
	kit.finish(MeshKit.Finish.STONE)
	# Stepping stones from the sandbox to the door.
	for stone: int in 9:
		var t: float = float(stone) / 8.0
		var at: Vector3 = Vector3(5.5, 0.0, 7.5).lerp(Vector3(1.6, 0.0, 5.0), t).lerp(
			Vector3(1.6, 0.0, 5.0).lerp(Vector3(1.1, 0.0, 2.2), t), t
		)
		kit.cylinder(at + Vector3(0.0, 0.02, 0.0), 0.55, 0.06, STONE, 9, 0.5)
	kit.finish(MeshKit.Finish.WOOD)
	for side: float in [-1.0, 1.0]:
		for plank: int in 9:
			var x: float = side * (5.0 + float(plank) * 0.75)
			var high: float = 1.3 + 0.12 * float((plank * 7) % 3)
			kit.box(Vector3(x, high * 0.5, -0.6), Vector3(0.6, high, 0.08), GardenDecor.FENCE)
		kit.box(Vector3(side * 8.0, 0.9, -0.7), Vector3(7.0, 0.13, 0.1), GardenDecor.FENCE)
	# The post of the lantern.
	kit.finish(MeshKit.Finish.STEEL)
	var iron: Color = Color("4a4d52")
	kit.cylinder(Vector3(4.1, 0.62, 3.0), 0.05, 1.25, iron, 8)
	kit.cylinder(Vector3(4.1, 1.98, 3.0), 0.38, 0.24, iron, 6, 0.06)
	kit.box(Vector3(4.1, 1.24, 3.0), Vector3(0.52, 0.06, 0.52), iron)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var post: Vector3 = Vector3(4.1 + corner.x * 0.23, 1.55, 3.0 + corner.y * 0.23)
		kit.box(post, Vector3(0.035, 0.62, 0.035), iron)
	return kit.commit()


## Bare trees behind the fence and beside the house.
static func _trees() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.WOOD)
	var spots: Array[Vector3] = [
		Vector3(-7.0, 0.0, -1.8),
		Vector3(8.2, 0.0, -3.0),
		Vector3(-11.5, 0.0, -5.0),
		Vector3(13.0, 0.0, -6.0)
	]
	for index: int in spots.size():
		_branch(
			kit, spots[index], Vector3(0.05, 1.0, 0.0), 2.4 + 0.3 * float(index % 2), 0.24, 0, index
		)
	# A wood far behind the fence.
	kit.finish(MeshKit.Finish.CLOTH)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	for tree: int in 90:
		var at: Vector3 = Vector3(-34.0 + 0.77 * float(tree), 0.0, rng.randf_range(-25.0, -21.0))
		var high: float = rng.randf_range(2.2, 4.6)
		for tier: int in 6:
			var up: float = high * (0.16 + 0.14 * float(tier))
			var wide: float = high * (0.2 - 0.028 * float(tier)) * rng.randf_range(0.85, 1.1)
			kit.cylinder(at + Vector3(0.0, up, 0.0), wide, high * 0.26, WOOD, 6, wide * 0.2)
	return kit.commit()


## A branch with smaller ones at its end. turned: which of the trees, so no two are alike.
static func _branch(
	kit: MeshKit, from: Vector3, way: Vector3, long: float, thick: float, depth: int, turned: int
) -> void:
	var to: Vector3 = from + way.normalized() * long
	kit.rod(from, to, thick, thick * 0.66, BARK, 7 if depth < 2 else 4)
	if depth == 4:
		return
	for index: int in 3 if depth < 3 else 2:
		var angle: float = TAU * float(index) / 3.0 + float(turned) * 1.3 + float(depth) * 0.9
		var out: Vector3 = Vector3(cos(angle), 0.0, sin(angle) * 0.6)
		var next: Vector3 = way.normalized() * 0.9 + out * (0.55 + 0.08 * float(index))
		_branch(kit, to, next, long * 0.7, thick * 0.6, depth + 1, turned + index)
