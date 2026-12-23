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
	var ring: Control = Control.new()
	ring.show_behind_parent = true
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ring.draw.connect(_draw_ring.bind(ring, tone))
	card.picture.add_child(ring)
	card.picture.visible = texture != null
	column.add_child(card.picture)
	if stamped:
		card.picture.add_child(_pin())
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


## A thin ring behind the picture, like the edge of a specimen dish, in the color of the card.
static func _draw_ring(ring: Control, tone: Color) -> void:
	var middle: Vector2 = ring.size * 0.5
	ring.draw_circle(middle, SIDE * 0.5, Color("20252f"), true, -1.0, true)
	ring.draw_arc(middle, SIDE * 0.5, 0.0, TAU, 48, Color(tone, 0.8), 2.0, true)


## A beaten bug belongs to the collection: a pin with a brass head goes through it.
static func _pin() -> Control:
	var pin: Control = Control.new()
	pin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pin.draw.connect(
		func() -> void:
			var foot: Vector2 = pin.size * 0.5 + Vector2(-2.0, 2.0)
			var head: Vector2 = foot + Vector2(20.0, -58.0)
			pin.draw_line(foot, foot + Vector2(34.0, 12.0), Color(0.0, 0.0, 0.0, 0.45), 3.0, true)
			pin.draw_line(foot, head, Color("aeb4bd"), 3.0, true)
			pin.draw_circle(head, 7.0, Color("6e5426"), true, -1.0, true)
			pin.draw_circle(head + Vector2(-0.5, -0.5), 5.5, Color("d6ab5e"), true, -1.0, true)
			pin.draw_circle(head + Vector2(-2.0, -2.0), 1.8, Color("fbeecb"), true, -1.0, true)
	)
	return pin
