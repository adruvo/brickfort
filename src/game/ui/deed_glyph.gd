class_name DeedGlyph
extends RefCounted
## Every promise as a small drawing in one ink, for the page of the rooms and the badge in a run.


## u: half of its height.
static func paint(on: CanvasItem, deed: int, c: Vector2, u: float, ink: Color) -> void:
	var dim: Color = Color(ink, ink.a * 0.45)
	if DeedCatalog.has_area(deed):
		_place(on, deed, c, u, ink)
		return
	match deed:
		DeedCatalog.Deed.SHORT_WAY:
			_way(on, c, u, ink, [Vector2(-0.5, -0.9), Vector2(-0.5, 0.0), Vector2(0.5, 0.0)])
			_box(on, c + Vector2(0.5, 0.45) * u, u * 0.36, ink)
		DeedCatalog.Deed.ISLANDS:
			for at: Vector2 in [Vector2(-0.5, -0.6), Vector2(0.5, -0.1), Vector2(-0.35, 0.6)]:
				_box(on, c + at * u, u * 0.3, ink)
		DeedCatalog.Deed.DRY_FEET:
			_belt(on, c, u, dim)
			on.draw_line(c + Vector2(-0.7, 0.8) * u, c + Vector2(0.7, -0.8) * u, ink, 5.0, true)
		DeedCatalog.Deed.HANDFUL:
			for spot: int in DeedCatalog.LIMIT[deed]:
				@warning_ignore("integer_division")
				var at: Vector2 = Vector2(spot % 3 - 1.0, spot / 3 - 1.5) * 0.54
				on.draw_circle(c + at * u, u * 0.19, ink, true, -1.0, true)
		DeedCatalog.Deed.HALF_WOUND:
			# The two lamps of a toy, one of them out.
			_box(on, c + Vector2(0.0, -0.25) * u, u * 0.5, ink)
			on.draw_circle(c + Vector2(-0.35, 0.7) * u, u * 0.2, ink, true, -1.0, true)
			on.draw_arc(c + Vector2(0.35, 0.7) * u, u * 0.18, 0.0, TAU, 18, dim, 4.0, true)
		DeedCatalog.Deed.TWO_EACH:
			for x: float in [-0.42, 0.42]:
				_box(on, c + Vector2(x, -0.45) * u, u * 0.3, ink)
				on.draw_circle(c + Vector2(x, 0.5) * u, u * 0.33, ink, true, -1.0, true)
		DeedCatalog.Deed.FOUR_KINDS:
			_box(on, c + Vector2(-0.5, 0.45) * u, u * 0.3, ink)
			on.draw_circle(c + Vector2(0.5, 0.45) * u, u * 0.34, ink, true, -1.0, true)
			on.draw_arc(c + Vector2(0.5, -0.45) * u, u * 0.28, 0.0, TAU, 20, ink, 4.0, true)
			var roof: PackedVector2Array = [
				c + Vector2(-0.5, -0.85) * u,
				c + Vector2(-0.12, -0.15) * u,
				c + Vector2(-0.88, -0.15) * u
			]
			on.draw_colored_polygon(roof, ink)
		DeedCatalog.Deed.OFF_DUTY:
			# The tall hat of a soldier, struck out.
			on.draw_colored_polygon(
				_points(c, u, [-0.42, -0.85, 0.42, -0.85, 0.34, 0.4, -0.34, 0.4]), ink
			)
			on.draw_line(c + Vector2(-0.62, 0.58) * u, c + Vector2(0.62, 0.58) * u, ink, u * 0.2)
			var slash: Color = ThemeBuilder.SLATE.darkened(0.3)
			on.draw_line(c + Vector2(-0.8, 0.9) * u, c + Vector2(0.8, -0.9) * u, slash, u * 0.42)
			on.draw_line(c + Vector2(-0.8, 0.9) * u, c + Vector2(0.8, -0.9) * u, ink, u * 0.15)


