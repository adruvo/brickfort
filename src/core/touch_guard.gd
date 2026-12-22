class_name TouchGuard
extends RefCounted
## Keeps the real mouse out of a touch. Godot turns a finger into a mouse for the controls. On a
## computer with a touch screen the system pointer rests somewhere else and still reports itself
## (Windows does so whenever a window opens or closes, without anybody moving it). Such a report
## between finger down and finger up told the pressed button that the pointer had left it, and the
## tap was lost; a brick under the finger jumped to the pointer. While a finger is down the real
## pointer is ignored.

var _fingers: Dictionary[int, bool] = {}


## Looks at every event in order. True when it comes from the real mouse during a touch and must
## go nowhere. Asking twice about one event gives the same answer.
func blocks(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed:
			_fingers[touch.index] = true
		else:
			_fingers.erase(touch.index)
		return false
	if _fingers.is_empty() or event.device == InputEvent.DEVICE_ID_EMULATION:
		return false
	if event is InputEventMouseButton:
		# Somebody really clicks: a finger whose end was never told must not lock the mouse.
		_fingers.clear()
		return false
	return event is InputEventMouseMotion


## The window lost the focus: the end of a touch may never be told.
func release() -> void:
	_fingers.clear()
