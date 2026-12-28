class_name Letters
extends RefCounted
## How large words are. A phone is a small window: 24 units, fine on a desk, are under 9 of its
## pixels. There nothing is written smaller than LEAST_SMALL, which is 11 pixels of a phone 390
## wide or high. Every label with a size of its own asks here (put), what is drawn by hand too (of),
## and the styles of the theme follow (fit).

const LEAST_SMALL: int = 31
const GROUP: StringName = &"letters"
const META: StringName = &"letters"

## Nothing is written smaller than this, 0 for no limit.
static var least: int = 0
## The sizes the theme was built with.
static var _built: Dictionary[StringName, int] = {}


static func of(size: int) -> int:
	return maxi(size, least)


## Gives a label or button letters of its own size and keeps them right when the window changes.
static func put(control: Control, size: int) -> void:
	control.set_meta(META, size)
	control.add_to_group(GROUP)
	control.add_theme_font_size_override("font_size", of(size))


## Seconds somebody needs to read a message: a moment to look there, then about five words each.
static func reading(text: String) -> float:
	return 1.6 + 0.21 * float(text.split(" ", false).size())


## The window became small, or large again.
static func fit(tree: SceneTree, small: bool) -> void:
	var wanted: int = LEAST_SMALL if small else 0
	if wanted == least:
		return
	least = wanted
	var theme: Theme = ThemeDB.get_project_theme()
	if theme != null:
		_fit_theme(theme)
	for node: Node in tree.get_nodes_in_group(GROUP):
		var control: Control = node as Control
		var size: int = control.get_meta(META)
		control.add_theme_font_size_override("font_size", of(size))


static func _fit_theme(theme: Theme) -> void:
	if _built.is_empty():
		_built[&""] = theme.default_font_size
		for type: String in theme.get_font_size_type_list():
			_built[StringName(type)] = theme.get_font_size(&"font_size", type)
	for type: StringName in _built:
		if type == &"":
			theme.default_font_size = of(_built[type])
		else:
			theme.set_font_size(&"font_size", type, of(_built[type]))