## A place that stays free: the thing that stands there.
static func _place(on: CanvasItem, deed: int, c: Vector2, u: float, ink: Color) -> void:
	var thick: float = u * 0.17
	match deed:
		DeedCatalog.Deed.PANTRY:
			# A door that stands open: its frame and the leaf.
			var frame: PackedVector2Array = _points(
				c, u, [-0.65, 0.9, -0.65, -0.9, 0.65, -0.9, 0.65, 0.9]
			)
			on.draw_polyline(frame, ink, thick, true)
			on.draw_colored_polygon(
				_points(c, u, [-0.42, -0.66, 0.2, -0.4, 0.2, 1.0, -0.42, 0.9]), ink
			)
		DeedCatalog.Deed.CLEAN_EDGE:
			# A broom.
			on.draw_line(c + Vector2(0.75, -0.95) * u, c + Vector2(-0.1, 0.1) * u, ink, thick, true)
			on.draw_colored_polygon(
				_points(c, u, [-0.4, -0.15, 0.2, 0.35, -0.2, 1.0, -0.95, 0.4]), ink
			)
		DeedCatalog.Deed.TUB:
			on.draw_line(c + Vector2(-1.0, 0.0) * u, c + Vector2(1.0, 0.0) * u, ink, thick, true)
			on.draw_colored_polygon(
				_points(
					c, u, [-0.85, 0.0, 0.85, 0.0, 0.7, 0.55, 0.4, 0.72, -0.4, 0.72, -0.7, 0.55]
				),
				ink
			)
			var tap: PackedVector2Array = _points(
				c, u, [0.7, 0.0, 0.7, -0.75, 0.3, -0.75, 0.3, -0.5]
			)
			on.draw_polyline(tap, ink, thick, true)
			for x: float in [-0.45, 0.45]:
				on.draw_line(c + Vector2(x, 0.6) * u, c + Vector2(x, 0.95) * u, ink, thick, true)
		DeedCatalog.Deed.HALF:
			# A window in a slope.
			var pane: PackedVector2Array = _points(
				c, u, [-0.45, -0.8, 0.95, -0.8, 0.45, 0.8, -0.95, 0.8, -0.45, -0.8]
			)
			on.draw_polyline(pane, ink, thick, true)
			on.draw_line(c + Vector2(-0.7, 0.0) * u, c + Vector2(0.7, 0.0) * u, ink, thick, true)
			on.draw_line(c + Vector2(0.25, -0.8) * u, c + Vector2(-0.25, 0.8) * u, ink, thick, true)
		DeedCatalog.Deed.PARKING:
			# The letter of a car park, struck out.
			on.draw_arc(c, u * 0.92, 0.0, TAU, 32, ink, thick, true)
			on.draw_line(
				c + Vector2(-0.22, -0.5) * u, c + Vector2(-0.22, 0.5) * u, ink, thick, true
			)
			on.draw_arc(
				c + Vector2(-0.15, -0.2) * u, u * 0.3, -PI * 0.5, PI * 0.5, 12, ink, thick, true
			)
			on.draw_line(
				c + Vector2(-0.62, 0.62) * u, c + Vector2(0.62, -0.62) * u, ink, thick, true
			)
		DeedCatalog.Deed.TERRACE:
			# A sunshade over the boards.
			var shade: PackedVector2Array = PackedVector2Array()
			for step: int in 13:
				shade.append(
					c + Vector2(0.0, -0.1) * u + Vector2.LEFT.rotated(PI * step / 12.0) * u * 0.85
				)
			on.draw_colored_polygon(shade, ink)
			on.draw_line(c + Vector2(0.0, -0.2) * u, c + Vector2(0.0, 0.8) * u, ink, thick, true)
			on.draw_line(c + Vector2(-0.8, 0.88) * u, c + Vector2(0.8, 0.88) * u, ink, thick, true)
		DeedCatalog.Deed.DRY_GUNS:
			# A gun barrel on its wheel, over the water.
			on.draw_line(
				c + Vector2(-0.5, 0.0) * u, c + Vector2(0.8, -0.6) * u, ink, u * 0.36, true
			)
			on.draw_circle(c + Vector2(-0.35, 0.1) * u, u * 0.36, ink, true, -1.0, true)
			_wave(on, c + Vector2(0.0, 0.8) * u, u, ink, thick)
		DeedCatalog.Deed.LANDLUBBERS:
			# A boot on dry ground.
			on.draw_colored_polygon(
				_points(c, u, [-0.4, -1.0, 0.2, -1.0, 0.2, 0.0, 0.8, 0.2, 0.8, 0.5, -0.4, 0.5]), ink
			)
			on.draw_line(c + Vector2(-0.9, 0.85) * u, c + Vector2(0.9, 0.85) * u, ink, thick, true)
		DeedCatalog.Deed.HANDS_OFF:
			# A brick with an arrow up, struck out.
			on.draw_rect(Rect2(c + Vector2(-0.7, 0.3) * u, Vector2(1.4, 0.6) * u), ink)
			on.draw_line(c + Vector2(0.0, 0.2) * u, c + Vector2(0.0, -0.9) * u, ink, thick, true)
			for side: float in [-1.0, 1.0]:
				var barb: Vector2 = c + Vector2(side * 0.35, -0.5) * u
				on.draw_line(c + Vector2(0.0, -0.9) * u, barb, ink, thick, true)
			on.draw_line(
				c + Vector2(-0.95, 0.95) * u, c + Vector2(0.95, -0.95) * u, ink, thick, true
			)
		DeedCatalog.Deed.PATCH:
			# A carrot.
			on.draw_colored_polygon(
				_points(
					c, u, [-0.42, -0.25, 0.0, -0.4, 0.42, -0.25, 0.28, 0.3, 0.0, 1.0, -0.28, 0.3]
				),
				ink
			)
			for x: float in [-0.45, 0.0, 0.45]:
				var top: Vector2 = c + Vector2(x, -1.0 + absf(x) * 0.3) * u
				on.draw_line(c + Vector2(0.0, -0.35) * u, top, ink, thick, true)


