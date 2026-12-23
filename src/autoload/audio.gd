extends Node
## Plays sounds through pooled players on the SFX and UI buses; music is a MusicPlayer.
## Buttons get hover and click sounds automatically. No game rules here.

const SFX_PLAYERS: int = 14
const UI_PLAYERS: int = 4
const LIMIT_DB: float = -1.0
## Moments that push the music down: how far (0..1) and for how many seconds.
const DUCKS: Dictionary[StringName, Vector2] = {
	&"boss_arrive": Vector2(0.6, 1.4),
	&"boss_clear": Vector2(0.55, 1.6),
	&"leak": Vector2(0.35, 0.3),
	&"stomp": Vector2(0.35, 0.3),
	&"sticker": Vector2(0.3, 0.4),
	&"star": Vector2(0.4, 0.4),
	&"wagon": Vector2(0.4, 1.0),
}

var music: MusicPlayer = MusicPlayer.new()

var _streams: Dictionary[StringName, AudioStream] = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _ui_players: Array[AudioStreamPlayer] = []
var _next_sfx: int = 0
## Per SFX player: it holds a sound that the fight must not cut off.
var _sfx_kept: Array[bool] = []
var _next_ui: int = 0
var _ui_quiet_until_msec: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus(&"Music")
	_ensure_bus(&"SFX")
	_ensure_bus(&"UI")
	_limit(&"Master")
	for index: int in SFX_PLAYERS:
		_sfx_players.append(_make_player(&"SFX"))
		_sfx_kept.append(false)
	for index: int in UI_PLAYERS:
		_ui_players.append(_make_player(&"UI"))
	music.name = "Music"
	add_child(music)
	# Without a sound device (servers, CI) nobody hears it, so nothing is rendered.
	if AudioServer.get_driver_name() != "Dummy":
		music.setup(MusicBook.themes())
	# Placeholder sounds generated in code. Register real streams over the same names.
	register(&"ui_hover", SfxSynth.hover())
	register(&"ui_click", SfxSynth.click())
	register(&"ui_confirm", SfxSynth.confirm())
	register(&"ui_back", SfxSynth.back())
	register(&"ui_error", SfxSynth.error())
	register(&"pickup", SfxSynth.pickup())
	get_tree().node_added.connect(_on_node_added)


func register(sound: StringName, stream: AudioStream) -> void:
	_streams[sound] = stream


func has_sound(sound: StringName) -> bool:
	return _streams.has(sound)


## keep: a moment that a later sound must not cut off. A new sound takes a free player first;
## a sound of the fight that finds none is left out (SfxGate.pick).
func play_sfx(
	sound: StringName, pitch_variation: float = 0.0, volume_db: float = 0.0, keep: bool = false
) -> void:
	var busy: Array[bool] = []
	for index: int in _sfx_players.size():
		busy.append(_sfx_players[index].playing)
		_sfx_kept[index] = _sfx_kept[index] and busy[index]
	var slot: int = SfxGate.pick(busy, _sfx_kept, _next_sfx, keep)
	if slot < 0:
		return
	if _streams.has(sound):
		_sfx_kept[slot] = keep
	if DUCKS.has(sound):
		music.duck(DUCKS[sound].x, DUCKS[sound].y)
	_next_sfx = _play(_sfx_players, slot, sound, pitch_variation, volume_db)


func play_ui(sound: StringName) -> void:
	if Time.get_ticks_msec() < _ui_quiet_until_msec:
		return
	_next_ui = _play(_ui_players, _next_ui, sound, 0.0)


## Silences UI sounds briefly, used when a screen moves focus by itself.
func quiet_ui(seconds: float = 0.15) -> void:
	_ui_quiet_until_msec = Time.get_ticks_msec() + int(seconds * 1000.0)


func _play(
	players: Array[AudioStreamPlayer],
	next: int,
	sound: StringName,
	pitch_variation: float,
	volume_db: float = 0.0
) -> int:
	if not _streams.has(sound):
		push_warning("Unknown sound: %s" % sound)
		return next
	var player: AudioStreamPlayer = players[next]
	player.stream = _streams[sound]
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	player.volume_db = volume_db
	player.play()
	return (next + 1) % players.size()


func _make_player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _ensure_bus(bus: StringName) -> void:
	if AudioServer.get_bus_index(bus) >= 0:
		return
	AudioServer.add_bus()
	var index: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus)
	AudioServer.set_bus_send(index, &"Master")


## Many loud sounds at once stay below full level.
func _limit(bus: StringName) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	if AudioServer.get_bus_effect_count(index) > 0:
		return
	var limiter: AudioEffectHardLimiter = AudioEffectHardLimiter.new()
	limiter.ceiling_db = LIMIT_DB
	AudioServer.add_bus_effect(index, limiter)


func _on_node_added(node: Node) -> void:
	# A button that only moved to another parent has its sounds already.
	if node is BaseButton and not node.has_meta(&"ui_sounds"):
		node.set_meta(&"ui_sounds", true)
		var button: BaseButton = node
		button.focus_entered.connect(play_ui.bind(&"ui_hover"))
		button.mouse_entered.connect(play_ui.bind(&"ui_hover"))
		button.pressed.connect(play_ui.bind(&"ui_click"))
