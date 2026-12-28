class_name DeedBadge
extends Control
## How the deed of the run stands, beside the pause button: its drawing, the number it is about and
## a tick or a cross. The words come at the start of the run and stand in the pause.

const HIGH: float = 88.0
const LETTERS: int = 34

var _deed: int = DeedCatalog.NONE
var _text: String = ""
var _holds: bool = true
var _lost: bool = false


func _init() -> void:
	name = "Deed"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func refresh(sim: TdSim) -> void:
	var deed: int = TdDeed.of(sim)
	visible = DeedCatalog.is_valid(deed)
	if not visible:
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


func _draw() -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(ThemeBuilder.SLATE, 0.94)
	box.set_corner_radius_all(4)
	box.set_border_width_all(3)
	var tone: Color = Palette.positive() if _holds else Palette.negative()
	tone = Palette.TEXT_DIM if _lost else tone
	box.border_color = tone
	draw_style_box(box, Rect2(Vector2.ZERO, size))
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
