class_name DeedBadge
extends Control
## How the deed of the run stands, beside the pause button: its drawing, the number it is about and
## a tick or a cross. The words come at the start of the run and stand in the pause. In a run with
## whims of the house (WhimCatalog) their drawings stand there instead.

const HIGH: float = 88.0
const LETTERS: int = 34

const WHIM_WIDE: float = 62.0

var _deed: int = DeedCatalog.NONE
var _whims: Array[int] = []
var _text: String = ""
var _holds: bool = true
var _lost: bool = false


func _init() -> void:
	name = "Deed"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func refresh(sim: TdSim) -> void:
	var deed: int = TdDeed.of(sim)
	visible = DeedCatalog.is_valid(deed) or not sim.plan.whims.is_empty()
	if not visible:
		return
	if not DeedCatalog.is_valid(deed):
		var known: Array[int] = sim.plan.whims.duplicate()
		if sim.wave < sim.plan.wakes - WhimCatalog.NOTICE:
			known[-1] = WhimCatalog.NONE
		if _whims != known:
			_whims = known
			custom_minimum_size = Vector2(24.0 + WHIM_WIDE * float(_whims.size()), HIGH)
			queue_redraw()
		return
	var count: int = TdDeed.count(sim)
	var limit: int = DeedCatalog.LIMIT[deed]
	var text: String = str(count) if limit == 0 else "%d/%d" % [count, limit]
	var holds: bool = DeedCatalog.holds(deed, count)
	var lost: bool = not TdDeed.is_kept(sim)
	if deed == _deed and text == _text and holds == _holds and lost == _lost:
		return
	_deed = deed
	_text = text
	_holds = holds
	_lost = lost
	custom_minimum_size = Vector2(118.0 + _long(), HIGH)
	queue_redraw()


func _long() -> float:
	var font: Font = get_theme_font(&"font", &"StatLabel")
	return font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letters.of(LETTERS)).x


## Something sleeps still.
func _ask(place: Vector2) -> void:
	var font: Font = get_theme_font(&"font", &"StatLabel")
	var letters: int = Letters.of(46)
	var wide: float = font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters).x
	var line: float = font.get_ascent(letters) - font.get_height(letters) * 0.5
	var from: Vector2 = place + Vector2(-wide * 0.5, line)
	draw_string(font, from, "?", HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters, Palette.TEXT_DIM)


func _draw() -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(ThemeBuilder.SLATE, 0.94)
	box.set_corner_radius_all(4)
	box.set_border_width_all(3)
	var tone: Color = Palette.positive() if _holds else Palette.negative()
	tone = Palette.TEXT_DIM if _lost else tone
	box.border_color = tone if _whims.is_empty() else Palette.ACCENT
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	for index: int in _whims.size():
		var place: Vector2 = Vector2(12.0 + WHIM_WIDE * (float(index) + 0.5), HIGH * 0.5)
		if _whims[index] == WhimCatalog.NONE:
			_ask(place)
			continue
		WhimGlyph.paint(self, _whims[index], place, 23.0, Palette.LIGHT)
	if not _whims.is_empty():
		return
	var ink: Color = Palette.TEXT_DIM if _lost else Palette.LIGHT
	DeedGlyph.paint(self, _deed, Vector2(38.0, HIGH * 0.5), 22.0, ink)
	var font: Font = get_theme_font(&"font", &"StatLabel")
	var line: float = (
		(HIGH - font.get_height(Letters.of(LETTERS))) * 0.5 + font.get_ascent(Letters.of(LETTERS))
	)
	draw_string(
		font, Vector2(70.0, line), _text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letters.of(LETTERS), ink
	)
	# A tick or a cross: not color alone.
	var at: Vector2 = Vector2(size.x - 24.0, HIGH * 0.5)
	if _holds and not _lost:
		draw_polyline(
			[at + Vector2(-9.0, 0.0), at + Vector2(-2.0, 8.0), at + Vector2(10.0, -8.0)],
			tone,
			5.0,
			true
		)
	else:
		draw_line(at + Vector2(-8.0, -8.0), at + Vector2(8.0, 8.0), tone, 5.0, true)
		draw_line(at + Vector2(-8.0, 8.0), at + Vector2(8.0, -8.0), tone, 5.0, true)
