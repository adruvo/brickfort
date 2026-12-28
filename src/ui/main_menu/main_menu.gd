extends Control
## Main menu over the living toy room. One big card says what comes next (go on with the
## saved run, or the next goal of the profile), picture tiles lead to everything else.
## Works with keyboard, gamepad, mouse and touch, in portrait and landscape.

const SETTINGS_SCENE: PackedScene = preload("res://src/ui/settings/settings_screen.tscn")
const PANEL_WIDTH: float = 600.0

var _room: MenuRoom = MenuRoom.new()
var _content: Control = Control.new()
var _title_box: VBoxContainer = VBoxContainer.new()
var _panel: PanelContainer = PanelContainer.new()
var _next: NextCard = NextCard.new()
var _step: NextStep
var _goals: GoalLines = GoalLines.new()
var _tiles: GridContainer = GridContainer.new()
var _rooms: MenuTile
var _puzzles: MenuTile
var _challenges: MenuTile
var _shelf: MenuTile
var _stars: Label = Label.new()
var _demo_badge: PanelContainer = PanelContainer.new()
var _version: Label = Label.new()
var _hints: HintBar = HintBar.new()
var _hint_panel: PanelContainer = PanelContainer.new()
var _music: RoomMusic = RoomMusic.new()


func _ready() -> void:
	GameSfx.register()
	# An old profile gets the achievements it already earned.
	if not AchievementBook.collect(Save.data).is_empty():
		Save.save_game()
	AchievementSync.send(Save.data, Platform.backend)
	var last: int = MetaProgress.last_choice(Save.data).x
	if MetaCatalog.room_open(Save.data, last, _full_game()):
		_room.room.room = last
	add_child(_room)
	add_child(RoomLens.create(Vector2(0.04, 0.8)))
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
	_refresh()
	_layout()
	UiOverlay.focus(_next)
	Juice.fade_in(_content, 0.35)


func _process(delta: float) -> void:
	_music.idle(delta)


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


func _full_game() -> bool:
	return Platform.entitlements.is_full_game()


func _build_title() -> void:
	_title_box.add_theme_constant_override("separation", 4)
	_title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_box.draw.connect(_draw_title_shade.bind(_title_shade()))
	_content.add_child(_title_box)
	var title: Label = Label.new()
	title.name = "Title"
	title.theme_type_variation = &"TitleLabel"
	title.text = "GAME_TITLE"
	title.uppercase = true
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_box.add_child(title)
	var tagline: Label = Label.new()
	tagline.theme_type_variation = &"LightLabel"
	tagline.text = "MENU_TAGLINE"
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_color_override("font_outline_color", Palette.BACKGROUND_DEEP)
	tagline.add_theme_constant_override("outline_size", 6)
	_title_box.add_child(tagline)


## Shade behind the title, so that its thin letters read on every wall.
static func _title_shade() -> Texture2D:
	var fade: Gradient = Gradient.new()
	fade.set_color(0, Color(Palette.BACKGROUND_DEEP, 0.72))
	fade.set_color(1, Color(Palette.BACKGROUND_DEEP, 0.0))
	var shade: GradientTexture2D = GradientTexture2D.new()
	shade.gradient = fade
	shade.fill = GradientTexture2D.FILL_RADIAL
	shade.fill_from = Vector2(0.5, 0.5)
	shade.fill_to = Vector2(1.0, 0.5)
	return shade


func _draw_title_shade(shade: Texture2D) -> void:
	var around: Vector2 = _title_box.size * Vector2(0.4, 0.9)
	_title_box.draw_texture_rect(
		shade, Rect2(-around, _title_box.size + around * 2.0), false, Color.WHITE
	)


func _build_panel() -> void:
	_panel.theme_type_variation = &"HudPanel"
	_content.add_child(_panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	_panel.add_child(column)
	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	column.add_child(top)
	top.add_child(HudIcon.create(HudIcon.Kind.STAR, 48.0))
	_stars.name = "Stars"
	_stars.theme_type_variation = &"StatLabel"
	_stars.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	top.add_child(_stars)
	_demo_badge.theme_type_variation = &"BadgePanel"
	_demo_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var badge: Label = Label.new()
	badge.theme_type_variation = &"SectionLabel"
	badge.text = "MENU_DEMO_BADGE"
	_demo_badge.add_child(badge)
	top.add_child(_demo_badge)
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(gap)
	_icon_button(top, "Trophies", MenuIcon.Kind.TROPHY, "ACH_TITLE").pressed.connect(_on_trophies)
	_icon_button(top, "Settings", MenuIcon.Kind.GEAR, "MENU_SETTINGS").pressed.connect(_on_settings)
	var quit: Button = _icon_button(top, "Quit", MenuIcon.Kind.EXIT, "MENU_QUIT")
	quit.pressed.connect(_on_quit)
	# Quit makes no sense on phones and consoles handle it themselves.
	quit.visible = not OS.has_feature("mobile")
	_next.name = "Next"
	_next.pressed.connect(_on_next)
	column.add_child(_next)
	_goals.name = "Goals"
	column.add_child(_goals)
	_tiles.add_theme_constant_override("h_separation", 12)
	_tiles.add_theme_constant_override("v_separation", 12)
	column.add_child(_tiles)
	_rooms = _tile("Rooms", MenuIcon.Kind.ROOMS, "MENU_ROOMS", PageHead.GREEN)
	_puzzles = _tile("Puzzles", MenuIcon.Kind.PUZZLE, "MENU_PUZZLES", PageHead.BLUE)
	_challenges = _tile("Challenges", MenuIcon.Kind.CALENDAR, "MENU_CHALLENGES", PageHead.RED)
	_shelf = _tile("Shelf", MenuIcon.Kind.SHELF, "MENU_SHELF_SHORT", PageHead.ORANGE)
	_rooms.pressed.connect(_on_rooms)
	_puzzles.pressed.connect(_on_puzzles)
	_challenges.pressed.connect(_on_challenges)
	_shelf.pressed.connect(_on_shelf)


## color: the one of the page behind the tile.
func _tile(node_name: String, icon: MenuIcon.Kind, title: String, color: Color) -> MenuTile:
	var tile: MenuTile = MenuTile.create(node_name, icon, title, color)
	_tiles.add_child(tile)
	return tile


func _icon_button(parent: Control, node_name: String, icon: MenuIcon.Kind, hint: String) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.tooltip_text = hint
	button.custom_minimum_size = Vector2(96.0, 84.0)
	var holder: CenterContainer = CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(MenuIcon.create(icon, 50.0))
	button.add_child(holder)
	parent.add_child(button)
	return button


func _layout() -> void:
	var full: Vector2 = get_viewport_rect().size
	var portrait: bool = full.y > full.x
	_tiles.columns = 4 if portrait else 2
	for tile: MenuTile in [_rooms, _puzzles, _challenges, _shelf]:
		tile.custom_minimum_size.y = 196.0 if portrait else 170.0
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
		_panel.offset_left = 40.0
		_panel.offset_right = -40.0
		_panel.offset_bottom = -70.0
		_room.room.stage(true, full.x / full.y)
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
		_room.room.stage(false, full.x / full.y)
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
	var data: Dictionary = Save.data
	var full_game: bool = _full_game()
	_step = NextStep.of(data, full_game)
	if _can_continue():
		_next.show_step("MENU_CONTINUE", _saved_run_text())
	else:
		_next.show_step(_step.button_key(), _step.sentence(tr))
	_demo_badge.visible = Platform.entitlements.is_demo()
	_stars.text = str(MetaProgress.stars(data))
	# Before the first run only the big card asks for attention.
	var started: bool = MetaProgress.best_wave(data) > 0
	_goals.refresh(data, full_game, started)
	_rooms.show_detail(_rooms_detail(data, full_game), false)
	var solved: int = MetaProgress.puzzles_solved(data).size()
	_puzzles.show_detail("%d/%d" % [solved, PuzzleCatalog.count()], started and solved == 0)
	var now: int = int(Time.get_unix_time_from_system())
	var best: int = MetaProgress.daily_best(data, RunStart.date_key(now))
	var long: bool = NightBook.is_open(data, full_game)
	var record: String = NightCatalog.RECORD if long else NightCatalog.SHORT_RECORD
	var untried: bool = (
		(long or Road.short_night_open(data, full_game)) and MetaProgress.record(data, record) == 0
	)
	var daily: String = tr("MENU_DAY_DONE").format({"score": best})
	daily = tr("MENU_DAY_OPEN") if best == 0 else daily
	_challenges.show_detail(
		tr("NIGHT_TITLE" if long else "NIGHT_SHORT") if untried else daily,
		(started and best == 0) or untried
	)
	var buys: int = NextStep.affordable(data, full_game).size()
	var owned: String = "%d/%d" % [MetaProgress.unlocked(data).size(), MetaCatalog.ids().size()]
	_shelf.show_detail(owned, buys > 0)


## The line under the rooms tile: the best wave before the first win, then the rooms won,
## and once every room is won the farthest endless wave (a won ladder always says wave 20).
func _rooms_detail(data: Dictionary, full_game: bool) -> String:
	var won: Vector2i = MetaProgress.rooms_won(data, full_game)
	if won.x == 0:
		return tr("MENU_BEST").format({"wave": MetaProgress.best_wave(data)})
	var endless: int = MetaProgress.endless_best_wave(data)
	if won.x < won.y or endless == 0 or not full_game:
		return tr("MENU_ROOMS_WON").format({"won": won.x, "total": won.y})
	return tr("MENU_ENDLESS_BEST").format({"wave": endless})


## "Bedroom, wave 7/20", with the kind of run when it is not a normal one.
func _saved_run_text() -> String:
	var saved: Dictionary = MetaProgress.saved_run(Save.data)
	var sim_data: Dictionary = SimJson.dict_of(saved.get("sim"))
	var room: int = maxi(RoomCatalog.room_of(str(sim_data.get("room", ""))), 0)
	var plan: Dictionary = SimJson.dict_of(sim_data.get("plan"))
	var endless: bool = is_same(plan.get("endless"), true)
	var night: String = RunWords.night_line(plan, tr)
	var last: int = WaveTable.COUNT if night.is_empty() else NightCatalog.WAVES
	var wave: String = tr("HUD_WAVE_ENDLESS" if endless else "HUD_WAVE").format(
		{"wave": SimJson.int_of(sim_data.get("wave")), "count": last}
	)
	var parts: PackedStringArray = [tr(RoomCatalog.name_key(room)), wave]
	if not night.is_empty():
		parts.insert(0, night)
	elif endless:
		parts.insert(0, tr("ROOMS_ENDLESS"))
	elif not str(saved.get("daily", "")).is_empty():
		parts.insert(0, tr("CHALLENGE_DAILY"))
	elif not str(saved.get("weekly", "")).is_empty():
		parts.insert(0, tr("CHALLENGE_WEEKLY"))
	return ", ".join(parts)


func _can_continue() -> bool:
	return MetaCatalog.can_continue(Save.data, _full_game())


func _on_next() -> void:
	if _can_continue():
		RunRequest.mode = RunRequest.Mode.CONTINUE
		_go()
	elif _step.kind == NextStep.Kind.GIFT:
		var gift: ToyGiftPage = ToyGiftPage.create(null)
		gift.closed.connect(_refresh)
		_open(gift)
	elif _step.kind == NextStep.Kind.FULL_GAME:
		_open(UpsellScreen.new())
	elif _step.request():
		_go()


func _on_rooms() -> void:
	var rooms: RoomSelectScreen = RoomSelectScreen.new()
	rooms.chosen.connect(_on_room_chosen.bind(rooms))
	UiOverlay.open(_content, rooms, self)


func _on_room_chosen(room: int, rung: int, rooms: RoomSelectScreen) -> void:
	RunRequest.mode = RunRequest.Mode.ENDLESS if rooms.endless else RunRequest.Mode.NEW
	RunRequest.room = room
	RunRequest.rung = rung
	RunRequest.keepsake = rooms.keepsakes().keepsake
	RunRequest.deed = rooms.deeds().deed
	RunRequest.whims = rooms.deeds().whims
	_start_new_run(rooms.content(), rooms)


func _on_challenges() -> void:
	var page: ChallengesScreen = ChallengesScreen.new()
	page.chosen.connect(_on_challenge_chosen.bind(page))
	_open(page)


func _on_challenge_chosen(mode: RunRequest.Mode, page: ChallengesScreen) -> void:
	RunRequest.mode = mode
	_start_new_run(page.content, page)


## Only one run is saved: a new one asks before it takes the place of the old one.
func _start_new_run(locked: Control, page: Control) -> void:
	if not _can_continue():
		_go()
		return
	var dialog: ConfirmDialog = ConfirmDialog.create(
		"MENU_NEW_RUN_TITLE", "MENU_NEW_RUN_TEXT", "MENU_NEW_RUN_CONFIRM"
	)
	UiOverlay.open(locked, dialog, page)
	dialog.finished.connect(_on_new_run_answer)


func _on_new_run_answer(confirmed: bool) -> void:
	if confirmed:
		_go()
	else:
		RunRequest.reset()


func _on_puzzles() -> void:
	var page: PuzzleScreen = PuzzleScreen.new()
	page.chosen.connect(_on_puzzle_chosen)
	_open(page)


func _on_puzzle_chosen(index: int) -> void:
	RunRequest.mode = RunRequest.Mode.PUZZLE
	RunRequest.puzzle = index
	_go()


func _go() -> void:
	Audio.play_ui(&"ui_confirm")
	SceneRouter.go_to_game()


func _open(page: Control) -> void:
	UiOverlay.open(_content, page, self)


func _on_trophies() -> void:
	_open(AchievementsScreen.new())


func _on_shelf() -> void:
	var shelf: ShelfScreen = ShelfScreen.new()
	shelf.closed.connect(_refresh)
	_open(shelf)


func _on_settings() -> void:
	var screen: Control = SETTINGS_SCENE.instantiate()
	_open(screen)


func _on_quit() -> void:
	var dialog: ConfirmDialog = ConfirmDialog.create("QUIT_TITLE", "QUIT_TEXT", "QUIT_CONFIRM")
	_open(dialog)
	dialog.finished.connect(_on_quit_answer)


func _on_quit_answer(confirmed: bool) -> void:
	if confirmed:
		SceneRouter.quit_game()
