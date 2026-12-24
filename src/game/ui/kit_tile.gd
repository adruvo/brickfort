class_name KitTile
extends Button
## One toy on the page of the kit: its picture, its name and its price. A press packs it or puts it
## back. A tick and the bright frame say that it goes along.

const SIDE: Vector2 = Vector2(150.0, 176.0)
const TICK: float = 17.0

var toy: int = 0
var packed: bool = false:
	set(value):
		packed = value
		queue_redraw()

var _picture: TextureRect = TextureRect.new()
var _name: Label = Label.new()


static func create(toy_id: int, picture: Texture2D) -> KitTile:
	var tile: KitTile = KitTile.new()
	tile.toy = toy_id
	tile.name = "Kit%d" % toy_id
	tile._picture.texture = picture
	return tile


func _ready() -> void:
	theme_type_variation = &"NicheButton"
	custom_minimum_size = SIDE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggle_mode = false
	accessibility_name = tr(ToyCatalog.name_key(toy))
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	_name.theme_type_variation = &"KeycapLabel"
	_name.text = ToyCatalog.short_key(toy)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.clip_text = true
	_name.add_theme_font_size_override("font_size", 28)
	add_child(_name)
	resized.connect(_place)
	for sent: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited]:
		sent.connect(queue_redraw)
	_place()


func _place() -> void:
	_picture.position = Vector2(6.0, 6.0)
	_picture.size = Vector2(size.x - 12.0, size.y - 48.0)
	_name.position = Vector2(3.0, size.y - 42.0)
	_name.size = Vector2(size.x - 6.0, 36.0)


func _draw() -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.set_corner_radius_all(3)
	box.bg_color = Color("4a3a22") if packed else ThemeBuilder.SLATE.darkened(0.25)
	if is_hovered() or has_focus():
		box.bg_color = box.bg_color.lightened(0.12)
	box.border_color = Palette.STAR if packed else ThemeBuilder.SLATE.lightened(0.08)
	box.set_border_width_all(4 if packed else 2)
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	_picture.modulate = Color.WHITE if packed else Color(0.66, 0.66, 0.7)
	if packed:
		var corner: Vector2 = Vector2(size.x - 24.0, 24.0)
		draw_circle(corner, TICK, Palette.STAR, true, -1.0, true)
		var tick: PackedVector2Array = [
			corner + Vector2(-8.0, 0.0), corner + Vector2(-2.0, 7.0), corner + Vector2(9.0, -7.0)
		]
		draw_polyline(tick, Palette.BACKGROUND_DEEP, 4.0, true)
	if has_focus():
		draw_style_box(get_theme_stylebox(&"focus", &"Button"), Rect2(Vector2.ZERO, size))
