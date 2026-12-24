class_name HoleButton
extends Button
## Stands beside the start button while the card with two doors is played: shuts one hole of the
## wave, then the other, then opens both again. The lock in the room shows which one it is.


func _init() -> void:
	name = "Holes"
	theme_type_variation = &"SmallButton"
	custom_minimum_size.x = 236.0
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	add_theme_font_size_override("font_size", 24)
	visible = false


## free: nothing else has the attention of the player.
func refresh(sim: TdSim, free: bool) -> void:
	visible = free and sim.cards.can_shut(sim)
	if not visible:
		return
	var shut: int = sim.cards.shut_hole()
	if shut < 0:
		text = tr("HOLE_SHUT")
	elif shut < TdGrid.ENTRY_COUNT - 1:
		text = tr("HOLE_OTHER")
	else:
		text = tr("HOLE_OPEN")


## Which hole is shut after the next press, -1 for none.
static func next(sim: TdSim) -> int:
	var after: int = sim.cards.shut_hole() + 1
	return after if after < TdGrid.ENTRY_COUNT else -1
