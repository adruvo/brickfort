class_name PairPlate
extends Control
## Two toys tied together by a string: a pair that was found. While it is not, two dark outlines and
## a question mark. small leaves out the sentence.

const SMALL: float = 84.0
const LARGE: float = 132.0
const STRING: Color = Color("c9a35e")
const DARK: Color = Color(0.0, 0.0, 0.0, 0.72)

var pair: int = 0
var known: bool = false

var _small: bool = false
var _pictures: Array[TextureRect] = []


static func create(which: int, is_known: bool, icons: ToyIcons, small: bool) -> PairPlate:
	var plate: PairPlate = PairPlate.new()
	plate.pair = which
	plate.known = is_known
	plate._small = small
	plate.name = "Pair_%s" % PairCatalog.IDS[which]
	var toys: Vector2i = PairCatalog.TOYS[which]
	for toy: int in [toys.x, toys.y]:
		var picture: TextureRect = TextureRect.new()
		picture.texture = icons.texture(toy)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.modulate = Color.WHITE if is_known else DARK
		picture.visible = is_known
		plate._pictures.append(picture)
		plate.add_child(picture)
	return plate


func _ready() -> void:
	var side: float = SMALL if _small else LARGE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(side * 1.9, side)
	for index: int in _pictures.size():
		_pictures[index].size = Vector2(side, side)
		_pictures[index].position = Vector2(side * 0.9 * float(index), 0.0)


func _draw() -> void:
	var side: float = SMALL if _small else LARGE
	var left: Vector2 = Vector2(side * 0.5, side * 0.86)
	var right: Vector2 = Vector2(side * 1.4, side * 0.86)
	draw_set_transform(Vector2(side * 0.95, side * 0.9), 0.0, Vector2(1.0, 0.2))
	draw_circle(Vector2.ZERO, side * 0.9, Color(0.0, 0.0, 0.0, 0.26), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	if known:
		var line: PackedVector2Array = PackedVector2Array()
		for step: int in 13:
			var t: float = float(step) / 12.0
			line.append(left.lerp(right, t) + Vector2(0.0, sin(t * PI) * side * 0.1))
		draw_polyline(line, STRING.darkened(0.45), 7.0, true)
		draw_polyline(line, STRING, 4.0, true)
		return
	var font: Font = get_theme_font(&"font", &"HeaderLabel")
	for index: int in 2:
		var middle: Vector2 = Vector2(side * (0.5 + 0.9 * float(index)), side * 0.48)
		draw_circle(middle, side * 0.34, Color(0.0, 0.0, 0.0, 0.42), true, -1.0, true)
		draw_arc(middle, side * 0.34, 0.0, TAU, 40, Color(STRING, 0.45), 2.0, true)
		var letters: int = int(side * 0.42)
		var wide: float = font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters).x
		var foot: Vector2 = middle + Vector2(-wide * 0.5, side * 0.15)
		draw_string(font, foot, "?", HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters, STRING)
