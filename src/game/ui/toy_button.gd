class_name ToyButton
extends Button
## One toy in the shop: a big picture, a big price and the small name. A toy the coins do not
## reach keeps its picture and price readable on a pale tile, in a quiet color. Toys that are
## not unlocked yet are not in the shop at all (GameHud).

const GAP: float = 8.0
## From this width on the name stands above the price, not under the picture.
const WIDE: float = 210.0
## From this height on the picture stands above the price and the name.
const TALL: float = 150.0
const COIN_SIDE: float = 26.0
const NAME_HIGH: float = 30.0
const SMALLEST_NAME: int = 18
const POOR_PRICE: Color = Color("766c70")
## The rendered pictures have a margin around the toy.
const OVERSCAN: float = 1.22
const POOR: Color = Color(1.0, 1.0, 1.0, 0.45)
const POOR_FOCUSED: Color = Color(1.0, 1.0, 1.0, 0.8)

var toy: int = 0
var locked: bool = false
var armed: bool = false

var _picture: TextureRect = TextureRect.new()
var _name: Label = Label.new()
var _price: Label = Label.new()
var _coin: HudIcon = HudIcon.create(HudIcon.Kind.COIN, COIN_SIDE)


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	_name.theme_type_variation = &"KeycapLabel"
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_name)
	add_child(_coin)
	_price.theme_type_variation = &"StatLabel"
	_price.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_price)
	resized.connect(_place)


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
	_price.add_theme_color_override("font_color", Palette.TEXT if affordable else POOR_PRICE)
	_picture.modulate = Color.WHITE if affordable else Color(0.86, 0.84, 0.86, 0.8)
	_name.modulate.a = 1.0 if affordable else 0.78
	_coin.modulate = Color.WHITE if affordable else Color(0.8, 0.78, 0.8, 0.7)
	# The focus ring pales with the tile, so a tile in focus pales less.
	var pale: Color = POOR_FOCUSED if has_focus() else POOR
	self_modulate = Color.WHITE if affordable or is_armed else pale
	queue_redraw()


func _place() -> void:
	var inner: Rect2 = Rect2(Vector2.ZERO, size).grow(-GAP)
	inner.size.y -= 2.0
	var wide: bool = size.x >= WIDE
	var high: float = inner.size.y if wide else inner.size.y - NAME_HIGH + 4.0
	var side: float = minf(high, inner.size.x * (0.4 if wide else 0.48))
	var spill: float = side * (OVERSCAN - 1.0)
	_picture.position = (
		inner.position + Vector2(-spill * 0.5, (high - side) * 0.5 - spill * (0.5 if wide else 1.0))
	)
	_picture.size = Vector2(side + spill, side + spill)
	var left: float = inner.position.x + side + 6.0
	var price_top: float = inner.position.y
	var price_high: float = high
	if wide:
		var middle: float = inner.get_center().y
		_name.position = Vector2(left, middle - NAME_HIGH - 4.0)
		_name.size = Vector2(inner.end.x - left, NAME_HIGH)
		price_top = middle - 4.0
		price_high = 38.0
	else:
		_name.position = Vector2(inner.position.x, inner.end.y - NAME_HIGH)
		_name.size = Vector2(inner.size.x, NAME_HIGH)
	_name.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_LEFT if wide else HORIZONTAL_ALIGNMENT_CENTER
	)
	_name.add_theme_font_size_override("font_size", _name_size(25))
	_price.add_theme_font_size_override("font_size", 30)
	_coin.size = Vector2(COIN_SIDE, COIN_SIDE)
	if not wide and size.y >= TALL:
		_place_tall(inner)
		return
	_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_coin.position = Vector2(left, price_top + (price_high - COIN_SIDE) * 0.5)
	var text_left: float = left + (COIN_SIDE + 4.0 if _coin.visible else 0.0)
	_price.position = Vector2(text_left, price_top)
	_price.size = Vector2(inner.end.x - text_left, price_high)


## Few toys on sale have tall tiles: the picture over the whole width, the price, the name.
func _place_tall(inner: Rect2) -> void:
	var high: float = 40.0
	var top: float = inner.size.y - NAME_HIGH - high
	var side: float = minf(top * OVERSCAN, inner.size.x)
	_picture.position = Vector2(
		inner.get_center().x - side * 0.5, inner.position.y + (top - side) * 0.5
	)
	_picture.size = Vector2(side, side)
	var middle: float = inner.get_center().x
	var coin: float = COIN_SIDE + 4.0 if _coin.visible else 0.0
	var text: float = 54.0
	var left: float = middle - (coin + text) * 0.5
	_coin.position = Vector2(left, inner.position.y + top + (high - COIN_SIDE) * 0.5)
	_price.position = Vector2(left + coin, inner.position.y + top)
	_price.size = Vector2(text, high)
	_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT


## A long name gets a smaller font before it would lose letters.
func _name_size(wanted: int) -> int:
	var font: Font = _name.get_theme_font(&"font")
	var result: int = wanted
	while result > SMALLEST_NAME:
		var long: Vector2 = font.get_string_size(
			tr(_name.text), HORIZONTAL_ALIGNMENT_LEFT, -1.0, result
		)
		if long.x <= _name.size.x - 2.0:
			break
		result -= 1
	return result


func _draw() -> void:
	if armed:
		var fill: StyleBoxFlat = StyleBoxFlat.new()
		fill.bg_color = Color(Palette.STAR, 0.3)
		fill.set_corner_radius_all(ThemeBuilder.RADIUS)
		draw_style_box(fill, Rect2(Vector2.ZERO, size))
		var ring: StyleBox = get_theme_stylebox(&"focus", &"Button")
		draw_style_box(ring, Rect2(Vector2.ZERO, size))
