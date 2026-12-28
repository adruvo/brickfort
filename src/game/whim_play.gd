class_name WhimPlay
extends RefCounted
## Tells of a whim that wakes in the middle of a run (WavePlan.wakes): two waves before the house
## stirs, and when it wakes its name and its rule cross the room like a guest.

const TONE: Color = Color("c9924a")
const SECONDS: float = 5.0


static func after_wave(game: Game) -> void:
	var sim: TdSim = game.sim
	if sim.plan.whims.is_empty() or sim.is_over():
		return
	var whim: int = sim.plan.whims[-1]
	var title: String = game.tr(WhimCatalog.name_key(whim))
	var text: String = game.tr(WhimCatalog.text_key(whim))
	if TdWhims.woke(sim.plan, sim.wave):
		GameSfx.play(&"boss_arrive", 0.0)
		MomentCard.over(game.hud, [title, text], TONE, null, SECONDS, false)
	elif sim.plan.wakes > 1 and sim.wave == sim.plan.wakes - WhimCatalog.NOTICE:
		GameSfx.play(&"guest_in", 0.0)
		var values: Dictionary[String, String] = {
			"wave": str(sim.plan.wakes), "whim": title, "rule": text
		}
		game.hud.banner(game.tr("TOAST_WHIM_SOON").format(values), 8.0)
