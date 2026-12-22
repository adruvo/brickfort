extends Node
## Tracks which input device the player used last so hints can show the right glyphs.

var device: int = InputGlyphs.Device.KEYBOARD
## Set while the Mobile autoload sends a key that no keyboard sent (Android back).
var locked: bool = false
## Keeps the real mouse out while a finger is down. The game asks it too: scenes get events first.
var guard: TouchGuard = TouchGuard.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.is_touchscreen_available() and OS.has_feature("mobile"):
		device = InputGlyphs.Device.TOUCH


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		guard.release()


func _input(event: InputEvent) -> void:
	if guard.blocks(event):
		get_viewport().set_input_as_handled()
		return
	if locked:
		return
	var seen: int = InputGlyphs.device_for_event(event)
	if seen == InputGlyphs.Device.GAMEPAD:
		_note_pad(event.device)
	if seen >= 0:
		set_device(seen)


## Button labels of the pad that was used, Steam Deck first (Steam sets SteamDeck=1).
func _note_pad(joy: int) -> void:
	var on_deck: bool = OS.get_environment("SteamDeck") == "1"
	var family: int = InputGlyphs.pad_for(Input.get_joy_name(joy), on_deck)
	if family == InputGlyphs.pad:
		return
	InputGlyphs.pad = family
	Events.input_device_changed.emit(device)


func set_device(new_device: int) -> void:
	if new_device == device:
		return
	device = new_device
	Events.input_device_changed.emit(device)


## Glyph text for an action on the current device, for example "Enter" or "A".
func glyph(action: StringName) -> String:
	return InputGlyphs.action_text(action, device)
