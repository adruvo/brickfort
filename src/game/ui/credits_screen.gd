class_name CreditsScreen
extends MenuPage
## Who made the game and what it is built with, with the licenses that ask to be shown:
## the Godot Engine and its parts, the Fredoka font and, on Steam, GodotSteam.

const SCROLL_STEP: int = 120
## Name, author line and license of what ships with the game, not translated.
const PARTS: Array[PackedStringArray] = [
	["Godot Engine", "Juan Linietsky, Ariel Manzur and contributors", "MIT"],
	["Fredoka", "The Fredoka Project Authors", "SIL Open Font License 1.1"],
	["GodotSteam", "GP Garcia, Chris Ridenour and contributors", "MIT"],
]

var _scroll: ScrollContainer = ScrollContainer.new()


func _ready() -> void:
	build("CreditsScreen", "CREDITS_TITLE", BrickHeader.PURPLE)
	fill_height()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(_scroll)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.name = "Rows"
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 10)
	_scroll.add_child(rows)
	rows.add_child(BrickHeader.section("CREDITS_MADE_BY", BrickHeader.PURPLE))
	rows.add_child(label("CREDITS_MADE_TEXT", &"DimLabel"))
	rows.add_child(BrickHeader.section("CREDITS_ART", BrickHeader.ORANGE))
	rows.add_child(label("CREDITS_ART_TEXT", &"DimLabel"))
	rows.add_child(BrickHeader.section("CREDITS_BUILT_WITH", BrickHeader.BLUE))
	for part: PackedStringArray in PARTS:
		rows.add_child(_part(part))
	rows.add_child(BrickHeader.section("CREDITS_THANKS", BrickHeader.RED))
	rows.add_child(BrickHeader.section("CREDITS_LICENSES", BrickHeader.GREEN))
	rows.add_child(label(paragraphs(Engine.get_license_text()), &"DimLabel", false))
	rows.add_child(label(_engine_parts(), &"DimLabel", false))
	relayout()
	UiOverlay.focus(back_button)


func layout(portrait: bool, full: Vector2) -> void:
	set_page_width(full.x - 80.0 if portrait else 1180.0)


## Nothing to press in the list, so up and down scroll it.
func _input(event: InputEvent) -> void:
	var step: int = 0
	if event.is_action_pressed(&"ui_down", true):
		step = 1
	elif event.is_action_pressed(&"ui_up", true):
		step = -1
	if step != 0:
		get_viewport().set_input_as_handled()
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
