class_name MenuTile
extends Button
## A place in the main menu as a picture tile: icon, name and how far the player is there. The icon
## stands on a dark field with a line in the color of the page behind the tile. A small light says
## that something new waits behind it.

const FIELD_EDGE: float = 9.0

var alert: bool = false
var color: Color = PageHead.RED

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
	Letters.put(tile._detail, 24)
	if Letters.least > 0:
		tile._detail.add_theme_font_override("font", ThemeBuilder.slim())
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
	_draw_field()
	if alert:
		var at: Vector2 = Vector2(size.x - 26.0, 26.0)
		draw_circle(at, 9.0, Palette.BACKGROUND_DEEP, true, -1.0, true)
		draw_circle(at, 6.5, Palette.FOCUS, true, -1.0, true)


## The dark field the icon stands on, with a line in the color of the page.
func _draw_field() -> void:
	var low: float = _icon.position.y + _icon.size.y + 10.0
	var field: Rect2 = Rect2(
		FIELD_EDGE, FIELD_EDGE, size.x - FIELD_EDGE * 2.0, maxf(low - FIELD_EDGE, 40.0)
	)
	draw_rect(field, ThemeBuilder.SLATE)
	draw_rect(Rect2(field.position.x, field.end.y - 2.0, field.size.x, 2.0), color)
