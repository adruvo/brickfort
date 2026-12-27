class_name WindowWatch
extends Node
## Tells when nobody looks at the run any more: the window lost the focus, the app went to the
## background, or the window was made small. The last one is asked for, because a window that had no
## focus before sends nothing when it goes away.

signal gone

## Seconds between two looks at the window.
const EVERY: float = 0.25

## Is the window small now? The tests put another answer here.
var is_small: Callable = _is_minimized

var _left: float = EVERY


func _process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left = EVERY
	if is_small.call():
		_tell()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_tell()


func _tell() -> void:
	if not DevTools.is_automated():
		# Deferred: the tree cannot take the pause menu while it passes a notification on.
		gone.emit.call_deferred()


func _is_minimized() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED
