class_name HouseScreen
extends Control
## The closing scene after the garden, and the short one when a window turns golden: the
## house in the evening with a line of text after the other. The button, a tap or any
## confirm key ends it at once.

signal closed

const LINE_SECONDS: float = 3.2

var lines: PackedStringArray = PackedStringArray()

var _house: HouseView = HouseView.new()
var _viewport: SubViewport = SubViewport.new()
var _text: Label = Label.new()
var _go: Button = Button.new()
var _credits: Button = Button.new()
var _safe: MarginContainer = MarginContainer.new()
var _time: float = 0.0
var _shown: int = -1
## Windows that rang their note.
var _rung: int = 0


## The scene for a finished run, null when nothing happened to the house.
static func for_book(book: RunBook, data: Dictionary, translate: Callable) -> HouseScreen:
	if not book.ending and book.golden < 0:
		return null
	var screen: HouseScreen = HouseScreen.new()
	screen._house.with_wagon = book.ending
	for room: int in RoomCatalog.COUNT:
		screen._house.golden[room] = MetaProgress.is_golden(data, room)
	screen._house.cellar_lit = MetaProgress.room_wins(data, RoomCatalog.Room.CELLAR) > 0
	if book.ending:
		for part: int in [1, 2, 3]:
			var words: String = translate.call("HOUSE_END_%d" % part)
			screen.lines.append(words.format({"waves": MetaProgress.STEADY}))
	if book.golden >= 0:
		var why: String = "HOUSE_GOLD_STEADY"
		if MetaProgress.room_rung(data, book.golden) >= LadderCatalog.GOLD:
			why = "HOUSE_GOLD_1"
		elif MetaProgress.deeds_done(data, book.golden).size() == DeedCatalog.PER_ROOM:
			why = "HOUSE_GOLD_DEEDS"
		var first: String = translate.call(why)
		var room_name: String = translate.call(RoomCatalog.name_key(book.golden))
		screen.lines.append(
			first.format(
				{"room": room_name, "step": LadderCatalog.GOLD, "waves": MetaProgress.STEADY}
			)
		)
		var count: String = translate.call(
			"HOUSE_GOLD_ALL" if MetaProgress.house_is_golden(data) else "HOUSE_GOLD_2"
		)
		screen.lines.append(
			count.format({"have": MetaProgress.golden_rooms(data), "need": RoomCatalog.HOUSE})
		)
	return screen


func _ready() -> void:
	name = "HouseScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var holder: SubViewportContainer = SubViewportContainer.new()
	holder.stretch = true
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	holder.add_child(_viewport)
	_viewport.add_child(_house)
	var safe: MarginContainer = _safe
	SafeArea.keep(safe)
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		safe.add_theme_constant_override(side, 36)
	add_child(safe)
	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_SHRINK_END
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.custom_minimum_size = Vector2(minf(get_viewport_rect().size.x - 72.0, 1180.0), 0.0)
	safe.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	panel.add_child(column)
	_text.name = "Text"
	_text.theme_type_variation = &"AccentLabel"
	_text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.custom_minimum_size = Vector2(0.0, 132.0)
	column.add_child(_text)
	_go.name = "Continue"
	_go.text = "HOUSE_CONTINUE"
	_go.theme_type_variation = &"PrimaryButton"
	_go.custom_minimum_size = Vector2(0.0, 104.0)
	_go.pressed.connect(close)
	_go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	column.add_child(buttons)
	# The end of the story is where the people who made it say thank you.
	_credits.name = "Credits"
	_credits.text = "CREDITS_TITLE"
	_credits.custom_minimum_size = Vector2(300.0, 104.0)
	_credits.visible = _house.with_wagon
	_credits.pressed.connect(_on_credits)
	buttons.add_child(_credits)
	buttons.add_child(_go)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_show_line(0)
	UiOverlay.focus(_go)
	Juice.fade_in(self, 0.5)
	RoomMusic.ending()


func _process(delta: float) -> void:
	_time += delta
	_house.update(delta)
	_show_line(int(_time / LINE_SECONDS))
	# Every window rings its own note when it lights, a golden one sparkles on top.
	while _rung < _house.lit_count():
		GameSfx.play(StringName("window_%d" % _rung), 0.0)
		if _house.golden[_rung]:
			GameSfx.play(&"window_gold", 0.0)
		_rung += 1


func _unhandled_input(event: InputEvent) -> void:
	if _safe.focus_behavior_recursive == Control.FOCUS_BEHAVIOR_DISABLED:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	UiOverlay.close(self)
	closed.emit()


func _on_credits() -> void:
	UiOverlay.open(_safe, CreditsScreen.new(), self)


func continue_button() -> Button:
	return _go


## The line on the screen now.
func text() -> String:
	return _text.text


func _fit() -> void:
	var full: Vector2 = get_viewport_rect().size
	_house.fit(full.x / full.y)


func _show_line(index: int) -> void:
	var at: int = mini(index, lines.size() - 1)
	if at == _shown or at < 0:
		return
	_shown = at
	_text.text = lines[at]
	Juice.fade_in(_text, 0.4)
