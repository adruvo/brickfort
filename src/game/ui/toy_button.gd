class_name ToyButton
extends Button
## One toy in the shop: a niche in the furniture with the toy in it. Light falls into the niches the
## coins reach, the others lie in the dark. A wide niche has the name of the toy on the board below.
## With many toys on sale (plain) the niche is a glass case: the toy fills it, the price is on the
## board, and a short name stands over the board until the toy was built once in this save and
## whenever somebody points at it, walks onto it or holds it. Toys that are not unlocked yet are not
## in the shop at all.

## The board the toy stands on; the name or the price is pinned to it.
const BOARD: float = 36.0
## The strip with the short name over the board of a glass case.
const NAME_HIGH: float = 30.0
## From this height on the picture stands above the price, over the whole width. In a lower niche
## the price would leave the toy the size of a thumbnail.
const STACKED: float = 168.0
## A tile wider than this many times its height has the price beside the toy, not under it.
const WIDE: float = 1.35
const COIN_SIDE: float = 26.0
const SMALLEST_NAME: int = 18
## A narrower niche has the short name, or half of them would be too small to read.
const NAME_WIDE: float = 168.0
const LETTERS: int = 28
const SHADE: Color = Color("050403")
const POOR_TAG: Color = Color("171a20")
const POOR_PICTURE: Color = Color(0.72, 0.71, 0.76)
## The light behind the toy, so that a dark one is a clear shape.
const GLOW: Color = Color("ffe2b4")
const POOR_PRICE: Color = Color("9a938a")
## The light in a niche comes and goes in this many seconds: with the coins of one bug half of the
## shop can come in reach at once, and it must not blink.
const LIGHT_SECONDS: float = 0.6

static var _glow_picture: GradientTexture2D

var toy: int = 0
var locked: bool = false
var armed: bool = false
## Many toys are on sale: a glass case with a short name.
var plain: bool = false:
	set(value):
		if plain != value:
			plain = value
			_place()
## The toy was built once: its name is only there when somebody asks for it.
var known: bool = false:
	set(value):
		if known != value:
			known = value
			_place()
## It waits in the suitcase of a long night and costs nothing: a golden frame.
var gift: bool = false
## The floor lacks it for the wave that comes (TdCounsel): a golden pennant.
var wanted: bool = false:
	set(value):
		if wanted != value:
			wanted = value
			queue_redraw()
var look: TrayLook = TrayLook.of(RoomCatalog.Room.BEDROOM)

var _picture: TextureRect = TextureRect.new()
var _name: Label = Label.new()
var _price: Label = Label.new()
var _coin: HudIcon = HudIcon.create(HudIcon.Kind.COIN, COIN_SIDE)
var _rich: bool = true
## How much light is in the niche, 0 to 1. Below 0: not lit yet, the first refresh sets it at once.
var _light: float = -1.0
var _tag: Rect2 = Rect2()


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
	for sent: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited]:
		sent.connect(_ask)


func setup(toy_id: int, picture: Texture2D) -> void:
	toy = toy_id
	name = "Toy%d" % toy_id
	_picture.texture = picture


## left is how many of this toy a puzzle box still holds, -1 when coins are the limit.
func refresh(price: int, affordable: bool, is_locked: bool, is_armed: bool, left: int = -1) -> void:
	locked = is_locked
	if armed != is_armed:
		armed = is_armed
		_ask()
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


## A soft round light, one picture for all niches.
static func _glow() -> GradientTexture2D:
	if _glow_picture == null:
		var fade: Gradient = Gradient.new()
		fade.set_color(0, Color.WHITE)
		fade.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		_glow_picture = GradientTexture2D.new()
		_glow_picture.gradient = fade
		_glow_picture.fill = GradientTexture2D.FILL_RADIAL
		_glow_picture.fill_from = Vector2(0.5, 0.5)
		_glow_picture.fill_to = Vector2(1.0, 0.5)
		_glow_picture.width = 128
		_glow_picture.height = 128
	return _glow_picture


func _shine() -> float:
	return smoothstep(0.0, 1.0, maxf(_light, 0.0))


func _tag_color() -> Color:
	return TrayLook.PAPER if armed else POOR_TAG.lerp(TrayLook.PAPER, _shine())


## Does the niche say what the toy is?
func shows_name() -> bool:
	return _name.visible


## Somebody points at the niche, or stopped doing so.
func _ask() -> void:
	if plain and known:
		_name.visible = armed or has_focus() or is_hovered()
		queue_redraw()


func _paint_price() -> void:
	_price.add_theme_color_override("font_color", TrayLook.CREAM if _rich or armed else POOR_PRICE)


