class_name BugFacts
extends HBoxContainer
## One kind of bug on the note of the wave in portrait: its picture, its name and how many come, its
## trick in a few words and the toys that answer it. The narrower and lower the card, the less of
## that is on it; picture, name and number always are.

## From this width on the words stand beside the picture.
const BESIDE: float = 300.0
## From this width on the whole sentence about the bug fits.
const WIDE: float = 800.0
## The toys stand at the end of the card when it is this wide and high; fewer on half a note.
const TOYS_FROM: Vector2 = Vector2(420.0, 84.0)
const TOY_MOST: float = 76.0
const PICTURE_MOST: float = 220.0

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


func _fill(kind: int, number: int, icons: ToyIcons, answers: Array[int], place: Vector2) -> void:
	var beside: bool = place.x >= BESIDE
	var id: String = EnemyCatalog.IDS[kind].to_upper()
	picture.texture = icons.bug_texture(kind)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var side: float = minf(place.y - (4.0 if beside else 68.0), PICTURE_MOST)
	if beside:
		side = minf(side, place.x * (0.2 if place.x >= WIDE else 0.24))
	side = maxf(floorf(side), 48.0)
	picture.custom_minimum_size = Vector2(side, side)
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
	var head: HBoxContainer = HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.alignment = BoxContainer.ALIGNMENT_BEGIN if beside else BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 12)
	words.add_child(head)
	var big: bool = place.y >= 110.0 and beside
	var title: Label = Label.new()
	title.theme_type_variation = &"SmallBoldLabel"
	title.text = "BUG_%s" % id
	title.add_theme_font_size_override("font_size", 34 if big else 26)
	head.add_child(title)
	count.theme_type_variation = &"SmallBoldLabel"
	count.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	count.add_theme_font_size_override("font_size", 34 if big else 26)
	count.add_theme_color_override("font_color", Palette.ACCENT)
	count.text = "x%d" % number
	head.add_child(count)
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
		add_child(_toys(icons, answers.slice(0, most), minf(place.y - 40.0, TOY_MOST)))


## "Helps:" over the pictures of the toys.
func _toys(icons: ToyIcons, answers: Array[int], side: float) -> Control:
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
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	stack.add_child(row)
	for toy: int in answers:
		var icon: TextureRect = TextureRect.new()
		icon.texture = icons.texture(toy)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(side, side)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	return stack


## Columns for so many kinds on a note of this height: the fewest cards beside each other that are
## still high enough to say something.
static func columns(kinds: int, high: float) -> int:
	var least: Array[int] = [1, 1, 1, 2, 2, 2]
	var from: int = least[clampi(kinds, 0, least.size() - 1)]
	for wide: int in range(from, kinds + 1):
		if high / ceilf(float(kinds) / float(wide)) >= 84.0:
			return wide
	return maxi(kinds, 1)
