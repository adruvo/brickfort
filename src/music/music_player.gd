class_name MusicPlayer
extends Node
## Plays MusicThemes: loops with layers that fade with the game, crossfades between themes,
## stings on top, ducking under loud sounds. A theme that has faded out is only stopped: when it
## is asked for again it goes on where it was. While the tree is paused the music goes on
## quietly, so nothing restarts after a pause.
##
## Themes are rendered on an own low priority thread the first time they are needed and
## then read from MusicCache. play() never blocks: the theme fades in when it is ready.
## All fades use real time, so game speed and hit-stop do not change the music.

signal theme_ready(id: StringName)

const BUS: StringName = &"Music"
const STING_PLAYERS: int = 2
const DUCK_ATTACK: float = 0.05
const DUCK_RELEASE: float = 0.7
const DIM_SECONDS: float = 0.35
const DIM_LEVEL: float = 0.4

var cache: MusicCache = MusicCache.new()
## Milliseconds the last theme took to read or render, and where it came from.
var last_load: Dictionary[String, Variant] = {}

var _themes: Dictionary[StringName, MusicTheme] = {}
var _streams: Dictionary[StringName, Array] = {}
var _order: Array[StringName] = []
var _wanted: StringName = &""
var _wanted_fade: float = 1.0
var _levels: Dictionary[StringName, float] = {}
var _deck: MusicDeck
var _leaving: Array[MusicDeck] = []
## Themes that have faded out and wait to go on.
var _parked: Dictionary[StringName, MusicDeck] = {}
var _stings: Array[AudioStreamPlayer] = []
var _next_sting: int = 0
var _duck: float = 0.0
var _duck_target: float = 0.0
var _duck_hold: float = 0.0
var _dim: float = 1.0
var _last_usec: int = 0
var _thread: Thread
var _lock: Mutex = Mutex.new()
## Themes the thread still has to load. Shared with the thread, like _busy: use _lock.
var _queue: Array[StringName] = []
var _busy: bool = false
## Themes that somebody wants to hear. The others are only rendered ahead into the cache:
## all rooms at once would take 40 MB.
var _held: Dictionary[StringName, bool] = {}
## Themes that were handed to the thread at any time.
var _asked: Dictionary[StringName, bool] = {}
var _renderer: MusicRenderer = MusicRenderer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_last_usec = Time.get_ticks_usec()
	for index: int in STING_PLAYERS:
		_stings.append(_make_player())


func _exit_tree() -> void:
	_renderer.cancelled = true
	_join()


