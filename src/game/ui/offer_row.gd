class_name OfferRow
extends HBoxContainer
## The bricks on offer in the tray, and the button that takes coins instead of one.

signal piece_pressed(index: int)
signal skip_pressed

## A puzzle box gives up to four bricks, a run offers three.
const CARDS: int = 4
const SKIP_WIDE: float = 124.0

var cards: Array[PieceCard] = []
var skip_button: Button = Button.new()


func _init() -> void:
	name = "Offers"
	add_theme_constant_override("separation", 12)
	for index: int in CARDS:
		var card: PieceCard = PieceCard.new()
		card.name = "Piece%d" % index
		card.button_down.connect(piece_pressed.emit.bind(index))
		add_child(card)
		cards.append(card)
	skip_button.name = "Skip"
	skip_button.theme_type_variation = &"DrawerButton"
	skip_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	skip_button.add_theme_font_size_override("font_size", 26)
	skip_button.pressed.connect(skip_pressed.emit)
	add_child(skip_button)


func set_high(high: float) -> void:
	skip_button.custom_minimum_size = Vector2(SKIP_WIDE, high)
	for card: PieceCard in cards:
		card.custom_minimum_size.y = high


func refresh(sim: TdSim) -> void:
	for index: int in cards.size():
		var card: PieceCard = cards[index]
		card.visible = index < sim.brick_offer.size()
		if card.visible:
			card.show_piece(sim.brick_offer[index])
	skip_button.text = "%s\n+%d" % [tr("HUD_SKIP"), sim.rules.skip_coins()]
	skip_button.visible = not sim.plan.is_puzzle()
