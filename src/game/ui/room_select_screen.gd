class_name RoomSelectScreen
extends Control
## Choose the room and the kind of run: twenty waves on a step of the difficulty ladder, or
## the endless run with the best list of the room. Rooms that are not open yet say what
## opens them.

signal chosen(room: int, rung: int)
signal closed

const LIST_ROWS: int = 3
## The margin of the screen and the padding of the panel, above and below.
const PANEL_EDGES: float = 160.0
## The same left and right, with the gap between two cards.
const PANEL_SIDES: float = 170.0
const CARD_GAP: float = 14.0
## The ladder and the endless box take turns under the cards: the same height for both, so
## the cards keep their size when the tab changes.
const TURN_HEIGHT: float = 176.0
const TAB_HIGH: float = 88.0
const TABS_WIDE: float = 720.0

var room: int = RoomCatalog.Room.BEDROOM
var rung: int = 0
var endless: bool = false

var _content: MarginContainer = MarginContainer.new()
var _cards: Array[RoomCard] = []
var _pips: Array[Control] = []
## Two columns in portrait, the last room over the full width; one row in landscape.
var _card_box: HFlowContainer = HFlowContainer.new()
var _step_name: Label = Label.new()
var _step_text: Label = Label.new()
var _easier: Button = Button.new()
var _harder: Button = Button.new()
var _start: Button = Button.new()
var _waves_tab: Button = Button.new()
var _endless_tab: Button = Button.new()
var _ladder_panel: Control
var _endless_panel: PanelContainer = PanelContainer.new()
var _endless_text: Label = Label.new()
var _endless_list: Label = Label.new()
var _parcel: Button = Button.new()
var _keepsakes: KeepsakeRow = KeepsakeRow.new()
var _deeds: DeedRow = DeedRow.new()
## The ladder and the keepsakes: side by side in landscape, so the pictures of the rooms keep their
## height, one over the other in portrait.
var _pair: BoxContainer = BoxContainer.new()
var _column: VBoxContainer = VBoxContainer.new()
## In portrait under the cards. In landscape beside the title: a row of its own would leave the
## pictures of the rooms a strip.
var _tab_row: HBoxContainer = HBoxContainer.new()
var _title: Label = Label.new()
var _head: HBoxContainer = HBoxContainer.new()
## What only makes sense once a step of the ladder is open.
var _ladder_parts: Array[Control] = []


func _ready() -> void:
	name = "RoomSelectScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var last: Vector2i = MetaProgress.last_choice(Save.data)
	room = last.x if _is_open(last.x) else RoomCatalog.Room.BEDROOM
	rung = mini(last.y, _open_rung())
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	SafeArea.keep(_content)
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		_content.add_theme_constant_override(side, 28)
	add_child(_content)
	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_content.add_child(panel)
	var column: VBoxContainer = _column
	column.add_theme_constant_override("separation", 16)
	panel.add_child(column)
	_title.theme_type_variation = &"HeaderLabel"
	_title.text = "ROOMS_TITLE"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.size_flags_vertical = Control.SIZE_FILL
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	column.add_child(_head)
	_head.add_child(_title)
	PageHead.dress(panel, _title, PageHead.GREEN)
	_card_box.add_theme_constant_override("h_separation", 14)
	_card_box.add_theme_constant_override("v_separation", 14)
	column.add_child(_card_box)
	# Nobody speaks of the cellar before the ending.
	for id: int in RoomCatalog.COUNT if LateBook.is_home(Save.data) else RoomCatalog.HOUSE:
		var room_card: RoomCard = RoomCard.create(id, _is_open(id))
		room_card.pressed.connect(_on_card.bind(id))
		_card_box.add_child(room_card)
		_cards.append(room_card)
	column.add_child(_tabs())
	_ladder_panel = _ladder()
	_pair.add_theme_constant_override("separation", 14)
	column.add_child(_pair)
	for half: Control in [_ladder_panel, _keepsakes, _deeds]:
		half.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_pair.add_child(half)
	# Its texts only know their lines, and the cards what is left for them, once it is laid out.
	_pair.minimum_size_changed.connect(_layout, CONNECT_DEFERRED)
	column.add_child(_endless_box())
	_keepsakes.changed.connect(_refresh)
	_deeds.changed.connect(_refresh)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 14)
	column.add_child(buttons)
	var back: Button = Button.new()
	back.name = "Back"
	back.text = "COMMON_BACK"
	back.custom_minimum_size = Vector2(240.0, 100.0)
	back.pressed.connect(close)
	buttons.add_child(back)
	_start.name = "Start"
	_start.text = "ROOMS_START"
	_start.theme_type_variation = &"PrimaryButton"
	_start.custom_minimum_size = Vector2(0.0, 100.0)
	_start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_start.pressed.connect(_on_start)
	buttons.add_child(_start)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_refresh()
	UiOverlay.focus(_start)
	Juice.fade_in(self, 0.15)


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


