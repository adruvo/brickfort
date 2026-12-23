class_name CreditsScreen
extends MenuPage
## Who made the game and what it is built with, with the licenses that ask to be shown:
## the Godot Engine and its parts, the Overpass font and, on Steam, GodotSteam. The words roll
## slowly beside the house at night; whoever scrolls takes over.

const SCROLL_STEP: int = 120
const COLUMN: float = 860.0
## Pixels per second, after a moment to read the head.
const ROLL: float = 34.0
const ROLL_AFTER: float = 3.0
## Name, author line and license of what ships with the game, not translated.
const PARTS: Array[PackedStringArray] = [
	["Godot Engine", "Juan Linietsky, Ariel Manzur and contributors", "MIT"],
	["Overpass", "The Overpass Project Authors", "SIL Open Font License 1.1"],
	["GodotSteam", "GP Garcia, Chris Ridenour and contributors", "MIT"],
]

var _scroll: ScrollContainer = ScrollContainer.new()
var _house: HouseView = HouseView.new()
var _viewport: SubViewport = SubViewport.new()
var _time: float = 0.0
var _rolled: float = 0.0
var _rolls: bool = not Juice.reduced_motion


func _ready() -> void:
	build("CreditsScreen", "CREDITS_TITLE", PageHead.PURPLE)
	fill_height()
	_show_house()
	var glass: StyleBoxFlat = _panel.get_theme_stylebox(&"panel").duplicate()
	glass.bg_color = Color(glass.bg_color, 0.84)
	_panel.add_theme_stylebox_override("panel", glass)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(_scroll)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.name = "Rows"
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 10)
	_scroll.add_child(rows)
	rows.add_child(PageHead.section("CREDITS_MADE_BY", PageHead.PURPLE))
	rows.add_child(label("CREDITS_MADE_TEXT", &"DimLabel"))
	rows.add_child(PageHead.section("CREDITS_ART", PageHead.ORANGE))
	rows.add_child(label("CREDITS_ART_TEXT", &"DimLabel"))
	rows.add_child(PageHead.section("CREDITS_BUILT_WITH", PageHead.BLUE))
	for part: PackedStringArray in PARTS:
		rows.add_child(_part(part))
	rows.add_child(PageHead.section("CREDITS_THANKS", PageHead.RED))
	rows.add_child(PageHead.section("CREDITS_LICENSES", PageHead.GREEN))
	rows.add_child(label(paragraphs(Engine.get_license_text()), &"DimLabel", false))
	rows.add_child(label(_engine_parts(), &"DimLabel", false))
	relayout()
	UiOverlay.focus(back_button)


func layout(portrait: bool, full: Vector2) -> void:
	set_page_width(full.x - 80.0 if portrait else COLUMN)
	_panel.size_flags_horizontal = Control.SIZE_FILL if portrait else Control.SIZE_SHRINK_END
	_house.fit(full.x / full.y)
	# The house stands in what the column leaves free.
	_house.camera.h_offset = 0.0 if portrait else 4.2


func _process(delta: float) -> void:
	_house.update(delta)
	_time += delta
	if not _rolls or _time < ROLL_AFTER:
		return
	_rolled += delta * ROLL
	_scroll.scroll_vertical = int(_rolled)


## Behind the words, in place of the dimmed menu.
func _show_house() -> void:
	var holder: SubViewportContainer = SubViewportContainer.new()
	holder.stretch = true
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	move_child(holder, content.get_index())
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	holder.add_child(_viewport)
	_viewport.add_child(_house)


## Nothing to press in the list, so up and down scroll it.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenDrag:
		_rolls = false
	var step: int = 0
	if event.is_action_pressed(&"ui_down", true):
		step = 1
	elif event.is_action_pressed(&"ui_up", true):
		step = -1
	if step != 0:
		get_viewport().set_input_as_handled()
		_rolls = false
		_scroll.scroll_vertical += step * SCROLL_STEP


func _part(part: PackedStringArray) -> Control:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = &"RowPanel"
	var texts: VBoxContainer = VBoxContainer.new()
	texts.add_theme_constant_override("separation", 2)
	panel.add_child(texts)
	texts.add_child(label(part[0], &"SmallBoldLabel", false))
	texts.add_child(label("%s - %s" % [part[1], part[2]], &"DimLabel", false))
	return panel


## The third-party parts inside the engine, one line each: name and license.
static func _engine_parts() -> String:
	var lines: PackedStringArray = PackedStringArray()
	for item: Dictionary in Engine.get_copyright_info():
		var licenses: PackedStringArray = PackedStringArray()
		var parts: Array = item.get("parts", [])
		for part: Variant in parts:
			if part is Dictionary:
				var info: Dictionary = part
				var license: String = str(info.get("license", ""))
				if not license.is_empty() and not licenses.has(license):
					licenses.append(license)
		lines.append("%s: %s" % [str(item.get("name", "")), ", ".join(licenses)])
	return "\n".join(lines)


## License texts come wrapped at 80 columns: keep the paragraphs, let the label wrap lines.
static func paragraphs(text: String) -> String:
	var kept: PackedStringArray = PackedStringArray()
	for block: String in text.split("\n\n"):
		kept.append(" ".join(block.split("\n")).strip_edges())
	return "\n\n".join(kept)
