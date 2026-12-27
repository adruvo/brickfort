class_name EveningPlay
extends Node
## The cards of an evening in the game: puts the two of a choice on the table, tells of guests, and
## gives the events of the cards their sounds and words.

const GUEST_TONE: Color = Color("6a5a8c")
## Seconds between two rolls of the drummer.
const MARCH_SECONDS: float = 2.2
const TOAST: float = 3.0

var page: CardsPage
## The kit before the first wave, and the pairs of toys.
var together: TogetherPlay = TogetherPlay.new()

var _game: Game
var _holes: HoleButton = HoleButton.new()
var _march: float = 0.0


func bind(game: Game) -> void:
	_game = game
	add_child(together)
	together.bind(game)
	var start: Button = game.hud.start_button
	start.add_sibling(_holes)
	start.get_parent().move_child(_holes, start.get_index())
	_holes.pressed.connect(_turn_holes)


## Lays the cards on the table when the wave that comes has a choice.
func offer() -> void:
	var sim: TdSim = _game.sim
	if together.offer() or page != null or not sim.cards.is_open(sim):
		return
	_game.build.blocked = true
	page = CardsPage.create(sim, _game.hud.icons(), _game.hud.start_button)
	page.picked.connect(_on_picked)
	_hush(true)
	GameSfx.play(&"card_deal", 0.0)
	UiOverlay.open(_game.hud, page, _game)


## Is a page open on which the player picks?
func is_open() -> bool:
	return page != null or together.page != null


func _on_picked(side: int) -> void:
	page = null
	_game.build.blocked = false
	_hush(false)
	if _game.sim.cards.pick(_game.sim, side):
		GameSfx.play(&"card_pick", 0.0)
	# The room gets what the card needs, and the run is saved with the pick.
	_game.build.changed.emit()
	_game.build.update_view()
	UiOverlay.focus(_game.hud.first_focus())


## The note of the wave and the keys of the rug say nothing while two cards wait.
func _hush(quiet: bool) -> void:
	var shown: float = 0.0 if quiet else 1.0
	_game.hud.strip.modulate.a = shown
	_game.hud.hints.get_parent_control().modulate.a = shown


## Says one wave ahead who will visit, "" when nobody will.
func guest_line() -> String:
	var sim: TdSim = _game.sim
	var guest: Vector2i = sim.plan.evening.guest()
	if guest.y != sim.wave + 1:
		return ""
	var name_text: String = tr(CardCatalog.name_key(guest.x))
	return tr("TOAST_GUEST").format({"wave": guest.y, "name": name_text})


func _turn_holes() -> void:
	if not _game.sim.cards.shut(_game.sim, HoleButton.next(_game.sim)):
		return
	GameSfx.play(&"lock_open", 0.0)
	_game.build.changed.emit()
	_game.build.update_view()


func _process(delta: float) -> void:
	if _game == null or _game.sim == null:
		return
	var asking: bool = _game.hud.placing and not _game.hud.dragging
	_holes.refresh(_game.sim, not asking and _game.hud.selected == null)
	if _game.sim.phase != TdSim.Phase.WAVE:
		return
	var parade: ParadeAct = _game.sim.cards.act as ParadeAct
	if parade == null or not parade.beats:
		_march = 0.0
		return
	_march -= delta
	if _march <= 0.0:
		_march = MARCH_SECONDS
		GameSfx.play(&"drum_march", 0.0)


func play_event(events: TdEvents, index: int) -> void:
	var a: float = events.value(index, 0)
	together.play_event(events, index)
	match events.kind_at(index):
		TdEvents.Kind.GUEST_IN:
			_guest_in(int(a), events.value(index, 2))
		TdEvents.Kind.DRUM:
			if a < 0.5:
				GameSfx.play(&"drum_stop", 0.0)
		TdEvents.Kind.STUD_TAKEN:
			_say(&"stud_out", "TOAST_STUD_TAKEN")
		TdEvents.Kind.HURRY:
			_say(&"drum_march", "TOAST_HURRY")
		TdEvents.Kind.STUD_BACK:
			GameSfx.play(&"stud_back", 0.05)
		TdEvents.Kind.TOY_SLEEPS:
			GameSfx.play(&"toy_sleeps" if a > 0.5 else &"toy_wakes", 0.05)
		TdEvents.Kind.TUNNEL:
			if a > 0.5:
				_say(&"tunnel_open", "TOAST_TUNNEL")
			else:
				_say(&"tunnel_shut", "TOAST_TUNNEL_SHUT")
			_game.room.show_current_path()
		TdEvents.Kind.LOCK_OPEN:
			_say(&"lock_open", "TOAST_LOCK_OPEN")
			_game.room.show_current_path()
		TdEvents.Kind.THREAD_TORN:
			_say(&"thread_torn", "TOAST_THREAD")
		TdEvents.Kind.TWIN_BACK:
			_say(&"twin_back", "TOAST_TWIN")
		TdEvents.Kind.LAMP:
			if a >= 0.0:
				GameSfx.play(&"lamp_dark", 0.0)


func _say(sound: StringName, key: String) -> void:
	GameSfx.play(sound, 0.0)
	_game.hud.banner(tr(key), TOAST)


## A guest steps in like a boss does, a little quieter.
func _guest_in(card: int, y: float) -> void:
	GameSfx.play(&"guest_in", 0.0)
	var words: PackedStringArray = [tr(CardCatalog.name_key(card)), tr(CardCatalog.text_key(card))]
	var picture: Texture2D = _game.hud.bug_picture(CardCatalog.STAR[card])
	MomentCard.over(_game.hud, words, GUEST_TONE, picture, 3.0, y < TdGrid.HEIGHT * 0.5)
