class_name ScreenFit
extends RefCounted
## Picks the layout base size from the window shape, so the same project runs in
## portrait (phones) and landscape (desktop, Steam Deck).

const LANDSCAPE: Vector2i = Vector2i(1920, 1080)
const PORTRAIT: Vector2i = Vector2i(1080, 1920)


static func is_portrait(size: Vector2) -> bool:
	return size.y > size.x * 1.05


static func base_size(window_size: Vector2) -> Vector2i:
	return PORTRAIT if is_portrait(window_size) else LANDSCAPE


## Applies the base size to the window. Returns true when it changed.
static func apply(window: Window) -> bool:
	var wanted: Vector2i = base_size(Vector2(window.size))
	if window.content_scale_size == wanted:
		return false
	window.content_scale_size = wanted
	return true
