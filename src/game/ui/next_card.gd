class_name NextCard
extends Button
## The one big button of a screen: what the player does next, with the goal in a sentence.

var _title: Label = Label.new()
var _goal: Label = Label.new()


func _init() -> void:
	theme_type_variation = &"PrimaryButton"
	custom_minimum_size = Vector2(0.0, 172.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 0)
	add_child(column)
	_title.theme_type_variation = &"StatLabel"
	_title.add_theme_font_size_override("font_size", 50)
	_goal.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_goal.theme_type_variation = &"KeycapLabel"
	_goal.add_theme_font_size_override("font_size", 28)
	_goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_goal.add_theme_constant_override("line_spacing", -3)
	for label: Label in [_title, _goal]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color", Palette.ACCENT_TEXT)
		column.add_child(label)


## title is a translation key, goal a finished sentence ("" for none).
func show_step(title: String, goal: String) -> void:
	_title.text = title
	_goal.text = goal
	_goal.visible = not goal.is_empty()


func goal_text() -> String:
	return _goal.text
