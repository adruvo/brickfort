class_name ToyIcons
extends Node
## Renders each toy once into a small texture for the HUD buttons and the toy shelf, so
## the icons are the real 3D toys.

const SIZE: int = 200

var _viewports: Array[SubViewport] = []


func _ready() -> void:
	for toy: int in ToyCatalog.COUNT:
		var viewport: SubViewport = SubViewport.new()
		viewport.size = Vector2i(SIZE, SIZE)
		viewport.own_world_3d = true
		viewport.transparent_bg = true
		viewport.msaa_3d = Viewport.MSAA_4X
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(viewport)
		var model: Node3D = ToyLayer.build(toy, 0, GameMaterials.plastic())
		model.rotation.y = 0.7
		viewport.add_child(model)
		var camera: Camera3D = Camera3D.new()
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = 1.25
		camera.position = Vector3(0.0, 2.6, 3.4)
		viewport.add_child(camera)
		camera.look_at(Vector3(0.0, 0.5, 0.0))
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
		_viewports.append(viewport)


func texture(toy: int) -> Texture2D:
	return _viewports[toy].get_texture()
