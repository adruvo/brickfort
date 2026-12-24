class_name CardsPage
extends Control
## The table with two cards before a wave (TdCards). Modal, but the player may push it aside and
## look at the room first: what a card asks for depends on the maze.

signal picked(side: int)

const SLIDE: float = 0.34

var _sim: TdSim
var _icons: ToyIcons
## The start button of the tray: it waits for the pick, and the way back to the cards lies on it.
var _start: Control
var _cards: Array[EveningCard] = []
var _dim: ColorRect = ColorRect.new()
var _table: VBoxContainer = VBoxContainer.new()
var _look: Button = Button.new()
var _aside: bool = false


static func create(sim: TdSim, icons: ToyIcons, start: Control) -> CardsPage:
	var page: CardsPage = CardsPage.new()
	page._sim = sim
	page._icons = icons
	page._start = start
	return page


func _ready() -> void:
	name = "CardsPage"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.color = Color(Palette.BACKGROUND_DEEP, 0.84)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_dim)
	_look.name = "Look"
	_look.theme_type_variation = &"SmallButton"
	_look.custom_minimum_size = Vector2(420.0, 76.0)
	_look.pressed.connect(turn)
	add_child(_look)
	_table.alignment = BoxContainer.ALIGNMENT_CENTER
	_table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_table)
	_lay()
	get_viewport().size_changed.connect(_lay)


## Both cards and the words over them, new for every shape of the screen.
func _lay() -> void:
	for child: Node in _table.get_children():
		_table.remove_child(child)
		child.queue_free()
	_cards.clear()
	var full: Vector2 = get_viewport_rect().size
	var tall: bool = full.aspect() < 1.0
	_table.add_theme_constant_override("separation", 18 if tall else 14)
	_table.add_child(
		_line(&"HeaderLabel", tr("CARDS_TITLE").format({"wave": _sim.wave}), 58 if tall else 52)
	)
	_table.add_child(_line(&"DimLabel", tr("CARDS_HINT"), 34 if tall else 28))
	var row: BoxContainer = VBoxContainer.new() if tall else HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28 if tall else 48)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_table.add_child(row)
	for dealt: WaveCard in _sim.cards.table(_sim):
		var side: int = _cards.size()
		var bugs: Array[Vector2i] = _sim.cards.preview(_sim, side)
		var many: int = TdCards.amount(_sim, dealt)
		var card: EveningCard = EveningCard.create(dealt, bugs, many, _icons, tall)
		card.name = "Card%d" % side
		card.pressed.connect(_on_pressed.bind(side))
		card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.add_child(card)
		_cards.append(card)
	_table.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_table.offset_bottom = -100.0
	_look.add_theme_font_size_override("font_size", 36 if tall else 28)
	_place_look()
	# The tray turns with the screen, maybe after this page.
	_place_look.call_deferred()
	if not _aside:
		UiOverlay.focus(_cards[0])
		_deal.call_deferred()


func card(side: int) -> EveningCard:
	return _cards[side]


## Pushes the cards aside, or takes them back.
func turn() -> void:
	_aside = not _aside
	_table.visible = not _aside
	_dim.visible = not _aside
	mouse_filter = Control.MOUSE_FILTER_IGNORE if _aside else Control.MOUSE_FILTER_STOP
	_place_look()
	if not _aside:
		UiOverlay.focus(_cards[0])


## Under the cards, or in the place of the start button while they are aside.
func _place_look() -> void:
	_look.text = "CARDS_BACK" if _aside else "CARDS_LOOK"
	if _aside:
		_look.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_look.global_position = _start.global_position
		_look.size = _start.size
		return
	var edge: float = SafeArea.insets(self).w
	_look.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_look.offset_left = -210.0
	_look.offset_right = 210.0
	_look.offset_top = -96.0 - edge
	_look.offset_bottom = -20.0 - edge


func is_aside() -> bool:
	return _aside


## The two cards slide onto the table one after the other.
func _deal() -> void:
	if Juice.reduced_motion or not is_inside_tree():
		return
	for index: int in _cards.size():
		var card: EveningCard = _cards[index]
		card.pivot_offset = card.size * 0.5
		var home: Vector2 = card.position
		card.position = home + Vector2(0.0, 420.0)
		card.rotation = 0.09 if index == 0 else -0.09
		card.modulate.a = 0.0
		var tween: Tween = card.create_tween().set_parallel()
		tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var wait: float = 0.13 * float(index)
		tween.tween_property(card, "position", home, SLIDE).set_delay(wait)
		tween.tween_property(card, "rotation", 0.0, SLIDE).set_delay(wait)
		tween.tween_property(card, "modulate:a", 1.0, SLIDE * 0.5).set_delay(wait)


func _line(look: StringName, text: String, letters: int) -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = look
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", letters)
	return label


func _on_pressed(side: int) -> void:
	if is_queued_for_deletion():
		return
	UiOverlay.close(self)
	picked.emit(side)
