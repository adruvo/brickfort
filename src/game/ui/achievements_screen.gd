class_name AchievementsScreen
extends MenuPage
## All achievements with the progress of this profile. Works without a platform.

const BAR_HEIGHT: float = 14.0
const SCROLL_STEP: int = 120

var _scroll: ScrollContainer = ScrollContainer.new()


func _ready() -> void:
	build("AchievementsScreen", "ACH_TITLE", PageHead.ORANGE)
	fill_height()
	add_count("%d/%d" % [AchievementBook.count(Save.data), AchievementCatalog.ITEMS.size()])
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(_scroll)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 10)
	_scroll.add_child(rows)
	for id: String in AchievementCatalog.ids():
		rows.add_child(_row(id))
	relayout()
	UiOverlay.focus(back_button)


func layout(portrait: bool, full: Vector2) -> void:
	set_page_width(full.x - 80.0 if portrait else 1180.0)


## The rows have nothing to press, so up and down scroll the list.
func _input(event: InputEvent) -> void:
	var step: int = 0
	if event.is_action_pressed(&"ui_down", true):
		step = 1
	elif event.is_action_pressed(&"ui_up", true):
		step = -1
	if step != 0:
		get_viewport().set_input_as_handled()
		_scroll.scroll_vertical += step * SCROLL_STEP


## The line a result screen shows for an achievement that was just earned: its name and
## what it was for.
static func earned_row(id: String) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Earned_%s" % id
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	row.add_child(MenuIcon.create(MenuIcon.Kind.TROPHY, 48.0))
	var title: Label = Label.new()
	title.theme_type_variation = &"AccentLabel"
	title.text = AchievementCatalog.name_key(id)
	var texts: VBoxContainer = VBoxContainer.new()
	texts.add_theme_constant_override("separation", -4)
	texts.add_child(title)
	var why: Label = Label.new()
	why.name = "Why"
	why.theme_type_variation = &"DimLabel"
	why.text = AchievementCatalog.text_key(id)
	texts.add_child(why)
	row.add_child(texts)
	return row


func _row(id: String) -> Control:
	var earned: bool = AchievementBook.has(Save.data, id)
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Ach_%s" % id
	panel.theme_type_variation = &"RowPanel"
	var line: HBoxContainer = HBoxContainer.new()
	line.add_theme_constant_override("separation", 20)
	panel.add_child(line)
	var cup: MenuIcon = MenuIcon.create(MenuIcon.Kind.TROPHY, 70.0)
	cup.modulate = Color.WHITE if earned else Color(0.3, 0.31, 0.35, 0.6)
	line.add_child(cup)
	if earned:
		# Earned rows have a golden frame and a tick: not the tint of the cup alone.
		var base: StyleBox = panel.get_theme_stylebox(&"panel", &"RowPanel")
		var frame: StyleBoxFlat = base.duplicate() as StyleBoxFlat
		if frame != null:
			frame.border_color = Palette.STAR
			frame.set_border_width_all(1)
			panel.add_theme_stylebox_override(&"panel", frame)
		var tick: Control = Control.new()
		tick.name = "Tick"
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		tick.offset_left = -26.0
		tick.offset_top = -26.0
		tick.offset_right = 4.0
		tick.offset_bottom = 4.0
		tick.draw.connect(_draw_tick.bind(tick))
		cup.add_child(tick)
	var texts: VBoxContainer = VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 2)
	line.add_child(texts)
	texts.add_child(label(AchievementCatalog.name_key(id), &"SmallBoldLabel"))
	texts.add_child(label(AchievementCatalog.text_key(id), &"DimLabel"))
	var goal: int = AchievementCatalog.goal(id)
	if goal > 1 and not earned:
		var have: int = AchievementCatalog.progress(Save.data, id)
		var bar: Control = Control.new()
		bar.custom_minimum_size = Vector2(0.0, BAR_HEIGHT)
		bar.draw.connect(_draw_bar.bind(bar, float(have) / float(goal)))
		texts.add_child(bar)
		var count: Label = label("%d/%d" % [have, goal], &"SmallBoldLabel", false)
		count.autowrap_mode = TextServer.AUTOWRAP_OFF
		line.add_child(count)
	return panel


func _draw_tick(tick: Control) -> void:
	var middle: Vector2 = tick.size * 0.5
	var radius: float = minf(tick.size.x, tick.size.y) * 0.5
	tick.draw_circle(middle, radius, Palette.BACKGROUND_DEEP, true, -1.0, true)
	tick.draw_circle(middle, radius - 2.5, Palette.positive().darkened(0.45), true, -1.0, true)
	var points: PackedVector2Array = [
		middle + Vector2(-0.45, 0.0) * radius,
		middle + Vector2(-0.12, 0.35) * radius,
		middle + Vector2(0.45, -0.32) * radius
	]
	tick.draw_polyline(points, Palette.LIGHT, 3.0, true)


func _draw_bar(bar: Control, share: float) -> void:
	var back: StyleBoxFlat = StyleBoxFlat.new()
	back.set_corner_radius_all(1)
	back.bg_color = Color(Palette.TEXT, 0.14)
	bar.draw_style_box(back, Rect2(Vector2.ZERO, bar.size))
	if share <= 0.0:
		return
	back.bg_color = Palette.STAR
	var wide: float = maxf(bar.size.x * share, BAR_HEIGHT)
	bar.draw_style_box(back, Rect2(0.0, 0.0, wide, bar.size.y))
