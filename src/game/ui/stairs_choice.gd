class_name StairsChoice
extends Button
## One of two things to choose between on the stairs of a long night: a door with the room behind
## it, or something that goes along. A picture at the left, what it is and what it changes beside
## it.

const TALL: float = 184.0
const PICTURE: Vector2 = Vector2(232.0, 145.0)

var chosen: bool = false:
	set(value):
		chosen = value
		queue_redraw()

var _picture: TextureRect = TextureRect.new()


static func create(
	picture: Texture2D, title: String, lines: PackedStringArray, whole: bool = false
) -> StairsChoice:
	var choice: StairsChoice = StairsChoice.new()
	choice._picture.texture = picture
	choice._picture.stretch_mode = (
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if whole
		else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	)
	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	choice.add_child(row)
	choice._picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	choice._picture.custom_minimum_size = PICTURE
	choice._picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	choice._picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(choice._picture)
	var words: VBoxContainer = VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", 2)
	row.add_child(words)
	words.add_child(MenuPage.label(title, &"StatLabel", false))
	for line: String in lines:
		words.add_child(MenuPage.label(line, &"SmallBoldLabel", false))
	for part: Node in words.get_children():
		(part as Label).mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A door with a rule of its own has more to say than one line: the card grows with its words.
	row.minimum_size_changed.connect(choice._grow.bind(row))
	return choice


func _ready() -> void:
	theme_type_variation = &"NicheButton"
	custom_minimum_size = Vector2(0.0, TALL)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for sent: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited]:
		sent.connect(queue_redraw)


func _grow(row: Control) -> void:
	custom_minimum_size.y = maxf(TALL, row.get_combined_minimum_size().y + 32.0)


func _draw() -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.set_corner_radius_all(2)
	box.bg_color = Color("4a3a22") if chosen else ThemeBuilder.SLATE
	if is_hovered() or has_focus():
		box.bg_color = box.bg_color.lightened(0.12)
	box.border_color = Palette.STAR if chosen else ThemeBuilder.SLATE.lightened(0.14)
	box.set_border_width_all(4 if chosen else 2)
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	if chosen:
		NightCard.tick(self, Vector2(size.x - 26.0, 26.0))
	if has_focus():
		draw_style_box(get_theme_stylebox(&"focus", &"Button"), Rect2(Vector2.ZERO, size))
