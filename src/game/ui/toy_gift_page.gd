class_name ToyGiftPage
extends MenuPage
## A run brought a toy: two stand on the table, the player takes one (ToyGifts). The other one comes
## back later. Closing the page keeps the gift for another time.

signal taken(toy: int)

const CARD: Vector2 = Vector2(520.0, 560.0)
const CARD_TALL: Vector2 = Vector2(470.0, 640.0)

var cards: Array[Button] = []

var _icons: ToyIcons
var _words: Label
var _table: HBoxContainer = HBoxContainer.new()


## icons: pictures of the toys, null when the page has to make its own.
static func create(icons: ToyIcons) -> ToyGiftPage:
	var page: ToyGiftPage = ToyGiftPage.new()
	page._icons = icons
	return page


func _ready() -> void:
	build("ToyGiftPage", "GIFT_TITLE", PageHead.ORANGE)
	if _icons == null:
		_icons = ToyIcons.new()
		add_child(_icons)
	_words = label("GIFT_TEXT", &"DimLabel")
	body.add_child(_words)
	_table.alignment = BoxContainer.ALIGNMENT_CENTER
	_table.add_theme_constant_override("separation", 22)
	body.add_child(_table)
	back_button.text = "GIFT_LATER"
	_lay()
	relayout()
	GameSfx.play(&"card_deal", 0.0)


func layout(portrait: bool, _full: Vector2) -> void:
	for card: Button in cards:
		card.custom_minimum_size = CARD_TALL if portrait else CARD


func _offer() -> Array[int]:
	return ToyGifts.offer(Save.data, Platform.entitlements.is_full_game())


func _lay() -> void:
	for card: Button in cards:
		card.queue_free()
	cards.clear()
	if ToyGifts.are_last(Save.data, Platform.entitlements.is_full_game()):
		_words.text = "GIFT_TEXT_ONE" if _offer().size() == 1 else "GIFT_TEXT_LAST"
	for toy: int in _offer():
		var card: Button = _card(toy)
		card.name = "Gift%d" % cards.size()
		card.pressed.connect(_on_card.bind(toy))
		_table.add_child(card)
		cards.append(card)
	if not cards.is_empty():
		UiOverlay.focus(cards[0])


func _card(toy: int) -> Button:
	var card: Button = Button.new()
	card.theme_type_variation = &"NicheButton"
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 22)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 10)
	card.add_child(column)
	var picture: TextureRect = TextureRect.new()
	picture.texture = _icons.texture(toy)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(picture)
	var id: String = MetaCatalog.unlock_of_toy(toy)
	var title: Label = label(ToyCatalog.name_key(toy), &"StatLabel")
	var words: Label = label(MetaCatalog.text_key(id), &"DimLabel")
	for line: Label in [title, words]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(line)
	return card


func _on_card(toy: int) -> void:
	if not ToyGifts.take(Save.data, toy, Platform.entitlements.is_full_game()):
		return
	Save.save_game()
	GameSfx.play(&"sticker", 0.0)
	taken.emit(toy)
	if _offer().is_empty():
		close()
	else:
		_lay()
		relayout()
