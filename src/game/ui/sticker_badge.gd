class_name StickerBadge
extends Control
## A round token with the sign of a sticker engraved in it, drawn in code.

const BACK: Color = Color("171b22")

var sticker: int = 0


func _init() -> void:
	custom_minimum_size = Vector2(108.0, 108.0)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.5
	draw_circle(center, radius * 0.96, Palette.OUTLINE_BRIGHT, true, -1.0, true)
	draw_circle(center, radius * 0.9, BACK, true, -1.0, true)
	draw_arc(center, radius * 0.8, 0.0, TAU, 40, Color(Palette.OUTLINE_BRIGHT, 0.35), 1.5, true)
	_glyph(center, radius * 0.44, StickerGlyphs.INK, BACK)


func _glyph(c: Vector2, u: float, ink: Color, back: Color) -> void:
	match sticker:
		StickerCatalog.Sticker.GOLD_STAR:
			draw_colored_polygon(HudIcon.star_points(c, u * 1.2, u * 0.52), ink)
		StickerCatalog.Sticker.SHARP_PENCIL:
			var way: Vector2 = Vector2(0.7071, -0.7071) * u
			draw_line(c - way * 1.1, c + way * 0.5, ink, u * 0.55, true)
			var side: Vector2 = Vector2(0.7071, 0.7071) * u * 0.275
			draw_colored_polygon([c + way * 0.55 + side, c + way * 0.55 - side, c + way * 1.3], ink)
			draw_line(c - way * 0.75 + side, c - way * 0.75 - side, back, u * 0.12, true)
		StickerCatalog.Sticker.RUBBER_BAND:
			_ellipse(c, Vector2(1.1, 0.7) * u, ink)
			_ellipse(c, Vector2(0.78, 0.42) * u, back)
		StickerCatalog.Sticker.WIND_UP_KEY:
			for x: float in [-0.5, 0.5]:
				draw_arc(c + Vector2(x, -0.5) * u, u * 0.36, 0.0, TAU, 20, ink, u * 0.24, true)
			draw_rect(Rect2(c + Vector2(-0.13, -0.4) * u, Vector2(0.26, 1.5) * u), ink)
		StickerCatalog.Sticker.STICKY_TAPE:
			draw_arc(c + Vector2(0.0, -0.1) * u, u * 0.7, 0.0, TAU, 28, ink, u * 0.45, true)
			draw_rect(Rect2(c + Vector2(0.0, 0.38) * u, Vector2(1.1, 0.44) * u), ink)
		StickerCatalog.Sticker.PIGGY_BANK:
			_ellipse(c, Vector2(1.0, 0.72) * u, ink)
			for x: float in [-0.6, 0.35]:
				draw_rect(Rect2(c + Vector2(x, 0.4) * u, Vector2(0.26, 0.55) * u), ink)
			draw_colored_polygon(
				[
					c + Vector2(0.3, -0.5) * u,
					c + Vector2(0.75, -1.0) * u,
					c + Vector2(0.8, -0.35) * u
				],
				ink
			)
			draw_rect(Rect2(c + Vector2(-0.35, -0.5) * u, Vector2(0.6, 0.14) * u), back)
			draw_circle(c + Vector2(0.62, -0.1) * u, u * 0.1, back)
		StickerCatalog.Sticker.BAND_AID:
			var way: Vector2 = Vector2(0.7071, -0.7071) * u
			draw_line(c - way * 0.8, c + way * 0.8, ink, u * 0.75, true)
			draw_circle(c - way * 0.8, u * 0.37, ink, true, -1.0, true)
			draw_circle(c + way * 0.8, u * 0.37, ink, true, -1.0, true)
			for dot: Vector2 in [
				Vector2(-0.15, 0), Vector2(0.15, 0), Vector2(0, -0.15), Vector2(0, 0.15)
			]:
				draw_circle(c + dot * u, u * 0.07, back)
		StickerCatalog.Sticker.BIG_MARBLES:
			draw_circle(c + Vector2(-0.3, 0.2) * u, u * 0.72, ink, true, -1.0, true)
			draw_circle(c + Vector2(0.65, -0.55) * u, u * 0.4, ink, true, -1.0, true)
			draw_circle(c + Vector2(-0.5, -0.05) * u, u * 0.2, back, true, -1.0, true)
		StickerCatalog.Sticker.BUBBLE_GUM:
			draw_circle(c, u * 0.95, ink, true, -1.0, true)
			draw_arc(c, u * 0.62, PI * 1.05, PI * 1.5, 12, back, u * 0.18, true)
		StickerCatalog.Sticker.GLITTER:
			_sparkle(c + Vector2(-0.25, 0.15) * u, u * 1.05, ink)
			_sparkle(c + Vector2(0.75, -0.7) * u, u * 0.5, ink)
			_sparkle(c + Vector2(0.75, 0.75) * u, u * 0.38, ink)
		StickerCatalog.Sticker.PRICE_TAG:
			draw_colored_polygon(
				[
					c + Vector2(-1.1, 0.0) * u,
					c + Vector2(-0.5, -0.65) * u,
					c + Vector2(1.0, -0.65) * u,
					c + Vector2(1.0, 0.65) * u,
					c + Vector2(-0.5, 0.65) * u
				],
				ink
			)
			draw_circle(c + Vector2(-0.55, 0.0) * u, u * 0.17, back, true, -1.0, true)
		StickerCatalog.Sticker.SPARE_BRICKS:
			draw_rect(Rect2(c + Vector2(-1.0, -0.4) * u, Vector2(2.0, 1.2) * u), ink)
			for x: float in [-0.75, 0.15]:
				draw_rect(Rect2(c + Vector2(x, -0.75) * u, Vector2(0.6, 0.4) * u), ink)
		_:
			_new_glyph(c, u, ink, back)


