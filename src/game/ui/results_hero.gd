class_name ResultsHero
extends PanelContainer
## A picture on the results screen: the bug the run turned around and the toy that did the most.
## The end of a run was all text before, nobody saw what had happened.

const SIDE: float = 132.0

var picture: TextureRect = TextureRect.new()


## head and text are ready to show, texture may be null without an icon set.
static func create(
	texture: Texture2D, head: String, text: String, tone: Color, stamped: bool = false
) -> ResultsHero:
	var card: ResultsHero = ResultsHero.new()
	card.theme_type_variation = &"RowPanel"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 0)
	card.add_child(column)
	card.picture.texture = texture
	card.picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card.picture.custom_minimum_size = Vector2(SIDE, SIDE)
	card.picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.picture.draw.connect(card._draw_rays.bind(tone))
	card.picture.visible = texture != null
	column.add_child(card.picture)
	if stamped:
		card.picture.add_child(_stamp())
	var name_line: Label = _line(head, &"SmallBoldLabel")
	column.add_child(name_line)
	var line: Label = _line(text, &"SmallBoldLabel")
	line.add_theme_color_override("font_color", tone)
	column.add_child(line)
	return card


static func _line(text: String, style: StringName) -> Label:
	var line: Label = Label.new()
	line.theme_type_variation = style
	line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.text = text
	return line


## Soft rays behind the picture, in the color of the card.
func _draw_rays(tone: Color) -> void:
	var middle: Vector2 = picture.size * 0.5
	var rays: Color = Color(tone.lightened(0.45), 0.4)
	for ray: int in 10:
		var way: float = TAU * float(ray) / 10.0
		var far: float = SIDE * 0.52
		var corner: Vector2 = middle + Vector2.from_angle(way - 0.14) * far
		var other: Vector2 = middle + Vector2.from_angle(way + 0.14) * far
		picture.draw_colored_polygon(PackedVector2Array([middle, corner, other]), rays)


## A crossed-out bug: two strokes of a red crayon.
static func _stamp() -> Control:
	var stamp: Control = Control.new()
	stamp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stamp.draw.connect(
		func() -> void:
			var middle: Vector2 = stamp.size * 0.5
			for way: float in [-1.0, 1.0]:
				var points: PackedVector2Array = PackedVector2Array()
				for step: int in 9:
					var t: float = float(step) / 4.0 - 1.0
					var bow: float = 4.0 * sin(t * 2.6 + way)
					points.append(middle + Vector2(t * 50.0, way * t * 46.0 + bow))
				stamp.draw_polyline(points, Color(1.0, 1.0, 1.0, 0.9), 17.0, true)
				stamp.draw_polyline(points, Color("e0383b"), 11.0, true)
	)
	return stamp
