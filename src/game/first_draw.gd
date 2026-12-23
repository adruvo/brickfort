class_name FirstDraw
extends Node3D
## Draws everything once that is hidden when a room opens. A shader is compiled and a glyph is
## painted when it is on the screen for the first time, and that took 14 to 20 ms in the middle of a
## wave: the first marble, the first glow at the toy box, the first number. Here it happens in the
## first frames of the room, as specks nobody sees.

const FRAMES: int = 3
const SPECK: float = 0.002
## What the numbers over the rug are made of.
const DIGITS: String = "+-0123456789"

var _left: int = FRAMES
var _done: Dictionary[String, bool] = {}


static func of(room: Node3D) -> FirstDraw:
	var result: FirstDraw = FirstDraw.new()
	result.name = "FirstDraw"
	result._collect(room)
	return result


func _process(_delta: float) -> void:
	_left -= 1
	if _left <= 0:
		queue_free()


func _collect(node: Node) -> void:
	for child: Node in node.get_children():
		if child is Label3D:
			_label(child as Label3D)
		elif child is CPUParticles3D:
			var dust: CPUParticles3D = child
			_speck(dust, dust.mesh, true, true, true)
		elif child is MultiMeshInstance3D:
			var many: MultiMesh = (child as MultiMeshInstance3D).multimesh
			if many != null:
				_speck(child, many.mesh, true, many.use_colors, many.use_custom_data)
		elif child is MeshInstance3D:
			_speck(child, (child as MeshInstance3D).mesh, false, false, false)
		_collect(child)


func _speck(like: Node, mesh: Mesh, many: bool, colors: bool, custom: bool) -> void:
	var model: GeometryInstance3D = like
	if mesh == null or mesh.get_surface_count() == 0:
		return
	var paint: Material = model.material_override
	if paint == null:
		paint = mesh.surface_get_material(0)
	var look: String = str([paint, many, colors, custom, model.cast_shadow])
	if _done.has(look):
		return
	_done[look] = true
	var speck: GeometryInstance3D
	if many:
		var one: MultiMesh = MultiMesh.new()
		one.transform_format = MultiMesh.TRANSFORM_3D
		one.use_colors = colors
		one.use_custom_data = custom
		one.mesh = mesh
		one.instance_count = 1
		one.set_instance_transform(0, Transform3D.IDENTITY)
		var batch: MultiMeshInstance3D = MultiMeshInstance3D.new()
		batch.multimesh = one
		speck = batch
	else:
		var single: MeshInstance3D = MeshInstance3D.new()
		single.mesh = mesh
		speck = single
	speck.material_override = paint
	speck.cast_shadow = model.cast_shadow
	speck.scale = Vector3.ONE * SPECK
	# On the rug, where every camera of the room looks.
	speck.position = Vector3(0.0, 0.3, 0.0)
	add_child(speck)


func _label(like: Label3D) -> void:
	var look: String = str([like.font, like.font_size, like.outline_size])
	if _done.has(look):
		return
	_done[look] = true
	var speck: Label3D = Label3D.new()
	speck.font = like.font
	speck.font_size = like.font_size
	speck.outline_size = like.outline_size
	speck.billboard = like.billboard
	speck.no_depth_test = like.no_depth_test
	speck.text = DIGITS
	speck.scale = Vector3.ONE * SPECK
	speck.position = Vector3(0.0, 0.3, 0.0)
	add_child(speck)
