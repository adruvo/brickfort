class_name MenuIcon
extends Control
## The larger pictures of the menu, drawn in code: one per place a player can go to. Nothing
## here is drawn antialiased: the soft edge would be one unit wide, half the icon.

enum Kind { ROOMS, PUZZLE, CALENDAR, SHELF, TROPHY, GEAR, EXIT, ENDLESS, BULB, WEEK, NIGHT }

const RED: Color = Color("a8523f")
const BLUE: Color = Color("6b8299")
const GOLD: Color = Color("d6b06a")
const GREEN: Color = Color("7d9270")
const WOOD: Color = Color("8a6a48")
const PAPER: Color = Color("cfc5ac")

var kind: Kind = Kind.ROOMS


static func create(icon_kind: Kind, size_px: float = 64.0) -> MenuIcon:
	var icon: MenuIcon = MenuIcon.new()
	icon.kind = icon_kind
	icon.custom_minimum_size = Vector2(size_px, size_px)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _draw() -> void:
	var unit: float = minf(size.x, size.y) * 0.5
	draw_set_transform(size * 0.5, 0.0, Vector2(unit, unit))
	match kind:
		Kind.ROOMS:
			_rooms()
		Kind.PUZZLE:
			_puzzle()
		Kind.CALENDAR, Kind.WEEK:
			_calendar()
		Kind.SHELF:
			_shelf()
		Kind.TROPHY:
			_trophy()
		Kind.GEAR:
			_gear()
		Kind.EXIT:
			_exit()
		Kind.ENDLESS:
			_endless()
		Kind.BULB:
			_bulb()
		Kind.NIGHT:
			_night()


## A little brick wall with a flag.
func _rooms() -> void:
	_box(-0.9, 0.3, 0.85, 0.5, RED)
	_box(0.05, 0.3, 0.85, 0.5, BLUE)
	_box(-0.45, -0.25, 0.9, 0.5, GOLD)
	_box(-0.08, -0.95, 0.12, 0.7, Palette.TEXT)
	_shape([Vector2(0.04, -0.95), Vector2(0.75, -0.72), Vector2(0.04, -0.48)], GREEN)


func _puzzle() -> void:
	_box(-0.9, -0.42, 1.32, 1.32, BLUE)
	_box(-0.36, -0.6, 0.24, 0.24, BLUE)
	_dot(-0.24, -0.68, 0.28, BLUE)
	_box(0.36, 0.12, 0.24, 0.24, BLUE)
	_dot(0.66, 0.24, 0.28, BLUE)
	_dot(-0.74, 0.24, 0.25, Palette.SURFACE_RAISED)
	_dot(-0.24, 0.76, 0.25, Palette.SURFACE_RAISED)
	_box(-0.9, 0.12, 0.2, 0.24, Palette.SURFACE_RAISED)
	_box(-0.36, 0.74, 0.24, 0.18, Palette.SURFACE_RAISED)


func _calendar() -> void:
	_box(-0.85, -0.7, 1.7, 1.55, Palette.TEXT)
	_box(-0.76, -0.25, 1.52, 1.0, PAPER)
	_box(-0.76, -0.61, 1.52, 0.36, RED)
	for hook: float in [-0.5, 0.38]:
		_box(hook, -0.95, 0.12, 0.4, Palette.TEXT)
	if kind == Kind.CALENDAR:
		_shape(HudIcon.star_points(Vector2(0.0, 0.26), 0.45, 0.2), Color("7a5a24"))
		return
	for day: int in 7:
		@warning_ignore("integer_division")
		var line: int = day / 4
		_box(-0.62 + float(day % 4) * 0.34, -0.08 + float(line) * 0.4, 0.22, 0.26, Color("4a4f58"))


