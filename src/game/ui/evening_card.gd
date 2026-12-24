class_name EveningCard
extends Button
## One of the two cards before a wave (WaveCard): who comes, what the trick is and what is given for
## it. A heavy old playing card with a brass line around it, and on it the bug in the light of a
## lamp. Upright beside its sister, or lying (wide) when the two are stacked on a phone.

const FACE: Color = Color("171a21")
const FACE_LIT: Color = Color("20252f")
const LINE: Color = Color("8c7a58")
const HARD: Color = Color("b5563f")
const LAMP: Color = Color("c9924a")
const HOLE: Color = Color("08080a")
const UPRIGHT: Vector2 = Vector2(600.0, 760.0)
const LYING: Vector2 = Vector2(1000.0, 660.0)
const EDGE: float = 30.0
const BUGS_SHOWN: int = 4
const GIFT_ICONS: Dictionary[int, HudIcon.Kind] = {
	CardCatalog.Gift.COINS: HudIcon.Kind.COIN,
	CardCatalog.Gift.BRICKS: HudIcon.Kind.BRICK,
	CardCatalog.Gift.LIVES: HudIcon.Kind.HEART,
}

var card: WaveCard

var _wide: bool = false
var _place: Control = Control.new()
var _star: Texture2D
var _icons: ToyIcons
var _bugs: Array[Vector2i] = []
var _many: int = 0


## bugs: what comes with it (WaveTable.summary_of), many: how much of its gift it gives.
static func create(
	dealt: WaveCard, bugs: Array[Vector2i], many: int, icons: ToyIcons, wide: bool
) -> EveningCard:
	var made: EveningCard = EveningCard.new()
	made.card = dealt
	made._wide = wide
	made._icons = icons
	made._bugs = bugs
	made._many = many
	var star: int = CardCatalog.STAR[dealt.card]
	if star < 0:
		star = _heaviest(bugs)
	made._star = icons.bug_texture(star)
	return made


func _init() -> void:
	theme_type_variation = &"NicheButton"
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


func _ready() -> void:
	custom_minimum_size = LYING if _wide else UPRIGHT
	tooltip_text = ""
	accessibility_name = tr(CardCatalog.name_key(card.card))
	var body: MarginContainer = MarginContainer.new()
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right", "top", "bottom"]:
		body.add_theme_constant_override("margin_" + side, int(EDGE) + 4)
	add_child(body)
	var column: VBoxContainer = _box(VBoxContainer.new(), 12)
	body.add_child(column)
	_place.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var words: VBoxContainer = _box(VBoxContainer.new(), 8)
	words.add_child(_title())
	words.add_child(_rule())
	if _wide:
		var top: HBoxContainer = _box(HBoxContainer.new(), 26)
		top.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_place.custom_minimum_size = Vector2(330.0, 300.0)
		top.add_child(_place)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		top.add_child(words)
		column.add_child(top)
	else:
		column.add_child(_place)
		column.add_child(words)
	column.add_child(_row_of_bugs())
	column.add_child(_foot())
	_place.resized.connect(queue_redraw)
	for sent: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited, resized]:
		sent.connect(queue_redraw)


func _title() -> Label:
	var title: Label = Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	title.text = tr(CardCatalog.name_key(card.card))
	title.horizontal_alignment = _way()
	title.add_theme_font_size_override("font_size", 56 if _wide else 50)
	title.add_theme_color_override("font_color", Palette.ACCENT_TEXT)
	return title


func _rule() -> Label:
	var rule: Label = Label.new()
	rule.theme_type_variation = &"LightLabel"
	rule.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	rule.text = tr(CardCatalog.text_key(card.card))
	rule.horizontal_alignment = _way()
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule.add_theme_font_size_override("font_size", 36 if _wide else 30)
	# Three lines on every card, so that both have their bugs on the same height.
	rule.custom_minimum_size.y = 0.0 if _wide else 118.0
	return rule


func _way() -> HorizontalAlignment:
	return HORIZONTAL_ALIGNMENT_LEFT if _wide else HORIZONTAL_ALIGNMENT_CENTER


