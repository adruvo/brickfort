class_name TogetherPlay
extends Node
## Toys that act together in the game: opens the page of the kit before the first wave, gives every
## pair its sound, and tells the name of a pair once, the first time this profile sees it.

const TONE: Color = Color("c9a35e")
## Seconds between two sounds of the same pair: with a full rug a spark runs ten times a second.
const REST: float = 0.5
const TOLD_SECONDS: float = 4.6

var page: KitPage

var _game: Game
var _quiet_until: PackedFloat32Array = PackedFloat32Array()
var _now: float = 0.0


func bind(game: Game) -> void:
	_game = game
	_quiet_until.resize(PairCatalog.COUNT)


## Lays the kit out when this run still has to choose. Returns true while it is open.
func offer() -> bool:
	if page != null:
		return true
	if not TdKit.is_open(_game.sim):
		return false
	_game.build.blocked = true
	page = KitPage.create(_game.sim, _game.hud.icons())
	page.packed.connect(_on_packed)
	UiOverlay.open(_game.hud, page, _game)
	return true


func _on_packed(kit: Array[int]) -> void:
	page = null
	_game.build.blocked = false
	if TdKit.choose(_game.sim, kit):
		PairBook.keep_kit(Save.data, kit)
		GameSfx.play(&"card_pick", 0.0)
	_game.build.changed.emit()
	_game.build.update_view()
	_game.hud.refresh(_game.sim)
	UiOverlay.focus(_game.hud.first_focus())


func _process(delta: float) -> void:
	_now += delta


func play_event(events: TdEvents, index: int) -> void:
	_game.room.pairs.play_event(_game.room.fx, events, index)
	match events.kind_at(index):
		TdEvents.Kind.POT:
			GameSfx.play(&"pot_breaks", 0.06)
		TdEvents.Kind.PAIR:
			var pair: int = int(events.value(index, 0))
			if PairBook.find(Save.data, pair):
				_tell(pair, events.value(index, 2))
			elif _now >= _quiet_until[pair]:
				GameSfx.play(StringName("pair_%s" % PairCatalog.IDS[pair]), 0.06)
			else:
				return
			_quiet_until[pair] = _now + REST


## The first time: the pair says its name. In the save at once, the run may end any moment.
func _tell(pair: int, y: float) -> void:
	Save.save_game()
	GameSfx.play(&"pair_found", 0.0)
	GameSfx.play(StringName("pair_%s" % PairCatalog.IDS[pair]), 0.0)
	var words: PackedStringArray = [tr(PairCatalog.name_key(pair)), tr(PairCatalog.text_key(pair))]
	var toys: Vector2i = PairCatalog.TOYS[pair]
	var icons: ToyIcons = _game.hud.icons()
	var low: bool = y < TdGrid.HEIGHT * 0.5
	MomentCard.over(_game.hud, words, TONE, icons.texture(toys.x), TOLD_SECONDS, low)
	var card: MomentCard = _game.hud.get_node_or_null(^"MomentCard")
	if card != null:
		card.add_second(icons.texture(toys.y))
