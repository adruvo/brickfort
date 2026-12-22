class_name ToyButton
extends Button
## One toy in the shop: a niche in the furniture with the toy in it and a price tag on the edge of
## the board below. Light falls into the niches the coins reach, the others lie in the dark. With
## many toys on sale the niches are narrow: beside the rug the name stands on a paper label under
## the toy then, on two lines, and the price in the corner (labelled). On a small phone there is no
## room for letters and the ToyCard says the name. Toys that are not unlocked yet are not in the
## shop at all.

## The board the toy stands on; the name or the price is pinned to it.
const BOARD: float = 36.0
## Under this width a niche shows picture and price only.
const NARROW: float = 160.0
## From this height on the toy on a label stands in the middle of its niche.
const TALL: float = 140.0
## From this height on the picture stands above the price, over the whole width. In a lower niche
## the price would leave the toy the size of a thumbnail.
const STACKED: float = 168.0
## A tile wider than this many times its height has the price beside the toy, not under it.
const WIDE: float = 1.35
const COIN_SIDE: float = 26.0
const SMALLEST_NAME: int = 18
const LETTERS: int = 28
## Letters on the label of a narrow niche, never smaller than 16 pixels on a 1280x800 screen. The
## shop gives all niches the same size.
const LABEL_LETTERS: Array[int] = [30, 28, 26, 24]
const LABEL_EDGE: float = 1.5
const LABEL_SPACING: int = -5
## The label takes at most this share of a niche, the toy needs the rest.
const LABEL_SHARE: float = 0.46
const CORNER_TAG: float = 32.0
## The rendered pictures have a margin around the toy.
const OVERSCAN: float = 1.22
const SHADE: Color = Color("20141c")
const POOR_TAG: Color = Color("c2a98a")
const POOR_PICTURE: Color = Color(0.8, 0.76, 0.82)
## The light in a niche comes and goes in this many seconds: with the coins of one bug half of the
## shop can come in reach at once, and it must not blink.
const LIGHT_SECONDS: float = 0.6

static var _slim: FontVariation

var toy: int = 0
var locked: bool = false
var armed: bool = false
var look: TrayLook = TrayLook.of(RoomCatalog.Room.BEDROOM)
## A narrow niche with its name on a label. Set by the shop.
var labelled: bool = false
## Letters of that label.
var letters: int = LABEL_LETTERS[-1]

var _picture: TextureRect = TextureRect.new()
## The price tag in the corner hangs in front of the toy.
var _corner: Control = Control.new()
var _name: Label = Label.new()
var _price: Label = Label.new()
var _coin: HudIcon = HudIcon.create(HudIcon.Kind.COIN, COIN_SIDE)
var _rich: bool = true
## How much light is in the niche, 0 to 1. Below 0: not lit yet, the first refresh sets it at once.
var _light: float = -1.0
var _tag: Rect2 = Rect2()
## The paper under a name on two lines, empty in all other niches.
var _label: Rect2 = Rect2()


func _init() -> void:
	theme_type_variation = &"NicheButton"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	_corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_corner.draw.connect(_draw_corner)
	add_child(_corner)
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


func write(on_label: bool, with_letters: int) -> void:
	if labelled == on_label and letters == with_letters:
		return
	labelled = on_label
	letters = with_letters
	_place()


## The bold letters of the theme, a little narrower: "Modelling" has to fit beside four others.
static func slim(of: Font) -> FontVariation:
	if _slim == null:
		_slim = FontVariation.new()
		var from: FontVariation = of as FontVariation
		_slim.base_font = from.base_font if from != null else of
		var server: TextServer = TextServerManager.get_primary_interface()
		_slim.variation_opentype = {server.name_to_tag("wght"): 590, server.name_to_tag("wdth"): 75}
	return _slim


## The largest letters with which every word of these names fits a niche of this size.
static func letters_for(names: PackedStringArray, font: Font, niche: Vector2) -> int:
	for size_now: int in LABEL_LETTERS:
		if label_height(font, size_now) > niche.y * LABEL_SHARE:
			continue
		var fits: bool = true
		for full_name: String in names:
			for word: String in full_name.split(" "):
				var long: float = _long(font, word, size_now)
				fits = fits and long <= niche.x - LABEL_EDGE * 2.0
		if fits:
			return size_now
	return LABEL_LETTERS[-1]


static func label_height(font: Font, with_letters: int) -> float:
	return ceilf(font.get_height(with_letters) * 2.0 + float(LABEL_SPACING)) + 4.0


static func _long(font: Font, text: String, with_letters: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, with_letters).x


## The price stands on the tag of a narrow niche, else on the back of the niche.
func _paint_price() -> void:
	var on_back: bool = not is_narrow()
	var light: bool = on_back and _light < 0.5 and not armed
	_price.add_theme_color_override("font_color", TrayLook.CREAM if light else Palette.TEXT)
	_price.modulate.a = 0.86 if light else 1.0


