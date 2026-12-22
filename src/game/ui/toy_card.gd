class_name ToyCard
extends Button
## What a toy is, before it costs anything: a paper card over the tray, right above the niches, with
## its picture, name, price, what it does and what to do next. It comes up when a niche is tapped or
## picked, when the mouse rests on it and when a pad or the keys walk onto it. It lies above the
## finger, moves nothing in the tray, and once the first toy of a kind is bought it makes room.
## In the hand a press on the card puts the toy back.

const LEAST: float = 200.0
const MOST: float = 400.0
const EDGE: float = 18.0
const COIN: float = 40.0
const CROSS: float = 52.0
const NAME_SIZES: Array[int] = [42, 38, 34, 30]
const TEXT_SIZES: Array[int] = [32, 30, 28, 26, 24, 22]

var _picture: TextureRect = TextureRect.new()
var _name: Label = Label.new()
var _price: Label = Label.new()
var _text: Label = Label.new()
var _stats: Label = Label.new()
var _act: Label = Label.new()
var _paper: StyleBoxFlat = TrayLook.paper()
var _held: bool = false
var _stock: bool = false
var _measured: String = ""
var _coin_at: Vector2 = Vector2.ZERO


func _init() -> void:
	name = "ToyCard"
	theme_type_variation = &"NicheButton"
	focus_mode = Control.FOCUS_NONE
	visible = false
	_paper.border_color = Palette.STAR
	_paper.set_border_width_all(5)
	_paper.set_expand_margin_all(4.0)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	for label: Label in [_name, _price, _text, _stats, _act]:
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)
	_name.name = "Title"
	_name.theme_type_variation = &"StatLabel"
	_price.theme_type_variation = &"StatLabel"
	_text.theme_type_variation = &"DimLabel"
	_text.add_theme_color_override("font_color", Palette.TEXT)
	_text.add_theme_constant_override("line_spacing", -3)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats.theme_type_variation = &"DimLabel"
	_act.theme_type_variation = &"SmallBoldLabel"
	resized.connect(_place)


## held: the toy is in the hand, not only looked at. note: why it did not work a moment ago.
func show_toy(
	sim: TdSim, toy: int, picture: Texture2D, stats: String, held: bool, note: String
) -> void:
	_held = held
	mouse_filter = Control.MOUSE_FILTER_STOP if held else Control.MOUSE_FILTER_IGNORE
	_picture.texture = picture
	_name.text = tr(ToyCatalog.name_key(toy))
	_text.text = effect_of(toy, tr)
	_stats.text = stats
	var left: int = sim.toys_left(toy)
	_stock = left >= 0
	_price.text = "x%d" % left if _stock else str(sim.toy_price(toy))
	var short: int = sim.toy_price(toy) - sim.coins
	var tone: Color = Palette.TEXT
	if not note.is_empty():
		_act.text = note
		tone = Palette.negative()
	elif not _stock and short > 0:
		_act.text = tr("HUD_COINS_SHORT").format({"count": short})
		tone = Palette.negative()
	elif held:
		var pad: bool = InputHints.device == InputGlyphs.Device.GAMEPAD
		_act.text = tr(BuildTips.worded("HUD_PUT_TOY", pad))
	else:
		_act.text = ""
	_act.add_theme_color_override("font_color", tone)
	visible = true
	var key: String = "|".join([_name.text, _price.text, _stats.text, _act.text, str(held)])
	if key != _measured:
		_measured = key
		_place()


## Its sentence without the name in front: the card has the name as its title.
static func effect_of(toy: int, translate: Callable) -> String:
	var text: String = translate.call("TOY_%s_TEXT" % ToyCatalog.IDS[toy].to_upper())
	var from: int = text.find(": ")
	if from < 0:
		return text
	text = text.substr(from + 2)
	return text.left(1).to_upper() + text.substr(1)


func toy_name() -> String:
	return _name.text


func hint() -> String:
	return _act.text


