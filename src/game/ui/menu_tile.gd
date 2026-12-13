class_name MenuTile
extends Button
## A place in the main menu as a picture tile: icon, name and how far the player is there.
## A red dot says that something new waits behind it.

var alert: bool = false

var _title: Label = Label.new()
var _detail: Label = Label.new()


static func create(
	node_name: String, icon: MenuIcon.Kind, title: String, icon_size: float = 78.0
) -> MenuTile:
	var tile: MenuTile = MenuTile.new()
	tile.name = node_name
	tile.custom_minimum_size = Vector2(0.0, 186.0)
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 2)
	tile.add_child(column)
	column.add_child(MenuIcon.create(icon, icon_size))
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
	return tile


func show_detail(text: String, something_new: bool) -> void:
	_detail.text = text
	alert = something_new
	queue_redraw()


func detail() -> String:
	return _detail.text


func _draw() -> void:
	if alert:
		var at: Vector2 = Vector2(size.x - 26.0, 26.0)
		draw_circle(at, 14.0, Palette.SURFACE, true, -1.0, true)
		draw_circle(at, 10.5, Palette.ACCENT_BRIGHT, true, -1.0, true)
