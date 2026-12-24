class_name HudIcon
extends Control
## Small icons drawn in code: heart, coin, star, flag, lock, path, ladder, a pointing hand.

enum Kind { HEART, COIN, STAR, FLAG, LOCK, PATH, PAUSE, LADDER, HAND, BRICK }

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
			var red: Color = Color("b5473a") * modulate_color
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
		Kind.BRICK:
			var clay: Color = Color("a5483c") * modulate_color
			for stud: float in [-0.42, 0.42]:
				var top: Vector2 = center + Vector2(stud - 0.24, -0.62) * unit
				canvas.draw_rect(Rect2(top, Vector2(0.48, 0.4) * unit), clay.lightened(0.18))
			canvas.draw_rect(
				Rect2(center + Vector2(-0.92, -0.32) * unit, Vector2(1.84, 1.0) * unit), clay
			)
		Kind.COIN:
			canvas.draw_circle(
				center, unit * 0.92, Color("8a6a30") * modulate_color, true, -1.0, true
			)
			canvas.draw_circle(
				center, unit * 0.78, Color("dcb566") * modulate_color, true, -1.0, true
			)
			canvas.draw_circle(
				center, unit * 0.42, Color("a98442") * modulate_color, true, -1.0, true
			)
		Kind.STAR:
			canvas.draw_colored_polygon(
				star_points(center, unit * 0.98, unit * 0.45), Color("8a6a30") * modulate_color
			)
			canvas.draw_colored_polygon(
				star_points(center, unit * 0.78, unit * 0.36), Color("e0b968") * modulate_color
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
				Color("b8623a") * modulate_color
			)
		Kind.LOCK:
			canvas.draw_arc(
				center + Vector2(0, -0.25) * unit, unit * 0.42, PI, TAU, 16, ink, unit * 0.2, true
			)
			canvas.draw_rect(
				Rect2(center + Vector2(-0.62, -0.25) * unit, Vector2(1.24, 1.05) * unit), ink
			)
		Kind.LADDER:
			var wood: Color = Color("a9855a") * modulate_color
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
			_hand(canvas, center, unit, modulate_color)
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


## A draughtsman's wooden hand that points up, with a brass ring at the wrist.
static func _hand(canvas: CanvasItem, center: Vector2, unit: float, tint: Color) -> void:
	for pass_index: int in 2:
		# The dark rim first, then the hand on it.
		var rim: float = 0.09 * unit if pass_index == 0 else 0.0
		var wood: Color = (Color("120e0b") if pass_index == 0 else Color("b9925f")) * tint
		var brass: Color = (Color("120e0b") if pass_index == 0 else Color("8c7a58")) * tint
		# Two bones of the first finger, the others rolled in.
		for bone: Rect2 in [
			Rect2(-0.44, -0.98, 0.3, 0.44),
			Rect2(-0.44, -0.5, 0.3, 0.42),
			Rect2(-0.1, -0.22, 0.24, 0.34),
			Rect2(0.17, -0.18, 0.24, 0.32),
			Rect2(0.44, -0.12, 0.22, 0.28),
			Rect2(-0.44, -0.02, 1.08, 0.6),
			Rect2(-0.74, 0.08, 0.26, 0.42),
		]:
			var place: Rect2 = Rect2(center + bone.position * unit, bone.size * unit)
			canvas.draw_rect(place.grow(rim), wood)
		var wrist: Rect2 = Rect2(center + Vector2(-0.26, 0.64) * unit, Vector2(0.72, 0.32) * unit)
		canvas.draw_rect(wrist.grow(rim), brass)


static func star_points(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in 10:
		var radius: float = outer if index % 2 == 0 else inner
		var angle: float = -PI * 0.5 + float(index) * PI / 5.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points