static func _wave(on: CanvasItem, middle: Vector2, u: float, ink: Color, thick: float) -> void:
	var line: PackedVector2Array = PackedVector2Array()
	for step: int in 17:
		var t: float = float(step) / 16.0
		line.append(middle + Vector2(t * 2.0 - 1.0, sin(t * TAU * 2.0) * 0.12) * u)
	on.draw_polyline(line, ink, thick, true)


## Pairs of numbers as points around the middle.
static func _points(c: Vector2, u: float, numbers: Array[float]) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in range(0, numbers.size(), 2):
		points.append(c + Vector2(numbers[index], numbers[index + 1]) * u)
	return points


static func _box(on: CanvasItem, c: Vector2, half: float, ink: Color) -> void:
	on.draw_rect(Rect2(c - Vector2.ONE * half, Vector2.ONE * half * 2.0), ink)


static func _belt(on: CanvasItem, c: Vector2, u: float, ink: Color) -> void:
	for y: float in [-0.45, 0.35]:
		on.draw_line(c + Vector2(-0.9, y) * u, c + Vector2(0.9, y) * u, ink, 4.0)


## A line with a head at its end.
static func _way(on: CanvasItem, c: Vector2, u: float, ink: Color, points: Array[Vector2]) -> void:
	var line: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		line.append(c + point * u)
	on.draw_polyline(line, ink, 4.0, true)
	var end: Vector2 = line[-1]
	var way: Vector2 = (end - line[-2]).normalized() * u * 0.26
	for side: float in [-1.0, 1.0]:
		on.draw_line(end, end - way + way.orthogonal() * side, ink, 4.0, true)
