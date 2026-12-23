class_name ToyButton
extends Button
## One toy in the shop: a niche in the furniture with the toy in it. Light falls into the niches the
## coins reach, the others lie in the dark. A wide niche has the name of the toy on the board below;
## with many toys on sale the niches are narrow and hold a large picture and the price, nothing
## else: the card of the toy (ToyCard) says its name as soon as somebody points at it. Toys that are
## not unlocked yet are not in the shop at all.

## The board the toy stands on; the name or the price is pinned to it.
const BOARD: float = 36.0
## The board of a niche without a name whose price stands beside the toy.
const BARE_BOARD: float = 14.0
## Under this width a niche shows picture and price only.
const NARROW: float = 160.0
## From this height on the picture stands above the price, over the whole width. In a lower niche
## the price would leave the toy the size of a thumbnail.
const STACKED: float = 168.0
## A tile wider than this many times its height has the price beside the toy, not under it.
const WIDE: float = 1.35
const COIN_SIDE: float = 26.0
const SMALLEST_NAME: int = 18
const LETTERS: int = 28
## The rendered pictures have a margin around the toy.
const OVERSCAN: float = 1.1
const SHADE: Color = Color("050403")
const POOR_TAG: Color = Color("171a20")
const POOR_PICTURE: Color = Color(0.62, 0.6, 0.66)
const POOR_PRICE: Color = Color("9a938a")
## The light in a niche comes and goes in this many seconds: with the coins of one bug half of the
## shop can come in reach at once, and it must not blink.
const LIGHT_SECONDS: float = 0.6

var toy: int = 0
var locked: bool = false
var armed: bool = false
## With many toys on sale the niche leaves the name to the card of the toy, also where it would fit.
var plain: bool = false:
	set(value):
		if plain != value:
			plain = value
			_place()
var look: TrayLook = TrayLook.of(RoomCatalog.Room.BEDROOM)

var _picture: TextureRect = TextureRect.new()
var _name: Label = Label.new()
var _price: Label = Label.new()
var _coin: HudIcon = HudIcon.create(HudIcon.Kind.COIN, COIN_SIDE)
var _rich: bool = true
## How much light is in the niche, 0 to 1. Below 0: not lit yet, the first refresh sets it at once.
var _light: float = -1.0
var _tag: Rect2 = Rect2()
var _board: float = BOARD


func _init() -> void:
	theme_type_variation = &"NicheButton"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	_name.theme_type_variation = &"KeycapLabel"
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	_rich = affordable
	_coin.visible = left < 0
	var text: String = str(price) if left < 0 else "x%d" % left
	if text != _price.text:
		_price.text = text
		_place()
	if _light < 0.0 or not is_visible_in_tree():
		_light = 1.0 if affordable else 0.0
	set_process(true)
	_paint()


func _process(delta: float) -> void:
	var wanted: float = 1.0 if _rich else 0.0
	if _light < 0.0 or _light == wanted:
		set_process(false)
		return
	_light = move_toward(_light, wanted, delta / LIGHT_SECONDS)
	_paint()


## Everything whose color hangs on the light in the niche.
func _paint() -> void:
	_picture.modulate = Color.WHITE if armed else POOR_PICTURE.lerp(Color.WHITE, _shine())
	_coin.modulate = Color(0.8, 0.76, 0.76, 0.9).lerp(Color.WHITE, _shine())
	_paint_price()
	queue_redraw()


func _shine() -> float:
	return smoothstep(0.0, 1.0, maxf(_light, 0.0))


func _tag_color() -> Color:
	return TrayLook.PAPER if armed else POOR_TAG.lerp(TrayLook.PAPER, _shine())


## Too narrow for name and price side by side.
func is_narrow() -> bool:
	return size.x < NARROW


## Does the niche say what the toy is, or is that left to the card?
func shows_name() -> bool:
	return _name.visible


func _paint_price() -> void:
	_price.add_theme_color_override("font_color", TrayLook.CREAM if _rich or armed else POOR_PRICE)


