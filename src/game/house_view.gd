class_name HouseView
extends Node3D
## The house in the evening, seen from the garden: one window per room. Windows light up one
## after the other, golden where the room was won on a high step, and the wagon with the
## toys rolls home.

const WALL: Color = Color("a8764f")
const ROOF: Color = Color("b23a3a")
const FRAME: Color = Color("e8dcc8")
const GRASS: Color = Color("2f6b4a")
const DARK: Color = Color("2a2a4a")
const LIT: Color = Color("ffdf9a")
const GOLDEN: Color = Color("ffb400")
## Where the window of each room is, and its size. The garden has the lantern at the path.
const WINDOWS: Array[Rect2] = [
	Rect2(-1.9, 2.75, 1.1, 1.1),
	Rect2(-1.9, 0.95, 1.5, 1.1),
	Rect2(1.9, 2.75, 1.1, 1.1),
	Rect2(0.0, 4.45, 0.95, 0.95),
	Rect2(4.1, 1.55, 0.6, 0.7),
]
const ROLL_SECONDS: float = 7.5
const FIRST_LIGHT: float = 1.2
const NEXT_LIGHT: float = 0.9

## Which rooms shine golden, by RoomCatalog.Room.
var golden: Array[bool] = [false, false, false, false, false]
## The wagon rolls home; without it the house stands alone.
var with_wagon: bool = true
var camera: Camera3D = Camera3D.new()

var _panes: Array[StandardMaterial3D] = []
var _lights: Array[OmniLight3D] = []
var _wagon: Node3D = Node3D.new()
var _time: float = 0.0


func _ready() -> void:
	RoomDecor.add(self, _house(), GameMaterials.matte())
	RoomDecor.add(self, _ground(), GameMaterials.matte())
	for room: int in RoomCatalog.COUNT:
		_add_window(room)
	RoomDecor.add(_wagon, WagonLayer.wagon_mesh(), GameMaterials.plastic())
	_wagon.scale = Vector3.ONE * 1.5
	_wagon.visible = with_wagon
	add_child(_wagon)
	var sky: WorldEnvironment = WorldEnvironment.new()
	var evening: Environment = Environment.new()
	evening.background_mode = Environment.BG_COLOR
	evening.background_color = Color("3a3570")
	evening.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	evening.ambient_light_color = Color("8f8fd6")
	evening.ambient_light_energy = 0.5
	evening.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	evening.glow_enabled = false
	sky.environment = evening
	add_child(sky)
	var moon: DirectionalLight3D = DirectionalLight3D.new()
	moon.rotation = Vector3(deg_to_rad(-38.0), deg_to_rad(40.0), 0.0)
	moon.light_color = Color("c9c8ff")
	moon.light_energy = 0.4
	moon.shadow_enabled = true
	add_child(moon)
	RoomDecor.add(self, _stars(), _glow(Color("fff8d8")))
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
		var tone: Color = GOLDEN if golden[room] else LIT
		_panes[room].albedo_color = DARK.lerp(tone, lit)
		_lights[room].light_energy = lit * (0.9 if golden[room] else 0.35)
	var still: bool = Juice.reduced_motion
	var way: float = 1.0 if still else smoothstep(0.0, 1.0, _time / ROLL_SECONDS)
	var from: Vector3 = Vector3(5.5, 0.0, 7.5)
	var turn: Vector3 = Vector3(1.6, 0.0, 5.0)
	var home: Vector3 = Vector3(1.1, 0.0, 2.2)
	var a: Vector3 = from.lerp(turn, way)
	var b: Vector3 = turn.lerp(home, way)
	var at: Vector3 = a.lerp(b, way)
	_wagon.position = at
	if way < 1.0 and not still:
		_wagon.position.y = absf(sin(_time * 9.0)) * 0.05
		var ahead: Vector3 = b - a
		_wagon.rotation.y = atan2(ahead.x, ahead.z)


## How many windows are lit by now.
func lit_count() -> int:
	var total: int = 0
	for room: int in _panes.size():
		total += 1 if _time > FIRST_LIGHT + NEXT_LIGHT * float(room) else 0
	return total


