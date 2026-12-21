class_name InputGlyphs
extends RefCounted
## Text glyphs for input hints, chosen by the device the player used last.
## Replace the text with icon textures per game if wanted; the lookup stays the same.

enum Device { KEYBOARD, GAMEPAD, TOUCH }
## Which labels the buttons of the last used gamepad carry. Godot numbers the buttons by
## place (A is the bottom one), the labels differ by maker.
enum Pad { XBOX, PLAYSTATION, NINTENDO, STEAM_DECK }

## Not an action of the input map: the four directions as one hint.
const MOVE: StringName = &"move"
const MOVE_ACTIONS: Array[StringName] = [&"move_up", &"move_left", &"move_down", &"move_right"]
const STICK_DEADZONE: float = 0.5
const PHONE_KEYS: Array[Key] = [KEY_BACK, KEY_MENU, KEY_VOLUMEDOWN, KEY_VOLUMEUP, KEY_VOLUMEMUTE]
const PAD_BUTTONS: Dictionary[int, String] = {
	JOY_BUTTON_A: "A",
	JOY_BUTTON_B: "B",
	JOY_BUTTON_X: "X",
	JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_SHOULDER: "LB",
	JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "LS",
	JOY_BUTTON_RIGHT_STICK: "RS",
	JOY_BUTTON_DPAD_UP: "D-Up",
	JOY_BUTTON_DPAD_DOWN: "D-Down",
	JOY_BUTTON_DPAD_LEFT: "D-Left",
	JOY_BUTTON_DPAD_RIGHT: "D-Right",
}
## Labels that differ from the Xbox ones, by family.
const PAD_LABELS: Dictionary[int, Dictionary] = {
	Pad.PLAYSTATION:
	{
		JOY_BUTTON_A: "Cross",
		JOY_BUTTON_B: "Circle",
		JOY_BUTTON_X: "Square",
		JOY_BUTTON_Y: "Triangle",
		JOY_BUTTON_BACK: "Share",
		JOY_BUTTON_START: "Options",
		JOY_BUTTON_LEFT_SHOULDER: "L1",
		JOY_BUTTON_RIGHT_SHOULDER: "R1",
		JOY_BUTTON_LEFT_STICK: "L3",
		JOY_BUTTON_RIGHT_STICK: "R3",
	},
	Pad.NINTENDO:
	{
		JOY_BUTTON_A: "B",
		JOY_BUTTON_B: "A",
		JOY_BUTTON_X: "Y",
		JOY_BUTTON_Y: "X",
		JOY_BUTTON_BACK: "-",
		JOY_BUTTON_START: "+",
		JOY_BUTTON_LEFT_SHOULDER: "L",
		JOY_BUTTON_RIGHT_SHOULDER: "R",
	},
	Pad.STEAM_DECK:
	{
		JOY_BUTTON_BACK: "View",
		JOY_BUTTON_START: "Menu",
		JOY_BUTTON_LEFT_SHOULDER: "L1",
		JOY_BUTTON_RIGHT_SHOULDER: "R1",
		JOY_BUTTON_LEFT_STICK: "L3",
		JOY_BUTTON_RIGHT_STICK: "R3",
	},
}
const TRIGGERS: Dictionary[int, PackedStringArray] = {
	Pad.XBOX: ["LT", "RT"],
	Pad.PLAYSTATION: ["L2", "R2"],
	Pad.NINTENDO: ["ZL", "ZR"],
	Pad.STEAM_DECK: ["L2", "R2"],
}

## The family of the gamepad used last. InputHints sets it.
static var pad: int = Pad.XBOX


## Device an event belongs to, or -1 when the event should not switch hints (mouse motion,
## stick noise, the mouse click Godot makes from a touch).
static func device_for_event(event: InputEvent) -> int:
	if event is InputEventKey:
		# Phones send their own buttons as keys; that does not mean a keyboard is there.
		var key: InputEventKey = event
		return -1 if key.keycode in PHONE_KEYS else Device.KEYBOARD
	if event is InputEventJoypadButton:
		return Device.GAMEPAD
	if event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event
		return Device.GAMEPAD if absf(motion.axis_value) >= STICK_DEADZONE else -1
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return Device.TOUCH
	if event is InputEventMouseButton:
		return -1 if event.device == InputEvent.DEVICE_ID_EMULATION else Device.KEYBOARD
	return -1


## The label family of a gamepad from the name the driver gives it. A Steam Deck shows its
## own pad to games as an Xbox pad, so the environment of Steam is asked first.
static func pad_for(joy_name: String, on_deck: bool = false) -> int:
	if on_deck:
		return Pad.STEAM_DECK
	var lower: String = joy_name.to_lower()
	if lower.contains("steam deck"):
		return Pad.STEAM_DECK
	for word: String in ["playstation", "dualshock", "dualsense", "ps3", "ps4", "ps5", "sony"]:
		if lower.contains(word):
			return Pad.PLAYSTATION
	for word: String in ["nintendo", "switch", "joy-con", "pro controller"]:
		if lower.contains(word):
			return Pad.NINTENDO
	return Pad.XBOX


## Short label for one event, for example "Space", "A" or "LS Left".
static func event_text(event: InputEvent) -> String:
	if event is InputEventKey:
		var key: InputEventKey = event
		var code: Key = key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
		return OS.get_keycode_string(code)
	if event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event
		var fallback: String = "Btn %d" % button.button_index
		var labels: Dictionary = PAD_LABELS.get(pad, {})
		if labels.has(button.button_index):
			return str(labels[button.button_index])
		return PAD_BUTTONS.get(button.button_index, fallback)
	if event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event
		var stick: String = "LS" if motion.axis <= JOY_AXIS_LEFT_Y else "RS"
		var triggers: PackedStringArray = TRIGGERS.get(pad, TRIGGERS[Pad.XBOX])
		if motion.axis == JOY_AXIS_TRIGGER_LEFT:
			return triggers[0]
		if motion.axis == JOY_AXIS_TRIGGER_RIGHT:
			return triggers[1]
		var horizontal: bool = motion.axis == JOY_AXIS_LEFT_X or motion.axis == JOY_AXIS_RIGHT_X
		if horizontal:
			return stick + (" Left" if motion.axis_value < 0.0 else " Right")
		return stick + (" Up" if motion.axis_value < 0.0 else " Down")
	if event is InputEventMouseButton:
		var mouse: InputEventMouseButton = event
		return "Mouse %d" % mouse.button_index
	return ""


## Glyph of the first binding of an action that matches the device. Empty for touch or
## when nothing is bound.
static func action_text(action: StringName, device: int) -> String:
	if action == MOVE:
		return _move_text(device)
	if device == Device.TOUCH or not InputMap.has_action(action):
		return ""
	for event: InputEvent in InputMap.action_get_events(action):
		var is_pad: bool = event is InputEventJoypadButton or event is InputEventJoypadMotion
		if device == Device.GAMEPAD and is_pad:
			return event_text(event)
		if device == Device.KEYBOARD and event is InputEventKey:
			return event_text(event)
	return ""


## "D-Pad" on a gamepad, the four keys on a keyboard ("WASD", or "Up/Left/..." for long names).
static func _move_text(device: int) -> String:
	if device == Device.GAMEPAD:
		return "D-Pad"
	var keys: PackedStringArray = PackedStringArray()
	var longest: int = 0
	for action: StringName in MOVE_ACTIONS:
		var key: String = action_text(action, device)
		if not key.is_empty():
			keys.append(key)
			longest = maxi(longest, key.length())
	return ("" if longest <= 1 else "/").join(keys)
