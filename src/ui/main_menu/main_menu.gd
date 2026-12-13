extends Control
## Main menu over the living toy room: continue or start a run, the daily run, the toy
## shelf, settings, quit. Works with keyboard, gamepad, mouse and touch, in portrait and
## landscape.

const SETTINGS_SCENE: PackedScene = preload("res://src/ui/settings/settings_screen.tscn")
const PANEL_WIDTH: float = 560.0

var _room: MenuRoom = MenuRoom.new()
var _content: Control = Control.new()
var _title_box: VBoxContainer = VBoxContainer.new()
var _panel: PanelContainer = PanelContainer.new()
var _continue: Button
var _play: Button
var _daily: Button
var _shelf: Button
var _settings: Button
var _quit: Button
var _stars: Label = Label.new()
var _demo_badge: PanelContainer = PanelContainer.new()
var _version: Label = Label.new()
var _hints: HintBar = HintBar.new()
var _hint_panel: PanelContainer = PanelContainer.new()


func _ready() -> void:
	GameSfx.register()
	GameSfx.start_music()
	var last: int = MetaProgress.last_choice(Save.data).x
	if MetaCatalog.room_open(Save.data, last, Platform.entitlements.is_full_game()):
		_room.room.room = last
	add_child(_room)
	_content.name = "Content"
	SafeArea.keep(_content)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)
	_build_title()
	_build_panel()
	_version.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_version.theme_type_variation = &"LightLabel"
	_version.text = "v%s" % str(ProjectSettings.get_setting("application/config/version", ""))
	_content.add_child(_version)
	_hint_panel.theme_type_variation = &"HintPanel"
	_hints.name = "Hints"
	_hint_panel.add_child(_hints)
	_content.add_child(_hint_panel)
	_hints.set_hints([&"ui_accept", &"ui_cancel"], ["HINT_SELECT", "HINT_QUIT"])
	get_viewport().size_changed.connect(_layout)
	_layout()
	_refresh()
	UiOverlay.focus(_continue if _continue.visible else _play)
	Juice.fade_in(_content, 0.35)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if _is_blocked():
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_quit()


func _is_blocked() -> bool:
	return _content.focus_behavior_recursive == Control.FOCUS_BEHAVIOR_DISABLED


func _build_title() -> void:
	_title_box.add_theme_constant_override("separation", -6)
	_title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_title_box)
	var title: Label = Label.new()
	title.name = "Title"
	title.theme_type_variation = &"TitleLabel"
	title.text = "GAME_TITLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_box.add_child(title)
	var tagline: Label = Label.new()
	tagline.theme_type_variation = &"LightLabel"
	tagline.text = "MENU_TAGLINE"
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_color_override("font_outline_color", Palette.BACKGROUND_DEEP)
	tagline.add_theme_constant_override("outline_size", 10)
	_title_box.add_child(tagline)


func _build_panel() -> void:
	_panel.theme_type_variation = &"HudPanel"
	_content.add_child(_panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_panel.add_child(column)
	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	column.add_child(top)
	top.add_child(HudIcon.create(HudIcon.Kind.STAR, 44.0))
	_stars.theme_type_variation = &"SmallBoldLabel"
	_stars.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_stars.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_stars)
	_demo_badge.theme_type_variation = &"BadgePanel"
	var badge: Label = Label.new()
	badge.theme_type_variation = &"SectionLabel"
	badge.text = "MENU_DEMO_BADGE"
	_demo_badge.add_child(badge)
	top.add_child(_demo_badge)
	_continue = _button(column, "Continue", "MENU_CONTINUE", true)
	_continue.pressed.connect(_on_continue)
	_play = _button(column, "Play", "MENU_PLAY", true)
	_play.pressed.connect(_on_play)
	_daily = _button(column, "Daily", "MENU_DAILY", false)
	_daily.pressed.connect(_on_daily)
	_shelf = _button(column, "Shelf", "MENU_SHELF", false)
	_shelf.pressed.connect(_on_shelf)
	_settings = _button(column, "Settings", "MENU_SETTINGS", false)
	_settings.pressed.connect(_on_settings)
	_quit = _button(column, "Quit", "MENU_QUIT", false)
	_quit.pressed.connect(_on_quit)
	# Quit makes no sense on phones and consoles handle it themselves.
	_quit.visible = not OS.has_feature("mobile")


func _button(parent: Control, node_name: String, text: String, primary: bool) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size = Vector2(0.0, 100.0 if primary else 88.0)
	if primary:
		button.theme_type_variation = &"PrimaryButton"
	parent.add_child(button)
	return button


