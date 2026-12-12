class_name StickerBadge
extends Control
## A round sticker with a simple picture, drawn in code. One look per sticker.

const COLORS: Array[Color] = [
	Color("f2a900"),
	Color("e5383b"),
	Color("2f7fe6"),
	Color("8e5bd9"),
	Color("3dba5c"),
	Color("ff7eb6"),
	Color("f77f00"),
	Color("138a8a"),
	Color("ff5fa2"),
	Color("6a4c93"),
	Color("1f8f4d"),
	Color("c81d25"),
]

var sticker: int = 0


func _init() -> void:
	custom_minimum_size = Vector2(108.0, 108.0)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.5
	var color: Color = COLORS[sticker % COLORS.size()]
	draw_circle(
		center + Vector2(0.0, 4.0), radius, Color(Palette.BACKGROUND_DEEP, 0.25), true, -1.0, true
	)
	draw_circle(center, radius, Color.WHITE, true, -1.0, true)
	draw_circle(center, radius * 0.86, color, true, -1.0, true)
	var white: Color = Color.WHITE
	var unit: float = radius * 0.5
	match sticker % 4:
		0:
			draw_colored_polygon(HudIcon.star_points(center, unit * 1.2, unit * 0.52), white)
		1:
			draw_colored_polygon(
				[
					center + Vector2(0.0, -1.1) * unit,
					center + Vector2(0.95, 0.75) * unit,
					center + Vector2(-0.95, 0.75) * unit
				],
				white
			)
		2:
			draw_circle(center, unit * 0.95, white, true, -1.0, true)
			draw_circle(center, unit * 0.5, color, true, -1.0, true)
		_:
			draw_rect(Rect2(center - Vector2(0.28, 1.0) * unit, Vector2(0.56, 2.0) * unit), white)
			draw_rect(Rect2(center - Vector2(1.0, 0.28) * unit, Vector2(2.0, 0.56) * unit), white)
	draw_arc(center, radius * 0.7, -2.4, -1.5, 10, Color(1.0, 1.0, 1.0, 0.55), radius * 0.08, true)
