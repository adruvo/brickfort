class_name ToyIcons
extends Node
## Renders each toy and each bug once into a small texture for the HUD, so the icons are
## the real 3D models.

const SIZE: int = 200
const LONG_FEELERS: Array[int] = [
	EnemyCatalog.Kind.ROACH_KING,
]

## False leaves the bugs out: the toy shelf shows only toys.
var with_bugs: bool = true

var _viewports: Array[SubViewport] = []
var _bugs: Array[SubViewport] = []
var _luggage: Array[SubViewport] = []


func _ready() -> void:
	GameMaterials.use(GameMaterials.NO_ROOM)
	for toy: int in ToyCatalog.COUNT:
		var model: Node3D = ToyLayer.build(toy, 0, GameMaterials.icon())
		_viewports.append(_render(model, 1.25, 0.5))
	for kind: int in EnemyCatalog.COUNT if with_bugs else 0:
		var bug: MeshInstance3D = MeshInstance3D.new()
		bug.mesh = EnemyModels.mesh(kind)
		bug.material_override = GameMaterials.matte()
		var box: AABB = bug.mesh.get_aabb()
		# The long feelers of the roaches may reach to the edge: the body is what counts.
		var feelers: bool = LONG_FEELERS.has(kind)
		var frame: float = box.get_longest_axis_size() * (0.72 if feelers else 0.98)
		var middle: Vector3 = box.get_center()
		_bugs.append(_render(bug, frame, middle.y))
		if not feelers:
			bug.position = -Vector3(middle.x, 0.0, middle.z).rotated(Vector3.UP, bug.rotation.y)


## A thing a bug carries (LuggageCatalog.Item), rendered when it is first asked for.
func luggage_texture(item: int) -> Texture2D:
	if _luggage.is_empty():
		_luggage.resize(LuggageCatalog.COUNT)
	if _luggage[item] == null:
		var thing: MeshInstance3D = MeshInstance3D.new()
		thing.mesh = LuggageModels.mesh(item)
		thing.material_override = GameMaterials.icon()
		var box: AABB = thing.mesh.get_aabb()
		_luggage[item] = _render(thing, box.get_longest_axis_size() * 1.12, box.get_center().y)
	return _luggage[item].get_texture()


func texture(toy: int) -> Texture2D:
	return _viewports[toy].get_texture()


func bug_texture(kind: int) -> Texture2D:
	return _bugs[kind].get_texture()


func _render(model: Node3D, frame: float, middle: float) -> SubViewport:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = Vector2i(SIZE, SIZE)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(viewport)
	model.rotation.y = 0.7
	viewport.add_child(model)
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = frame
	camera.position = Vector3(0.0, middle + 2.1, 3.4)
	viewport.add_child(camera)
	camera.look_at(Vector3(0.0, middle, 0.0))
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-50.0), deg_to_rad(-35.0), 0.0)
	viewport.add_child(sun)
	var world: WorldEnvironment = WorldEnvironment.new()
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("c9cfe6")
	environment.ambient_light_energy = 0.7
	world.environment = environment
	viewport.add_child(world)
	return viewport
