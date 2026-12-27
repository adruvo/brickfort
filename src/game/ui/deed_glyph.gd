class_name DeedGlyph
extends RefCounted
## Every deed as a small drawing in one ink, for the page of the rooms and the badge in a run.


## u: half of its height.
static func paint(on: CanvasItem, deed: int, c: Vector2, u: float, ink: Color) -> void:
	var dim: Color = Color(ink, ink.a * 0.45)
	if DeedCatalog.has_area(deed) and deed != DeedCatalog.Deed.PARKING:
		_area(on, deed, c, u, ink, dim)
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
		DeedCatalog.Deed.SCALES:
			on.draw_line(c + Vector2(-0.8, -0.4) * u, c + Vector2(0.8, -0.4) * u, ink, 4.0)
			on.draw_line(c + Vector2(0.0, -0.4) * u, c + Vector2(0.0, 0.85) * u, dim, 4.0)
			for x: float in [-0.8, 0.8]:
				on.draw_arc(c + Vector2(x * 0.75, -0.1) * u, u * 0.3, 0.0, PI, 12, ink, 4.0, true)
		DeedCatalog.Deed.PARKING:
			_box(on, c + Vector2(0.0, -0.1) * u, u * 0.4, ink)
			on.draw_arc(c + Vector2(0.0, -0.1) * u, u * 0.85, 0.0, TAU, 28, dim, 4.0, true)


## The rug as small cells, the ones that stay free in full ink.
static func _area(on: CanvasItem, deed: int, c: Vector2, u: float, ink: Color, dim: Color) -> void:
	var cell: float = u * 1.9 / float(TdGrid.HEIGHT)
	var corner: Vector2 = c - Vector2(TdGrid.WIDTH, TdGrid.HEIGHT) * cell * 0.5
	for index: int in TdGrid.SIZE:
		var at: Vector2i = TdGrid.cell_of(index)
		var barred: bool = DeedCatalog.bars_brick(deed, at, [])
		var place: Rect2 = Rect2(corner + Vector2(at) * cell, Vector2.ONE * cell)
		on.draw_rect(place.grow(-0.3), ink if barred else Color(dim, dim.a * 0.35))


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
