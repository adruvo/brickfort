class_name ShelfPlace
extends Button
## The button over one place of the toy shelf: a thin frame while it is chosen and a paper tag with
## the price on the board. The thing itself is a model of ShelfView behind it.

const TAG_HIGH: float = 38.0
const LETTERS: int = 28
const STAR: float = 13.0
const TAG: Color = Color("171310")

var chosen: bool = false
## Pressed with a finger or the mouse: that only chooses. A key or a pad button buys at once.
var tapped: bool = false

var _price: int = 0
var _within_reach: bool = false


func _init() -> void:
	flat = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	for style: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	gui_input.connect(_on_input)
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)


## price: 0 for what is owned already.
func write(price: int, within_reach: bool) -> void:
	_price = price
	_within_reach = within_reach
	queue_redraw()


func _on_input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		tapped = true
	elif event is InputEventKey or event is InputEventJoypadButton or event is InputEventAction:
		tapped = false


func _draw() -> void:
	if chosen or is_hovered():
		var frame: StyleBoxFlat = StyleBoxFlat.new()
		frame.draw_center = false
		frame.border_color = Palette.FOCUS if chosen else Color(Palette.FOCUS, 0.35)
		frame.set_border_width_all(4 if chosen else 2)
		frame.set_corner_radius_all(6)
		draw_style_box(frame, Rect2(Vector2.ZERO, size).grow(-3.0))
	if _price <= 0:
		return
	var font: Font = get_theme_font(&"font", &"StatLabel")
	var text: String = str(_price)
	var long: float = (
		font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letters.of(LETTERS)).x
	)
	var wide: float = long + STAR * 2.0 + 28.0
	var tag: Rect2 = Rect2((size.x - wide) * 0.5, size.y - TAG_HIGH - 2.0, wide, TAG_HIGH)
	var paper: StyleBoxFlat = StyleBoxFlat.new()
	paper.bg_color = TAG
	paper.border_color = Palette.STAR if _within_reach else Palette.OUTLINE
	paper.set_border_width_all(2)
	paper.set_corner_radius_all(4)
	draw_style_box(paper, tag)
	var ink: Color = Palette.STAR if _within_reach else Palette.TEXT_DIM
	var star: Vector2 = tag.position + Vector2(10.0 + STAR, TAG_HIGH * 0.5)
	draw_colored_polygon(HudIcon.star_points(star, STAR, STAR * 0.45), ink)
	var line: float = (
		(TAG_HIGH - font.get_height(Letters.of(LETTERS))) * 0.5
		+ font.get_ascent(Letters.of(LETTERS))
	)
	var at: Vector2 = tag.position + Vector2(STAR * 2.0 + 18.0, line)
	var words: Color = Palette.LIGHT if _within_reach else Palette.TEXT_DIM
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letters.of(LETTERS), words)
