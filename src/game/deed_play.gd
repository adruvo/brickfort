class_name DeedPlay
extends Node
## The deed of a run in the game: says it when the run begins, draws its places on the rug in chalk,
## keeps the badge up to date and warns once before a wave that would break it. The rules are in
## TdDeed.

## Blue shows on every rug of the house, and two lines say: not in here.
const CHALK: Color = Color("3a6ea5")
const EVERY: float = 0.2

var badge: DeedBadge = DeedBadge.new()

var _game: Game
var _left: float = 0.0
var _warned: int = 0
var _told: bool = false


func bind(game: Game) -> void:
	_game = game
	var pause: Button = game.hud.pause_button
	pause.get_parent().add_child(badge)
	pause.get_parent().move_child(badge, 0)
	badge.refresh(game.sim)
	var bound: bool = DeedCatalog.is_valid(TdDeed.of(game.sim))
	set_process(badge.visible)
	if not bound:
		return
	_draw_places()
	if game.sim.wave == 1:
		game.hud.banner(words(game.sim, tr), 7.0)


## "The short way: the way never has more than 30 steps." "" without a deed.
static func words(sim: TdSim, translate: Callable) -> String:
	var deed: int = TdDeed.of(sim)
	if not DeedCatalog.is_valid(deed):
		return ""
	return (
		"%s: %s"
		% [translate.call(DeedCatalog.name_key(deed)), translate.call(DeedCatalog.text_key(deed))]
	)


## Asks once in every build phase before a start that would break the promise.
func warns() -> bool:
	if _warned == _game.sim.wave or not TdDeed.would_break(_game.sim):
		return false
	_warned = _game.sim.wave
	Audio.play_ui(&"ui_error")
	var promise: String = tr(DeedCatalog.name_key(TdDeed.of(_game.sim)))
	_game.hud.banner(tr("DEED_WARN").format({"deed": promise}), 5.0)
	return true


func _process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left = EVERY
	badge.refresh(_game.sim)
	if not DeedCatalog.is_valid(TdDeed.of(_game.sim)):
		return
	if not _told and not TdDeed.is_kept(_game.sim):
		_told = true
		_game.hud.banner(tr("DEED_LOST"), 4.0)


func _draw_places() -> void:
	var cells: Array[Vector2i] = DeedCatalog.marks(TdDeed.of(_game.sim), _game.sim.grid.stops)
	if cells.is_empty():
		return
	var kit: MeshKit = MeshKit.new()
	Chalk.outline(kit, cells, CHALK, 0.09)
	Chalk.outline(kit, cells, CHALK, -0.05)
	var lines: MeshInstance3D = RoomDecor.add(
		_game.room, kit.commit(), GameMaterials.surface(), false
	)
	lines.name = "DeedPlaces"
	lines.position.y = 0.012
