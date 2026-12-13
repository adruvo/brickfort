class_name ResultsScreen
extends Control
## End of a run: how far the player got, the stars earned and, for the daily run, the
## leaderboard. Offers to play again, visit the toy shelf or go to the menu.

signal again_pressed
signal menu_pressed

const SHELF_DELAY: float = 0.18

var won: bool = false
var waves: int = 0
var score: int = 0
var stars_earned: int = 0
var daily_key: String = ""
## Statistics of the run, null hides the button.
var stats: RunStats
## A line about what this run opened, "" for nothing.
var news: String = ""

var _content: CenterContainer = CenterContainer.new()
var _again: Button = Button.new()
var _board: VBoxContainer
var _star_row: HBoxContainer = HBoxContainer.new()
var _full_button: Button
var _menu: Button


static func create(
	run_won: bool, waves_cleared: int, run_score: int, stars: int, daily: String
) -> ResultsScreen:
	var screen: ResultsScreen = ResultsScreen.new()
	screen.won = run_won
	screen.waves = waves_cleared
	screen.score = run_score
	screen.stars_earned = stars
	screen.daily_key = daily
	return screen


func _ready() -> void:
	name = "ResultsScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	SafeArea.keep(_content)
	add_child(_content)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(860.0, 0.0)
	_content.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	var title: Label = Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.text = "RESULT_WON" if won else "RESULT_LOST"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title)
	var summary: Label = Label.new()
	summary.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	summary.text = tr("RESULT_SUMMARY").format(
		{"waves": waves, "count": WaveTable.COUNT, "score": score}
	)
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(summary)
	_star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_star_row.add_theme_constant_override("separation", 6)
	_star_row.custom_minimum_size = Vector2(0.0, 64.0)
	column.add_child(_star_row)
	var earned: Label = Label.new()
	earned.theme_type_variation = &"SmallBoldLabel"
	earned.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	earned.text = tr("RESULT_STARS").format(
		{"stars": stars_earned, "total": MetaProgress.stars(Save.data)}
	)
	earned.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	earned.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(earned)
	if not news.is_empty():
		var line: Label = Label.new()
		line.name = "News"
		line.theme_type_variation = &"AccentLabel"
		line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		line.text = news
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(line)
	if not daily_key.is_empty():
		_board = VBoxContainer.new()
		_board.add_theme_constant_override("separation", 4)
		column.add_child(_board)
		_board_line(tr("RESULT_DAILY").format({"date": daily_key}), true)
		Platform.backend.leaderboard_received.connect(_on_leaderboard)
		Platform.backend.fetch_top(GameConfig.daily_board(daily_key), 5)
	_again.name = "Again"
	_again.text = "RESULT_AGAIN"
	_again.theme_type_variation = &"PrimaryButton"
	_again.custom_minimum_size = Vector2(0.0, 110.0)
	_again.pressed.connect(again_pressed.emit)
	column.add_child(_again)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	column.add_child(row)
	if stats != null:
		_small_button(row, "Stats", "RESULT_STATS").pressed.connect(open_stats)
	_small_button(row, "Shelf", "MENU_SHELF").pressed.connect(_on_shelf)
	if not Platform.entitlements.is_full_game():
		_full_button = _small_button(row, "FullGame", "UPSELL_SHORT")
		_full_button.pressed.connect(open_upsell)
	_menu = _small_button(row, "ToMenu", "RESULT_MENU")
	_menu.pressed.connect(menu_pressed.emit)
	UiOverlay.focus(_again)
	Juice.fade_in(self, 0.25)
	_show_stars()


func again_button() -> Button:
	return _again


func menu_button() -> Button:
	return _menu


func open_stats() -> void:
	UiOverlay.open(_content, StatsScreen.create(stats), self)


func open_upsell() -> void:
	UiOverlay.open(_content, UpsellScreen.new(), self)


func _small_button(parent: Control, node_name: String, text: String) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size = Vector2(0.0, 96.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.clip_text = true
	parent.add_child(button)
	return button


func _show_stars() -> void:
	var shown: int = mini(stars_earned, 14)
	for index: int in shown:
		var star: HudIcon = HudIcon.create(HudIcon.Kind.STAR, 52.0)
		star.modulate.a = 0.0
		_star_row.add_child(star)
	for index: int in shown:
		await get_tree().create_timer(SHELF_DELAY, true, false, true).timeout
		if not is_inside_tree():
			return
		var star: HudIcon = _star_row.get_child(index)
		star.modulate.a = 1.0
		star.pivot_offset = star.size * 0.5
		Juice.pop(star, 0.2, 0.3)
		GameSfx.play(&"star", 0.0)


func _board_line(text: String, header: bool = false) -> void:
	var line: Label = Label.new()
	line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	line.theme_type_variation = &"SmallBoldLabel" if header else &"DimLabel"
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.text = text
	_board.add_child(line)


func _on_leaderboard(board: String, entries: Array[LeaderboardEntry], success: bool) -> void:
	if board != GameConfig.daily_board(daily_key) or _board == null or _board.get_child_count() > 1:
		return
	if not success or entries.is_empty():
		_board_line(tr("RESULT_NO_SCORES"))
		return
	for entry: LeaderboardEntry in entries:
		var mark: String = "  <" if entry.is_local_player else ""
		_board_line("%d.  %s  %d%s" % [entry.rank, entry.player_name, entry.score, mark])


func _on_shelf() -> void:
	UiOverlay.open(_content, ShelfScreen.new(), self)