func start_button() -> Button:
	return _start


func card(id: int) -> Button:
	return _cards[id]


func harder_button() -> Button:
	return _harder


func easier_button() -> Button:
	return _easier


func endless_button() -> Button:
	return _endless_tab


func keepsakes() -> KeepsakeRow:
	return _keepsakes


func deeds() -> DeedRow:
	return _deeds


func content() -> Control:
	return _content


## Two buttons side by side: the kind of run.
func _tabs() -> Control:
	var row: HBoxContainer = _tab_row
	row.add_theme_constant_override("separation", 12)
	_tab(row, _waves_tab, "Waves", "ROOMS_WAVES", false)
	_tab(row, _endless_tab, "Endless", "ROOMS_ENDLESS", true)
	return row


func _tab(row: Control, button: Button, node_name: String, text: String, is_endless: bool) -> void:
	button.name = node_name
	button.text = text
	button.custom_minimum_size = Vector2(0.0, TAB_HIGH)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(_on_tab.bind(is_endless))
	row.add_child(button)


func _endless_box() -> Control:
	_endless_panel.theme_type_variation = &"RowPanel"
	_endless_panel.custom_minimum_size = Vector2(0.0, TURN_HEIGHT)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	_endless_panel.add_child(row)
	row.add_child(MenuIcon.create(MenuIcon.Kind.ENDLESS, 110.0))
	for label: Label in [_endless_text, _endless_list]:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(label)
	_endless_text.theme_type_variation = &"DimLabel"
	_endless_text.text = "ROOMS_ENDLESS_TEXT"
	_endless_list.theme_type_variation = &"SmallBoldLabel"
	_endless_list.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return _endless_panel


func _ladder() -> Control:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = &"RowPanel"
	panel.custom_minimum_size = Vector2(0.0, TURN_HEIGHT)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)
	_step_button(_easier, "Easier", "-", -1)
	row.add_child(_easier)
	var middle: VBoxContainer = VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 4)
	row.add_child(middle)
	_step_name.theme_type_variation = &"SmallBoldLabel"
	_step_name.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_step_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	middle.add_child(_step_name)
	var pips: HBoxContainer = HBoxContainer.new()
	pips.alignment = BoxContainer.ALIGNMENT_CENTER
	pips.add_theme_constant_override("separation", 8)
	middle.add_child(pips)
	for step: int in LadderCatalog.MAX + 1:
		var pip: Control = Control.new()
		pip.custom_minimum_size = Vector2(34.0, 16.0)
		pip.draw.connect(_draw_pip.bind(pip, step))
		pips.add_child(pip)
		_pips.append(pip)
	_step_text.theme_type_variation = &"DimLabel"
	_step_text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_step_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_step_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_step_text.custom_minimum_size = Vector2(0.0, 72.0)
	middle.add_child(_step_text)
	_parcel.name = "Parcel"
	_parcel.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_parcel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_parcel.add_theme_font_size_override("font_size", 24)
	_parcel.custom_minimum_size = Vector2(0.0, 84.0)
	_parcel.pressed.connect(_on_parcel)
	middle.add_child(_parcel)
	_step_button(_harder, "Harder", "+", 1)
	row.add_child(_harder)
	_ladder_parts = [_easier, _harder, _step_name, pips, _step_text]
	return panel


