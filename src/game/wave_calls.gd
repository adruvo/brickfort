class_name WaveCalls
extends Node
## Nobody waits for the next bug: the button "next wave now" beside the speed during a wave
## (TdCall), and the setting that starts the next wave by itself once nothing is left to choose.

## So long the player can look at the rug before a wave starts by itself.
const AUTO_SECONDS: float = 6.0
const TOAST: float = 3.0
const WORDS: Array[String] = ["CALL_NEXT", "CALL_REST", "CALL_NEXT", "CALL_DRIVE"]
const TOLD: Array[String] = ["", "CALL_TOLD_REST", "CALL_TOLD_NEXT", "CALL_TOLD_DRIVE"]

var button: Button = Button.new()

var _game: Game
var _offer: int = -1
var _coins: int = -1
var _left: float = AUTO_SECONDS


func bind(game: Game) -> void:
	_game = game
	button.name = "Call"
	button.theme_type_variation = &"PrimaryButton"
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.visible = false
	button.pressed.connect(call_now)
	game.hud.pace_button.add_sibling(button)


func _process(delta: float) -> void:
	_show_offer()
	_count_down(delta)


## Any touch of the player gives the full time back.
func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseMotion) and event.is_pressed():
		_left = AUTO_SECONDS


func call_now() -> void:
	var sim: TdSim = _game.sim
	var what: TdCall.Offer = sim.calls.offer(sim)
	var paid: int = sim.call_now()
	if paid <= 0:
		return
	GameSfx.play(&"coin", 0.05)
	_game.hud.banner(tr(TOLD[what]).format({"coins": paid}), TOAST)
	_game.hud.refresh(sim)


## Seconds until the wave starts by itself, 0 when it does not.
func seconds_left() -> float:
	return _left if _may_start() else 0.0


## The button is there in every wave and only lights up: nothing in the tray jumps.
func _show_offer() -> void:
	var sim: TdSim = _game.sim
	button.visible = sim.phase == TdSim.Phase.WAVE and not sim.plan.is_puzzle()
	if not button.visible:
		_offer = -1
		return
	var offer: int = sim.calls.offer(sim)
	var coins: int = sim.calls.coins(sim)
	if offer == _offer and coins == _coins:
		return
	_offer = offer
	_coins = coins
	button.disabled = offer == TdCall.Offer.NONE
	button.text = tr(WORDS[offer]) + ("" if button.disabled else " +%d" % coins)
	button.custom_minimum_size.y = _game.hud.pace_button.custom_minimum_size.y


func _count_down(delta: float) -> void:
	if not _may_start():
		_left = AUTO_SECONDS
		return
	_left -= delta
	if _left <= 0.0:
		_left = AUTO_SECONDS
		_game.start_wave()
		return
	var words: String = tr("HUD_START").format({"wave": _game.sim.wave})
	_game.hud.start_button.text = "%s (%d)" % [words, ceili(_left)]


## Is everything done that a build phase asks for? The first wave always waits for the player.
func _may_start() -> bool:
	var sim: TdSim = _game.sim
	if not Settings.data.auto_start or sim.phase != TdSim.Phase.BUILD or sim.plan.is_puzzle():
		return false
	if sim.wave < 2 or sim.brick_picks > 0 or sim.cards.is_choosing(sim) or TdKit.is_open(sim):
		return false
	if _game.is_choosing() or _game.is_pause_open() or _game.results() != null:
		return false
	return _game.build.mode == BuildInput.Mode.IDLE and _game.hud.selected == null
