class_name ToyButton
extends Button
## One toy in the tray as a flat card: its picture on the left, name and price on the right.
## Shows a lock when the toy is not unlocked yet, and dims when the coins do not reach.

const HEIGHT: float = 80.0
## The side tray of a 16:9 screen has more toys than height.
const SLIM_HEIGHT: float = 59.0
const PICTURE: float = 70.0

var toy: int = 0
var locked: bool = false
var armed: bool = false

var _picture: TextureRect = TextureRect.new()
var _name: Label = Label.new()
var _price: Label = Label.new()
var _coin: HudIcon = HudIcon.create(HudIcon.Kind.COIN, 26.0)
var _price_row: HBoxContainer = HBoxContainer.new()
var _column: VBoxContainer = VBoxContainer.new()


func _init() -> void:
	custom_minimum_size = Vector2(200.0, HEIGHT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.custom_minimum_size = Vector2(PICTURE, 0.0)
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_picture)
	var column: VBoxContainer = _column
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", -4)
	row.add_child(column)
	_name.theme_type_variation = &"KeycapLabel"
	_name.add_theme_font_size_override("font_size", 23)
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	column.add_child(_name)
	_price_row.add_theme_constant_override("separation", 5)
	_price_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_price_row)
	_price_row.add_child(_coin)
	_price.theme_type_variation = &"SmallBoldLabel"
	_price.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_price_row.add_child(_price)


func set_height(high: float) -> void:
	custom_minimum_size.y = clampf(high, SLIM_HEIGHT, HEIGHT)
	_picture.custom_minimum_size.x = minf(high - 4.0, PICTURE)
	_column.add_theme_constant_override("separation", -9 if high < 68.0 else -4)


func setup(toy_id: int, picture: Texture2D) -> void:
	toy = toy_id
	name = "Toy%d" % toy_id
	_picture.texture = picture
	_name.text = ToyCatalog.name_key(toy_id)


## left is how many of this toy a puzzle box still holds, -1 when coins are the limit.
func refresh(price: int, affordable: bool, is_locked: bool, is_armed: bool, left: int = -1) -> void:
	locked = is_locked
	armed = is_armed
	_coin.visible = left < 0
	_price.text = str(price) if left < 0 else "x%d" % left
	_price_row.modulate.a = 0.0 if is_locked else 1.0
	_name.modulate.a = 0.55 if is_locked else 1.0
	_picture.modulate = Color(1, 1, 1, 0.35) if is_locked or not affordable else Color.WHITE
	_price.modulate = Palette.negative() if not affordable else Color.WHITE
	queue_redraw()


func _draw() -> void:
	if armed:
		var ring: StyleBox = get_theme_stylebox(&"focus", &"Button")
		draw_style_box(ring, Rect2(Vector2.ZERO, size))
		draw_rect(Rect2(Vector2(6.0, 6.0), size - Vector2(12.0, 12.0)), Color(Palette.FOCUS, 0.14))
	if locked:
		var side: float = 34.0
		var at: Vector2 = Vector2(
			5.0 + (_picture.custom_minimum_size.x - side) * 0.5, (size.y - side) * 0.5
		)
		HudIcon.paint(self, HudIcon.Kind.LOCK, Rect2(at, Vector2(side, side)), Color.WHITE)
