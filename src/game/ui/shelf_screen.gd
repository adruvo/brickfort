class_name ShelfScreen
extends Control
## The toy shelf: spend stars to unlock toys, bricks and stickers for later runs. The things stand
## on a real shelf (ShelfView); a note beside it says what the chosen one is and sells it. Things of
## the full game show as locked in the free version.

signal closed

const EDGE: float = 36.0
const GAP: float = 28.0
const NOTE_WIDE: float = 540.0
const NOTE_HIGH: float = 470.0
const HEAD: float = 76.0
## Places beside each other on a wide and on a high screen.
const WIDE: int = 7
const NARROW: int = 4

var _ids: PackedStringArray = MetaCatalog.ids()
var _view: ShelfView = ShelfView.new()
var _viewport: SubViewport = SubViewport.new()
var _content: Control = Control.new()
var _places: Array[ShelfPlace] = []
var _stars: Label = Label.new()
var _head: HBoxContainer = HBoxContainer.new()
var _note: PanelContainer = PanelContainer.new()
var _name: Label = Label.new()
var _text: Label = Label.new()
var _state: Label = Label.new()
var _hint: Label = Label.new()
var _buy: Button = Button.new()
var _price: CenterContainer = CenterContainer.new()
var _back: Button = Button.new()
## The way to the pairs of toys that were found (PairsPage).
var _together: Button = Button.new()
var _chosen: int = -1
## Where the note lies. Its texts ask for more height until they know their width.
var _note_at: Rect2 = Rect2()


func _ready() -> void:
	name = "ShelfScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var holder: SubViewportContainer = SubViewportContainer.new()
	holder.stretch = true
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(holder)
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	holder.add_child(_viewport)
	_viewport.add_child(_view)
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)
	_build_head()
	for index: int in _ids.size():
		var place: ShelfPlace = ShelfPlace.new()
		place.name = "Place_%s" % _ids[index]
		place.focus_entered.connect(_choose.bind(index))
		place.pressed.connect(_on_place.bind(index))
		_content.add_child(place)
		_places.append(place)
	_build_note()
	get_viewport().size_changed.connect(_layout)
	_layout()
	_refresh()
	var first: int = _first()
	_choose(first)
	UiOverlay.focus(_places[first])
	Juice.fade_in(self, 0.15)


func _process(delta: float) -> void:
	_view.update(delta)
	if _note.size != _note_at.size or _note.position != _note_at.position:
		_note.position = _note_at.position
		_note.size = _note_at.size


func _unhandled_input(event: InputEvent) -> void:
	if _content.focus_behavior_recursive == Control.FOCUS_BEHAVIOR_DISABLED:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		Audio.play_ui(&"ui_back")
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	UiOverlay.close(self)
	closed.emit()


## Chooses the thing and gives the button that sells it.
func buy_button(id: String) -> Button:
	_choose(_ids.find(id))
	return _buy


func chosen_id() -> String:
	return _ids[_chosen]


func _build_head() -> void:
	_head.add_theme_constant_override("separation", 12)
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_head)
	var title: Label = Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.text = "SHELF_TITLE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_head.add_child(title)
	_together.name = "Together"
	_together.theme_type_variation = &"SmallButton"
	_together.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_together.text = (
		"%s %d/%d" % [tr("SHELF_PAIRS"), PairBook.found(Save.data).size(), PairCatalog.COUNT]
	)
	_together.pressed.connect(func() -> void: UiOverlay.open(_content, PairsPage.new(), self))
	_head.add_child(_together)
	_head.add_child(HudIcon.create(HudIcon.Kind.STAR, 54.0))
	_stars.theme_type_variation = &"StatLabel"
	_stars.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_stars.add_theme_color_override("font_color", Palette.LIGHT)
	_head.add_child(_stars)


func _build_note() -> void:
	_content.add_child(_note)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	_note.add_child(column)
	_name.theme_type_variation = &"AccentLabel"
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_name)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_text)
	_hint.theme_type_variation = &"DimLabel"
	_hint.text = "SHELF_HINT"
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_hint)
	_state.theme_type_variation = &"DimLabel"
	_state.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	column.add_child(_state)
	_buy.name = "Buy"
	_buy.custom_minimum_size = Vector2(0.0, 96.0)
	_buy.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_buy.pressed.connect(_on_buy)
	column.add_child(_buy)
	_price.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_buy.add_child(_price)
	_back.name = "Back"
	_back.text = "COMMON_BACK"
	_back.custom_minimum_size = Vector2(0.0, 88.0)
	_back.pressed.connect(close)
	column.add_child(_back)


