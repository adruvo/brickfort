class_name KitBoard
extends VBoxContainer
## What a kit can do in this room (KitPage): every bug that comes with the best answer that was
## packed, or a red ring when nobody has one, and what the kit has and lacks.

## Upright there is room for large pictures, lying down the button must stay on the screen.
const PICTURE: float = 122.0
const PICTURE_WIDE: float = 88.0
const LETTERS: int = 28
const BUGS: int = 7

## The bugs shown, the worst first.
var bugs: Array[int] = []

var _icons: ToyIcons
var _owned: Array[int] = []
var _kit: Array[int] = []
var _answers: Array[TextureRect] = []
var _pictures: Array[TextureRect] = []
var _checks: Array[Check] = []
var _advice: Label = Label.new()


## A word with a tick or a cross before it: not color alone.
class Check:
	extends Control
	var text: String = ""
	var has: bool = true

	func say(word: String, there: bool) -> void:
		text = word
		has = there
		var font: Font = get_theme_font(&"font", &"SmallBoldLabel")
		var long: float = (
			font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letters.of(LETTERS)).x
		)
		custom_minimum_size = Vector2(long + 38.0, 40.0)
		queue_redraw()

	func _draw() -> void:
		var tone: Color = Palette.positive() if has else Palette.negative()
		var at: Vector2 = Vector2(14.0, 20.0)
		if has:
			var tick: PackedVector2Array = [
				at + Vector2(-9.0, 0.0), at + Vector2(-2.0, 8.0), at + Vector2(10.0, -8.0)
			]
			draw_polyline(tick, tone, 5.0, true)
		else:
			draw_line(at + Vector2(-8.0, -8.0), at + Vector2(8.0, 8.0), tone, 5.0, true)
			draw_line(at + Vector2(-8.0, 8.0), at + Vector2(8.0, -8.0), tone, 5.0, true)
		var font: Font = get_theme_font(&"font", &"SmallBoldLabel")
		var line: float = (
			20.0 - font.get_height(Letters.of(LETTERS)) * 0.5 + font.get_ascent(Letters.of(LETTERS))
		)
		var ink: Color = Palette.TEXT_DIM if has else Palette.LIGHT
		draw_string(
			font,
			Vector2(34.0, line),
			text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1.0,
			Letters.of(LETTERS),
			ink
		)


static func create(sim: TdSim, icons: ToyIcons, owned: Array[int]) -> KitBoard:
	var board: KitBoard = KitBoard.new()
	board.name = "Board"
	board._icons = icons
	board._owned = owned
	for wave: int in range(1, sim.plan.last_wave() + 1):
		for entry: Vector2i in sim.plan.summary(wave):
			if not board.bugs.has(entry.x):
				board.bugs.append(entry.x)
	board.bugs.sort_custom(
		func(a: int, b: int) -> bool: return EnemyCatalog.threat(a) > EnemyCatalog.threat(b)
	)
	board.bugs = board.bugs.slice(0, BUGS)
	return board


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	var title: Label = Label.new()
	title.name = "Title"
	title.theme_type_variation = &"SmallBoldLabel"
	title.text = "KIT_WHO_STOPS"
	title.add_theme_font_size_override("font_size", LETTERS)
	add_child(title)
	var row: HBoxContainer = HBoxContainer.new()
	add_child(row)
	for kind: int in bugs:
		var pair: Control = Control.new()
		pair.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pair.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(pair)
		var bug: TextureRect = _picture(_icons.bug_texture(kind))
		pair.add_child(bug)
		_pictures.append(bug)
		var answer: TextureRect = _picture(null)
		answer.draw.connect(_draw_ring.bind(answer))
		pair.add_child(answer)
		_answers.append(answer)
	var words: HFlowContainer = HFlowContainer.new()
	words.add_theme_constant_override("h_separation", 26)
	add_child(words)
	for need: int in KitCatalog.Need.size():
		var check: Check = Check.new()
		check.name = "Need%d" % need
		check.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_child(check)
		_checks.append(check)
	_advice.name = "Advice"
	_advice.theme_type_variation = &"AccentLabel"
	_advice.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_advice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Letters.put(_advice, LETTERS)
	# The big button must not move under the finger.
	_advice.custom_minimum_size.y = 40.0
	add_child(_advice)
	layout(true, self)
	refresh(_kit)


## Lying down the advice goes to the column at the side.
func layout(portrait: bool, side: Control) -> void:
	var size_now: float = PICTURE if portrait else PICTURE_WIDE
	for index: int in _pictures.size():
		_put(_pictures[index], 0.0, size_now)
		_put(_answers[index], size_now * 0.8, size_now)
		var pair: Control = _pictures[index].get_parent()
		pair.custom_minimum_size = Vector2(size_now, size_now * 1.8)
	var home: Control = self if portrait else side
	if _advice.get_parent() != home:
		_advice.reparent(home, false)


func refresh(kit: Array[int]) -> void:
	_kit = kit
	for index: int in _answers.size():
		var toy: int = KitCatalog.answer(kit, bugs[index])
		_answers[index].texture = _icons.texture(toy) if toy >= 0 else null
		_answers[index].queue_redraw()
	var lacks: Array[KitCatalog.Need] = KitCatalog.lacks(kit)
	for need: int in _checks.size():
		_checks[need].say(tr(KitCatalog.need_key(need)), not lacks.has(need))
	_advice.text = ""
	for need: KitCatalog.Need in lacks:
		var toy: int = KitCatalog.helper(need, _owned)
		if toy >= 0:
			_advice.text = tr("KIT_LACKS").format(
				{"need": tr(KitCatalog.need_key(need)), "toy": tr(ToyCatalog.name_key(toy))}
			)
			break


## The words of the advice, "" for a kit that lacks nothing.
func advice() -> String:
	return _advice.text


func _draw_ring(answer: TextureRect) -> void:
	if answer.texture == null:
		var middle: Vector2 = answer.size * 0.5
		draw_ring(answer, middle)


static func draw_ring(on: Control, middle: Vector2) -> void:
	on.draw_arc(middle, 32.0, 0.0, TAU, 28, Palette.negative(), 4.0, true)
	on.draw_line(
		middle + Vector2(-22.0, 22.0), middle + Vector2(22.0, -22.0), Palette.negative(), 4.0, true
	)


static func _put(picture: TextureRect, top: float, tall: float) -> void:
	picture.offset_top = top
	picture.offset_bottom = top + tall


static func _picture(texture: Texture2D) -> TextureRect:
	var picture: TextureRect = TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.set_anchors_preset(Control.PRESET_TOP_WIDE)
	return picture
