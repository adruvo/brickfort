class_name ResultsScreen
extends Control
## End of a run: how far the player got, the stars earned, what the run opened and what to
## do next. Shows the leaderboard of a daily or weekly run and the best list of an endless
## one. Only draws what RunBook booked.

signal again_pressed
signal next_pressed(step: NextStep)
signal menu_pressed

const STAR_DELAY: float = 0.18
const EARNED_SHOWN: int = 5
## With the endless goal box above them fewer fit on a low screen.
const EARNED_SHOWN_ENDLESS: int = 3
const STARS_SHOWN: int = 14
## The head of the screen after a loss: dusk, no alarm.
const LOST_TONE: Color = Color("8a4a44")
const LIST_ROWS: int = 5
const ONLINE_ROWS: int = 3

var book: RunBook
## Pictures of toys and bugs, null for a screen without them.
var icons: ToyIcons
## Statistics of the run, null hides the button.
var stats: RunStats

var _room: int = 0
var _rung: int = 0
var _boss: int = 0
var _content: CenterContainer = CenterContainer.new()
var _again: Button = Button.new()
var _next: NextCard = NextCard.new()
var _step: NextStep
var _board: VBoxContainer = VBoxContainer.new()
var _board_head: String = ""
var _stars_label: Label
var _row: GridContainer
var _star_row: HBoxContainer = HBoxContainer.new()
var _full_button: Button
var _menu: Button
var _goal: EndlessGoal
## The puzzle box offered beside the big button, -1 for none.
var _box: int = -1


static func create(run_book: RunBook, sim: TdSim) -> ResultsScreen:
	var screen: ResultsScreen = ResultsScreen.new()
	screen.book = run_book
	screen.stats = sim.combat.stats
	screen._room = sim.room
	screen._rung = sim.rung
	screen._boss = WaveTable.boss_of(sim.room)
	if run_book.endless:
		screen._goal = EndlessGoal.of(Save.data, sim, run_book.new_best)
	return screen


## Points at the toy shelf only while something is left on it.
static func stars_key() -> String:
	for id: String in MetaCatalog.ids():
		var buyable: bool = (
			Platform.entitlements.is_full_game() or not MetaCatalog.needs_full_game(id)
		)
		if buyable and not MetaProgress.is_unlocked(Save.data, id):
			return "RESULT_STARS"
	return "RESULT_STARS_ONLY"


