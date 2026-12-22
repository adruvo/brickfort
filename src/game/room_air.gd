class_name RoomAir
extends RefCounted
## What hangs in the air of a room: dust in the light and the light of the windows itself.

const SHAFT: Shader = preload("res://src/game/shaders/shaft.gdshader")
## Middle of every window in the left wall, along the room (z), and its width.
const WINDOWS: Array[Array] = [
	[Vector2(5.4, 6.0)],
	[Vector2(8.6, 5.4), Vector2(-0.4, 5.4)],
	[Vector2(6.4, 5.8)],
	[Vector2(1.0, 3.6)],
	[],
]
const SHAFT_COLOR: Array[Color] = [
	Color("ffe2a0"), Color("fff0c8"), Color("d8f6ff"), Color("ffab66"), Color.WHITE
]
## Sheets of light one behind the other make one beam.
const SHEETS: int = 4


## Beams from the windows of the left wall down to the rug.
static func shafts(room: int) -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.name = "Shafts"
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = SHAFT
	material.set_shader_parameter("color", SHAFT_COLOR[room])
	for place: Vector2 in WINDOWS[room]:
		var tool: SurfaceTool = SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		for sheet: int in SHEETS:
			var deep: float = float(sheet) / float(SHEETS - 1)
			var high: float = lerpf(4.2, 8.6, deep)
			var reach: float = lerpf(-5.2, 2.2, deep)
			var half: float = place.y * 0.5
			var corners: Array[Vector3] = [
				Vector3(-7.7, high, place.x - half),
				Vector3(-7.7, high, place.x + half),
				Vector3(reach, 0.05, place.x + half - 3.4),
				Vector3(reach, 0.05, place.x - half - 3.4),
			]
			var spots: Array[Vector2] = [
				Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)
			]
			for corner: int in [0, 1, 2, 0, 2, 3]:
				tool.set_uv(spots[corner])
				tool.add_vertex(corners[corner])
		var beam: MeshInstance3D = MeshInstance3D.new()
		beam.mesh = tool.commit()
		beam.material_override = material
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(beam)
	return holder


static func motes() -> CPUParticles3D:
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
