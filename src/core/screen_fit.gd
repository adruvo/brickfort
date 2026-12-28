class_name ScreenFit
extends RefCounted
## Picks the layout base size from the window shape, so the same project runs in
## portrait (phones) and landscape (desktop, Steam Deck).

const LANDSCAPE: Vector2i = Vector2i(1920, 1080)
const PORTRAIT: Vector2i = Vector2i(1080, 1920)
## A window on its side that is lower than this is a phone, in points (a finger is 44 of them).
const PHONE_HIGH: float = 520.0
## No phone is narrower on its side; a smaller window is only squeezed together.
const PHONE_LONG: float = 480.0

## Points per pixel for tests and tools, 0 asks the system.
static var forced_density: float = 0.0


static func is_portrait(size: Vector2) -> bool:
	return size.y > size.x * 1.05


static func base_size(window_size: Vector2) -> Vector2i:
	return PORTRAIT if is_portrait(window_size) else LANDSCAPE


## Upright always (phones), on its side only as low as a phone.
static func is_small(size: Vector2, density: float) -> bool:
	var points: Vector2 = size / maxf(density, 0.1)
	return is_portrait(size) or (points.y < PHONE_HIGH and points.x >= PHONE_LONG)


## Pixels of the screen in one point.
static func density() -> float:
	if forced_density > 0.0:
		return forced_density
	if not OS.has_feature("mobile"):
		return 1.0
	if OS.has_feature("ios"):
		return DisplayServer.screen_get_scale()
	return float(DisplayServer.screen_get_dpi()) / 160.0


## Applies the base size to the window. Returns true when it changed.
static func apply(window: Window) -> bool:
	var wanted: Vector2i = base_size(Vector2(window.size))
	if window.is_inside_tree():
		Letters.fit(window.get_tree(), is_small(Vector2(window.size), density()))
	if window.content_scale_size == wanted:
		return false
	window.content_scale_size = wanted
	return true