func _ready() -> void:
	name = "ResultsScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	# The room stays in sight: the paper scraps after a win, the night after a loss.
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.34)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	SafeArea.keep(_content)
	add_child(_content)
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Panel"
	# Low and wide in landscape, narrow and tall in portrait.
	var wide: bool = not ScreenFit.is_portrait(get_viewport_rect().size)
	var landscape_width: float = 1480.0
	panel.custom_minimum_size = Vector2(landscape_width if wide else 860.0, 0.0)
	_content.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	var values: Dictionary[String, int] = {
		"waves": book.waves, "count": WaveTable.COUNT, "score": book.score
	}
	var title: String = tr("RESULT_WON" if book.won else "RESULT_LOST")
	var summary: String = tr("RESULT_SUMMARY").format(values)
	var tone: Color = PageHead.GREEN if book.won else LOST_TONE
	if book.endless:
		title = tr("RESULT_ENDLESS_TITLE").format(values)
		summary = tr("RESULT_ENDLESS_SUMMARY").format(values)
		tone = PageHead.ORANGE
	elif book.night >= 0:
		var night: Dictionary[String, int] = {
			"night": book.night,
			"rooms": book.rooms,
			"all": NightCatalog.rooms_of(book.night),
			"waves": book.waves,
		}
		var which: String = "SHORT" if book.night == NightCatalog.SHORT_NIGHT else "NIGHT"
		title = tr("RESULT_%s_%s" % [which, "WON" if book.won else "LOST"]).format(night)
		summary = tr("RESULT_NIGHT_SUMMARY").format(night)
	PageHead.dress(panel, _line(column, title, &"HeaderLabel"), tone)
	var middle: VBoxContainer = VBoxContainer.new()
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override("separation", 8)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.size_flags_stretch_ratio = 3.2
	_line(middle, summary, &"")
	_star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_star_row.add_theme_constant_override("separation", 6)
	_star_row.custom_minimum_size = Vector2(0.0, 64.0)
	middle.add_child(_star_row)
	_stars_label = _line(middle, _stars_line(), &"SmallBoldLabel")
	_build_heroes(column, middle, wide)
	if _goal != null:
		column.add_child(_goal_box())
	if book.review != null:
		column.add_child(_review_box())
	var news: HFlowContainer = HFlowContainer.new()
	news.alignment = FlowContainer.ALIGNMENT_CENTER
	news.add_theme_constant_override("h_separation", 12)
	news.add_theme_constant_override("v_separation", 8)
	news.visible = not book.news.is_empty()
	column.add_child(news)
	for opened: Dictionary in book.news:
		var opened_key: String = opened["key"]
		var opened_values: Dictionary = SimJson.dict_of(opened["values"]).duplicate()
		for named: String in ["room", "thing"]:
			if opened_values.has(named):
				opened_values[named] = tr(str(opened_values[named]))
		var note: PanelContainer = PanelContainer.new()
		note.theme_type_variation = &"RowPanel"
		news.add_child(note)
		var words: Label = _line(note, tr(opened_key).format(opened_values), &"SmallBoldLabel")
		words.name = "News"
		words.autowrap_mode = TextServer.AUTOWRAP_OFF
		words.add_theme_color_override("font_color", Palette.ACCENT)
	# Even columns: a good run earns many at once, and the screen is low in landscape.
	var cap: int = EARNED_SHOWN if _goal == null else EARNED_SHOWN_ENDLESS
	var shown: PackedStringArray = book.achievements.slice(0, cap)
	var earned: GridContainer = GridContainer.new()
	earned.name = "Earned"
	earned.columns = clampi(shown.size(), 1, 3) if wide else 1
	earned.add_theme_constant_override("h_separation", 40)
	earned.add_theme_constant_override("v_separation", 6)
	var holder: CenterContainer = CenterContainer.new()
	holder.visible = not book.achievements.is_empty()
	holder.add_child(earned)
	for id: String in shown:
		var line: HBoxContainer = AchievementsScreen.earned_row(id)
		line.alignment = BoxContainer.ALIGNMENT_BEGIN
		earned.add_child(line)
	var more: int = book.achievements.size() - cap
	if more > 0:
		var rest: Label = _line(earned, "+%d" % more, &"AccentLabel")
		rest.name = "MoreEarned"
		rest.autowrap_mode = TextServer.AUTOWRAP_OFF
	column.add_child(holder)
	_build_board(column)
	_build_next(column, wide)
	var row: GridContainer = GridContainer.new()
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 12)
	column.add_child(row)
	if _again.get_parent() == null:
		row.add_child(_again)
		_again.custom_minimum_size.y = 96.0
		_again.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if stats != null:
		_small_button(row, "Stats", "RESULT_STATS").pressed.connect(open_stats)
	_small_button(row, "Shelf", "RESULT_SHELF").pressed.connect(_on_shelf)
	_box = Road.fitting_box(Save.data, Platform.entitlements.is_full_game())
	if _box >= 0:
		var box: Button = _small_button(row, "Box", "MENU_PUZZLE")
		box.pressed.connect(func() -> void: next_pressed.emit(NextStep.box(_box)))
		box.visible = _step.puzzle < 0
	if not Platform.entitlements.is_full_game():
		_full_button = _small_button(row, "FullGame", "UPSELL_SHORT")
		_full_button.pressed.connect(open_upsell)
		_full_button.visible = _step.kind != NextStep.Kind.FULL_GAME
	_menu = _small_button(row, "ToMenu", "RESULT_MENU")
	_menu.pressed.connect(menu_pressed.emit)
	_row = row
	_fit_row()
	UiOverlay.focus(_again if not _next.visible else _next)
	Juice.fade_in(self, 0.25)
	_show_stars()


## The bug and the toy of the run: beside the stars on a wide screen, under them on a tall one.
func _build_heroes(column: Control, middle: Control, wide: bool) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Heroes"
	row.add_theme_constant_override("separation", 14)
	if not wide:
		column.add_child(middle)
	column.add_child(row)
	var bug: ResultsHero = _bug_card()
	var toy: ResultsHero = _toy_card()
	if bug != null:
		row.add_child(bug)
	if wide:
		row.add_child(middle)
	if toy != null:
		row.add_child(toy)
	row.visible = row.get_child_count() > 0


## Won: the boss that did not get through. Lost: the bug that cost the most lives.
func _bug_card() -> ResultsHero:
	var kind: int = _boss
	var text: String = tr("RESULT_HERO_POPPED")
	var tone: Color = PageHead.GREEN
	if not book.won:
		if book.review == null or book.review.leaks.is_empty():
			return null
		kind = book.review.leaks[0].x
		text = tr("RESULT_HERO_IN").format({"count": book.review.leaks[0].y})
		tone = Palette.ACCENT
	var picture: Texture2D = icons.bug_texture(kind) if icons != null else null
	var head: String = tr("BUG_%s" % EnemyCatalog.IDS[kind].to_upper())
	return ResultsHero.create(picture, head, text, tone, book.won)


func _toy_card() -> ResultsHero:
	var best: Array[Dictionary] = []
	if stats != null:
		best = stats.by_toy()
	if best.is_empty():
		return null
	var toy: int = best[0]["toy"]
	var picture: Texture2D = icons.texture(toy) if icons != null else null
	var text: String = tr("RESULT_HERO_TOY")
	return ResultsHero.create(picture, tr(ToyCatalog.name_key(toy)), text, PageHead.BLUE)


func _fit_row() -> void:
	var shown: int = 0
	for button: Control in _row.get_children():
		shown += 1 if button.visible else 0
	var wide: bool = not ScreenFit.is_portrait(get_viewport_rect().size)
	_row.columns = 2 if shown == 4 and not wide else shown


func again_button() -> Button:
	return _again


func next_button() -> NextCard:
	return _next


func menu_button() -> Button:
	return _menu


func open_stats() -> void:
	UiOverlay.open(_content, StatsScreen.create(stats), self)


## The toy this run brought. Closed without a choice it waits as the next step.
func open_gift() -> void:
	var page: ToyGiftPage = ToyGiftPage.create(icons)
	page.closed.connect(_on_gift_closed)
	UiOverlay.open(_content, page, self)


func open_upsell() -> void:
	UiOverlay.open(_content, UpsellScreen.new(), self)


## The stars of the run and how far the next thing on the shelf is.
func _stars_line() -> String:
	var total: int = MetaProgress.stars(Save.data)
	var line: String = tr(stars_key()).format({"stars": book.stars, "total": total})
	var wish: String = MetaProgress.next_unlock(Save.data, Platform.entitlements.is_full_game())
	if wish.is_empty() or MetaCatalog.cost(wish) <= total:
		return line
	var missing: int = MetaCatalog.cost(wish) - total
	var item: String = tr(MetaCatalog.name_key(wish))
	line = tr("RESULT_STARS_ONLY").format({"stars": book.stars, "total": total})
	return line + " " + tr("RESULT_STARS_WISH").format({"missing": missing, "item": item})


## Why the run was lost, what to try, and the gifts for the next one.
func _review_box() -> Control:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Review"
	panel.theme_type_variation = &"RowPanel"
	var lines: VBoxContainer = VBoxContainer.new()
	lines.add_theme_constant_override("separation", 4)
	panel.add_child(lines)
	var leaks: String = book.review.leak_line(tr)
	if not leaks.is_empty():
		_line(lines, leaks, &"DimLabel")
	_line(lines, book.review.advice(tr), &"SmallBoldLabel").name = "Advice"
	if book.gifts > 0:
		var gifts: String = HelpParcel.line(book.gifts, tr)
		_line(lines, tr("PARCEL_NEXT").format({"gifts": gifts}), &"AccentLabel").name = "Parcel"
	return panel