func _row_of_bugs() -> Control:
	var row: HBoxContainer = _box(HBoxContainer.new(), 20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for index: int in mini(_bugs.size(), BUGS_SHOWN):
		var one: HBoxContainer = _box(HBoxContainer.new(), 4)
		var picture: TextureRect = TextureRect.new()
		picture.texture = _icons.bug_texture(_bugs[index].x)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2.ONE * (84.0 if _wide else 68.0)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		one.add_child(picture)
		var count: Label = Label.new()
		count.theme_type_variation = &"SmallBoldLabel"
		count.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		count.text = "x%d" % _bugs[index].y
		count.add_theme_font_size_override("font_size", 34 if _wide else 27)
		one.add_child(count)
		row.add_child(one)
	return row


## The gift, and for the hard card what it costs.
func _foot() -> Control:
	var foot: VBoxContainer = _box(VBoxContainer.new(), 2)
	foot.add_child(_gift())
	var hard: Label = Label.new()
	hard.name = "Hard"
	hard.theme_type_variation = &"SmallBoldLabel"
	hard.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	hard.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hard.add_theme_font_size_override("font_size", 32 if _wide else 26)
	hard.add_theme_color_override("font_color", Palette.negative())
	if card.hard:
		hard.text = tr("CARDS_HARD")
	else:
		# Keeps the place, or the gifts of the two cards would not stand on one line.
		hard.text = " "
	foot.add_child(hard)
	return foot


## "+4" and a heart: read without words.
func _gift() -> Control:
	var row: HBoxContainer = _box(HBoxContainer.new(), 12)
	row.name = "Gift"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var letters: int = 52 if _wide else 44
	var label: Label = Label.new()
	label.theme_type_variation = &"StatLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.add_theme_font_size_override("font_size", letters)
	row.add_child(label)
	if _many == 0:
		label.text = tr("CARDS_NO_GIFT")
		label.add_theme_color_override("font_color", Palette.TEXT_DIM)
		return row
	label.text = "+%d" % _many
	label.add_theme_color_override("font_color", Palette.ACCENT)
	row.add_child(HudIcon.create(GIFT_ICONS[card.gift], float(letters)))
	accessibility_description = RunWords.gift(card.gift, _many, tr)
	return row


static func _box(box: BoxContainer, gap: int) -> BoxContainer:
	box.add_theme_constant_override("separation", gap)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box


static func _heaviest(bugs: Array[Vector2i]) -> int:
	var best: int = EnemyCatalog.Kind.ANT
	for one: Vector2i in bugs:
		if EnemyCatalog.threat(one.x) > EnemyCatalog.threat(best):
			best = one.x
	return best


func _draw() -> void:
	var lit: bool = is_hovered() or has_focus()
	var full: Rect2 = Rect2(Vector2.ZERO, size)
	var body: StyleBoxFlat = StyleBoxFlat.new()
	body.bg_color = FACE_LIT if lit else FACE
	body.border_color = Palette.FOCUS if lit else LINE.darkened(0.35)
	body.set_border_width_all(4 if lit else 2)
	body.set_corner_radius_all(16)
	body.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	body.shadow_size = 22
	body.shadow_offset = Vector2(0.0, 10.0)
	draw_style_box(body, full)
	# The line of an old playing card, with its corners cut.
	var inner: Rect2 = full.grow(-15.0)
	var cut: float = 20.0
	var a: Vector2 = inner.position
	var b: Vector2 = inner.end
	var line: PackedVector2Array = [
		Vector2(a.x + cut, a.y),
		Vector2(b.x - cut, a.y),
		Vector2(b.x, a.y + cut),
		Vector2(b.x, b.y - cut),
		Vector2(b.x - cut, b.y),
		Vector2(a.x + cut, b.y),
		Vector2(a.x, b.y - cut),
		Vector2(a.x, a.y + cut),
		Vector2(a.x + cut, a.y),
	]
	var ink: Color = HARD if card.hard else LINE
	draw_polyline(line, Color(ink, 0.85), 2.0, true)
	for corner: Vector2 in [a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]:
		var to_middle: Vector2 = (full.get_center() - corner).sign() * 7.0
		draw_circle(corner + to_middle, 3.5, Color(ink, 0.85), true, -1.0, true)
	_draw_picture(Rect2(_place.global_position - global_position, _place.size))


## The bug of the card in a pool of lamp light, with a sign of the rule for cards without a bug of
## their own.
func _draw_picture(place: Rect2) -> void:
	var middle: Vector2 = place.get_center()
	# The widest picture is two holes beside each other.
	var side: float = minf(place.size.x * 0.8, place.size.y)
	for step: int in 9:
		var wide: float = side * (0.62 - 0.05 * float(step))
		draw_set_transform(middle + Vector2(0.0, side * 0.12), 0.0, Vector2(1.0, 0.72))
		draw_circle(Vector2.ZERO, wide, Color(LAMP, 0.032), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	match card.card:
		CardCatalog.Card.TWO_DOORS:
			for way: float in [-1.0, 1.0]:
				var hole: Vector2 = middle + Vector2(way * side * 0.34, 0.0)
				draw_circle(hole, side * 0.27, HOLE, true, -1.0, true)
				draw_arc(hole, side * 0.27, 0.0, TAU, 48, Color(LINE, 0.9), 3.0, true)
				_draw_bug(hole, side * 0.42, 1.0)
		CardCatalog.Card.LIGHTS_OUT:
			# The cone of a torch cuts the bug out of the dark.
			var lamp: Vector2 = middle + Vector2(-side * 0.62, side * 0.34)
			_draw_bug(middle + Vector2(side * 0.14, 0.0), side * 0.8, 0.28)
			for step: int in 5:
				var open: float = 0.3 - 0.045 * float(step)
				var far: float = side * 1.25
				var cone: PackedVector2Array = [
					lamp,
					lamp + Vector2.from_angle(-0.42 - open) * far,
					lamp + Vector2.from_angle(-0.42 + open) * far,
				]
				draw_colored_polygon(cone, Color(LAMP, 0.06))
			draw_circle(lamp, side * 0.05, Color("ffd890"), true, -1.0, true)
		CardCatalog.Card.TWINS:
			for way: float in [-1.0, 1.0]:
				_draw_bug(middle + Vector2(way * side * 0.3, way * side * 0.06), side * 0.66, 1.0)
		CardCatalog.Card.CROWD, CardCatalog.Card.QUEUE:
			for back: int in [3, 2, 1]:
				var at: Vector2 = middle + Vector2(-0.24, -0.1) * side * float(back)
				_draw_bug(
					at + Vector2(side * 0.24, side * 0.1), side * 0.5, 0.75 - 0.18 * float(back)
				)
			_draw_bug(middle + Vector2(side * 0.24, side * 0.1), side * 0.66, 1.0)
		_:
			_draw_bug(middle, side * 0.96, 1.0)


func _draw_bug(at: Vector2, side: float, bright: float) -> void:
	var box: Rect2 = Rect2(at - Vector2.ONE * side * 0.5, Vector2.ONE * side)
	draw_texture_rect(_star, box, false, Color(bright, bright, bright))
