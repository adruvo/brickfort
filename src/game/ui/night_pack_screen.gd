class_name NightPackScreen
extends MenuPage
## Between two rooms of a long night: the room was held, only a few toys fit into the suitcase, and
## the next room waits. Says what is ahead before the choice is made.

signal packed(toys: Array[TdTower])
signal menu_pressed(toys: Array[TdTower])

## More toys than this are not looked through by anybody; the best ones come first.
const SHOWN: int = 20

var cards: Array[NightCard] = []

var _sim: TdSim
var _icons: ToyIcons
var _grid: GridContainer = GridContainer.new()
var _ahead: BoxContainer = BoxContainer.new()
var _picture: TextureRect = TextureRect.new()
var _count: Label = Label.new()


static func create(sim: TdSim, icons: ToyIcons) -> NightPackScreen:
	var page: NightPackScreen = NightPackScreen.new()
	page._sim = sim
	page._icons = icons
	return page


func _ready() -> void:
	build("NightPackScreen", "NIGHT_PACK_TITLE", PageHead.PURPLE)
	var plan: NightPlan = NightRun.plan_of(_sim)
	var next: NightPlan = NightPlan.of(plan.night_seed, plan.night, plan.leg + 1)
	add_count("%d/%d" % [plan.leg + 1, plan.rooms()])
	body.add_child(_ahead)
	_ahead.add_theme_constant_override("separation", 20)
	_show_next(next)
	body.add_child(label("NIGHT_PACK_TEXT", &""))
	_count.theme_type_variation = &"AccentLabel"
	_count.name = "Count"
	_count.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	body.add_child(_count)
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	body.add_child(_grid)
	var order: Array[TdTower] = NightRun.by_worth(_sim)
	for tower: TdTower in order.slice(0, SHOWN):
		var card: NightCard = NightCard.create(tower, _icons.texture(tower.toy))
		card.name = "Pack%d" % cards.size()
		card.packed = cards.size() < plan.pack()
		card.pressed.connect(_on_card.bind(card))
		_grid.add_child(card)
		cards.append(card)
	var room_name: String = tr(RoomCatalog.name_key(next.room))
	back_button.text = tr("NIGHT_GO").format({"room": room_name})
	back_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	back_button.theme_type_variation = &"PrimaryButton"
	var stop: Button = Button.new()
	stop.name = "ToMenu"
	stop.text = "NIGHT_LATER"
	stop.custom_minimum_size = Vector2(0.0, 84.0)
	stop.pressed.connect(func() -> void: menu_pressed.emit(chosen()))
	back_button.get_parent().add_child(stop)
	closed.connect(func() -> void: packed.emit(chosen()))
	_refresh()
	relayout()
	UiOverlay.focus(back_button if cards.is_empty() else cards[0])


func layout(portrait: bool, full: Vector2) -> void:
	_grid.columns = 5 if portrait else 10
	_ahead.vertical = false
	_picture.custom_minimum_size = Vector2(300.0, 187.0)
	set_page_width(minf(full.x - 80.0, 900.0 if portrait else 1660.0))


## The toys that go along.
func chosen() -> Array[TdTower]:
	var toys: Array[TdTower] = []
	for card: NightCard in cards:
		if card.packed:
			toys.append(card.tower)
	return toys


## The room that waits: its picture, its own rule and what bends it tonight.
func _show_next(next: NightPlan) -> void:
	var viewport: RoomPicture = RoomPicture.create(next.room)
	add_child(viewport)
	_picture.texture = viewport.get_texture()
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_ahead.add_child(_picture)
	var words: VBoxContainer = VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	_ahead.add_child(words)
	var room_name: String = tr(RoomCatalog.name_key(next.room))
	words.add_child(label(tr("NIGHT_NEXT").format({"room": room_name}), &"StatLabel", false))
	var rule: String = tr(RoomCatalog.text_key(next.room))
	# Only the last room of the night has its boss.
	rule = rule if next.is_last_room() else rule.get_slice(" Boss:", 0)
	words.add_child(label(rule, &"DimLabel", false))
	for line: String in RunWords.rules(next.twists, tr):
		words.add_child(label(line, &"AccentLabel", false))


func _on_card(card: NightCard) -> void:
	if not card.packed and chosen().size() >= NightRun.plan_of(_sim).pack():
		# The suitcase is full: the lid says so, nothing is thrown out behind the player's back.
		Audio.play_ui(&"ui_back")
		Juice.pop(_count, 0.12, 0.2)
		return
	card.packed = not card.packed
	GameSfx.play(&"brick_pick")
	_refresh()


func _refresh() -> void:
	_count.text = tr("NIGHT_PACK_COUNT").format(
		{"count": chosen().size(), "most": mini(NightRun.plan_of(_sim).pack(), cards.size())}
	)