## What to aim for after an endless run: the wave to beat, the next achievement, a toy and
## a sticker to try.
func _goal_box() -> Control:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Goal"
	panel.theme_type_variation = &"RowPanel"
	var lines: VBoxContainer = VBoxContainer.new()
	lines.add_theme_constant_override("separation", 4)
	panel.add_child(lines)
	var best_key: String = "RESULT_ENDLESS_NEW_BEST" if _goal.new_best else "RESULT_ENDLESS_BEAT"
	_line(lines, tr(best_key).format({"wave": _goal.best_wave}), &"SmallBoldLabel").name = "Best"
	if not _goal.achievement.is_empty():
		var reach: Dictionary = {
			"name": tr(AchievementCatalog.name_key(_goal.achievement)),
			"progress": _goal.progress,
			"goal": _goal.goal,
		}
		_line(lines, tr("RESULT_ENDLESS_NEXT").format(reach), &"AccentLabel").name = "Next"
	var tip: String = ""
	if _goal.toy >= 0 and _goal.sticker >= 0:
		tip = (
			tr("RESULT_ENDLESS_TRY_BOTH")
			. format(
				{
					"toy": tr(ToyCatalog.name_key(_goal.toy)),
					"sticker": tr(StickerCatalog.name_key(_goal.sticker)),
				}
			)
		)
	elif _goal.toy >= 0:
		tip = tr("RESULT_ENDLESS_TRY_TOY").format({"toy": tr(ToyCatalog.name_key(_goal.toy))})
	if not tip.is_empty():
		_line(lines, tip, &"DimLabel").name = "Try"
	return panel


func _line(column: Control, text: String, style: StringName) -> Label:
	var line: Label = MenuPage.label(text, style, false)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(line)
	return line


## The next goal as the big button. When it is this run again, or the run was lost, "Play again"
## stays the only big one.
func _build_next(column: Control, wide: bool) -> void:
	_step = _find_step()
	var goal: String = _step.sentence(tr)
	var same_run: bool = (
		not book.endless
		and book.night < 0
		and book.board.is_empty()
		and _step.is_run_in(_room, _rung)
	)
	_again.name = "Again"
	_again.text = "RESULT_AGAIN"
	_again.pressed.connect(again_pressed.emit)
	_next.name = "Next"
	var rematch: bool = _is_rematch()
	if same_run or rematch:
		if same_run:
			_line(column, goal, &"SmallBoldLabel")
		_next.visible = false
		_again.theme_type_variation = &"PrimaryButton"
		_again.custom_minimum_size = Vector2(0.0, 110.0)
	else:
		_next.custom_minimum_size.y = 148.0
		_next.show_step(_step.button_key(), goal)
		_next.pressed.connect(_on_next)
		_again.custom_minimum_size = Vector2(0.0, 92.0)
	column.add_child(_next)
	# In landscape "Play again" joins the row of small buttons when it is not the big one.
	if not wide or same_run or rematch:
		column.add_child(_again)


## Who lost a room wants to try it again. A goal somewhere else waits in the menu; only a new thing
## goes before the next try, and after two evenings in this room something else does.
func _is_rematch() -> bool:
	if book.won or book.endless or not book.board.is_empty() or book.night >= 0:
		return false
	if Road.is_tired_of(Save.data, _room):
		return false
	var first: Array[NextStep.Kind] = [NextStep.Kind.FULL_GAME, NextStep.Kind.GIFT]
	return not first.has(_step.kind)


func _find_step() -> NextStep:
	return NextStep.of(Save.data, Platform.entitlements.is_full_game())


func _on_next() -> void:
	match _step.kind:
		NextStep.Kind.GIFT:
			open_gift()
		NextStep.Kind.FULL_GAME:
			open_upsell()
		_:
			next_pressed.emit(_step)


