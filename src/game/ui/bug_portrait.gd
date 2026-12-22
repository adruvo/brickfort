class_name BugPortrait
extends PanelContainer
## The bug to know in this wave, big: its picture, its name, how many come and what it does.
## Fills the tray beside the rug while a young run has few stickers to show there. In a low gap it
## lies on its side, with the words beside the picture.

const LEAST: float = 330.0
const LYING_LEAST: float = 112.0
const PICTURE_LEAST: float = 130.0
const PICTURE_MOST: float = 300.0
const WORDS: float = 180.0

var picture: TextureRect = TextureRect.new()
var count: Label = Label.new()


## high: the height it may take.
static func create(kind: int, number: int, texture: Texture2D, high: float) -> BugPortrait:
	var lying: bool = high < LEAST
	var card: BugPortrait = BugPortrait.new()
	card.name = "BugPortrait"
	card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box: BoxContainer = BoxContainer.new()
	box.vertical = not lying
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 16 if lying else 0)
	card.add_child(box)
	card.picture.texture = texture
	card.picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card.picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side: float = clampf(high - WORDS, PICTURE_LEAST, PICTURE_MOST)
	if lying:
		side = minf(high - 4.0, 190.0)
	card.picture.custom_minimum_size = Vector2(side, side)
	box.add_child(card.picture)
	var words: VBoxContainer = VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(words)
	var id: String = EnemyCatalog.IDS[kind].to_upper()
	var head: HBoxContainer = HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_BEGIN if lying else BoxContainer.ALIGNMENT_CENTER
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 18)
	words.add_child(head)
	var title: Label = Label.new()
	title.theme_type_variation = &"StatLabel"
	title.text = "BUG_%s" % id
	head.add_child(title)
	card.count.theme_type_variation = &"StatLabel"
	card.count.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	card.count.add_theme_color_override("font_color", Palette.ACCENT)
	card.count.text = "x%d" % number
	head.add_child(card.count)
	var text: Label = Label.new()
	text.theme_type_variation = &"DimLabel"
	text.text = "BUG_%s_TEXT" % id
	text.add_theme_constant_override("line_spacing", -4)
	text.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_LEFT if lying else HORIZONTAL_ALIGNMENT_CENTER
	)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(text)
	return card