func _step_button(button: Button, node_name: String, text: String, step: int) -> void:
	button.name = node_name
	button.text = text
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.add_theme_font_size_override("font_size", 48)
	button.custom_minimum_size = Vector2(104.0, 104.0)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(_on_step.bind(step))


func _layout() -> void:
	var full: Vector2 = get_viewport_rect().size
	var portrait: bool = full.y > full.x
	# The flow breaks the row where the cards no longer fit.
	_pair.vertical = portrait
	_house_tabs(portrait)
	var columns: float = 2.0 if portrait else float(_cards.size())
	var gaps: float = CARD_GAP * (columns - 1.0)
	var room_left: float = full.x - _side_insets() - PANEL_SIDES - gaps
	var wide: float = 460.0 if portrait else minf(floorf(room_left / columns), 400.0)
	_card_box.custom_minimum_size.x = wide * columns + gaps
	# The cards get the height that everything else leaves.
	var edge: Vector4 = SafeArea.insets(self)
	var rows: float = ceilf(float(_cards.size()) / columns)
	var others: float = PANEL_EDGES + (rows - 1.0) * 14.0
	for part: Node in _column.get_children():
		var line: Control = part
		if line != _card_box and line.visible:
			others += line.get_combined_minimum_size().y + 16.0
	var high: float = (full.y - edge.y - edge.w - others) / rows
	for button: RoomCard in _cards:
		button.custom_minimum_size = Vector2(wide, clampf(high, 250.0, 480.0))
	_even_cards.call_deferred()


## Rooms without a win have no tabs: the head keeps their height, so nothing jumps.
func _house_tabs(portrait: bool) -> void:
	var home: Control = _column if portrait else _head
	if _tab_row.get_parent() != home:
		_tab_row.reparent(home, false)
		if portrait:
			_column.move_child(_tab_row, _card_box.get_index() + 1)
	_tab_row.custom_minimum_size.x = 0.0 if portrait else TABS_WIDE
	_head.custom_minimum_size.y = 0.0 if portrait else TAB_HIGH
	_title.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER if portrait else HORIZONTAL_ALIGNMENT_LEFT
	)


## A longer text took height from its picture and lifted the name of the room above the
## others: every card keeps room for the lines of the longest text instead.
func _even_cards() -> void:
	var lines: int = 0
	for button: RoomCard in _cards:
		lines = maxi(lines, button.text_lines())
	for button: RoomCard in _cards:
		button.hold_lines(lines)


func _side_insets() -> float:
	var edge: Vector4 = SafeArea.insets(self)
	return edge.x + edge.z


func _refresh() -> void:
	rung = clampi(rung, 0, _open_rung())
	for id: int in _cards.size():
		_cards[id].chosen = id == room
	for pip: Control in _pips:
		pip.queue_redraw()
	_step_name.text = tr("LADDER_TITLE").format({"step": rung, "count": LadderCatalog.MAX})
	var more: int = roundi((LadderCatalog.hp_mult(rung, room) - 1.0) * 100.0)
	_step_text.text = tr(LadderCatalog.text_key(rung)).format({"percent": more})
	if rung > 1:
		_step_text.text += " " + tr("LADDER_PLUS").format({"percent": more})
	if rung >= _open_rung() and rung < LadderCatalog.MAX:
		var next: String = "LADDER_NEXT"
		if not _full_game() and rung >= LadderCatalog.FREE_MAX:
			next = "LADDER_FULL"
		_step_text.text += "\n" + tr(next)
	_refresh_parcel()
	_refresh_endless()
	_keepsakes.refresh(Save.data, room, not endless)
	_deeds.refresh(Save.data, room, not endless, _full_game())
	_pair.visible = _ladder_panel.visible or _keepsakes.visible or _deeds.visible
	_easier.disabled = rung <= 0
	_harder.disabled = rung >= _open_rung()
	_layout.call_deferred()


