class_name BugPortrait
extends PanelContainer
## The bug to know in this wave, big: its picture, its name, how many come and what it does.
## Fills the tray beside the rug while a wave has a single kind of bug and the tray has the height
## for it; the toys that help stand under the words.

const LEAST: float = 380.0
const TOY: float = 70.0
const PICTURE_LEAST: float = 130.0
const PICTURE_MOST: float = 300.0
const WORDS: float = 270.0

var picture: TextureRect = TextureRect.new()
var count: Label = Label.new()


## high: the height it may take, answers: the toys that help.
static func create(
	kind: int, number: int, icons: ToyIcons, answers: Array[int], high: float
) -> BugPortrait:
	var card: BugPortrait = BugPortrait.new()
	card.name = "BugPortrait"
	card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 0)
	card.add_child(box)
	card.picture.texture = icons.bug_texture(kind)
	card.picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card.picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side: float = clampf(high - WORDS, PICTURE_LEAST, PICTURE_MOST)
	card.picture.custom_minimum_size = Vector2(side, side)
	box.add_child(card.picture)
	var id: String = EnemyCatalog.IDS[kind].to_upper()
	var head: HBoxContainer = HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 18)
	box.add_child(head)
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
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(text)
	if not answers.is_empty():
		box.add_child(BugFacts.toys_block(icons, answers, TOY))
	return card
