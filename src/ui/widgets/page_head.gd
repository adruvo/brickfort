class_name PageHead
extends Control
## The head of a panel: a dark bar with the title and a thin line in the color of the page. Also
## makes the headings inside a page.

const RED: Color = Color("a8523f")
const BLUE: Color = Color("5d7f9e")
const GREEN: Color = Color("6d8a62")
const ORANGE: Color = Color("c08a4c")
const PURPLE: Color = Color("8f86a0")
const TEAL: Color = Color("5c8a8c")
const BAR: Color = Color("0f1217")
const UNDER: float = 14.0

var _panel: PanelContainer
var _color: Color = RED


## title is a label at the top of panel. The panel pops in once it is laid out.
static func dress(panel: PanelContainer, title: Label, color: Color) -> void:
	title.add_theme_color_override("font_color", Palette.LIGHT)
	var header: PageHead = PageHead.new()
	header.name = "Head"
	header.show_behind_parent = true
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header._panel = panel
	header._color = color
	title.add_child(header)
	# Air between the bar and what stands under it.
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


## A heading inside a page: a mark in the color of the group, the text and a line.
static func section(text: String, color: Color) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.add_child(Mark.create(color))
	var label: Label = Label.new()
	label.theme_type_variation = &"AccentLabel"
	label.text = text
	label.add_theme_color_override("font_color", color.lightened(0.25))
	row.add_child(label)
	var line: ColorRect = ColorRect.new()
	line.color = Color(color, 0.5)
	line.custom_minimum_size = Vector2(0.0, 1.0)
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
	draw_rect(body, BAR)
	draw_rect(Rect2(body.position.x, body.end.y - 3.0, body.size.x, 3.0), _color)


## A small standing bar.
class Mark:
	extends Control

	var color: Color = Color.WHITE

	static func create(tint: Color) -> Mark:
		var mark: Mark = Mark.new()
		mark.color = tint
		mark.custom_minimum_size = Vector2(6.0, 28.0)
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return mark

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), color)