## Teddy's parcel lies here while the room was lost and never won.
func _refresh_parcel() -> void:
	var gifts: int = MetaProgress.parcel_waiting(Save.data, room)
	_parcel.visible = gifts > 0 and rung == 0
	var key: String = "PARCEL_CLOSED" if MetaProgress.help_off(Save.data) else "PARCEL_OPEN"
	_parcel.text = tr(key).format({"gifts": HelpParcel.line(gifts, tr)})


func _refresh_endless() -> void:
	var open: bool = MetaCatalog.endless_open(Save.data, room, _full_game())
	endless = endless and open
	_waves_tab.theme_type_variation = &"" if endless else &"PrimaryButton"
	_endless_tab.theme_type_variation = &"PrimaryButton" if endless else &""
	_endless_tab.modulate.a = 1.0 if open else 0.55
	# Before the first win here there is nothing to choose: only the rooms and the button.
	_tab_row.visible = open or MetaProgress.wins(Save.data) >= Road.ENDLESS_WINS
	var steps: bool = _open_rung() > 0
	for part: Control in _ladder_parts:
		part.visible = steps
	_ladder_panel.visible = not endless and (steps or _parcel.visible)
	_endless_panel.visible = endless
	var lines: PackedStringArray = PackedStringArray()
	for row: Dictionary in MetaProgress.endless_list(Save.data, room).slice(0, LIST_ROWS):
		var values: Dictionary = row.duplicate()
		values["place"] = lines.size() + 1
		lines.append(tr("RESULT_ENDLESS_ROW").format(values))
	if lines.is_empty():
		_endless_list.text = tr("RESULT_NO_SCORES")
	else:
		_endless_list.text = tr("RESULT_ENDLESS_LIST") + "\n" + "\n".join(lines)


func _draw_pip(pip: Control, step: int) -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.set_corner_radius_all(1)
	var won: bool = step <= MetaProgress.room_rung(Save.data, room)
	if won:
		box.bg_color = Palette.STAR
	elif step <= _open_rung():
		box.bg_color = Palette.SURFACE
	else:
		box.bg_color = Color(Palette.TEXT, 0.14)
	if step == rung:
		box.border_color = Palette.ACCENT
		box.set_border_width_all(4)
	elif step <= _open_rung():
		box.border_color = Palette.OUTLINE_BRIGHT
		box.set_border_width_all(2)
	pip.draw_style_box(box, Rect2(Vector2.ZERO, pip.size))


func _is_open(id: int) -> bool:
	return MetaCatalog.room_open(Save.data, id, _full_game())


func _open_rung() -> int:
	return MetaCatalog.open_rung(Save.data, room, _full_game())


func _full_game() -> bool:
	return Platform.entitlements.is_full_game()


func _on_card(id: int) -> void:
	if not _is_open(id):
		if RoomCatalog.needs_full_game(id) and not _full_game():
			UiOverlay.open(_content, UpsellScreen.new(), self)
		else:
			Audio.play_ui(&"ui_error")
		return
	if room != id:
		room = id
		rung = _open_rung()
	_refresh()


func _on_tab(is_endless: bool) -> void:
	if is_endless and not MetaCatalog.endless_open(Save.data, room, _full_game()):
		if not _full_game():
			UiOverlay.open(_content, UpsellScreen.new(), self)
		else:
			Audio.play_ui(&"ui_error")
			Events.toast_requested.emit("ROOMS_ENDLESS_LOCK")
		return
	endless = is_endless
	_refresh()


func _on_parcel() -> void:
	MetaProgress.set_help_off(Save.data, not MetaProgress.help_off(Save.data))
	Save.save_game()
	_refresh()


func _on_step(step: int) -> void:
	rung += step
	_refresh()
	# A button that just got disabled would drop the focus.
	if _harder.disabled and _harder.has_focus():
		UiOverlay.focus(_easier if not _easier.disabled else _start)
	elif _easier.disabled and _easier.has_focus():
		UiOverlay.focus(_harder if not _harder.disabled else _start)


func _on_start() -> void:
	chosen.emit(room, rung)
