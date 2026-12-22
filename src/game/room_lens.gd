class_name RoomLens
extends ColorRect
## Darker corners over the 3D room and, on high quality, a soft blur toward the near and the far
## edge, which makes the room look as small as a toy box. Sits between the room and the HUD.

var _sharp: Vector2 = Vector2.ZERO


## sharp: the part of the screen height that stays sharp (0 is the top).
static func create(sharp: Vector2 = Vector2(0.13, 0.88)) -> RoomLens:
	var lens: RoomLens = RoomLens.new()
	lens.name = "Lens"
	lens.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lens._sharp = sharp
	return lens


func _ready() -> void:
	Events.setting_changed.connect(_on_setting)
	_apply()


func _on_setting(key: StringName) -> void:
	if key == &"high_quality" or key == &"":
		_apply()


func _apply() -> void:
	var high: bool = Settings.data.high_quality
	material = GameMaterials.special(
		GameMaterials.LENS if high else GameMaterials.VIGNETTE,
		{"sharp_from": _sharp.x, "sharp_to": _sharp.y} if high else {}
	)