## Frames the house for the shape of the screen: portrait steps back.
func fit(aspect: float) -> void:
	var away: float = 25.0 if aspect >= 1.0 else 29.0
	var middle: Vector3 = Vector3(0.6, 0.6, 0.0) if aspect >= 1.0 else Vector3(0.7, 0.6, 0.0)
	camera.position = middle + Vector3(1.5, 3.2, away)
	camera.look_at(middle, Vector3.UP)


func _add_window(room: int) -> void:
	var place: Rect2 = WINDOWS[room]
	var front: float = 1.03 if room != RoomCatalog.Room.GARDEN else 3.0
	var kit: MeshKit = MeshKit.new()
	var at: Vector3 = Vector3(place.position.x, place.position.y, front)
	if room == RoomCatalog.Room.ATTIC:
		kit.cylinder(at, place.size.x * 0.5, 0.06, Color.WHITE, 24, -1.0, ToyModels.FORWARD)
	elif room == RoomCatalog.Room.GARDEN:
		kit.box(at, Vector3(0.42, 0.55, 0.42), Color.WHITE)
	else:
		kit.box(at, Vector3(place.size.x, place.size.y, 0.06), Color.WHITE)
	var pane: StandardMaterial3D = _glow(DARK)
	RoomDecor.add(self, kit.commit(), pane)
	_panes.append(pane)
	var light: OmniLight3D = OmniLight3D.new()
	light.position = at + Vector3(0.0, -0.1, 0.9)
	light.light_color = Color("ffc870")
	light.omni_range = 4.0
	light.light_energy = 0.0
	add_child(light)
	_lights.append(light)


