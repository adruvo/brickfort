class_name MenuTile
extends Button
## A place in the main menu as a picture tile: icon, name and how far the player is there. The icon
## stands on a field in the color of the page behind the tile, so no two tiles look alike and the
## page that opens is known by its color. A red dot says that something new waits behind it.

const FIELD_EDGE: float = 9.0

var alert: bool = false
var color: Color = BrickHeader.RED

var _title: Label = Label.new()
var _detail: Label = Label.new()
var _icon: MenuIcon


static func create(
	node_name: String, icon: MenuIcon.Kind, title: String, tint: Color, icon_size: float = 78.0
) -> MenuTile:
	var tile: MenuTile = MenuTile.new()
	tile.name = node_name
	tile.color = tint
	tile.custom_minimum_size = Vector2(0.0, 186.0)
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 2)
	tile.add_child(column)
	tile._icon = MenuIcon.create(icon, icon_size)
	column.add_child(tile._icon)
	tile._icon.item_rect_changed.connect(tile.queue_redraw)
	tile._title.theme_type_variation = &"SmallBoldLabel"
	tile._title.text = title
	tile._detail.theme_type_variation = &"DimLabel"
	tile._detail.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	tile._detail.add_theme_font_size_override("font_size", 24)
	for label: Label in [tile._title, tile._detail]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		column.add_child(label)
	# A pressed tile is red: dark words would not be readable on it.
	tile.button_down.connect(tile._ink.bind(Palette.SURFACE))
	tile.button_up.connect(tile._ink.bind(Color.TRANSPARENT))
	return tile


## The color of the words, transparent for that of the theme.
func _ink(tone: Color) -> void:
	for label: Label in [_title, _detail]:
		if tone.a > 0.0:
			label.add_theme_color_override("font_color", tone)
		else:
			label.remove_theme_color_override("font_color")


func show_detail(text: String, something_new: bool) -> void:
	_detail.text = text
	alert = something_new
	queue_redraw()


func detail() -> String:
	return _detail.text


func _draw() -> void:
	_draw_field()
	if alert:
		var at: Vector2 = Vector2(size.x - 26.0, 26.0)
		draw_circle(at, 14.0, Palette.SURFACE, true, -1.0, true)
		draw_circle(at, 10.5, Palette.ACCENT_BRIGHT, true, -1.0, true)


## The colored field with its studs, and the light round the icon stands on.
func _draw_field() -> void:
	var low: float = _icon.position.y + _icon.size.y + 10.0
	var field: Rect2 = Rect2(
		FIELD_EDGE, FIELD_EDGE, size.x - FIELD_EDGE * 2.0, maxf(low - FIELD_EDGE, 40.0)
	)
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color.lightened(0.16)
	box.set_corner_radius_all(12)
	box.border_color = color.darkened(0.14)
	box.border_width_bottom = 5
	draw_style_box(box, field)
	var middle: Vector2 = field.get_center() - Vector2(0.0, 2.0)
	var step: float = 46.0
	for side: float in [-1.0, 1.0]:
		var x: float = middle.x + side * (field.size.y * 0.5 + step * 0.6)
		while x > field.position.x + 18.0 and x < field.end.x - 18.0:
			for y: float in [-0.24, 0.24]:
				var at: Vector2 = Vector2(x, middle.y + field.size.y * y)
				draw_circle(at + Vector2(0.0, 2.0), 14.0, color.darkened(0.12), true, -1.0, true)
				draw_circle(at, 13.0, color.lightened(0.28), true, -1.0, true)
			x += side * step
	draw_circle(middle, field.size.y * 0.5 - 5.0, Color(Palette.SURFACE, 0.94), true, -1.0, true)
