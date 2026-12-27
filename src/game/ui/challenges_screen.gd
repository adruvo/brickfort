class_name ChallengesScreen
extends MenuPage
## The two runs everybody plays with the same bricks, the one of the day and the one of the week
## with its changed rules, and the long night for whoever won all rooms.

signal chosen(mode: RunRequest.Mode)

var daily_button: Button = Button.new()
var weekly_button: Button = Button.new()
var night_button: Button = Button.new()

var _cards: BoxContainer = BoxContainer.new()
var _panels: Array[Control] = []


func _ready() -> void:
	build("ChallengesScreen", "CHALLENGES_TITLE", PageHead.RED)
	body.add_child(
		label(
			"CHALLENGES_HINT" if Platform.entitlements.is_full_game() else "CHALLENGES_HINT_FREE",
			&"DimLabel"
		)
	)
	_cards.add_theme_constant_override("separation", 16)
	body.add_child(_cards)
	var now: int = int(Time.get_unix_time_from_system())
	_add_daily(now)
	_add_weekly(now)
	_add_night()
	relayout()
	UiOverlay.focus(daily_button)


func layout(portrait: bool, full: Vector2) -> void:
	_cards.vertical = portrait
	for panel: Control in _panels:
		panel.custom_minimum_size.x = full.x - 130.0 if portrait else (full.x - 170.0) / 3.0


func _add_daily(now: int) -> void:
	var key: String = RunStart.date_key(now)
	var full_game: bool = Platform.entitlements.is_full_game()
	var room: int = RunStart.daily_room(now, full_game)
	var rules: DailyRules = DailyRules.for_date(key, full_game)
	var column: VBoxContainer = _card(
		MenuIcon.Kind.CALENDAR, "CHALLENGE_DAILY", key, room, PageHead.TEAL
	)
	var details: VBoxContainer = VBoxContainer.new()
	details.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 8)
	column.add_child(details)
	details.add_child(label("CHALLENGE_DAILY_TEXT", &"DimLabel"))
	for twist: int in rules.twists():
		details.add_child(_twist_row(twist))
	if not rules.toys.is_empty():
		var names: PackedStringArray = PackedStringArray()
		for toy: int in rules.toys:
			names.append(tr(ToyCatalog.name_key(toy)))
		var toys: String = tr("CHALLENGE_DAILY_TOYS").format({"toys": ", ".join(names)})
		details.add_child(label(toys, &"SmallBoldLabel", false))
	_finish_card(
		column, daily_button, "Daily", _score_line(MetaProgress.daily_best(Save.data, key))
	)
	daily_button.pressed.connect(chosen.emit.bind(RunRequest.Mode.DAILY))


func _add_weekly(now: int) -> void:
	var week: String = MetaProgress.week_key(now)
	var room: int = RunStart.weekly_room(week)
	var column: VBoxContainer = _card(
		MenuIcon.Kind.WEEK, "CHALLENGE_WEEKLY", week, room, PageHead.PURPLE
	)
	var rules: VBoxContainer = VBoxContainer.new()
	rules.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rules.add_theme_constant_override("separation", 8)
	column.add_child(rules)
	for twist: int in TwistCatalog.for_week(week):
		rules.add_child(_twist_row(twist))
	_finish_card(
		column, weekly_button, "Weekly", _score_line(MetaProgress.weekly_best(Save.data, week))
	)
	if Platform.entitlements.is_full_game():
		weekly_button.pressed.connect(chosen.emit.bind(RunRequest.Mode.WEEKLY))
	else:
		weekly_button.text = "SHELF_FULL_GAME"
		weekly_button.pressed.connect(_on_upsell)


