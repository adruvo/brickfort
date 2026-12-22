class_name BrickHeader
extends Control
## Turns the head of a panel into a long toy brick: the title stands in white on the color of
## the page and studs look over the top edge. Also makes the headings inside a page.

const RED: Color = Color("e0383b")
const BLUE: Color = Color("2f7fe6")
const GREEN: Color = Color("2f9e57")
const ORANGE: Color = Color("e9822a")
const PURPLE: Color = Color("8a55d0")
const TEAL: Color = Color("1f9aa0")
const STUD: Vector2 = Vector2(58.0, 15.0)
const STUD_STEP: float = 104.0
const UNDER: float = 14.0

var _panel: PanelContainer
var _color: Color = RED


## title is a label at the top of panel. The panel pops in once it is laid out.
static func dress(panel: PanelContainer, title: Label, color: Color) -> void:
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_color_override("font_shadow_color", color.darkened(0.45))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 4)
	var header: BrickHeader = BrickHeader.new()
	header.name = "Brick"
	header.show_behind_parent = true
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header._panel = panel
	header._color = color
	title.add_child(header)
	# Air between the brick and what stands under it.
	var row: Node = title
	if not title.get_parent() is VBoxContainer:
		row = title.get_parent()
	var gap: Control = Control.new()
	gap.custom_minimum_size.y = UNDER
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_sibling(gap)
	header.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.resized.connect(header.queue_redraw)
	title.item_rect_changed.connect(header.queue_redraw)


## A heading inside a page: a small brick in the color of the group, the text and a line.
static func section(text: String, color: Color) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.add_child(Mark.create(color))
	var label: Label = Label.new()
	label.theme_type_variation = &"AccentLabel"
	label.text = text
	label.add_theme_color_override("font_color", color.darkened(0.3))
	row.add_child(label)
	var line: ColorRect = ColorRect.new()
	line.color = Color(color, 0.3)
	line.custom_minimum_size = Vector2(0.0, 4.0)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line)
	return row


func _ready() -> void:
	await get_tree().process_frame
	if is_instance_valid(_panel):
		_panel.pivot_offset = _panel.size * 0.5
		Juice.pop(_panel, 0.26, 0.9)
		queue_redraw()


func _draw() -> void:
	if not is_instance_valid(_panel):
		return
	var to_here: Transform2D = get_global_transform().affine_inverse()
	var frame: Rect2 = to_here * _panel.get_global_transform() * Rect2(Vector2.ZERO, _panel.size)
	var body: Rect2 = Rect2(
		frame.position, Vector2(frame.size.x, size.y + UNDER - frame.position.y)
	)
	var count: int = maxi(int((frame.size.x - 60.0) / STUD_STEP), 1)
	var first: float = frame.get_center().x - STUD_STEP * 0.5 * float(count - 1)
	var stud: StyleBoxFlat = StyleBoxFlat.new()
	stud.bg_color = _color.darkened(0.12)
	stud.corner_radius_top_left = 9
	stud.corner_radius_top_right = 9
	stud.border_color = _color.lightened(0.28)
	stud.border_width_top = 4
	for index: int in count:
		var x: float = first + STUD_STEP * float(index) - STUD.x * 0.5
		draw_style_box(stud, Rect2(Vector2(x, body.position.y - STUD.y + 1.0), STUD))
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = _color
	box.corner_radius_top_left = 28
	box.corner_radius_top_right = 28
	box.border_color = _color.darkened(0.28)
	box.border_width_bottom = 8
	draw_style_box(box, body)
	# The light on the upper edge of the plastic.
	var shine: StyleBoxFlat = StyleBoxFlat.new()
	shine.bg_color = Color(1.0, 1.0, 1.0, 0.24)
	shine.set_corner_radius_all(4)
	draw_style_box(
		shine, Rect2(body.position + Vector2(26.0, 7.0), Vector2(body.size.x - 52.0, 6.0))
	)


## A little brick with two studs.
class Mark:
	extends Control

	var color: Color = RED

	static func create(tint: Color) -> Mark:
		var mark: Mark = Mark.new()
		mark.color = tint
		mark.custom_minimum_size = Vector2(40.0, 32.0)
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return mark

	func _draw() -> void:
		for x: float in [5.0, 23.0]:
			draw_rect(Rect2(x, 2.0, 12.0, 8.0), color.darkened(0.1))
			draw_rect(Rect2(x, 2.0, 12.0, 3.0), color.lightened(0.3))
		draw_rect(Rect2(0.0, 8.0, 40.0, 22.0), color)
		draw_rect(Rect2(0.0, 26.0, 40.0, 4.0), color.darkened(0.3))
