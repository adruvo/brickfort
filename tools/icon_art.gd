extends RefCounted
## The picture on the app icon: the old tin soldier on a red brick, at night, made from the game's
## own models. tools/build_icon.gd turns it into files. Keep the subject inside the middle 60
## percent of the layer: launchers cut the rest away.


func background(size: int) -> Node:
	var rect: TextureRect = TextureRect.new()
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, Color("2c3a55"))
	gradient.set_color(1, Color("0a0d14"))
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.42)
	texture.fill_to = Vector2(0.5, 1.1)
	texture.width = 512
	texture.height = 512
	rect.texture = texture
	rect.size = Vector2(size, size)
	return rect


func foreground(_size: int) -> Node:
	var scene: Node3D = Node3D.new()
	GameMaterials.use(GameMaterials.NO_ROOM)
	var brick: MultiMeshInstance3D = MultiMeshInstance3D.new()
	var many: MultiMesh = MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = true
	many.mesh = BrickModels.mesh()
	many.instance_count = 1
	many.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3(1.35, 1.0, 1.35))))
	many.set_instance_color(0, BrickModels.tint(0))
	brick.multimesh = many
	brick.material_override = GameMaterials.brick()
	scene.add_child(brick)
	var toy: Node3D = ToyLayer.build(0, 1, GameMaterials.icon())
	var top: float = BrickModels.mesh().get_aabb().end.y
	toy.position = Vector3(0.0, top * 0.8, 0.0)
	toy.scale = Vector3.ONE * 1.35
	toy.rotation.y = -0.15
	scene.add_child(toy)
	var pivot: Node3D = Node3D.new()
	scene.rotation.y = 0.6
	pivot.add_child(scene)
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 4.1
	var middle: Vector3 = Vector3(0.0, 0.82, 0.0)
	camera.look_at_from_position(middle + Vector3(0.0, 2.0, 4.2), middle)
	pivot.add_child(camera)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	pivot.add_child(sun)
	var environment: Environment = Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	RoomLight.picture(sun, environment)
	sun.light_energy = 2.6
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	pivot.add_child(world)
	return pivot
