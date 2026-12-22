class_name MenuPage
extends Control
## Frame of a full screen page over the menu: dimmed room, panel with a title, a body for
## the page and a back button. Open it with UiOverlay.open, it closes itself.

signal closed

const MARGIN: int = 28

## Everything that is locked while a dialog is open over the page.
var content: MarginContainer = MarginContainer.new()
var body: VBoxContainer = VBoxContainer.new()
var back_button: Button = Button.new()

var _panel: PanelContainer = PanelContainer.new()
var _head: HBoxContainer = HBoxContainer.new()


## Call from _ready of the page, before anything is put into body.
func build(node_name: String, title_key: String, color: Color = BrickHeader.BLUE) -> void:
	name = node_name
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	SafeArea.keep(content)
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		content.add_theme_constant_override(side, MARGIN)
	add_child(content)
	_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content.add_child(_panel)
	var frame: StyleBoxFlat = _panel.get_theme_stylebox(&"panel").duplicate()
	frame.set_content_margin_all(32.0)
	_panel.add_theme_stylebox_override("panel", frame)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	_panel.add_child(column)
	column.add_child(_head)
	var title: Label = Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.text = title_key
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_head.add_child(title)
	BrickHeader.dress(_panel, title, color)
	body.add_theme_constant_override("separation", 14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	back_button.name = "Back"
	back_button.text = "COMMON_BACK"
	back_button.custom_minimum_size = Vector2(0.0, 92.0)
	back_button.pressed.connect(close)
	column.add_child(back_button)
	get_viewport().size_changed.connect(relayout)
	Juice.fade_in(self, 0.15)


func close() -> void:
	if is_queued_for_deletion():
		return
	UiOverlay.close(self)
	closed.emit()


## A number at the right of the title, for example "7/15".
func add_count(text: String) -> void:
	var count: Label = label(text, &"StatLabel", false)
	count.autowrap_mode = TextServer.AUTOWRAP_OFF
	count.add_theme_color_override("font_color", Color.WHITE)
	_head.add_child(count)


## Pages arrange their body for the orientation here.
func layout(_portrait: bool, _full: Vector2) -> void:
	pass


func relayout() -> void:
	var full: Vector2 = get_viewport_rect().size
	layout(full.y > full.x, full)


func set_page_width(width: float) -> void:
	_panel.custom_minimum_size.x = width


## Lets the panel use the whole height, for pages that scroll.
func fill_height() -> void:
	_panel.size_flags_vertical = Control.SIZE_FILL


func _unhandled_input(event: InputEvent) -> void:
	if content.focus_behavior_recursive == Control.FOCUS_BEHAVIOR_DISABLED:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		Audio.play_ui(&"ui_back")
		close()


static func label(text: String, style: StringName, translated: bool = true) -> Label:
	var line: Label = Label.new()
	line.theme_type_variation = style
	line.text = text
	if not translated:
		line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return line
