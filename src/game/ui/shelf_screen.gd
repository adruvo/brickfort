class_name ShelfScreen
extends Control
## The toy shelf: spend stars to unlock toys, bricks and stickers for later runs.
## Things of the full game show as locked in the free version.

signal closed

var _stars: Label = Label.new()
var _rows: VBoxContainer = VBoxContainer.new()
var _back: Button = Button.new()
var _buy_buttons: Dictionary[String, Button] = {}
var _content: MarginContainer = MarginContainer.new()


func _ready() -> void:
	name = "ShelfScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.8)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	SafeArea.keep(_content)
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		_content.add_theme_constant_override(side, 40)
	add_child(_content)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(980.0, 0.0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_content.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	column.add_child(header)
	var title: Label = Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.text = "SHELF_TITLE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(HudIcon.create(HudIcon.Kind.STAR, 54.0))
	_stars.theme_type_variation = &"StatLabel"
	_stars.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	header.add_child(_stars)
	var hint: Label = Label.new()
	hint.theme_type_variation = &"DimLabel"
	hint.text = "SHELF_HINT"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hint)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 10)
	scroll.add_child(_rows)
	_back.name = "Back"
	_back.text = "COMMON_BACK"
	_back.theme_type_variation = &"PrimaryButton"
	_back.custom_minimum_size = Vector2(0.0, 96.0)
	_back.pressed.connect(close)
	column.add_child(_back)
	_rebuild()
	Juice.fade_in(self, 0.15)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		Audio.play_ui(&"ui_back")
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	UiOverlay.close(self)
	closed.emit()


func buy_button(id: String) -> Button:
	return _buy_buttons.get(id)


func _rebuild() -> void:
	for child: Node in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	_buy_buttons.clear()
	var full_game: bool = Platform.entitlements.is_full_game()
	_stars.text = str(MetaProgress.stars(Save.data))
	var first: Control = null
	for id: String in MetaCatalog.ids():
		var owned: bool = MetaProgress.is_unlocked(Save.data, id)
		var row: PanelContainer = PanelContainer.new()
		row.theme_type_variation = &"RowPanel"
		_rows.add_child(row)
		var line: HBoxContainer = HBoxContainer.new()
		line.add_theme_constant_override("separation", 16)
		row.add_child(line)
		var texts: VBoxContainer = VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(texts)
		var title: Label = Label.new()
		title.theme_type_variation = &"SmallBoldLabel"
		title.text = MetaCatalog.name_key(id)
		texts.add_child(title)
		var text: Label = Label.new()
		text.theme_type_variation = &"DimLabel"
		text.text = MetaCatalog.text_key(id)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texts.add_child(text)
		var button: Button = Button.new()
		button.name = "Buy_%s" % id
		button.custom_minimum_size = Vector2(250.0, 92.0)
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		if owned:
			button.text = tr("SHELF_OWNED")
			button.disabled = true
		elif MetaCatalog.needs_full_game(id) and not full_game:
			button.text = tr("SHELF_FULL_GAME")
			button.pressed.connect(_on_full_game)
		else:
			button.text = tr("SHELF_BUY").format({"stars": MetaCatalog.cost(id)})
			button.disabled = not MetaProgress.can_buy(Save.data, id, full_game)
			button.pressed.connect(_on_buy.bind(id))
			if not button.disabled and first == null:
				first = button
		line.add_child(button)
		_buy_buttons[id] = button
	UiOverlay.focus(first if first != null else _back)


## What the full game adds, and the way to buy or restore it.
func _on_full_game() -> void:
	var upsell: UpsellScreen = UpsellScreen.new()
	upsell.closed.connect(_rebuild)
	UiOverlay.open(_content, upsell, self)


func _on_buy(id: String) -> void:
	if not MetaProgress.buy(Save.data, id, Platform.entitlements.is_full_game()):
		Audio.play_ui(&"ui_error")
		return
	Save.save_game()
	GameSfx.play(&"sticker")
	_rebuild()