func _build_board(column: Control) -> void:
	column.add_child(_board)
	_board.visible = not book.board.is_empty()
	if not _board.visible:
		return
	_board.add_theme_constant_override("separation", 2)
	if book.endless:
		_board_line(tr("RESULT_ENDLESS_LIST"), true)
		_list_endless()
		if not Platform.backend.has_online_boards():
			return
		_board_head = tr("RESULT_WORLD")
	elif not book.daily_key.is_empty():
		_board_head = tr("RESULT_DAILY").format({"date": book.daily_key})
	else:
		_board_head = tr("RESULT_WEEKLY").format({"week": book.week})
	Platform.backend.leaderboard_received.connect(_on_leaderboard)
	Platform.backend.fetch_top(book.board, ONLINE_ROWS if book.endless else LIST_ROWS)


func _list_endless() -> void:
	var place: int = 0
	for row: Dictionary in MetaProgress.endless_list(Save.data, _room).slice(0, LIST_ROWS):
		place += 1
		var values: Dictionary = row.duplicate()
		values["place"] = place
		var text: String = tr("RESULT_ENDLESS_ROW").format(values)
		_board_line(text + ("  <" if place == book.place else ""))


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
	var shown: int = mini(book.stars, STARS_SHOWN)
	for index: int in shown:
		var star: HudIcon = HudIcon.create(HudIcon.Kind.STAR, 52.0)
		star.modulate.a = 0.0
		_star_row.add_child(star)
	# More stars than fit the row: the rest as a number, so the row matches the line below.
	if book.stars > shown:
		var rest: Label = Label.new()
		rest.name = "MoreStars"
		rest.theme_type_variation = &"StatLabel"
		rest.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		rest.text = "+%d" % (book.stars - shown)
		rest.add_theme_color_override("font_color", Palette.TEXT)
		rest.modulate.a = 0.0
		_star_row.add_child(rest)
	for index: int in shown:
		await get_tree().create_timer(STAR_DELAY, true, false, true).timeout
		if not is_inside_tree():
			return
		var star: HudIcon = _star_row.get_child(index)
		star.modulate.a = 1.0
		star.pivot_offset = star.size * 0.5
		Juice.pop(star, 0.2, 0.3)
		GameSfx.play(&"star", 0.0)
	var more: Label = _star_row.get_node_or_null(^"MoreStars") as Label
	if more != null:
		more.modulate.a = 1.0
		more.pivot_offset = more.size * 0.5
		Juice.pop(more, 0.2, 0.3)


func _board_line(text: String, header: bool = false) -> void:
	var line: Label = Label.new()
	line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	line.theme_type_variation = &"SmallBoldLabel" if header else &"DimLabel"
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.text = text
	_board.add_child(line)


func _on_leaderboard(board: String, entries: Array[LeaderboardEntry], success: bool) -> void:
	if board != book.board or _board_head.is_empty():
		return
	_board_line(_board_head, true)
	_board_head = ""
	if not success or entries.is_empty():
		_board_line(tr("RESULT_NO_SCORES"))
		return
	for entry: LeaderboardEntry in entries:
		var mark: String = "  <" if entry.is_local_player else ""
		_board_line("%d.  %s  %d%s" % [entry.rank, entry.player_name, entry.score, mark])


func _on_shelf() -> void:
	var shelf: ShelfScreen = ShelfScreen.new()
	shelf.closed.connect(_on_shelf_closed)
	UiOverlay.open(_content, shelf, self)


## After the toy of a free win comes the word about the full game, never before it.
func _on_gift_closed() -> void:
	_on_shelf_closed()
	if book.won and not Platform.entitlements.is_full_game():
		open_upsell()


## The stars and the next goal after a visit to the shelf.
func _on_shelf_closed() -> void:
	_stars_label.text = _stars_line()
	if not _next.visible:
		return
	_step = _find_step()
	_next.show_step(_step.button_key(), _step.sentence(tr))
	# The big button may now offer this very run.
	_again.visible = not _step.is_run_in(_room, _rung)
	_fit_row()
