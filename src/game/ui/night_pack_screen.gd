class_name NightPackScreen
extends MenuPage
## Between two rooms of a long night, after the stairs (NightStairsScreen): only a few toys fit
## into the suitcase. A toy the bugs of the next room know is marked.

signal packed(toys: Array[TdTower])
signal menu_pressed(toys: Array[TdTower])

## More toys than this are not looked through by anybody; the best ones come first.
const SHOWN: int = 20

var cards: Array[NightCard] = []

var _sim: TdSim
var _icons: ToyIcons
var _grid: GridContainer = GridContainer.new()
var _door: int = 0
var _thing: int = StairsCatalog.Thing.NONE
var _count: Label = Label.new()


static func create(sim: TdSim, icons: ToyIcons, door: int, thing: int) -> NightPackScreen:
	var page: NightPackScreen = NightPackScreen.new()
	page._sim = sim
	page._icons = icons
	page._door = door
	page._thing = thing
	return page


func _ready() -> void:
	build("NightPackScreen", "NIGHT_PACK_TITLE", PageHead.PURPLE)
	var plan: NightPlan = NightRun.plan_of(_sim)
	var next: NightPlan = NightRun.behind(_sim, _door)
	add_count("%d/%d" % [plan.leg + 1, plan.rooms()])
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
	if _thing == StairsCatalog.Thing.TOWER:
		# They come on their brick.
		for rider: TdTower in NightRun.riders(_sim, NightRun.best_brick(_sim)):
			order.erase(rider)
	var known: Array[int] = NightRun.known_next(_sim)
	for tower: TdTower in order.slice(0, SHOWN):
		var card: NightCard = NightCard.create(tower, _icons.texture(tower.toy))
		card.name = "Pack%d" % cards.size()
		if known.has(tower.toy) and _thing != StairsCatalog.Thing.DOOR:
			card.cap = _icons.luggage_texture(LuggageCatalog.Item.CAP)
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
	set_page_width(minf(full.x - 80.0, 900.0 if portrait else 1660.0))


## The toys that go along.
func chosen() -> Array[TdTower]:
	var toys: Array[TdTower] = []
	for card: NightCard in cards:
		if card.packed:
			toys.append(card.tower)
	return toys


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
