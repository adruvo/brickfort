class_name StickerGlyphs
extends RefCounted
## The white pictures of the later stickers, drawn on the canvas of a StickerBadge. c is
## the middle, u a quarter of the badge and back its color.

const WHITE: Color = Color.WHITE


static func draw(on: CanvasItem, sticker: int, c: Vector2, u: float, back: Color) -> void:
	match sticker:
		StickerCatalog.Sticker.BLANKET:
			_blanket(on, c, u, back)
		StickerCatalog.Sticker.COUPON:
			_coupon(on, c, u, back)
		StickerCatalog.Sticker.RULER:
			_ruler(on, c, u, back)
		StickerCatalog.Sticker.HOURGLASS:
			_hourglass(on, c, u, back)
		StickerCatalog.Sticker.TWINS:
			for side: float in [-0.55, 0.55]:
				_dot(on, c + Vector2(side, -0.5) * u, u * 0.36, WHITE)
				_dot(on, c + Vector2(side, 0.3) * u, u * 0.46, WHITE)
				on.draw_rect(
					Rect2(c + Vector2(side - 0.46, 0.3) * u, Vector2(0.92, 0.6) * u), WHITE
				)
		StickerCatalog.Sticker.SNOWBALL:
			_dot(on, c + Vector2(0.25, 0.2) * u, u * 0.78, WHITE)
			_dot(on, c + Vector2(-0.72, -0.5) * u, u * 0.28, WHITE)
			_dot(on, c + Vector2(-1.0, -0.95) * u, u * 0.14, WHITE)
			on.draw_arc(c + Vector2(0.25, 0.2) * u, u * 0.5, 0.2, 1.5, 12, back, u * 0.14, true)
		StickerCatalog.Sticker.SHINY_STUD:
			_stud(on, c, u)
		StickerCatalog.Sticker.YARN:
			_yarn(on, c, u, back)
		StickerCatalog.Sticker.PARTY_HAT:
			_hat(on, c, u, back)
		StickerCatalog.Sticker.SKIRTING:
			# A rug with its edge and an arrow to it.
			on.draw_rect(Rect2(c + Vector2(-0.95, -0.95) * u, Vector2(1.9, 1.9) * u), WHITE)
			on.draw_rect(Rect2(c + Vector2(-0.6, -0.6) * u, Vector2(1.2, 1.2) * u), back)
			for spot: Vector2 in [Vector2(-0.78, 0.0), Vector2(0.78, 0.35), Vector2(0.1, -0.78)]:
				_dot(on, c + spot * u, u * 0.2, back)
		StickerCatalog.Sticker.RAINBOW:
			var from: Vector2 = c + Vector2(0.0, 0.6) * u
			for arc: int in 3:
				var wide: float = (1.05 - float(arc) * 0.32) * u
				on.draw_arc(from, wide, PI, TAU, 24, WHITE, u * 0.18, true)
		StickerCatalog.Sticker.BROOM:
			on.draw_line(
				c + Vector2(0.75, -1.05) * u, c + Vector2(-0.1, 0.1) * u, WHITE, u * 0.2, true
			)
			var brush: PackedVector2Array = [
				c + Vector2(-0.42, -0.12) * u,
				c + Vector2(0.2, 0.34) * u,
				c + Vector2(-0.35, 1.05) * u,
				c + Vector2(-1.1, 0.5) * u,
			]
			on.draw_colored_polygon(brush, WHITE)
			on.draw_line(
				c + Vector2(-0.4, 0.2) * u, c + Vector2(-0.75, 0.7) * u, back, u * 0.1, true
			)
		StickerCatalog.Sticker.SCRAPED_KNEE:
			# A heart with a plaster.
			for side: float in [-0.42, 0.42]:
				_dot(on, c + Vector2(side, -0.3) * u, u * 0.52, WHITE)
			var tip: PackedVector2Array = [
				c + Vector2(-0.9, -0.06) * u,
				c + Vector2(0.9, -0.06) * u,
				c + Vector2(0.0, 0.95) * u
			]
			on.draw_colored_polygon(tip, WHITE)
			on.draw_line(
				c + Vector2(-0.4, 0.3) * u, c + Vector2(0.4, -0.35) * u, back, u * 0.3, true
			)
		StickerCatalog.Sticker.SLINGSHOT:
			on.draw_line(
				c + Vector2(0.0, 1.0) * u, c + Vector2(0.0, 0.1) * u, WHITE, u * 0.28, true
			)
			for side: float in [-1.0, 1.0]:
				var end: Vector2 = c + Vector2(side * 0.65, -0.8) * u
				on.draw_line(c + Vector2(0.0, 0.2) * u, end, WHITE, u * 0.26, true)
				on.draw_line(end, c + Vector2(0.0, -0.35) * u, WHITE, u * 0.1, true)
			_dot(on, c + Vector2(0.0, -0.42) * u, u * 0.2, WHITE)
		StickerCatalog.Sticker.ALBUM:
			on.draw_rect(Rect2(c + Vector2(-0.95, -0.8) * u, Vector2(1.9, 1.6) * u), WHITE)
			on.draw_line(c + Vector2(0.0, -0.8) * u, c + Vector2(0.0, 0.8) * u, back, u * 0.12)
			for dot: Vector2 in [
				Vector2(-0.48, -0.36),
				Vector2(-0.48, 0.34),
				Vector2(0.48, -0.36),
				Vector2(0.48, 0.34)
			]:
				_dot(on, c + dot * u, u * 0.2, back)
		StickerCatalog.Sticker.FAVOURITE:
			# A teddy with a heart on his belly.
			for side: float in [-0.55, 0.55]:
				_dot(on, c + Vector2(side, -0.7) * u, u * 0.3, WHITE)
			_dot(on, c + Vector2(0.0, -0.1) * u, u * 0.85, WHITE)
			for side: float in [-0.3, 0.3]:
				_dot(on, c + Vector2(side, -0.25) * u, u * 0.12, back)
			on.draw_arc(
				c + Vector2(0.0, 0.05) * u, u * 0.36, 0.3, PI - 0.3, 12, back, u * 0.12, true
			)
		StickerCatalog.Sticker.SORE_FEET:
			for foot: float in [-0.5, 0.5]:
				var at: Vector2 = c + Vector2(foot, 0.25 - foot * 0.4) * u
				_dot(on, at + Vector2(0.0, 0.35) * u, u * 0.28, WHITE)
				_dot(on, at + Vector2(0.0, -0.05) * u, u * 0.34, WHITE)
				for toe: int in 3:
					_dot(on, at + Vector2(-0.26 + float(toe) * 0.26, -0.55) * u, u * 0.13, WHITE)
		StickerCatalog.Sticker.SWAP_BOX:
			on.draw_arc(c, u * 0.78, -2.8, -0.5, 16, WHITE, u * 0.22, true)
			on.draw_arc(c, u * 0.78, 0.35, 2.65, 16, WHITE, u * 0.22, true)
			for way: float in [-1.0, 1.0]:
				var head: PackedVector2Array = [
					c + Vector2(way * 0.42, way * -0.38) * u,
					c + Vector2(way * 1.15, way * -0.38) * u,
					c + Vector2(way * 0.82, way * 0.2) * u,
				]
				on.draw_colored_polygon(head, WHITE)
			on.draw_rect(Rect2(c + Vector2(-0.28, -0.28) * u, Vector2(0.56, 0.56) * u), WHITE)


## A folded blanket with a heart.
static func _blanket(on: CanvasItem, c: Vector2, u: float, back: Color) -> void:
	on.draw_rect(Rect2(c + Vector2(-0.95, -0.75) * u, Vector2(1.9, 1.55) * u), WHITE)
	on.draw_line(c + Vector2(-0.95, -0.45) * u, c + Vector2(0.95, -0.45) * u, back, u * 0.1)
	for side: float in [-0.19, 0.19]:
		_dot(on, c + Vector2(side, 0.05) * u, u * 0.24, back)
	var heart: PackedVector2Array = [
		c + Vector2(-0.4, 0.15) * u, c + Vector2(0.4, 0.15) * u, c + Vector2(0.0, 0.58) * u
	]
	on.draw_colored_polygon(heart, back)


## A ticket with notches and a percent sign.
static func _coupon(on: CanvasItem, c: Vector2, u: float, back: Color) -> void:
	on.draw_rect(Rect2(c + Vector2(-1.1, -0.62) * u, Vector2(2.2, 1.24) * u), WHITE)
	for side: float in [-1.1, 1.1]:
		_dot(on, c + Vector2(side, 0.0) * u, u * 0.26, back)
	on.draw_line(c + Vector2(-0.32, 0.4) * u, c + Vector2(0.32, -0.4) * u, back, u * 0.16, true)
	for dot: Vector2 in [Vector2(-0.38, -0.2), Vector2(0.38, 0.2)]:
		_dot(on, c + dot * u, u * 0.17, back)


