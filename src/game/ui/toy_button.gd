class_name ToyButton
extends Button
## One toy in the tray: its picture, name and price. Shows a lock when the toy is not
## unlocked yet, and dims when the coins do not reach.

var toy: int = 0
var locked: bool = false
var armed: bool = false

var _picture: TextureRect = TextureRect.new()
var _name: Label = Label.new()
var _price: Label = Label.new()
var _coin: HudIcon = HudIcon.create(HudIcon.Kind.COIN, 26.0)


func _init() -> void:
	custom_minimum_size = Vector2(124.0, 156.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", -4)
	add_child(column)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_picture)
	_name.theme_type_variation = &"KeycapLabel"
	_name.add_theme_font_size_override("font_size", 21)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.clip_text = true
	column.add_child(_name)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(row)
	row.add_child(_coin)
	_price.theme_type_variation = &"SmallBoldLabel"
	_price.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	row.add_child(_price)


func setup(toy_id: int, picture: Texture2D) -> void:
	toy = toy_id
	name = "Toy%d" % toy_id
	_picture.texture = picture
	_name.text = "TOY_%s" % ToyCatalog.IDS[toy_id].to_upper()


func refresh(price: int, affordable: bool, is_locked: bool, is_armed: bool) -> void:
	locked = is_locked
	armed = is_armed
	_price.text = str(price)
	_coin.modulate.a = 0.0 if is_locked else 1.0
	var dim: bool = is_locked or not affordable
	_picture.modulate = Color(1, 1, 1, 0.4) if dim else Color.WHITE
	_price.modulate = Color(Palette.negative(), 1.0) if not affordable else Color.WHITE
	if is_locked:
		_price.modulate.a = 0.0
	queue_redraw()


func _draw() -> void:
	if armed:
		var ring: StyleBox = get_theme_stylebox(&"focus", &"Button")
		draw_style_box(ring, Rect2(Vector2.ZERO, size))
		draw_rect(Rect2(Vector2(6.0, 6.0), size - Vector2(12.0, 18.0)), Color(Palette.FOCUS, 0.14))
	if locked:
		var box: Rect2 = Rect2(size * 0.5 - Vector2(22.0, 44.0), Vector2(44.0, 44.0))
		HudIcon.paint(self, HudIcon.Kind.LOCK, box, Color.WHITE)