func _place() -> void:
	if size.x < 20.0:
		return
	var narrow: bool = is_narrow()
	var tall: bool = not narrow and size.y >= STACKED and size.x < size.y * WIDE
	var bare: bool = plain and not narrow and not tall
	_board = BARE_BOARD if bare else BOARD
	var niche: Rect2 = Rect2(Vector2(5.0, 6.0), size - Vector2(10.0, _board + 4.0))
	_name.visible = not narrow and not plain
	_tag = Rect2(6.0, size.y - BOARD, size.x - 12.0, BOARD - 4.0)
	_price.add_theme_font_size_override("font_size", 28 if narrow else 31)
	var wide: float = _price.get_combined_minimum_size().x
	var coin: float = COIN_SIDE + 4.0 if _coin.visible else 0.0
	var picture: Rect2 = niche
	var price: Rect2
	if narrow:
		_tag = Rect2()
		price = Rect2((size.x - coin - wide) * 0.5, size.y - BOARD + 1.0, coin + wide, BOARD - 4.0)
	elif tall:
		picture.size.y -= 54.0
		price = Rect2(
			niche.get_center().x - (coin + wide) * 0.5, niche.end.y - 38.0, coin + wide, 36.0
		)
	else:
		picture.size.x = minf(niche.size.x * (0.56 if bare else 0.5), niche.size.y * 1.2)
		if bare:
			_tag = Rect2()
		var left: float = picture.end.x + 2.0
		price = Rect2(
			left + maxf((niche.end.x - left - coin - wide) * 0.5, 0.0),
			niche.position.y,
			coin + wide,
			niche.size.y
		)
	var side: float = minf(picture.size.x, picture.size.y) * (1.08 if tall else OVERSCAN)
	_picture.size = Vector2(side, side)
	_picture.position = Vector2(
		picture.get_center().x - side * 0.5, picture.end.y - side * (1.0 - (OVERSCAN - 1.0) * 0.3)
	)
	_coin.size = Vector2(COIN_SIDE, COIN_SIDE)
	_coin.position = Vector2(price.position.x, price.get_center().y - COIN_SIDE * 0.5)
	_price.position = Vector2(price.position.x + coin, price.position.y)
	_price.size = Vector2(wide, price.size.y)
	_name.position = _tag.position + Vector2(4.0, 0.0)
	_name.size = _tag.size - Vector2(8.0, 0.0)
	_name.add_theme_font_size_override("font_size", _name_size(LETTERS))
	_paint_price()
	queue_redraw()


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
	var hot: bool = is_hovered() or button_pressed
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.set_corner_radius_all(1)
	box.bg_color = look.dark.lerp(look.lit, lerpf(0.24, 1.0, _shine()))
	if armed:
		box.bg_color = Color("4a3a22")
	elif hot:
		box.bg_color = box.bg_color.lightened(0.14)
	var niche: Rect2 = Rect2(Vector2.ZERO, Vector2(size.x, size.y - _board * 0.5))
	draw_style_box(box, niche)
	# The shade of the board above and of the left wall.
	for step: int in 4:
		var deep: float = 5.0 + 5.0 * float(step)
		draw_rect(Rect2(3.0, 0.0, size.x - 6.0, deep), Color(SHADE, 0.11))
		draw_rect(Rect2(0.0, 4.0, deep * 0.6, niche.size.y - 4.0), Color(SHADE, 0.05))
	# Where the toy stands.
	var board_at: float = size.y - _board
	var foot: Vector2 = Vector2(_picture.position.x + _picture.size.x * 0.5, board_at - 1.0)
	draw_set_transform(foot, 0.0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, _picture.size.x * 0.34, Color(SHADE, 0.28), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	# The board with its lit upper edge.
	var board: Rect2 = Rect2(0.0, board_at + 1.0, size.x, size.y - board_at - 1.0)
	box.bg_color = look.body
	box.set_corner_radius_all(0)
	draw_style_box(box, board)
	draw_rect(Rect2(0.0, board.position.y, size.x, 2.0), look.body.lightened(0.22))
	draw_rect(Rect2(0.0, size.y - 3.0, size.x, 3.0), look.body.darkened(0.4))
	# The tag pinned to it.
	box.bg_color = _tag_color()
	box.set_corner_radius_all(1)
	box.shadow_color = Color(SHADE, 0.35)
	box.shadow_size = 2
	box.shadow_offset = Vector2(0.0, 2.0)
	if _tag.has_area():
		draw_style_box(box, _tag)
	if armed:
		draw_style_box(get_theme_stylebox(&"focus", &"Button"), Rect2(Vector2.ZERO, size))
