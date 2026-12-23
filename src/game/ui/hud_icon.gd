class_name HudIcon
extends Control
## Small icons drawn in code: heart, coin, star, flag, lock, path, ladder, a pointing glove.

enum Kind { HEART, COIN, STAR, FLAG, LOCK, PATH, PAUSE, LADDER, HAND }

var kind: Kind = Kind.HEART
var tint: Color = Color.WHITE
## The dark parts: poles, arrows and bars. Light on the wood of the tray.
var ink: Color = Palette.TEXT


static func create(icon_kind: Kind, size_px: float = 44.0) -> HudIcon:
	var icon: HudIcon = HudIcon.new()
	icon.kind = icon_kind
	icon.custom_minimum_size = Vector2(size_px, size_px)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _draw() -> void:
	paint(self, kind, Rect2(Vector2.ZERO, size), tint, ink)


## Draws an icon into any canvas item (cards and buttons reuse it).
static func paint(
	canvas: CanvasItem,
	icon_kind: Kind,
	rect: Rect2,
	modulate_color: Color,
	dark: Color = Palette.TEXT
) -> void:
	var center: Vector2 = rect.get_center()
	var unit: float = minf(rect.size.x, rect.size.y) * 0.5
	var ink: Color = dark * modulate_color
	match icon_kind:
		Kind.HEART:
			var red: Color = Color("e5383b") * modulate_color
			canvas.draw_circle(
				center + Vector2(-0.42, -0.25) * unit, unit * 0.5, red, true, -1.0, true
			)
			canvas.draw_circle(
				center + Vector2(0.42, -0.25) * unit, unit * 0.5, red, true, -1.0, true
			)
			canvas.draw_colored_polygon(
				[
					center + Vector2(-0.88, -0.02) * unit,
					center + Vector2(0.88, -0.02) * unit,
					center + Vector2(0.0, 0.9) * unit
				],
				red
			)
			canvas.draw_circle(
				center + Vector2(-0.5, -0.4) * unit, unit * 0.14, Color(1, 1, 1, 0.7)
			)
		Kind.COIN:
			canvas.draw_circle(
				center, unit * 0.92, Color("c98a12") * modulate_color, true, -1.0, true
			)
			canvas.draw_circle(
				center, unit * 0.74, Color("ffd23e") * modulate_color, true, -1.0, true
			)
			canvas.draw_circle(
				center, unit * 0.4, Color("f0b41c") * modulate_color, true, -1.0, true
			)
		Kind.STAR:
			canvas.draw_colored_polygon(
				star_points(center, unit * 0.98, unit * 0.45), Color("c98a12") * modulate_color
			)
			canvas.draw_colored_polygon(
				star_points(center, unit * 0.78, unit * 0.36), Color("ffd23e") * modulate_color
			)
		Kind.FLAG:
			canvas.draw_rect(
				Rect2(center + Vector2(-0.6, -0.9) * unit, Vector2(0.16, 1.8) * unit), ink
			)
			canvas.draw_colored_polygon(
				[
					center + Vector2(-0.44, -0.85) * unit,
					center + Vector2(0.8, -0.45) * unit,
					center + Vector2(-0.44, -0.05) * unit
				],
				Color("2f7fe6") * modulate_color
			)
		Kind.LOCK:
			canvas.draw_arc(
				center + Vector2(0, -0.25) * unit, unit * 0.42, PI, TAU, 16, ink, unit * 0.2, true
			)
			canvas.draw_rect(
				Rect2(center + Vector2(-0.62, -0.25) * unit, Vector2(1.24, 1.05) * unit), ink
			)
		Kind.LADDER:
			var wood: Color = Color("b9703a") * modulate_color
			for side: float in [-0.5, 0.34]:
				canvas.draw_rect(
					Rect2(center + Vector2(side, -0.9) * unit, Vector2(0.16, 1.8) * unit), wood
				)
			for bar: int in 4:
				canvas.draw_rect(
					Rect2(
						center + Vector2(-0.5, -0.66 + float(bar) * 0.42) * unit,
						Vector2(1.0, 0.14) * unit
					),
					wood
				)
		Kind.HAND:
			_glove(canvas, center, unit, modulate_color)
		Kind.PAUSE:
			for side: float in [-0.5, 0.2]:
				canvas.draw_rect(
					Rect2(center + Vector2(side, -0.6) * unit, Vector2(0.3, 1.2) * unit), ink
				)
		Kind.PATH:
			for step: int in 3:
				var at: Vector2 = center + Vector2(-0.6 + float(step) * 0.6, 0.0) * unit
				canvas.draw_polyline(
					[
						at + Vector2(-0.2, -0.45) * unit,
						at + Vector2(0.2, 0.0) * unit,
						at + Vector2(-0.2, 0.45) * unit
					],
					ink,
					unit * 0.2,
					true
				)


## A white glove that points up, with a blue cuff.
static func _glove(canvas: CanvasItem, center: Vector2, unit: float, tint: Color) -> void:
	for pass_index: int in 2:
		# The dark rim first, then the glove on it.
		var rim: float = 0.1 * unit if pass_index == 0 else 0.0
		var cloth: Color = (Color("3a2238") if pass_index == 0 else Color("fffaf0")) * tint
		var cuff: Color = (Color("3a2238") if pass_index == 0 else Color("2f7fe6")) * tint
		var tip: Vector2 = center + Vector2(-0.28, -0.85) * unit
		canvas.draw_circle(tip, 0.2 * unit + rim, cloth, true, -1.0, true)
		canvas.draw_rect(
			Rect2(tip - Vector2(0.2 * unit + rim, 0.0), Vector2(0.4 * unit + rim * 2.0, unit)),
			cloth
		)
		for finger: int in 3:
			var knuckle: Vector2 = center + Vector2(0.02 + 0.27 * float(finger), -0.1) * unit
			canvas.draw_circle(knuckle, 0.2 * unit + rim, cloth, true, -1.0, true)
		canvas.draw_circle(
			center + Vector2(-0.6, 0.12) * unit, 0.19 * unit + rim, cloth, true, -1.0, true
		)
		var palm: Rect2 = Rect2(center + Vector2(-0.5, -0.1) * unit, Vector2(1.24, 0.72) * unit)
		canvas.draw_rect(palm.grow(rim), cloth)
		var wrist: Rect2 = Rect2(center + Vector2(-0.46, 0.66) * unit, Vector2(1.16, 0.32) * unit)
		canvas.draw_rect(wrist.grow(rim), cuff)


static func star_points(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in 10:
		var radius: float = outer if index % 2 == 0 else inner
		var angle: float = -PI * 0.5 + float(index) * PI / 5.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points