func _process(delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	var passed: float = minf(float(now - _last_usec) / 1000000.0, 0.1)
	_last_usec = now
	# The movie writer runs on its own clock.
	if not Engine.get_write_movie_path().is_empty():
		passed = delta / maxf(Engine.time_scale, 0.01)
	advance(passed)


## Gives the player its music. Nothing is rendered before the first play() or prepare().
func setup(themes: Array[MusicTheme]) -> void:
	for theme: MusicTheme in themes:
		_themes[theme.id] = theme
		_order.append(theme.id)


## Makes this the theme that plays. Does nothing when it already plays, so every screen can
## ask for its theme without restarting it.
func play(id: StringName, fade_seconds: float = 1.6) -> void:
	if id == _wanted or not _themes.has(id):
		return
	_wanted = id
	_wanted_fade = fade_seconds
	_levels.clear()
	_retire(fade_seconds)
	if _return_to(id, fade_seconds):
		return
	if _streams.has(id):
		_start(id)
	else:
		prepare(id)


func stop(fade_seconds: float = 1.0) -> void:
	_wanted = &""
	_retire(fade_seconds)


## Id of the theme that plays or is about to, empty when the music is off.
func current() -> StringName:
	return _wanted


## True when the current theme can be heard (its stems are ready).
func is_sounding() -> bool:
	return _deck != null and _deck.player.playing


## Loudness 0..1 a layer of the current theme fades to.
func set_level(layer: StringName, level: float) -> void:
	_levels[layer] = level
	if _deck != null:
		_deck.set_level(layer, level)


func set_levels(levels: Dictionary[StringName, float]) -> void:
	for layer: StringName in levels:
		set_level(layer, levels[layer])


## The level a layer has at the moment, or the one it fades to.
func level(layer: StringName, wanted: bool = false) -> float:
	if _deck == null:
		return _levels.get(layer, 0.0) if wanted else 0.0
	return _deck.level(layer, wanted)


## Plays a theme that does not loop over the music, which steps back meanwhile.
func sting(id: StringName, duck_depth: float = 0.75) -> void:
	if not _streams.has(id):
		prepare(id)
		return
	_stings[_next_sting].stream = streams_of(id)[0]
	_stings[_next_sting].play()
	_next_sting = (_next_sting + 1) % STING_PLAYERS
	if duck_depth > 0.0:
		duck(duck_depth, _themes[id].seconds())


## Lowers the music by depth (0..1) for a moment, under a sound that has to be heard.
func duck(depth: float, seconds: float) -> void:
	_duck_target = maxf(_duck_target, clampf(depth, 0.0, 1.0))
	_duck_hold = maxf(_duck_hold, seconds)


## Everything that scales the music right now except its own fades.
func loudness() -> float:
	return _dim * (1.0 - _duck)


func is_ready_to_play(id: StringName) -> bool:
	return _streams.has(id)


## The stems of a theme, empty while it is not ready. For tests and tools.
func streams_of(id: StringName) -> Array[AudioStreamWAV]:
	var found: Array[AudioStreamWAV] = []
	if _streams.has(id):
		found.assign(_streams[id])
	return found


## Puts a theme first in the queue of the render thread; all others follow after it.
func prepare(id: StringName) -> void:
	if not _themes.has(id) or _streams.has(id):
		return
	_lock.lock()
	if _queue.has(id) or not _held.has(id):
		_held[id] = true
		_queue.erase(id)
		_queue.push_front(id)
		_asked[id] = true
	for other: StringName in _order:
		if not _asked.has(other):
			_queue.append(other)
			_asked[other] = true
	var start_thread: bool = not _busy and not _queue.is_empty()
	_busy = _busy or start_thread
	_lock.unlock()
	if start_thread:
		_join()
		_thread = Thread.new()
		_thread.start(_work, Thread.PRIORITY_LOW)


## One step of all fades. Called every frame with real seconds.
func advance(delta: float) -> void:
	var paused: bool = is_inside_tree() and get_tree().paused
	_dim = move_toward(_dim, DIM_LEVEL if paused else 1.0, delta / DIM_SECONDS)
	_duck_hold = maxf(_duck_hold - delta, 0.0)
	if _duck_hold <= 0.0:
		_duck_target = 0.0
	var pace: float = DUCK_ATTACK if _duck_target > _duck else DUCK_RELEASE
	_duck = move_toward(_duck, _duck_target, delta / pace)
	if _deck != null:
		_deck.advance(delta)
		_deck.player.volume_linear = _curve(_deck.fade) * loudness()
	for index: int in range(_leaving.size() - 1, -1, -1):
		var old: MusicDeck = _leaving[index]
		if old.advance(delta):
			old.player.volume_linear = _curve(old.fade) * loudness()
		else:
			old.park(true)
			_parked[old.theme.id] = old
			_leaving.remove_at(index)


## Equal power, so a crossfade has no hole in the middle.
static func _curve(fade: float) -> float:
	return sin(fade * PI * 0.5)


func _retire(fade_seconds: float) -> void:
	if _deck == null:
		return
	_deck.fade_to(0.0, fade_seconds)
	_leaving.append(_deck)
	_deck = null


## Takes back a theme that is still fading out or has, instead of starting it again.
func _return_to(id: StringName, fade_seconds: float) -> bool:
	for old: MusicDeck in _leaving:
		if old.theme.id == id:
			_leaving.erase(old)
			_deck = old
			_deck.fade_to(1.0, fade_seconds)
			return true
	if not _parked.has(id):
		return false
	_deck = _parked[id]
	_parked.erase(id)
	_deck.park(false)
	_deck.fade_to(1.0, fade_seconds)
	return true


func _start(id: StringName) -> void:
	_deck = _new_deck(id)
	for layer: StringName in _levels:
		_deck.set_level(layer, _levels[layer])
	_deck.snap_levels()
	_deck.fade_to(1.0, _wanted_fade)


func _new_deck(id: StringName) -> MusicDeck:
	var player: AudioStreamPlayer = _make_player()
	player.volume_linear = 0.0
	var deck: MusicDeck = MusicDeck.new(_themes[id], streams_of(id), player)
	player.play()
	return deck


func _make_player() -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = BUS
	add_child(player)
	return player


func _join() -> void:
	if _thread != null and _thread.is_started():
		_thread.wait_to_finish()


## Runs on the thread: reads or renders one theme after the other until the queue is empty.
func _work() -> void:
	while not _renderer.cancelled:
		_lock.lock()
		var id: StringName = &"" if _queue.is_empty() else _queue.pop_front()
		var ahead: bool = not _held.has(id)
		_busy = id != &""
		_lock.unlock()
		if id == &"":
			return
		var theme: MusicTheme = _themes[id]
		if ahead and cache.has(theme):
			continue
		var started: int = Time.get_ticks_msec()
		var streams: Array[AudioStreamWAV] = cache.read(theme)
		var cached: bool = not streams.is_empty()
		if not cached:
			streams = render_streams(theme, _renderer)
			if streams.is_empty():
				return
			cache.write(theme, streams)
		if ahead:
			continue
		_on_loaded.call_deferred(id, streams, Time.get_ticks_msec() - started, cached)


static func render_streams(theme: MusicTheme, renderer: MusicRenderer) -> Array[AudioStreamWAV]:
	var streams: Array[AudioStreamWAV] = []
	for stem: MusicStem in renderer.render(theme):
		streams.append(stem.to_stream(theme.loops))
	return streams


func _on_loaded(
	id: StringName, streams: Array[AudioStreamWAV], milliseconds: int, cached: bool
) -> void:
	_streams[id] = streams
	last_load = {"id": id, "ms": milliseconds, "cached": cached}
	if id == _wanted and _deck == null:
		_start(id)
	theme_ready.emit(id)
