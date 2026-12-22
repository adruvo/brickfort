class_name TrayBody
extends Panel
## The furniture around the shop: it stands at the edge of the screen, beside the rug or in front
## of it, and throws its shadow into the room. Pure picture, the content lies in GameHud's tray.

const FRAME: float = ThemeBuilder.TRAY_FRAME
const CORNER: float = 26.0
## It reaches this far over the edge of the screen it stands at, so no gap shows there.
const OVER: float = 24.0

var look: TrayLook = TrayLook.of(RoomCatalog.Room.BEDROOM)

var _boards: ColorRect = ColorRect.new()
var _material: ShaderMaterial = GameMaterials.special(GameMaterials.TRAY, {})


func _init() -> void:
	name = "TrayBody"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boards.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boards.material = _material
	_boards.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_boards)
	resized.connect(_measure)


func dress(of_look: TrayLook) -> void:
	look = of_look
	for key: String in ["body", "back", "metal", "grain"]:
		_material.set_shader_parameter(key, look.get(key))


## area: the part of the screen the tray takes, edge: the safe area around it.
func place(area: Rect2, edge: Vector4, portrait: bool) -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = look.back
	box.shadow_color = Color(Palette.BACKGROUND_DEEP, 0.4)
	box.shadow_size = 26
	box.corner_radius_top_left = int(CORNER)
	if portrait:
		area = area.grow_individual(edge.x + 4.0, 0.0, edge.z + 4.0, edge.w + OVER)
		box.corner_radius_top_right = int(CORNER)
	else:
		area = area.grow_individual(0.0, edge.y + 4.0, edge.z + OVER, edge.w + OVER)
		box.corner_radius_top_left = 0
	add_theme_stylebox_override("panel", box)
	var corner: Vector2 = Vector2.ONE * CORNER if portrait else Vector2.ZERO
	_material.set_shader_parameter("corner", corner)
	var over: Vector4 = (
		Vector4(edge.x + 4.0, 0.0, edge.z + 4.0, edge.w + OVER)
		if portrait
		else Vector4(0.0, edge.y + 4.0, edge.z + OVER, edge.w + OVER)
	)
	_material.set_shader_parameter("frame", over + Vector4.ONE * (FRAME - 4.0))
	position = area.position
	size = area.size


func _measure() -> void:
	_material.set_shader_parameter("size", size)
