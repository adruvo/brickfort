class_name BugFacts
extends HBoxContainer
## One kind of bug on the note of the wave: its picture, its name and how many come, its trick in a
## few words and the toys that answer it. The narrower and lower the card, the less of that is on
## it; picture, name and number always are. In portrait it is a card (create), on the note beside
## the rug one line of a list (line), whose heads say what stands in the columns.

## From this width on the words stand beside the picture.
const BESIDE: float = 300.0
## From this width on the whole sentence about the bug fits.
const WIDE: float = 800.0
## The toys stand at the end of the card when it is this wide and high; fewer on half a note.
const TOYS_FROM: Vector2 = Vector2(420.0, 84.0)
const TOY_MOST: float = 76.0
const PICTURE_MOST: float = 220.0

## A line of the list: under this height the trick stands beside the name and not under it. It is
## always the short one: whole sentences under each other are a page to read. A tap on the bug says
## the rest in the lane.
const LINE_LEAST: float = 54.0
const LINE_TOY_MOST: float = 66.0
const LINE_GAP: float = 8.0

## From this height on a line of the note says the trick of the bug under its name. In a full tray
## it only names the bug: the trick is a tap away.
const TRICK_FROM: float = 84.0

static var _slim: FontVariation

var picture: TextureRect = TextureRect.new()
var count: Label = Label.new()


## place: the width and height the card may take.
static func create(
	kind: int, number: int, icons: ToyIcons, answers: Array[int], place: Vector2
) -> BugFacts:
	var card: BugFacts = BugFacts.new()
	card.name = "BugFacts"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_theme_constant_override("separation", 14)
	card._fill(kind, number, icons, answers, place)
	return card


## One line of the note beside the rug. toys_wide: the width of the column of the helping toys.
static func line(
	kind: int, number: int, icons: ToyIcons, answers: Array[int], place: Vector2, toys_wide: float
) -> BugFacts:
	var row: BugFacts = BugFacts.new()
	row.name = "BugFacts"
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", int(LINE_GAP))
	row._fill_line(kind, number, icons, answers, place, toys_wide)
	return row


func _fill_line(
	kind: int, number: int, icons: ToyIcons, answers: Array[int], place: Vector2, toys_wide: float
) -> void:
	var id: String = EnemyCatalog.IDS[kind].to_upper()
	var tall: bool = place.y >= LINE_LEAST
	var side: float = clampf(floorf(place.y - 4.0), 28.0, minf(place.x * 0.24, PICTURE_MOST))
	_show_picture(icons.bug_texture(kind), side)
	picture.custom_minimum_size.x = maxf(side, 40.0)
	add_child(picture)
	var words: BoxContainer = BoxContainer.new()
	words.vertical = tall
	words.alignment = BoxContainer.ALIGNMENT_CENTER if tall else BoxContainer.ALIGNMENT_BEGIN
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", (-4 if place.y >= 64.0 else -8) if tall else 8)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(words)
	words.add_child(_head(id, number, 34 if place.y >= 100.0 else (28 if tall else 26)))
	if place.y >= TRICK_FROM:
		words.add_child(_trick(kind, place.y))
	var row: HBoxContainer = _toy_row(icons, answers, line_toy(place.y, toys_wide, answers.size()))
	row.custom_minimum_size.x = toys_wide
	add_child(row)


## Narrow letters, made once.
static func slim() -> FontVariation:
	if _slim == null:
		_slim = ThemeBuilder.slim()
	return _slim


func _trick(kind: int, high: float) -> Label:
	var text: Label = Label.new()
	text.theme_type_variation = &"DimLabel"
	text.text = BugCounsel.trait_key(kind)
	text.add_theme_font_size_override("font_size", 28 if high >= 100.0 else 24)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if high >= 100.0:
		text.add_theme_constant_override("line_spacing", -4)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return text
	# One line in slim letters, two would not fit.
	text.clip_text = true
	text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.size_flags_vertical = Control.SIZE_FILL
	text.add_theme_font_override("font", slim())
	return text


