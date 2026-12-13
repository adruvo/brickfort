class_name StickerBadge
extends Control
## A round sticker with a white picture of what it is, drawn in code.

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
	_glyph(center, unit, white, color)
	draw_arc(center, radius * 0.7, -2.4, -1.5, 10, Color(1.0, 1.0, 1.0, 0.55), radius * 0.08, true)


func _glyph(c: Vector2, u: float, white: Color, back: Color) -> void:
	match sticker:
		StickerCatalog.Sticker.GOLD_STAR:
			draw_colored_polygon(HudIcon.star_points(c, u * 1.2, u * 0.52), white)
		StickerCatalog.Sticker.SHARP_PENCIL:
			var way: Vector2 = Vector2(0.7071, -0.7071) * u
			draw_line(c - way * 1.1, c + way * 0.5, white, u * 0.55, true)
			var side: Vector2 = Vector2(0.7071, 0.7071) * u * 0.275
			draw_colored_polygon(
				[c + way * 0.55 + side, c + way * 0.55 - side, c + way * 1.3], white
			)
			draw_line(c - way * 0.75 + side, c - way * 0.75 - side, back, u * 0.12, true)
		StickerCatalog.Sticker.RUBBER_BAND:
			_ellipse(c, Vector2(1.1, 0.7) * u, white)
			_ellipse(c, Vector2(0.78, 0.42) * u, back)
		StickerCatalog.Sticker.WIND_UP_KEY:
			for x: float in [-0.5, 0.5]:
				draw_arc(c + Vector2(x, -0.5) * u, u * 0.36, 0.0, TAU, 20, white, u * 0.24, true)
			draw_rect(Rect2(c + Vector2(-0.13, -0.4) * u, Vector2(0.26, 1.5) * u), white)
		StickerCatalog.Sticker.STICKY_TAPE:
			draw_arc(c + Vector2(0.0, -0.1) * u, u * 0.7, 0.0, TAU, 28, white, u * 0.45, true)
			draw_rect(Rect2(c + Vector2(0.0, 0.38) * u, Vector2(1.1, 0.44) * u), white)
		StickerCatalog.Sticker.PIGGY_BANK:
			_ellipse(c, Vector2(1.0, 0.72) * u, white)
			for x: float in [-0.6, 0.35]:
				draw_rect(Rect2(c + Vector2(x, 0.4) * u, Vector2(0.26, 0.55) * u), white)
			draw_colored_polygon(
				[
					c + Vector2(0.3, -0.5) * u,
					c + Vector2(0.75, -1.0) * u,
					c + Vector2(0.8, -0.35) * u
				],
				white
			)
			draw_rect(Rect2(c + Vector2(-0.35, -0.5) * u, Vector2(0.6, 0.14) * u), back)
			draw_circle(c + Vector2(0.62, -0.1) * u, u * 0.1, back)
		StickerCatalog.Sticker.BAND_AID:
			var way: Vector2 = Vector2(0.7071, -0.7071) * u
			draw_line(c - way * 0.8, c + way * 0.8, white, u * 0.75, true)
			draw_circle(c - way * 0.8, u * 0.37, white, true, -1.0, true)
			draw_circle(c + way * 0.8, u * 0.37, white, true, -1.0, true)
			for dot: Vector2 in [
				Vector2(-0.15, 0), Vector2(0.15, 0), Vector2(0, -0.15), Vector2(0, 0.15)
			]:
				draw_circle(c + dot * u, u * 0.07, back)
		StickerCatalog.Sticker.BIG_MARBLES:
			draw_circle(c + Vector2(-0.3, 0.2) * u, u * 0.72, white, true, -1.0, true)
			draw_circle(c + Vector2(0.65, -0.55) * u, u * 0.4, white, true, -1.0, true)
			draw_circle(c + Vector2(-0.5, -0.05) * u, u * 0.2, back, true, -1.0, true)
		StickerCatalog.Sticker.BUBBLE_GUM:
			draw_circle(c, u * 0.95, white, true, -1.0, true)
			draw_arc(c, u * 0.62, PI * 1.05, PI * 1.5, 12, back, u * 0.18, true)
		StickerCatalog.Sticker.GLITTER:
			_sparkle(c + Vector2(-0.25, 0.15) * u, u * 1.05, white)
			_sparkle(c + Vector2(0.75, -0.7) * u, u * 0.5, white)
			_sparkle(c + Vector2(0.75, 0.75) * u, u * 0.38, white)
		StickerCatalog.Sticker.PRICE_TAG:
			draw_colored_polygon(
				[
					c + Vector2(-1.1, 0.0) * u,
					c + Vector2(-0.5, -0.65) * u,
					c + Vector2(1.0, -0.65) * u,
					c + Vector2(1.0, 0.65) * u,
					c + Vector2(-0.5, 0.65) * u
				],
				white
			)
			draw_circle(c + Vector2(-0.55, 0.0) * u, u * 0.17, back, true, -1.0, true)
		_:
			draw_rect(Rect2(c + Vector2(-1.0, -0.4) * u, Vector2(2.0, 1.2) * u), white)
			for x: float in [-0.75, 0.15]:
				draw_rect(Rect2(c + Vector2(x, -0.75) * u, Vector2(0.6, 0.4) * u), white)


func _ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in 28:
		points.append(center + Vector2.from_angle(TAU * float(index) / 28.0) * radii)
	draw_colored_polygon(points, color)


func _sparkle(center: Vector2, size_px: float, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in 8:
		var reach: float = size_px if index % 2 == 0 else size_px * 0.28
		points.append(center + Vector2.from_angle(TAU * float(index) / 8.0) * reach)
	draw_colored_polygon(points, color)