func _place() -> void:
	if size.x < 100.0 or _name.text.is_empty():
		return
	var side: float = minf(size.y - EDGE, size.x * 0.27)
	_picture.position = Vector2(6.0, (size.y - side) * 0.5)
	_picture.size = Vector2(side, side)
	var left: float = side + 20.0
	var wide: float = size.x - left - EDGE
	# Name, coin and price in one line, the cross that puts the toy back at its end.
	var room: float = wide - (CROSS + 14.0 if _held else 0.0)
	var font: Font = _name.get_theme_font(&"font")
	var letters: int = NAME_SIZES[-1]
	var long: float = 0.0
	for size_now: int in NAME_SIZES:
		long = font.get_string_size(_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size_now).x
		var cost: float = _width(font, _price.text, size_now)
		letters = size_now
		if long + cost + COIN + 32.0 <= room:
			break
	for label: Label in [_name, _price]:
		label.add_theme_font_size_override("font_size", letters)
	var line: float = font.get_height(letters)
	var top: float = 10.0
	_name.position = Vector2(left, top)
	_name.size = Vector2(long + 4.0, line)
	_coin_at = Vector2(left + long + 24.0, top + (line - COIN) * 0.5)
	_price.position = Vector2(_coin_at.x + (0.0 if _stock else COIN + 6.0), top)
	_price.size = Vector2(120.0, line)
	# The last lines stand at the foot, the sentence gets what is left between.
	var foot: float = size.y - 12.0
	var small: Font = _act.get_theme_font(&"font")
	if not _act.text.is_empty():
		var act: int = 30
		while act > 22 and _width(small, _act.text, act) > wide:
			act -= 2
		_act.add_theme_font_size_override("font_size", act)
		foot -= small.get_height(act)
		_act.position = Vector2(left, foot)
		_act.size = Vector2(wide, small.get_height(act))
	var plain: Font = _stats.get_theme_font(&"font")
	var tiny: int = 26
	while tiny > 20 and _width(plain, _stats.text, tiny) > wide:
		tiny -= 2
	_stats.add_theme_font_size_override("font_size", tiny)
	foot -= plain.get_height(tiny)
	_stats.position = Vector2(left, foot)
	_stats.size = Vector2(wide, plain.get_height(tiny))
	var from: float = top + line
	var words: Font = _text.get_theme_font(&"font")
	var chosen: int = TEXT_SIZES[-1]
	for size_now: int in TEXT_SIZES:
		var box: Vector2 = words.get_multiline_string_size(
			_text.text, HORIZONTAL_ALIGNMENT_LEFT, wide, size_now
		)
		if box.y <= foot - from:
			chosen = size_now
			break
	_text.add_theme_font_size_override("font_size", chosen)
	_text.position = Vector2(left, from)
	_text.size = Vector2(wide, foot - from)
	queue_redraw()


static func _width(font: Font, text: String, letters: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters).x


func _draw() -> void:
	draw_style_box(_paper, Rect2(Vector2.ZERO, size))
	# The picture stands in its own light.
	var middle: Vector2 = _picture.position + _picture.size * 0.5
	draw_circle(middle, _picture.size.x * 0.47, Color(Palette.STAR, 0.28), true, -1.0, true)
	if not _stock:
		HudIcon.paint(self, HudIcon.Kind.COIN, Rect2(_coin_at, Vector2(COIN, COIN)), Color.WHITE)
	if not _held:
		return
	var cross: Vector2 = Vector2(size.x - EDGE - CROSS * 0.5, 14.0 + CROSS * 0.5)
	draw_circle(cross, CROSS * 0.5, Color(Palette.TEXT, 0.14), true, -1.0, true)
	for way: Vector2 in [Vector2(1.0, 1.0), Vector2(1.0, -1.0)]:
		var arm: Vector2 = way * CROSS * 0.2
		draw_line(cross - arm, cross + arm, Palette.TEXT, 6.0, true)