func _new_glyph(c: Vector2, u: float, ink: Color, back: Color) -> void:
	match sticker:
		StickerCatalog.Sticker.JAM_JAR:
			draw_rect(Rect2(c + Vector2(-0.65, -0.45) * u, Vector2(1.3, 1.4) * u), ink)
			draw_rect(Rect2(c + Vector2(-0.75, -0.95) * u, Vector2(1.5, 0.36) * u), ink)
			_ellipse(c + Vector2(0.0, 0.3) * u, Vector2(0.38, 0.38) * u, back)
		StickerCatalog.Sticker.FIRECRACKER:
			var way: Vector2 = Vector2(0.5, -0.866) * u
			draw_line(c - way * 0.9, c + way * 0.35, ink, u * 0.6, true)
			draw_line(c + way * 0.35, c + way * 0.85, ink, u * 0.12, true)
			_sparkle(c + way * 1.05, u * 0.5, ink)
		StickerCatalog.Sticker.DOMINO:
			draw_rect(Rect2(c + Vector2(-1.1, -0.55) * u, Vector2(2.2, 1.1) * u), ink)
			draw_line(c + Vector2(0.0, -0.45) * u, c + Vector2(0.0, 0.45) * u, back, u * 0.1)
			for dot: Vector2 in [
				Vector2(-0.8, -0.28), Vector2(-0.55, 0.0), Vector2(-0.3, 0.28), Vector2(0.55, 0.0)
			]:
				draw_circle(c + dot * u, u * 0.14, back, true, -1.0, true)
		StickerCatalog.Sticker.LONE_KNIGHT:
			# A helmet with a visor and a plume.
			draw_circle(c + Vector2(0.0, -0.15) * u, u * 0.72, ink, true, -1.0, true)
			draw_rect(Rect2(c + Vector2(-0.72, -0.15) * u, Vector2(1.44, 1.05) * u), ink)
			draw_rect(Rect2(c + Vector2(-0.5, -0.15) * u, Vector2(1.0, 0.2) * u), back)
			draw_line(c + Vector2(0.0, 0.1) * u, c + Vector2(0.0, 0.8) * u, back, u * 0.12)
			draw_arc(c + Vector2(0.35, -0.85) * u, u * 0.4, PI, TAU, 12, ink, u * 0.25, true)
		StickerCatalog.Sticker.WET_PAINT:
			draw_rect(Rect2(c + Vector2(-0.9, -0.9) * u, Vector2(1.8, 0.65) * u), ink)
			for drop: Vector2 in [Vector2(-0.6, 0.35), Vector2(0.0, 0.75), Vector2(0.6, 0.1)]:
				var end: Vector2 = c + drop * u
				draw_line(Vector2(end.x, c.y - 0.4 * u), end, ink, u * 0.34, true)
				draw_circle(end, u * 0.17, ink, true, -1.0, true)
		StickerCatalog.Sticker.NIGHT_LIGHT:
			draw_circle(c, u * 0.95, ink, true, -1.0, true)
			draw_circle(c + Vector2(0.42, -0.25) * u, u * 0.78, back, true, -1.0, true)
			_sparkle(c + Vector2(0.6, 0.2) * u, u * 0.36, ink)
		StickerCatalog.Sticker.GUARD_DOG:
			# A paw print.
			_ellipse(c + Vector2(0.0, 0.4) * u, Vector2(0.62, 0.5) * u, ink)
			for toe: Vector2 in [
				Vector2(-0.75, -0.1),
				Vector2(-0.28, -0.62),
				Vector2(0.28, -0.62),
				Vector2(0.75, -0.1)
			]:
				_ellipse(c + toe * u, Vector2(0.23, 0.3) * u, ink)
		StickerCatalog.Sticker.FLY_PAPER:
			_ellipse(c + Vector2(0.0, 0.2) * u, Vector2(0.28, 0.62) * u, ink)
			for side: float in [-1.0, 1.0]:
				_ellipse(c + Vector2(side * 0.6, -0.15) * u, Vector2(0.52, 0.28) * u, ink)
			draw_circle(c + Vector2(0.0, -0.5) * u, u * 0.26, ink, true, -1.0, true)
		StickerCatalog.Sticker.CAN_OPENER:
			draw_circle(c, u * 0.8, ink, true, -1.0, true)
			for tooth: int in 8:
				var way: Vector2 = Vector2.from_angle(TAU * float(tooth) / 8.0) * u
				draw_line(c + way * 0.7, c + way * 1.12, ink, u * 0.3, true)
			draw_circle(c, u * 0.34, back, true, -1.0, true)
		StickerCatalog.Sticker.MOVING_BOX:
			draw_rect(Rect2(c + Vector2(-0.95, -0.4) * u, Vector2(1.9, 1.3) * u), ink)
			for side: float in [-1.0, 1.0]:
				draw_line(
					c + Vector2(side * 0.85, -0.42) * u,
					c + Vector2(side * 0.35, -0.95) * u,
					ink,
					u * 0.2,
					true
				)
			draw_rect(Rect2(c + Vector2(-0.14, -0.4) * u, Vector2(0.28, 0.6) * u), back)
		StickerCatalog.Sticker.TREASURE_MAP:
			draw_rect(Rect2(c + Vector2(-1.0, -0.8) * u, Vector2(2.0, 1.6) * u), ink)
			for step: int in 3:
				var at: Vector2 = (
					c + Vector2(-0.75 + float(step) * 0.35, 0.45 - float(step) * 0.3) * u
				)
				draw_circle(at, u * 0.1, back, true, -1.0, true)
			for way: Vector2 in [Vector2(0.25, 0.25), Vector2(0.25, -0.25)]:
				var mark: Vector2 = c + Vector2(0.5, -0.3) * u
				draw_line(mark - way * u, mark + way * u, back, u * 0.17, true)
		StickerCatalog.Sticker.RED_CRAYON, StickerCatalog.Sticker.BLUE_CRAYON:
			_crayon(c, u, ink, back)
		StickerCatalog.Sticker.YELLOW_CRAYON, StickerCatalog.Sticker.GREEN_CRAYON:
			_crayon(c, u, ink, back)
		_:
			StickerGlyphs.draw(self, sticker, c, u, back)


## A stick with a tip and a paper band.
func _crayon(c: Vector2, u: float, ink: Color, back: Color) -> void:
	var way: Vector2 = Vector2(0.7071, -0.7071) * u
	var side: Vector2 = Vector2(0.7071, 0.7071) * u * 0.3
	draw_line(c - way * 1.1, c + way * 0.45, ink, u * 0.6, true)
	draw_colored_polygon([c + way * 0.45 + side, c + way * 0.45 - side, c + way * 1.2], ink)
	draw_line(c - way * 0.7 + side, c - way * 0.7 - side, back, u * 0.12, true)
	draw_line(c + way * 0.1 + side, c + way * 0.1 - side, back, u * 0.12, true)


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
