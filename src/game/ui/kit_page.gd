class_name KitPage
extends MenuPage
## Before the first wave: six toys go along (TdKit). Six are packed already, so one press on the big
## button is enough. Four suggestions swap all of them at once, a tile swaps one.

signal packed(kit: Array[int])

var tiles: Array[KitTile] = []
var builds: Array[Button] = []

var _sim: TdSim
var _icons: ToyIcons
var _owned: Array[int] = []
var _kit: Array[int] = []
var _ways: GridContainer = GridContainer.new()
var _grid: GridContainer = GridContainer.new()
var _words: Label = MenuPage.label("", &"", false)
var _pairs: HBoxContainer = HBoxContainer.new()
var _count: Label
var _bugs: HBoxContainer = HBoxContainer.new()


static func create(sim: TdSim, icons: ToyIcons) -> KitPage:
	var page: KitPage = KitPage.new()
	page._sim = sim
	page._icons = icons
	page._owned = TdKit.owned(sim)
	page._kit = KitCatalog.first(PairBook.last_kit(Save.data), page._owned)
	return page


func _ready() -> void:
	build("KitPage", "KIT_TITLE", PageHead.PURPLE)
	add_count("")
	_count = _head.get_child(_head.get_child_count() - 1)
	_count.name = "Count"
	_who_comes()
	for build_id: int in KitCatalog.COUNT:
		var way: Button = Button.new()
		way.name = "Build_%s" % KitCatalog.IDS[build_id]
		way.theme_type_variation = &"SmallButton"
		way.text = KitCatalog.name_key(build_id)
		way.custom_minimum_size = Vector2(0.0, 84.0)
		way.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		way.pressed.connect(_on_build.bind(build_id))
		way.focus_entered.connect(_say_build.bind(build_id))
		way.mouse_entered.connect(_say_build.bind(build_id))
		_ways.add_child(way)
		builds.append(way)
	_ways.add_theme_constant_override("h_separation", 10)
	_ways.add_theme_constant_override("v_separation", 10)
	body.add_child(_ways)
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	body.add_child(_grid)
	for toy: int in _owned:
		var tile: KitTile = KitTile.create(toy, _icons.texture(toy))
		tile.pressed.connect(_on_tile.bind(tile))
		tile.focus_entered.connect(_say_toy.bind(toy))
		tile.mouse_entered.connect(_say_toy.bind(toy))
		_grid.add_child(tile)
		tiles.append(tile)
	body.add_child(_words)
	_pairs.alignment = BoxContainer.ALIGNMENT_CENTER
	_pairs.add_theme_constant_override("separation", 26)
	body.add_child(_pairs)
	back_button.name = "Go"
	back_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	back_button.theme_type_variation = &"PrimaryButton"
	relayout()
	_say_build(maxi(_build_now(), 0))
	_refresh()
	UiOverlay.focus(back_button)


func layout(portrait: bool, full: Vector2) -> void:
	_grid.columns = 5 if portrait else 7
	_ways.columns = 2 if portrait else 4
	set_page_width(minf(full.x - 60.0, 960.0 if portrait else 1360.0))
	_words.add_theme_font_size_override("font_size", 34 if portrait else 28)
	# Two lines, always: the tiles must not move under the finger.
	_words.custom_minimum_size.y = 100.0 if portrait else 80.0
	_pairs.custom_minimum_size.y = PairPlate.SMALL + 4.0


func kit() -> Array[int]:
	return _kit


## Leaving the page takes the kit; there is no run without one.
func close() -> void:
	if is_queued_for_deletion():
		return
	if KitCatalog.flaw(_kit, _owned) != KitCatalog.Flaw.NONE:
		Audio.play_ui(&"ui_error")
		Juice.pop(back_button, 0.03, 0.2)
		return
	UiOverlay.close(self)
	packed.emit(_kit)


## The bugs of the first waves of this room, so that the choice has something to answer to.
func _who_comes() -> void:
	_bugs.add_theme_constant_override("separation", 10)
	body.add_child(_bugs)
	var room_name: Label = MenuPage.label(tr(RoomCatalog.name_key(_sim.room)), &"StatLabel", false)
	room_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	room_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bugs.add_child(room_name)
	var seen: Array[int] = []
	for wave: int in range(1, _sim.plan.last_wave() + 1):
		for entry: Vector2i in _sim.plan.summary(wave):
			if not seen.has(entry.x):
				seen.append(entry.x)
	seen.sort_custom(
		func(a: int, b: int) -> bool: return EnemyCatalog.threat(a) > EnemyCatalog.threat(b)
	)
	for kind: int in seen.slice(0, 7):
		var picture: TextureRect = TextureRect.new()
		picture.texture = _icons.bug_texture(kind)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(64.0, 64.0)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bugs.add_child(picture)


func _on_build(build_id: int) -> void:
	_kit = KitCatalog.suggest(build_id, _owned)
	GameSfx.play(&"card_deal", 0.0)
	_say_build(build_id)
	_refresh()


func _on_tile(tile: KitTile) -> void:
	_say_toy(tile.toy)
	if _kit.has(tile.toy):
		_kit.erase(tile.toy)
	elif _kit.size() < KitCatalog.SIZE:
		_kit.append(tile.toy)
	else:
		# Six are packed: the count says so, nothing is thrown out behind the player's back.
		Audio.play_ui(&"ui_back")
		Juice.pop(_count, 0.12, 0.2)
		return
	GameSfx.play(&"brick_pick")
	_refresh()


func _say_toy(toy: int) -> void:
	_words.text = "%s: %s" % [tr(ToyCatalog.name_key(toy)), ToyCard.effect_of(toy, tr)]


func _say_build(build_id: int) -> void:
	_words.text = (
		"%s: %s" % [tr(KitCatalog.name_key(build_id)), tr(KitCatalog.text_key(build_id))]
	)


## The suggestion that is packed now, -1 for a kit of the player's own.
func _build_now() -> int:
	for build_id: int in KitCatalog.COUNT:
		var wanted: Array[int] = KitCatalog.suggest(build_id, _owned)
		if wanted.size() == _kit.size() and wanted.all(_kit.has):
			return build_id
	return -1


func _refresh() -> void:
	for tile: KitTile in tiles:
		tile.packed = _kit.has(tile.toy)
	var now: int = _build_now()
	for build_id: int in builds.size():
		builds[build_id].theme_type_variation = (
			&"PrimaryButton" if build_id == now else &"SmallButton"
		)
		builds[build_id].add_theme_font_size_override("font_size", 30)
	_count.text = "%d/%d" % [_kit.size(), KitCatalog.SIZE]
	for child: Node in _pairs.get_children():
		_pairs.remove_child(child)
		child.queue_free()
	for pair: int in PairCatalog.within(_kit):
		if PairBook.is_found(Save.data, pair):
			_pairs.add_child(PairPlate.create(pair, true, _icons, true))
	var flaw: KitCatalog.Flaw = KitCatalog.flaw(_kit, _owned)
	back_button.disabled = flaw != KitCatalog.Flaw.NONE
	back_button.text = tr("KIT_GO")
	if flaw != KitCatalog.Flaw.NONE:
		back_button.text = tr(KitCatalog.flaw_key(flaw)).format({"count": KitCatalog.SIZE})