func _place() -> void:
	if size.x < 20.0:
		return
	var narrow: bool = is_narrow()
	_write_name(narrow and labelled)
	if narrow and labelled:
		_place_labelled()
		return
	_label = Rect2()
	var tall: bool = not narrow and size.y >= STACKED and size.x < size.y * WIDE
	var niche: Rect2 = Rect2(Vector2(5.0, 6.0), size - Vector2(10.0, BOARD + 4.0))
	_name.visible = not narrow
	_tag = Rect2(6.0, size.y - BOARD, size.x - 12.0, BOARD - 4.0)
	_price.add_theme_font_size_override("font_size", 28 if narrow else 31)
	var wide: float = _price.get_combined_minimum_size().x
	var coin: float = COIN_SIDE + 4.0 if _coin.visible else 0.0
	var picture: Rect2 = niche
	var price: Rect2
	if narrow:
		var tag: float = minf(coin + wide + 18.0, size.x - 6.0)
		_tag = Rect2((size.x - tag) * 0.5, size.y - BOARD, tag, BOARD - 3.0)
		price = Rect2(_tag.position.x + 9.0, _tag.position.y, coin + wide, _tag.size.y)
	elif tall:
		picture.size.y -= 54.0
		price = Rect2(
			niche.get_center().x - (coin + wide) * 0.5, niche.end.y - 38.0, coin + wide, 36.0
		)
	else:
		picture.size.x = minf(niche.size.x * 0.5, niche.size.y * 1.2)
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


## One line that is cut at its end, or two lines in the slim letters of the label.
func _write_name(on_label: bool) -> void:
	_name.clip_text = not on_label
	_name.autowrap_mode = (TextServer.AUTOWRAP_WORD_SMART if on_label else TextServer.AUTOWRAP_OFF)
	if not on_label:
		_name.remove_theme_font_override("font")
		_name.remove_theme_constant_override("line_spacing")
		return
	_name.add_theme_font_override("font", slim(get_theme_font(&"font", &"SmallBoldLabel")))
	_name.add_theme_constant_override("line_spacing", LABEL_SPACING)


## The toy over its name, the price in the corner.
func _place_labelled() -> void:
	var font: Font = _name.get_theme_font(&"font")
	var high: float = label_height(font, letters)
	_label = Rect2(LABEL_EDGE, size.y - high - 2.0, size.x - LABEL_EDGE * 2.0, high)
	_name.visible = true
	_name.add_theme_font_size_override("font_size", letters)
	_name.position = _label.position
	_name.size = _label.size
	_price.add_theme_font_size_override("font_size", 27)
	var wide: float = ceilf(_long(_price.get_theme_font(&"font"), _price.text, 27)) + 2.0
	var side: float = CORNER_TAG - 10.0
	var coin: float = side + 2.0 if _coin.visible else 0.0
	_tag = Rect2(0.0, 0.0, coin + wide + 12.0, CORNER_TAG)
	_coin.size = Vector2(side, side)
	_coin.position = Vector2(5.0, (CORNER_TAG - side) * 0.5)
	_price.position = Vector2(5.0 + coin, 0.0)
	_price.size = Vector2(wide, CORNER_TAG)
	# The toy stands on the label, to the right of the price, over it where the niche is low.
	var free: Rect2 = Rect2(4.0, 5.0, size.x - 8.0, _label.position.y - 5.0)
	var big: float = minf(free.size.x, free.size.y) * OVERSCAN
	_picture.size = Vector2(big, big)
	var middle: float = maxf(free.get_center().x, size.x - big * 0.44)
	if size.y >= TALL:
		middle = free.get_center().x + 6.0
	_picture.position = Vector2(
		middle - big * 0.5, free.end.y - big * (1.0 - (OVERSCAN - 1.0) * 0.3)
	)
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
	box.set_corner_radius_all(8)
	box.bg_color = look.dark.lerp(look.lit, lerpf(0.24, 1.0, _shine()))
	if armed:
		box.bg_color = Color("ffd24a")
	elif hot:
		box.bg_color = box.bg_color.lightened(0.14)
	var niche: Rect2 = Rect2(Vector2.ZERO, Vector2(size.x, size.y - BOARD * 0.5))
	draw_style_box(box, niche)
	# The shade of the board above and of the left wall.
	for step: int in 4:
		var deep: float = 5.0 + 5.0 * float(step)
		draw_rect(Rect2(3.0, 0.0, size.x - 6.0, deep), Color(SHADE, 0.11))
		draw_rect(Rect2(0.0, 4.0, deep * 0.6, niche.size.y - 4.0), Color(SHADE, 0.05))
	# Where the toy stands.
	var board_at: float = _label.position.y if _label.has_area() else size.y - BOARD
	var foot: Vector2 = Vector2(_picture.position.x + _picture.size.x * 0.5, board_at - 1.0)
	draw_set_transform(foot, 0.0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, _picture.size.x * 0.34, Color(SHADE, 0.28), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	# The board with its lit upper edge.
	var board: Rect2 = Rect2(0.0, board_at + 1.0, size.x, size.y - board_at - 1.0)
	box.bg_color = look.body
	box.set_corner_radius_all(4)
	draw_style_box(box, board)
	draw_rect(Rect2(0.0, board.position.y, size.x, 4.0), look.body.lightened(0.3))
	draw_rect(Rect2(0.0, size.y - 4.0, size.x, 4.0), look.body.darkened(0.4))
	# The tag pinned to it.
	box.bg_color = _tag_color()
	box.set_corner_radius_all(7)
	box.shadow_color = Color(SHADE, 0.35)
	box.shadow_size = 2
	box.shadow_offset = Vector2(0.0, 2.0)
	draw_style_box(box, _label if _label.has_area() else _tag)
	_corner.queue_redraw()
	if armed:
		draw_style_box(get_theme_stylebox(&"focus", &"Button"), Rect2(Vector2.ZERO, size))


func _draw_corner() -> void:
	if not _label.has_area():
		return
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = _tag_color()
	box.corner_radius_top_left = 8
	box.corner_radius_bottom_right = 10
	box.shadow_color = Color(SHADE, 0.35)
	box.shadow_size = 2
	box.shadow_offset = Vector2(0.0, 2.0)
	_corner.draw_style_box(box, _tag)