## Shown to everybody: who still fights for the first rooms sees what waits behind them. The short
## night stands here until the long one opens.
func _add_night() -> void:
	var data: Dictionary = Save.data
	var full_game: bool = Platform.entitlements.is_full_game()
	var long: bool = NightCatalog.is_open(data, full_game)
	var short: bool = Road.short_night_open(data, full_game) and not long
	var night: int = NightCatalog.SHORT_NIGHT if short else NightCatalog.next(data)
	var values: Dictionary[String, int] = {
		"most": NightCatalog.pack_of(night),
		"night": night,
		"rooms": NightCatalog.rooms_of(night),
		"waves": NightCatalog.WAVES,
	}
	var column: VBoxContainer = _panel_of(
		MenuIcon.Kind.NIGHT,
		"NIGHT_SHORT" if short else "NIGHT_TITLE",
		tr("NIGHT_LINE").format(values),
		PageHead.BLUE
	)
	var rules: VBoxContainer = VBoxContainer.new()
	rules.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rules.add_theme_constant_override("separation", 8)
	column.add_child(rules)
	var text: String = tr("NIGHT_SHORT_TEXT" if short else "NIGHT_TEXT")
	rules.add_child(label(text.format(values), &"DimLabel", false))
	var held: int = MetaProgress.record(
		data, NightCatalog.SHORT_RECORD if short else NightCatalog.RECORD
	)
	values["all"] = values["rooms"]
	values["rooms"] = held if short else NightCatalog.rooms_in_next(data)
	var best: String = tr("NIGHT_SHORT_BEST" if short else "NIGHT_BEST").format(values)
	_finish_card(column, night_button, "Night", best if held > 0 else "")
	var mode: RunRequest.Mode = RunRequest.Mode.SHORT_NIGHT if short else RunRequest.Mode.NIGHT
	night_button.pressed.connect(chosen.emit.bind(mode) if full_game else _on_upsell)
	if not full_game:
		night_button.text = "SHELF_FULL_GAME"
	elif not long and not short:
		night_button.text = "NIGHT_LOCKED"
		night_button.disabled = true


func _card(
	icon: MenuIcon.Kind, title: String, when: String, room: int, color: Color
) -> VBoxContainer:
	return _panel_of(icon, title, "%s - %s" % [when, tr(RoomCatalog.name_key(room))], color)


func _panel_of(icon: MenuIcon.Kind, title: String, line: String, color: Color) -> VBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = &"RowPanel"
	_cards.add_child(panel)
	_panels.append(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 20)
	var band: PanelContainer = PanelContainer.new()
	var paint: StyleBoxFlat = StyleBoxFlat.new()
	paint.bg_color = PageHead.BAR
	paint.border_color = color
	paint.border_width_bottom = 2
	paint.set_content_margin_all(12.0)
	band.add_theme_stylebox_override("panel", paint)
	column.add_child(band)
	band.add_child(head)
	head.add_child(MenuIcon.create(icon, 84.0))
	var texts: VBoxContainer = VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", -2)
	head.add_child(texts)
	for words: Label in [label(title, &"StatLabel"), label(line, &"DimLabel", false)]:
		words.add_theme_color_override("font_color", TrayLook.CREAM)
		texts.add_child(words)
	return column


func _score_line(best: int) -> String:
	return tr("CHALLENGE_BEST").format({"score": best}) if best > 0 else ""


func _finish_card(column: VBoxContainer, button: Button, node_name: String, best: String) -> void:
	var line: String = tr("CHALLENGE_NEW") if best.is_empty() else best
	column.add_child(label(line, &"SmallBoldLabel", false))
	button.name = node_name
	button.text = "ROOMS_START"
	button.theme_type_variation = &"PrimaryButton"
	button.custom_minimum_size = Vector2(0.0, 100.0)
	column.add_child(button)


func _twist_row(twist: int) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Twist%d" % twist
	var arrow: Control = Control.new()
	arrow.custom_minimum_size = Vector2(44.0, 44.0)
	arrow.draw.connect(_draw_arrow.bind(arrow, TwistCatalog.helps(twist)))
	row.add_child(arrow)
	var texts: VBoxContainer = VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", -2)
	row.add_child(texts)
	texts.add_child(label(TwistCatalog.name_key(twist), &"SmallBoldLabel"))
	texts.add_child(label(TwistCatalog.text_key(twist), &"DimLabel"))
	return row


## Up for a rule that helps, down for one that hurts: not color alone.
func _draw_arrow(arrow: Control, helps: bool) -> void:
	var color: Color = Palette.positive() if helps else Palette.negative()
	var middle: Vector2 = Vector2(22.0, 22.0)
	var way: float = -1.0 if helps else 1.0
	arrow.draw_circle(middle, 21.0, color, true, -1.0, true)
	var points: PackedVector2Array = [
		middle + Vector2(-11.0, -5.0 * way),
		middle + Vector2(11.0, -5.0 * way),
		middle + Vector2(0.0, 11.0 * way)
	]
	arrow.draw_colored_polygon(points, Palette.LIGHT)


func _on_upsell() -> void:
	UiOverlay.open(content, UpsellScreen.new(), self)
