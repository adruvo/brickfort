class_name WhimGlyph
extends RefCounted
## Every whim of the house as a small drawing in one ink, beside the promises (DeedGlyph).


## u: half of its height.
static func paint(on: CanvasItem, whim: int, c: Vector2, u: float, ink: Color) -> void:
	var thick: float = u * 0.17
	match whim:
		WhimCatalog.Whim.BISCUIT:
			on.draw_arc(c, u * 0.82, 0.0, TAU, 32, ink, thick, true)
			for tooth: int in 12:
				var way: Vector2 = Vector2.RIGHT.rotated(TAU * float(tooth) / 12.0)
				on.draw_circle(c + way * u * 0.92, u * 0.13, ink, true, -1.0, true)
			for hole: Vector2 in [
				Vector2(-0.3, -0.25), Vector2(0.3, -0.25), Vector2(-0.3, 0.3), Vector2(0.3, 0.3)
			]:
				on.draw_circle(c + hole * u, u * 0.11, ink, true, -1.0, true)
		WhimCatalog.Whim.QUARREL:
			# Two blocks side by side and a spark between them.
			for side: float in [-1.0, 1.0]:
				var block: Rect2 = Rect2(
					c + Vector2(side * 0.66 - 0.3, -0.05) * u, Vector2(0.6, 0.9) * u
				)
				on.draw_rect(block, ink)
			var spark: PackedVector2Array = [
				c + Vector2(0.18, -1.0) * u,
				c + Vector2(-0.16, -0.62) * u,
				c + Vector2(0.14, -0.5) * u,
				c + Vector2(-0.12, -0.1) * u
			]
			on.draw_polyline(spark, ink, thick * 0.8, true)
		WhimCatalog.Whim.MOONLIGHT:
			on.draw_colored_polygon(_moon(c + Vector2(-0.1, 0.0) * u, u * 0.9), ink)
			for star: Vector2 in [Vector2(0.55, -0.5), Vector2(0.75, 0.15)]:
				on.draw_circle(c + star * u, u * 0.12, ink, true, -1.0, true)
		WhimCatalog.Whim.SCENT:
			# Three waves that rise from the floor.
			for x: float in [-0.55, 0.0, 0.55]:
				var line: PackedVector2Array = PackedVector2Array()
				for step: int in 13:
					var y: float = 0.55 - 1.4 * float(step) / 12.0
					line.append(c + Vector2(x + sin(float(step) * 0.8) * 0.13, y) * u)
				on.draw_polyline(line, ink, thick, true)
			on.draw_line(
				c + Vector2(-0.85, 0.85) * u, c + Vector2(0.85, 0.85) * u, ink, thick, true
			)


static func _moon(c: Vector2, u: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for step: int in 17:
		points.append(c + Vector2.RIGHT.rotated(0.9 + (TAU - 1.8) * float(step) / 16.0) * u)
	for step: int in range(15, 0, -1):
		var way: Vector2 = Vector2.RIGHT.rotated(1.25 + (TAU - 2.5) * float(step) / 16.0)
		points.append(c + Vector2(0.38, 0.0) * u + way * u * 0.76)
	return points
