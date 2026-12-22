class_name StatsScreen
extends Control
## What every toy did in the run: damage as bars, bugs popped and, for the helpers, how
## often they slowed, held or hurried something. Opened from the results screen.

signal closed

## With more rows than this they move closer together.
const ROOMY_ROWS: int = 10
const ROW_WIDTH: float = 720.0
## More rows than this need two columns on a wide screen.
const ONE_COLUMN_ROWS: int = 4

var _stats: RunStats
var _content: MarginContainer = MarginContainer.new()
var _panel: PanelContainer = PanelContainer.new()
var _rows: GridContainer = GridContainer.new()
var _back: Button = Button.new()
var _icons: ToyIcons = ToyIcons.new()


static func create(run_stats: RunStats) -> StatsScreen:
	var screen: StatsScreen = StatsScreen.new()
	screen._stats = run_stats
	return screen


func _ready() -> void:
	name = "StatsScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_icons)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	SafeArea.keep(_content)
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		_content.add_theme_constant_override(side, 40)
	add_child(_content)
	_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_content.add_child(_panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	_panel.add_child(column)
	var title: Label = Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.text = "STATS_TITLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	BrickHeader.dress(_panel, title, BrickHeader.BLUE)
	var total: Label = Label.new()
	total.theme_type_variation = &"DimLabel"
	total.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	total.text = tr("STATS_TOTAL").format({"damage": _thousands(_stats.total_damage())})
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(total)
	_rows.add_theme_constant_override("h_separation", 12)
	var many: bool = _stats.by_toy().size() > ROOMY_ROWS
	_rows.add_theme_constant_override("v_separation", 4 if many else 8)
	column.add_child(_rows)
	var entries: Array[Dictionary] = _stats.by_toy()
	var best: float = 1.0
	for entry: Dictionary in entries:
		var damage: float = entry["damage"]
		best = maxf(best, damage)
	for entry: Dictionary in entries:
		_rows.add_child(_row(entry, best))
	if entries.is_empty():
		var none: Label = Label.new()
		none.text = "STATS_EMPTY"
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_rows.add_child(none)
	_back.name = "Back"
	_back.text = "COMMON_BACK"
	_back.theme_type_variation = &"PrimaryButton"
	_back.custom_minimum_size = Vector2(0.0, 92.0)
	_back.pressed.connect(close)
	column.add_child(_back)
	get_viewport().size_changed.connect(_layout)
	_layout()
	UiOverlay.focus(_back)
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


func row_count() -> int:
	return _rows.get_child_count()


func _layout() -> void:
	var full: Vector2 = get_viewport_rect().size
	var wide: bool = full.x > full.y and row_count() > ONE_COLUMN_ROWS
	_rows.columns = 2 if wide else 1
	_panel.custom_minimum_size = Vector2(1560.0 if wide else 980.0, 0.0)


func _row(entry: Dictionary, best: float) -> Control:
	var toy: int = entry["toy"]
	var damage: float = entry["damage"]
	var share: float = entry["share"]
	var bought: int = entry["bought"]
	var pops: int = entry["pops"]
	var helps: int = entry["helps"]
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = &"RowPanel"
	panel.custom_minimum_size = Vector2(ROW_WIDTH, 0.0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var line: HBoxContainer = HBoxContainer.new()
	line.add_theme_constant_override("separation", 14)
	panel.add_child(line)
	var picture: TextureRect = TextureRect.new()
	picture.texture = _icons.texture(toy)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(72.0, 72.0)
	line.add_child(picture)
	var middle: VBoxContainer = VBoxContainer.new()
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tight: bool = _stats.by_toy().size() > ROOMY_ROWS
	middle.add_theme_constant_override("separation", -4 if tight else 4)
	line.add_child(middle)
	var top: HBoxContainer = HBoxContainer.new()
	middle.add_child(top)
	var title: Label = _label(&"SmallBoldLabel", "%s  x%d" % [tr(ToyCatalog.name_key(toy)), bought])
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	top.add_child(
		_label(
			&"SmallBoldLabel", "%s  (%d%%)" % [_thousands(roundi(damage)), roundi(share * 100.0)]
		)
	)
	var bar: ProgressBar = ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.step = 0.001
	bar.value = damage / best
	bar.custom_minimum_size = Vector2(0.0, 12.0 if tight else 16.0)
	bar.add_theme_stylebox_override("background", _bar_box(Color(Palette.TEXT, 0.12)))
	bar.add_theme_stylebox_override("fill", _bar_box(_bar_color(toy)))
	middle.add_child(bar)
	var small: String = tr("STATS_POPS").format({"count": pops})
	if helps > 0:
		small += "   " + tr("STATS_HELPS").format({"count": _thousands(helps)})
	middle.add_child(_label(&"DimLabel", small))
	return panel


func _label(variation: StringName, text: String) -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = variation
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.text = text
	return label


## The paper planes are white: their bar needs a tone that shows on the panel.
static func _bar_color(toy: int) -> Color:
	return Color("8d95a6") if toy == ToyCatalog.Toy.PLANE else GameColors.TOYS[toy]


static func _bar_box(color: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(8)
	return box


static func _thousands(value: int) -> String:
	var digits: String = str(value)
	var result: String = ""
	for index: int in digits.length():
		if index > 0 and (digits.length() - index) % 3 == 0:
			result += " "
		result += digits[index]
	return result