func _layout() -> void:
	var full: Vector2 = get_viewport_rect().size
	var cut: Vector4 = SafeArea.insets(self)
	var area: Rect2 = Rect2(
		cut.x + EDGE, cut.y + EDGE * 0.6, full.x - cut.x - cut.z - EDGE * 2.0, 0.0
	)
	area.end.y = full.y - cut.w - EDGE * 0.8
	var portrait: bool = full.y > full.x
	_head.position = area.position
	_head.size = Vector2(area.size.x, HEAD)
	var free: Rect2 = area.grow_side(SIDE_TOP, -HEAD - 10.0)
	_hint.visible = not portrait and full.y > 900.0
	if portrait:
		_note_at = Rect2(area.position.x, area.end.y - NOTE_HIGH, area.size.x, NOTE_HIGH)
		free.size.y -= NOTE_HIGH + GAP
	else:
		_note_at = Rect2(area.end.x - NOTE_WIDE, free.position.y, NOTE_WIDE, free.size.y)
		free.size.x -= NOTE_WIDE + GAP
	_view.arrange(NARROW if portrait else WIDE)
	_view.fit(free, full)
	for index: int in _places.size():
		var spot: Rect2 = _view.spot(index)
		_places[index].position = spot.position
		_places[index].size = spot.size


## The first thing the stars reach, else the first that is not there yet.
func _first() -> int:
	var missing: int = -1
	for index: int in _ids.size():
		if MetaProgress.can_buy(Save.data, _ids[index], Platform.entitlements.is_full_game()):
			return index
		if missing < 0 and not MetaProgress.is_unlocked(Save.data, _ids[index]):
			missing = index
	return maxi(missing, 0)


func _refresh() -> void:
	_stars.text = str(MetaProgress.stars(Save.data))
	var full_game: bool = Platform.entitlements.is_full_game()
	for index: int in _ids.size():
		var id: String = _ids[index]
		var owned: bool = MetaProgress.is_unlocked(Save.data, id)
		_view.light(index, owned)
		_places[index].write(
			0 if owned else MetaCatalog.cost(id), MetaProgress.can_buy(Save.data, id, full_game)
		)
	if _chosen >= 0:
		_write_note()


func _choose(index: int) -> void:
	if index == _chosen:
		return
	if _chosen >= 0:
		_places[_chosen].chosen = false
		_places[_chosen].queue_redraw()
	_chosen = index
	_places[index].chosen = true
	_places[index].queue_redraw()
	_view.choose(index)
	_write_note()


func _write_note() -> void:
	var id: String = _ids[_chosen]
	var full_game: bool = Platform.entitlements.is_full_game()
	var stars: int = MetaProgress.stars(Save.data)
	_name.text = MetaCatalog.name_key(id)
	_text.text = MetaCatalog.text_key(id)
	for child: Node in _price.get_children():
		_price.remove_child(child)
		child.queue_free()
	_buy.text = ""
	_buy.theme_type_variation = &""
	_state.text = ""
	var owned: bool = MetaProgress.is_unlocked(Save.data, id)
	if owned:
		_buy.text = tr("SHELF_OWNED")
		_buy.disabled = true
	elif MetaCatalog.needs_full_game(id) and not full_game:
		_buy.text = tr("SHELF_FULL_GAME")
		_buy.disabled = false
	elif MetaCatalog.is_gift(id):
		_buy.disabled = true
		_state.text = tr("SHELF_GIFT")
	else:
		_buy.disabled = not MetaProgress.can_buy(Save.data, id, full_game)
		_buy.theme_type_variation = &"" if _buy.disabled else &"PrimaryButton"
		_add_price(MetaCatalog.cost(id))
		if _buy.disabled:
			_state.text = tr("SHELF_MISSING").format({"count": MetaCatalog.cost(id) - stars})
	_state.visible = not _state.text.is_empty()
	_buy.visible = owned or not MetaCatalog.is_gift(id) or not _state.visible
	_buy.focus_mode = Control.FOCUS_NONE if _buy.disabled else Control.FOCUS_ALL


## A star and the price: shorter than any sentence.
func _add_price(stars: int) -> void:
	var price: HBoxContainer = HBoxContainer.new()
	price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_price.add_child(price)
	price.add_child(HudIcon.create(HudIcon.Kind.STAR, 42.0))
	var label: Label = Label.new()
	label.theme_type_variation = &"StatLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.text = str(stars)
	if not _buy.disabled:
		label.add_theme_color_override("font_color", Palette.ACCENT_TEXT)
	price.add_child(label)


## A tap chooses and leaves the buying to the button in the note; with keys and pads the place
## itself buys.
func _on_place(index: int) -> void:
	_choose(index)
	if not _places[index].tapped and not _buy.disabled:
		_on_buy()


func _on_buy() -> void:
	var id: String = _ids[_chosen]
	var full_game: bool = Platform.entitlements.is_full_game()
	if MetaCatalog.needs_full_game(id) and not full_game:
		_show_full_game()
		return
	if not MetaProgress.buy(Save.data, id, full_game):
		Audio.play_ui(&"ui_error")
		return
	Save.save_game()
	GameSfx.play(&"sticker")
	_view.welcome(_chosen)
	_refresh()
	# The button that was pressed says "Unlocked" now and takes no focus.
	UiOverlay.focus(_places[_chosen])


## What the full game adds, and the way to buy or restore it.
func _show_full_game() -> void:
	var upsell: UpsellScreen = UpsellScreen.new()
	upsell.closed.connect(_refresh)
	UiOverlay.open(_content, upsell, self)
