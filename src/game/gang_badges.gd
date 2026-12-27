class_name GangBadges
extends MultiMeshInstance3D
## The numbers over the gangs of a crowd (EnemyLayer): how many bugs stand in the picture of one.
## All of them are one draw call, their digits come from a strip that is drawn once.

const CAPACITY: int = 64
const SIZE: float = 0.52
## A number says at once if a heap is a big one.
const GROWS: float = 0.012
const MOST_SIZE: float = 0.72
const DIGIT: Vector2i = Vector2i(64, 88)
const BADGE: Shader = preload("res://src/game/shaders/badge.gdshader")

var used: int = 0


func _ready() -> void:
	name = "GangBadges"
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = quad
	multimesh.instance_count = CAPACITY
	multimesh.visible_instance_count = 0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	var look: ShaderMaterial = GameMaterials.special(BADGE, {})
	look.render_priority = 3
	look.set_shader_parameter("digits", _strip())
	material_override = look


func start() -> void:
	used = 0


func put(at: Vector3, number: int) -> void:
	if used >= CAPACITY:
		return
	var size: float = minf(SIZE + float(number) * GROWS, MOST_SIZE)
	multimesh.set_instance_transform(used, Transform3D(Basis.from_scale(Vector3.ONE * size), at))
	multimesh.set_instance_custom_data(used, Color(float(mini(number, 99)), 0.0, 0.0, 0.0))
	used += 1


func finish() -> void:
	multimesh.visible_instance_count = used


## The digits 0 to 9 beside each other, in the letters of the numbers of the run.
func _strip() -> Texture2D:
	var view: SubViewport = SubViewport.new()
	view.size = Vector2i(DIGIT.x * 10, DIGIT.y)
	view.transparent_bg = true
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	for value: int in 10:
		var label: Label = Label.new()
		label.theme_type_variation = &"StatLabel"
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		label.text = str(value)
		label.position = Vector2(DIGIT.x * value, 0)
		label.size = Vector2(DIGIT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 78)
		label.add_theme_color_override("font_color", Color.WHITE)
		view.add_child(label)
	return view.get_texture()