func _layout() -> void:
	var full: Vector2 = get_viewport_rect().size
	var portrait: bool = full.y > full.x
	_title_box.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE
	)
	_title_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.reset_size()
	if portrait:
		_title_box.offset_top = 70.0
		_panel.set_anchors_and_offsets_preset(
			Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE
		)
		_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_panel.offset_left = 60.0
		_panel.offset_right = -60.0
		_panel.offset_bottom = -70.0
		_room.room.fit(Rect2(0.06, 0.17, 0.88, 0.4), full.x / full.y, false)
	else:
		var left: float = 90.0
		_title_box.set_anchors_and_offsets_preset(
			Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE
		)
		_title_box.offset_left = left
		_title_box.offset_right = left + PANEL_WIDTH
		_title_box.offset_top = 40.0
		_panel.set_anchors_and_offsets_preset(
			Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE
		)
		_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_panel.offset_left = left
		_panel.offset_right = left + PANEL_WIDTH
		_panel.offset_bottom = -90.0
		var start: float = (left + PANEL_WIDTH + 40.0) / full.x
		_room.room.fit(Rect2(start, 0.05, 0.985 - start, 0.9), full.x / full.y, true)
	_version.set_anchors_and_offsets_preset(
		Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE
	)
	_version.offset_right = -24.0
	_version.offset_left = -200.0
	_version.offset_bottom = -14.0
	_version.offset_top = -54.0
	_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint_panel.visible = not portrait
	_hint_panel.set_anchors_and_offsets_preset(
		Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE
	)
	_hint_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint_panel.offset_left = 90.0
	_hint_panel.offset_bottom = -14.0


func _refresh() -> void:
	var has_run: bool = _can_continue()
	_continue.visible = has_run
	_play.text = "MENU_NEW_RUN" if has_run else "MENU_PLAY"
	_play.theme_type_variation = &"" if has_run else &"PrimaryButton"
	_demo_badge.visible = Platform.entitlements.is_demo()
	_stars.text = tr("MENU_STARS").format(
		{"stars": MetaProgress.stars(Save.data), "wave": MetaProgress.best_wave(Save.data)}
	)


func _on_continue() -> void:
	Audio.play_ui(&"ui_confirm")
	RunRequest.mode = RunRequest.Mode.CONTINUE
	SceneRouter.go_to_game()


func _can_continue() -> bool:
	return MetaCatalog.can_continue(Save.data, Platform.entitlements.is_full_game())


## The very first run starts right away. Later the player picks the room and the step.
func _on_play() -> void:
	if MetaProgress.best_wave(Save.data) == 0 and not _can_continue():
		_start(RunRequest.Mode.NEW)
		return
	var rooms: RoomSelectScreen = RoomSelectScreen.new()
	rooms.chosen.connect(_on_room_chosen.bind(rooms))
	UiOverlay.open(_content, rooms, self)


func _on_room_chosen(room: int, rung: int, rooms: RoomSelectScreen) -> void:
	RunRequest.room = room
	RunRequest.rung = rung
	if _can_continue():
		var dialog: ConfirmDialog = ConfirmDialog.create(
			"MENU_NEW_RUN_TITLE", "MENU_NEW_RUN_TEXT", "MENU_NEW_RUN_CONFIRM"
		)
		UiOverlay.open(rooms.content(), dialog, rooms)
		dialog.finished.connect(_on_new_run_answer)
		return
	_start(RunRequest.Mode.NEW)


func _on_new_run_answer(confirmed: bool) -> void:
	if confirmed:
		_start(RunRequest.Mode.NEW)


func _on_daily() -> void:
	_start(RunRequest.Mode.DAILY)


func _start(mode: RunRequest.Mode) -> void:
	Audio.play_ui(&"ui_confirm")
	RunRequest.mode = mode
	SceneRouter.go_to_game()


func _on_shelf() -> void:
	var shelf: ShelfScreen = ShelfScreen.new()
	shelf.closed.connect(_refresh)
	UiOverlay.open(_content, shelf, self)


func _on_settings() -> void:
	var screen: Control = SETTINGS_SCENE.instantiate()
	UiOverlay.open(_content, screen, self)


func _on_quit() -> void:
	var dialog: ConfirmDialog = ConfirmDialog.create("QUIT_TITLE", "QUIT_TEXT", "QUIT_CONFIRM")
	UiOverlay.open(_content, dialog, self)
	dialog.finished.connect(_on_quit_answer)


func _on_quit_answer(confirmed: bool) -> void:
	if confirmed:
		SceneRouter.quit_game()