static func _glow(color: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	return material


static func _house() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	# Walls out of toy bricks, every other row a shade darker.
	for row: int in 8:
		var tone: Color = WALL if row % 2 == 0 else WALL.darkened(0.07)
		kit.box(Vector3(0.0, 0.25 + float(row) * 0.5, 0.0), Vector3(6.4, 0.49, 2.0), tone)
	for row: int in 7:
		var wide: float = 5.6 - float(row) * 0.8
		var tone: Color = WALL if row % 2 == 0 else WALL.darkened(0.07)
		kit.box(Vector3(0.0, 4.2 + float(row) * 0.4, 0.0), Vector3(wide, 0.4, 1.96), tone)
	for side: float in [-1.0, 1.0]:
		var lean: Basis = Basis(Vector3.BACK, side * -0.79)
		kit.box(Vector3(side * 1.82, 5.55, 0.1), Vector3(5.3, 0.28, 2.9), ROOF, lean)
		for rib: int in 5:
			var along: Vector3 = lean * Vector3(side * (float(rib) - 2.0) * 1.0, 0.19, 0.0)
			kit.box(
				Vector3(side * 1.82, 5.55, 0.1) + along,
				Vector3(0.18, 0.12, 2.94),
				ROOF.lightened(0.12),
				lean
			)
	kit.box(Vector3(-1.6, 6.6, -0.3), Vector3(0.7, 1.7, 0.7), Color("8a4a3a"))
	kit.box(Vector3(-1.6, 7.45, -0.3), Vector3(0.9, 0.2, 0.9), FRAME)
	# The door, with a step and a knob.
	kit.box(Vector3(1.1, 0.95, 1.02), Vector3(1.3, 1.9, 0.08), FRAME)
	kit.box(Vector3(1.1, 0.9, 1.07), Vector3(1.05, 1.75, 0.08), Color("3f7fc0"))
	kit.ball(Vector3(1.45, 0.9, 1.15), Vector3.ONE * 0.08, GameColors.GOLD, 8, 5)
	kit.box(Vector3(1.1, 0.06, 1.45), Vector3(1.7, 0.12, 0.8), Color("a9a6a0"))
	for room: int in RoomCatalog.COUNT - 1:
		var place: Rect2 = WINDOWS[room]
		var at: Vector3 = Vector3(place.position.x, place.position.y, 1.0)
		if room == RoomCatalog.Room.ATTIC:
			kit.cylinder(at, 0.6, 0.07, FRAME, 24, -1.0, ToyModels.FORWARD)
			continue
		kit.box(at, Vector3(place.size.x + 0.22, place.size.y + 0.22, 0.07), FRAME)
		kit.box(at + Vector3(0.0, -place.size.y * 0.5 - 0.1, 0.2), Vector3(1.5, 0.22, 0.3), ROOF)
		for flower: int in 4:
			var spot: Vector3 = (
				at + Vector3(-0.5 + float(flower) * 0.33, -place.size.y * 0.5 + 0.1, 0.22)
			)
			kit.ball(spot, Vector3.ONE * 0.12, GardenDecor.PETALS[flower], 8, 5)
		kit.box(at + Vector3(0.0, 0.0, 0.1), Vector3(0.07, place.size.y, 0.06), FRAME)
		kit.box(at + Vector3(0.0, 0.0, 0.1), Vector3(place.size.x, 0.07, 0.06), FRAME)
	return kit.commit()


static func _ground() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.box(Vector3(0.0, -0.1, 0.0), Vector3(90.0, 0.2, 60.0), GRASS)
	# Stepping stones from the sandbox to the door.
	for stone: int in 9:
		var t: float = float(stone) / 8.0
		var at: Vector3 = Vector3(5.5, 0.0, 7.5).lerp(Vector3(1.6, 0.0, 5.0), t).lerp(
			Vector3(1.6, 0.0, 5.0).lerp(Vector3(1.1, 0.0, 2.2), t), t
		)
		kit.cylinder(at + Vector3(0.0, 0.02, 0.0), 0.55, 0.06, Color("8f8ca0"), 9, 0.5)
	for side: float in [-1.0, 1.0]:
		for plank: int in 9:
			var x: float = side * (5.0 + float(plank) * 0.75)
			kit.box(Vector3(x, 0.7, -0.6), Vector3(0.6, 1.4, 0.1), GardenDecor.FENCE.darkened(0.1))
		kit.box(
			Vector3(side * 8.0, 0.9, -0.7), Vector3(7.0, 0.15, 0.1), GardenDecor.FENCE.darkened(0.3)
		)
	# The post of the lantern.
	kit.cylinder(Vector3(4.1, 0.62, 3.0), 0.07, 1.25, GameColors.INK, 8)
	kit.box(Vector3(4.1, 1.9, 3.0), Vector3(0.6, 0.12, 0.6), GameColors.INK)
	kit.box(Vector3(4.1, 1.24, 3.0), Vector3(0.52, 0.08, 0.52), GameColors.INK)
	# Two trees and a round bush.
	for tree: Vector3 in [Vector3(-6.2, 0.0, -1.8), Vector3(7.2, 0.0, -3.0)]:
		kit.cylinder(tree + Vector3(0.0, 1.0, 0.0), 0.28, 2.0, Color("5b3a2a"), 10)
		kit.ball(tree + Vector3(0.0, 3.0, 0.0), Vector3(1.6, 1.7, 1.5), Color("2f7a4a"), 14, 8)
		kit.ball(tree + Vector3(0.8, 2.3, 0.3), Vector3(1.0, 1.0, 1.0), Color("37885a"), 12, 7)
	kit.ball(Vector3(-4.2, 0.4, 2.0), Vector3(0.9, 0.7, 0.7), Color("37885a"), 12, 7)
	kit.ball(Vector3(-3.2, 0.3, 2.5), Vector3(0.6, 0.5, 0.5), Color("2f7a4a"), 12, 7)
	return kit.commit()


static func _stars() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	for star: int in 70:
		# Steps of the plastic number spread evenly and never fall into columns.
		var x: float = -26.0 + fposmod(float(star) * 0.7549, 1.0) * 52.0
		var y: float = 2.0 + fposmod(float(star) * 0.5698, 1.0) * 12.0
		kit.ball(
			Vector3(x, y, -24.0), Vector3.ONE * (0.05 + 0.04 * float(star % 3)), Color.WHITE, 6, 3
		)
	kit.ball(Vector3(-7.6, 9.6, -23.0), Vector3(1.3, 1.3, 0.2), Color.WHITE, 24, 12)
	return kit.commit()