static func _ruler(on: CanvasItem, c: Vector2, u: float, back: Color) -> void:
	var way: Vector2 = Vector2(0.7071, -0.7071) * u
	var side: Vector2 = Vector2(0.7071, 0.7071) * u
	on.draw_line(c - way * 1.15, c + way * 1.15, WHITE, u * 0.75, true)
	for mark: int in 6:
		var at: Vector2 = c + way * (-0.9 + float(mark) * 0.36) - side * 0.36
		var long: float = 0.42 if mark % 2 == 0 else 0.25
		on.draw_line(at, at + side * long, back, u * 0.1, true)


static func _hourglass(on: CanvasItem, c: Vector2, u: float, back: Color) -> void:
	for way: float in [-1.0, 1.0]:
		var bulb: PackedVector2Array = [
			c + Vector2(-0.65, way * 0.85) * u,
			c + Vector2(0.65, way * 0.85) * u,
			c + Vector2(0.0, way * -0.08) * u,
		]
		on.draw_colored_polygon(bulb, WHITE)
		on.draw_rect(
			Rect2(c + Vector2(-0.82, way * 0.92 - 0.11) * u, Vector2(1.64, 0.22) * u), WHITE
		)
	_dot(on, c + Vector2(0.0, 0.6) * u, u * 0.16, back)


## A brick with its stud and rays above it.
static func _stud(on: CanvasItem, c: Vector2, u: float) -> void:
	on.draw_rect(Rect2(c + Vector2(-0.95, 0.2) * u, Vector2(1.9, 0.75) * u), WHITE)
	on.draw_rect(Rect2(c + Vector2(-0.5, -0.12) * u, Vector2(1.0, 0.33) * u), WHITE)
	for ray: int in 3:
		var way: Vector2 = Vector2.from_angle(-PI * 0.5 + (float(ray) - 1.0) * 0.7) * u
		var from: Vector2 = c + Vector2(0.0, 0.1) * u
		on.draw_line(from + way * 0.5, from + way * 1.05, WHITE, u * 0.18, true)


static func _yarn(on: CanvasItem, c: Vector2, u: float, back: Color) -> void:
	var ball: Vector2 = c + Vector2(-0.12, -0.12) * u
	_dot(on, ball, u * 0.85, WHITE)
	for loop: int in 3:
		var shift: float = -0.35 + float(loop) * 0.35
		on.draw_line(
			ball + Vector2(shift - 0.35, 0.45) * u,
			ball + Vector2(shift + 0.35, -0.45) * u,
			back,
			u * 0.1,
			true
		)
	on.draw_arc(c + Vector2(0.6, 0.62) * u, u * 0.42, 0.2, PI, 12, WHITE, u * 0.17, true)


static func _hat(on: CanvasItem, c: Vector2, u: float, back: Color) -> void:
	var cone: PackedVector2Array = [
		c + Vector2(-0.75, 0.85) * u, c + Vector2(0.75, 0.85) * u, c + Vector2(0.0, -0.8) * u
	]
	on.draw_colored_polygon(cone, WHITE)
	_dot(on, c + Vector2(0.0, -0.85) * u, u * 0.25, WHITE)
	for dot: Vector2 in [Vector2(-0.3, 0.58), Vector2(0.28, 0.48), Vector2(0.0, 0.05)]:
		_dot(on, c + dot * u, u * 0.13, back)


static func _dot(on: CanvasItem, at: Vector2, radius: float, color: Color) -> void:
	on.draw_circle(at, radius, color, true, -1.0, true)