## The side of a toy in the column of a line.
static func line_toy(high: float, toys_wide: float, toys: int) -> float:
	return minf(minf(high - 2.0, LINE_TOY_MOST), floorf(toys_wide / float(maxi(toys, 2))) - 4.0)


func _show_picture(texture: Texture2D, side: float) -> void:
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	picture.custom_minimum_size = Vector2(side, side)


## The name and how many come.
func _head(id: String, number: int, letters: int) -> HBoxContainer:
	var head: HBoxContainer = HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 8)
	var title: Label = Label.new()
	title.theme_type_variation = &"SmallBoldLabel"
	title.text = "BUG_%s" % id
	title.add_theme_font_size_override("font_size", letters)
	head.add_child(title)
	count.theme_type_variation = &"SmallBoldLabel"
	count.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	count.add_theme_font_size_override("font_size", letters)
	count.add_theme_color_override("font_color", Palette.ACCENT)
	count.text = "x%d" % number
	head.add_child(count)
	return head


func _fill(kind: int, number: int, icons: ToyIcons, answers: Array[int], place: Vector2) -> void:
	var beside: bool = place.x >= BESIDE
	var id: String = EnemyCatalog.IDS[kind].to_upper()
	var side: float = minf(place.y - (4.0 if beside else 68.0), PICTURE_MOST)
	if beside:
		side = minf(side, place.x * (0.2 if place.x >= WIDE else 0.24))
	side = maxf(floorf(side), 48.0)
	_show_picture(icons.bug_texture(kind), side)
	var words: VBoxContainer = VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if beside:
		add_child(picture)
	else:
		words.add_child(picture)
	add_child(words)
	var big: bool = place.y >= 110.0 and beside
	var head: HBoxContainer = _head(id, number, 34 if big else 26)
	head.alignment = BoxContainer.ALIGNMENT_BEGIN if beside else BoxContainer.ALIGNMENT_CENTER
	words.add_child(head)
	if not beside:
		return
	var line: Label = Label.new()
	line.theme_type_variation = &"DimLabel"
	line.text = "BUG_%s_TEXT" % id if place.x >= WIDE else BugCounsel.trait_key(kind)
	line.add_theme_font_size_override("font_size", 30 if place.x >= WIDE and big else 26)
	line.add_theme_constant_override("line_spacing", -4)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(line)
	if place.x >= TOYS_FROM.x and place.y >= TOYS_FROM.y and not answers.is_empty():
		var most: int = answers.size() if place.x >= WIDE else 2
		add_child(toys_block(icons, answers.slice(0, most), minf(place.y - 40.0, TOY_MOST)))


## "Helps:" over the pictures of the toys.
static func toys_block(icons: ToyIcons, answers: Array[int], side: float) -> Control:
	var stack: VBoxContainer = VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", 0)
	var label: Label = Label.new()
	label.theme_type_variation = &"SmallBoldLabel"
	label.text = "HUD_HELPS"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Palette.positive())
	stack.add_child(label)
	stack.add_child(_toy_row(icons, answers, side))
	return stack


static func _toy_row(icons: ToyIcons, answers: Array[int], side: float) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	for toy: int in answers:
		var icon: TextureRect = TextureRect.new()
		icon.texture = icons.texture(toy)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(side, side)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	return row


## Columns for so many kinds on a note of this height: the fewest cards beside each other that are
## still high enough to say something.
static func columns(kinds: int, high: float) -> int:
	var least: Array[int] = [1, 1, 1, 2, 2, 2]
	var from: int = least[clampi(kinds, 0, least.size() - 1)]
	for wide: int in range(from, kinds + 1):
		if high / ceilf(float(kinds) / float(wide)) >= 84.0:
			return wide
	return maxi(kinds, 1)
