class_name GoalLines
extends VBoxContainer
## The two quiet goals under the big card of the menu (RoadGoals): this evening and this month.

const LETTERS: int = 26
const DOT: float = 26.0

var _evening: Label = Label.new()
var _month: Label = Label.new()


func _init() -> void:
	add_theme_constant_override("separation", 2)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line(HudIcon.Kind.LOCK, _evening)
	_line(HudIcon.Kind.STAR, _month)


## started: before the first run only the big card asks for attention.
func refresh(data: Dictionary, full_game: bool, started: bool) -> void:
	_evening.text = RoadGoals.evening(data, full_game, tr)
	_month.text = RoadGoals.month(data, full_game, tr)
	for label: Label in [_evening, _month]:
		(label.get_parent() as Control).visible = not label.text.is_empty()
	visible = started and full_game


func evening_text() -> String:
	return _evening.text


func month_text() -> String:
	return _month.text


func _line(icon: HudIcon.Kind, label: Label) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	row.add_child(HudIcon.create(icon, DOT))
	label.theme_type_variation = &"DimLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.add_theme_font_size_override("font_size", LETTERS)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(label)
