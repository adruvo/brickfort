class_name ToyIcons
extends Node
## Renders each toy and each bug once into a small texture for the HUD, so the icons are
## the real 3D models.

const SIZE: int = 240
## How far a toy turns to the side for its picture: long guns point at the viewer, so that the toy
## and not its barrel fills the picture.
const TURN: float = 0.7
const TURNS: Dictionary[int, float] = {
	ToyCatalog.Toy.SOLDIER: 0.34,
	ToyCatalog.Toy.WATER: 0.95,
	ToyCatalog.Toy.TRAIN: 0.8,
}
## Where the camera stands, seen from the middle of the thing.
const EYE: Vector3 = Vector3(0.0, 2.1, 3.4)
const CLOSE_TURN: float = 0.45
const LONG_FEELERS: Array[int] = [
	EnemyCatalog.Kind.ROACH_KING,
]

var _viewports: Array[SubViewport] = []
var _bugs: Array[SubViewport] = []
var _luggage: Array[SubViewport] = []


func _ready() -> void:
	GameMaterials.use(GameMaterials.NO_ROOM)
	for toy: int in ToyCatalog.COUNT:
		var model: Node3D = ToyLayer.build(toy, 0, GameMaterials.icon())
		var turn: float = TURNS.get(toy, TURN)
		var seen: Rect2 = _seen([ToyLayer.base_mesh(toy, 0), ToyLayer.head_mesh(toy, 0)], turn)
		# The picture is as big as the toy: moved so that the toy stands in its middle.
		var view: Basis = Basis.looking_at(-EYE)
		var middle: Vector2 = seen.get_center()
		model.position = -(view.x * middle.x + view.y * middle.y)
		_viewports.append(_render(model, maxf(seen.size.x, seen.size.y) * 1.03, 0.0, turn))
	for kind: int in EnemyCatalog.COUNT:
		var bug: MeshInstance3D = MeshInstance3D.new()
		bug.mesh = EnemyModels.mesh(kind)
		bug.material_override = GameMaterials.bug_picture()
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


## What the camera sees of these meshes, turned around the upright axis: right and up from the
## origin.
static func _seen(meshes: Array[ArrayMesh], turn: float) -> Rect2:
	var view: Basis = Basis.looking_at(-EYE)
	var spin: Basis = Basis(Vector3.UP, turn)
	var found: Rect2 = Rect2()
	var first: bool = true
	for mesh: ArrayMesh in meshes:
		for surface: int in mesh.get_surface_count():
			var corners: PackedVector3Array = mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
			for corner: Vector3 in corners:
				var at: Vector3 = spin * corner
				var spot: Vector2 = Vector2(at.dot(view.x), at.dot(view.y))
				found = Rect2(spot, Vector2.ZERO) if first else found.expand(spot)
				first = false
	return found


## A large picture of the front of a bug, for the sheet of the walk (PlaytestSecond).
func close_up(kind: int) -> Texture2D:
	var bug: MeshInstance3D = MeshInstance3D.new()
	bug.mesh = EnemyModels.mesh(kind)
	bug.material_override = GameMaterials.bug_picture()
	var box: AABB = bug.mesh.get_aabb()
	var middle: Vector3 = box.get_center()
	var frame: float = maxf(box.size.y, minf(box.size.x, box.size.z)) * 0.95
	var viewport: SubViewport = _render(bug, frame, middle.y, CLOSE_TURN)
	viewport.size = Vector2i(SIZE, SIZE) * 3
	bug.position = -Vector3(0.0, 0.0, box.end.z - frame * 0.42).rotated(Vector3.UP, CLOSE_TURN)
	return viewport.get_texture()


func _render(model: Node3D, frame: float, middle: float, turn: float = TURN) -> SubViewport:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = Vector2i(SIZE, SIZE)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(viewport)
	model.rotation.y = turn
	viewport.add_child(model)
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = frame
	camera.position = EYE + Vector3(0.0, middle, 0.0)
	viewport.add_child(camera)
	camera.look_at(Vector3(0.0, middle, 0.0))
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	viewport.add_child(sun)
	var world: WorldEnvironment = WorldEnvironment.new()
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_CLEAR_COLOR
	RoomLight.picture(sun, environment)
	world.environment = environment
	viewport.add_child(world)
	return viewport