func _place() -> void:
	if size.x < 20.0:
		return
	var tall: bool = size.y >= STACKED and size.x < size.y * WIDE
	var niche: Rect2 = Rect2(Vector2(5.0, 6.0), size - Vector2(10.0, BOARD + 4.0))
	var letters: int = 31
	if plain:
		letters = clampi(int(size.x * 0.24), 26, 34)
	Letters.put(_price, letters)
	var wide: float = _price.get_combined_minimum_size().x
	var coin: float = COIN_SIDE + 4.0 if _coin.visible else 0.0
	var picture: Rect2 = niche
	var price: Rect2
	_tag = Rect2(6.0, size.y - BOARD, size.x - 12.0, BOARD - 4.0)
	if plain:
		_tag = Rect2(0.0, size.y - BOARD - NAME_HIGH + 1.0, size.x, NAME_HIGH)
		picture = Rect2(
			2.0, 3.0, size.x - 4.0, size.y - BOARD - (3.0 if known else NAME_HIGH + 1.0)
		)
		price = Rect2((size.x - coin - wide) * 0.5, size.y - BOARD + 1.0, coin + wide, BOARD - 4.0)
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
	var side: float = minf(picture.size.x, picture.size.y)
	_picture.size = Vector2(side, side)
	_picture.position = Vector2(picture.get_center().x - side * 0.5, picture.end.y - side)
	_coin.size = Vector2(COIN_SIDE, COIN_SIDE)
	_coin.position = Vector2(price.position.x, price.get_center().y - COIN_SIDE * 0.5)
	_price.position = Vector2(price.position.x + coin, price.position.y)
	_price.size = Vector2(wide, price.size.y)
	var brief: bool = plain or size.x < NAME_WIDE
	_name.text = ToyCatalog.short_key(toy) if brief else ToyCatalog.name_key(toy)
	_name.visible = not plain or not known or armed or has_focus() or is_hovered()
	_name.position = _tag.position + Vector2(2.0, 0.0)
	_name.size = _tag.size - Vector2(4.0, 0.0)
	Letters.put(_name, _name_size(LETTERS))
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
	var niche: Rect2 = Rect2(Vector2.ZERO, Vector2(size.x, size.y - BOARD * 0.5))
	draw_style_box(box, niche)
	# The light behind the toy.
	var middle: Vector2 = _picture.position + _picture.size * Vector2(0.5, 0.52)
	var light: float = 0.32 if armed else lerpf(0.17, 0.32, _shine())
	var wide: float = minf(_picture.size.y * 0.7, middle.x - 2.0)
	draw_texture_rect(
		_glow(),
		Rect2(middle - Vector2(wide, wide), Vector2(wide, wide) * 2.0),
		false,
		Color(GLOW, light)
	)
	# The shade of the board above and of the left wall.
	for step: int in 4:
		var deep: float = 3.0 + 4.0 * float(step)
		draw_rect(Rect2(3.0, 0.0, size.x - 6.0, deep), Color(SHADE, 0.1))
		draw_rect(Rect2(0.0, 4.0, deep * 0.6, niche.size.y - 4.0), Color(SHADE, 0.05))
	# Where the toy stands.
	var board_at: float = size.y - BOARD
	var foot: Vector2 = Vector2(middle.x, _picture.position.y + _picture.size.y * 0.93)
	draw_set_transform(foot, 0.0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, _picture.size.x * 0.36, Color(SHADE, 0.3), true, -1.0, true)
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
	if _name.visible and not plain:
		draw_style_box(box, _tag)
	elif _name.visible:
		draw_rect(_tag, Color(SHADE, 0.62))
	if wanted:
		_draw_pennant()
	if gift:
		box.draw_center = false
		box.shadow_size = 0
		box.border_color = Palette.STAR
		box.set_border_width_all(3)
		draw_style_box(box, Rect2(Vector2.ZERO, size))
	if armed:
		draw_style_box(get_theme_stylebox(&"focus", &"Button"), Rect2(Vector2.ZERO, size))


## It hangs from the upper right corner, away from the toy and from its name.
func _draw_pennant() -> void:
	var wide: float = clampf(size.x * 0.2, 16.0, 26.0)
	var right: float = size.x - 4.0
	var high: float = wide * 1.5
	var cloth: PackedVector2Array = [
		Vector2(right - wide, 0.0),
		Vector2(right, 0.0),
		Vector2(right, high),
		Vector2(right - wide * 0.5, high - wide * 0.42),
		Vector2(right - wide, high),
	]
	draw_colored_polygon(cloth, Palette.STAR)
	var middle: float = right - wide * 0.5
	draw_rect(Rect2(middle - wide * 0.09, wide * 0.16, wide * 0.18, wide * 0.5), SHADE)
	draw_rect(Rect2(middle - wide * 0.09, wide * 0.76, wide * 0.18, wide * 0.16), SHADE)