func _shelf() -> void:
	_box(-0.95, 0.45, 1.9, 0.18, WOOD)
	_box(-0.8, 0.63, 0.14, 0.3, WOOD)
	_box(0.66, 0.63, 0.14, 0.3, WOOD)
	# A tin soldier and a spinning top.
	_box(-0.7, -0.15, 0.36, 0.6, RED)
	_dot(-0.52, -0.3, 0.17, PAPER)
	_box(-0.68, -0.72, 0.32, 0.34, Palette.TEXT)
	_box(-0.26, -0.55, 0.07, 1.0, WOOD.lightened(0.3))
	_shape([Vector2(0.02, -0.12), Vector2(0.78, -0.12), Vector2(0.4, 0.45)], GOLD)
	_box(0.02, -0.26, 0.76, 0.14, BLUE)
	_box(0.35, -0.66, 0.1, 0.42, PAPER)


func _trophy() -> void:
	var dark: Color = GOLD.darkened(0.25)
	draw_arc(Vector2(-0.52, -0.4), 0.28, PI * 0.5, PI * 1.5, 12, dark, 0.14)
	draw_arc(Vector2(0.52, -0.4), 0.28, -PI * 0.5, PI * 0.5, 12, dark, 0.14)
	_shape(
		[
			Vector2(-0.58, -0.85),
			Vector2(0.58, -0.85),
			Vector2(0.45, -0.05),
			Vector2(0.15, 0.25),
			Vector2(-0.15, 0.25),
			Vector2(-0.45, -0.05)
		],
		GOLD
	)
	_box(-0.1, 0.2, 0.2, 0.4, dark)
	_box(-0.5, 0.58, 1.0, 0.3, WOOD)
	_box(-0.36, -0.72, 0.16, 0.5, Color(1, 1, 1, 0.3))


func _gear() -> void:
	for tooth: int in 8:
		var way: Vector2 = Vector2.from_angle(float(tooth) * TAU / 8.0)
		draw_line(way * 0.5, way * 0.92, Palette.TEXT, 0.3)
	_dot(0.0, 0.0, 0.68, Palette.TEXT)
	_dot(0.0, 0.0, 0.28, Palette.SURFACE_RAISED)


func _exit() -> void:
	draw_arc(Vector2.ZERO, 0.66, -PI * 0.28, PI * 1.28, 24, Palette.TEXT, 0.2)
	_box(-0.1, -0.95, 0.2, 0.85, Palette.TEXT)


func _endless() -> void:
	for side: float in [-0.46, 0.46]:
		draw_arc(Vector2(side, 0.0), 0.36, 0.0, TAU, 28, RED if side < 0.0 else BLUE, 0.24)


## A suitcase under the moon.
func _night() -> void:
	_dot(0.42, -0.52, 0.4, PAPER)
	_dot(0.6, -0.6, 0.32, Palette.SURFACE_RAISED)
	_box(-0.9, -0.05, 1.8, 0.95, WOOD)
	_box(-0.9, 0.12, 1.8, 0.1, WOOD.darkened(0.35))
	draw_arc(Vector2(0.0, -0.05), 0.26, PI, TAU, 14, GOLD, 0.12)
	for side: float in [-0.62, 0.46]:
		_box(side, -0.05, 0.16, 0.95, GOLD.darkened(0.2))


func _bulb() -> void:
	_dot(0.0, -0.22, 0.62, GOLD)
	_box(-0.28, 0.25, 0.56, 0.24, GOLD)
	_box(-0.28, 0.52, 0.56, 0.12, Palette.TEXT)
	_box(-0.2, 0.7, 0.4, 0.12, Palette.TEXT)
	_dot(-0.2, -0.42, 0.14, Color(1, 1, 1, 0.45))


func _box(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)


func _dot(x: float, y: float, radius: float, color: Color) -> void:
	# Not draw_circle: it picks too few corners for a radius below one unit.
	var points: PackedVector2Array = PackedVector2Array()
	for corner: int in 24:
		points.append(Vector2(x, y) + Vector2.from_angle(float(corner) * TAU / 24.0) * radius)
	draw_colored_polygon(points, color)


func _shape(points: PackedVector2Array, color: Color) -> void:
	draw_colored_polygon(points, color)
