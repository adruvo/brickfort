class_name RoomMoments
extends RefCounted
## The big moments of a run in the room: a boss at the door and its end, the last bug of a wave,
## a cleared wave, the end of a run. Moves the camera a little toward the place and changes the
## light. With reduced motion the camera stays where it is and only the light and the rings speak.

const BOSS_RED: Color = Color("ff3d2e")
const CREAM: Color = Color("fff3c4")
## Colors of the confetti for a cleared wave, a felled boss and an upgrade.
const CONFETTI: Array[Color] = [
	Color("ff5fa2"), Color("53d3ff"), Color("ffcf3a"), Color("7be36b"), Color("b98cff")
]
## Seconds between the two drum hits of the boss_arrive sound.
const DRUM_GAP: float = 0.42
## A punch narrows the view by this many degrees and lets it go again.
const PUNCH_DEGREES: float = 2.6
const PUNCH_FADE: float = 2.4
## Looking at a place narrows the view by this share and moves the camera this far toward it.
const LOOK_ZOOM: float = 0.24
const LOOK_SHIFT: float = 0.5
const LOOK_IN: float = 0.3
const LOOK_OUT: float = 0.55
## Light of the room while a boss steps in, after a win and after a loss (1 is as always).
const DUSK_BOSS: float = 0.62
const DUSK_LOST: float = 0.6
const DAWN_WON: float = 1.14
const LIGHT_SPEED: float = 1.9
## Night falls over a lost room in this many seconds.
const NIGHT_SECONDS: float = 0.9

## How far the camera may lean. Less on a tall screen: the rug fills its width there and the toy box
## would slide under the tray.
var reach: float = 1.0

var _fx: FxLayer
var _punch: float = 0.0
var _look_at: Vector3 = Vector3.ZERO
var _look_power: float = 0.0
var _look_time: float = 0.0
## How long the look lasts, negative while it stays.
var _look_total: float = 0.0
var _light: float = 1.0
var _light_wanted: float = 1.0
var _light_left: float = 0.0
var _night: float = 0.0
var _night_wanted: float = 0.0


func _init(fx: FxLayer) -> void:
	_fx = fx


## A short narrowing of the view, for heavy moments. Off with reduced motion.
func punch(strength: float) -> void:
	if not Juice.reduced_motion:
		_punch = maxf(_punch, strength)


## Leans the camera toward a place for this long; stay keeps it there.
func look(at: Vector3, power: float, seconds: float, stay: bool = false) -> void:
	if Juice.reduced_motion:
		return
	_look_at = at
	_look_power = power
	_look_time = 0.0
	_look_total = -1.0 if stay else seconds


## Changes the light of the room to this share for a while; 0 seconds: until the next change.
func light(share: float, seconds: float) -> void:
	_light_wanted = share
	_light_left = seconds if seconds > 0.0 else INF


## Steps everything on. Returns how much the view narrows: x as a share, y in degrees.
func update(delta: float) -> Vector2:
	_punch = maxf(_punch - delta * PUNCH_FADE, 0.0)
	_look_time += delta
	_light_left -= delta
	if _light_left <= 0.0:
		_light_wanted = 1.0
	_light = move_toward(_light, _light_wanted, delta * LIGHT_SPEED)
	_night = move_toward(_night, _night_wanted, delta / NIGHT_SECONDS)
	return Vector2(LOOK_ZOOM * look_weight(), PUNCH_DEGREES * _punch * _punch)


## How far the camera leans now, 0 to the power of the look.
func look_weight() -> float:
	if _look_power <= 0.0:
		return 0.0
	var rise: float = smoothstep(0.0, LOOK_IN, _look_time)
	if _look_total < 0.0:
		return _look_power * smoothstep(0.0, LOOK_IN * 4.0, _look_time)
	return _look_power * reach * rise * smoothstep(_look_total, _look_total - LOOK_OUT, _look_time)


## Where the camera moves from its place, given what it looks at.
func look_shift(target: Vector3) -> Vector3:
	return (_look_at - target) * Vector3(1.0, 0.0, 1.0) * LOOK_SHIFT * look_weight()


func light_share() -> float:
	return _light


## 1 when the room lies in the dark after a loss.
func night_share() -> float:
	return smoothstep(0.0, 1.0, _night)


## Confetti and a golden ring at the toy box: a wave is cleared. Bigger after a boss.
func celebrate(box: Vector3, big: bool) -> void:
	_fx.ring(box + Vector3(0.0, 0.06, 0.0), 2.6 if big else 1.8, GameColors.GOLD, 0.7)
	_fx.confetti(box + Vector3(0.0, 0.9, 0.0), CONFETTI, 70 if big else 40, 7.5 if big else 6.0)
	if big:
		_fx.ring(box + Vector3(0.0, 0.08, 0.0), 4.0, CREAM, 1.0)
		# A second cloud on the chord of the boss fanfare.
		var again: Callable = _fx.confetti.bind(box + Vector3(0.0, 0.9, 0.0), CONFETTI, 50, 8.5)
		_fx.later(0.36, again)
		punch(0.7)


## A boss steps onto the rug: the light goes down, the camera leans in, and on each of the two
## drums a red ring and dark dust burst where it lands.
func boss_arrives(door: Vector3) -> void:
	light(DUSK_BOSS, 1.5)
	look(door, 0.85, 1.9)
	_drum(door, 1.0)
	_fx.later(DRUM_GAP, _drum.bind(door, 1.6))


func _drum(door: Vector3, strength: float) -> void:
	_fx.ring(door, 2.4 * strength, BOSS_RED, 0.8)
	_fx.ring(door, 1.4 * strength, Color("ffe0a0"), 0.5)
	for part: int in 5:
		var way: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * float(part) / 5.0)
		_fx.burst(door + way * 0.7 * strength + Vector3.UP * 0.2, Color("8a745a"), 9, 3.6, 2.0)
	punch(strength * 0.8)


## The camera goes to a boss that swells up before it bursts.
func boss_swells(at: Vector3, seconds: float) -> void:
	light(DUSK_BOSS, seconds)
	look(at, 1.0, seconds + 1.1)
	for beat: int in 3:
		var ring: Callable = _fx.ring.bind(at, 1.2 + 0.5 * float(beat), CREAM, 0.3)
		_fx.later(seconds * (0.2 + 0.26 * float(beat)), ring)


## A boss bursts: rings one after the other, sparks, two clouds of confetti and falling coins.
func boss_bursts(at: Vector3) -> void:
	light(DAWN_WON, 1.2)
	var low: Vector3 = Vector3(at.x, 0.06, at.z)
	_fx.hit(at, 3.2, GameColors.GOLD, FxLayer.Hit.SPARKS, 0.5)
	_fx.hit(at, 1.9, Color.WHITE, FxLayer.Hit.STAR, 0.28)
	for wave: int in 3:
		var tone: Color = [GameColors.GOLD, Color("ff8a5c"), CREAM][wave]
		_fx.later(0.11 * float(wave), _fx.ring.bind(low, 2.6 + 1.5 * float(wave), tone, 0.8))
	_fx.confetti(at + Vector3(0.0, 0.2, 0.0), CONFETTI, 70, 7.5)
	_fx.later(0.22, _fx.confetti.bind(at + Vector3(0.0, 0.4, 0.0), CONFETTI, 50, 9.0))
	for coin: int in 5:
		var way: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * float(coin) / 5.0) * 0.9
		_fx.later(0.05 * float(coin), _fx.burst.bind(at + way, GameColors.GOLD, 8, 4.4, 1.5))
	punch(1.2)


## The last bug of a wave: the camera leans in and a golden ring runs out from it.
func last_bug(at: Vector3) -> void:
	look(at, 0.6, 1.0)
	_fx.ring(at + Vector3(0.0, 0.06, 0.0), 1.7, GameColors.GOLD, 0.55)
	_fx.ring(at + Vector3(0.0, 0.07, 0.0), 3.0, CREAM, 0.8)
	_fx.hit(at + Vector3(0.0, 0.6, 0.0), 1.5, CREAM, FxLayer.Hit.STAR, 0.34)
	_fx.burst(at + Vector3(0.0, 0.6, 0.0), GameColors.GOLD, 14, 4.0, 1.3)
	punch(0.6)


## The run is over. Won: bright light and confetti all over the rug. Lost: the light goes out
## around the toy box and the bugs shake it.
func run_over(box: Vector3, won: bool, seconds: float) -> void:
	light(DAWN_WON if won else DUSK_LOST, 0.0)
	_night_wanted = 0.0 if won else 1.0
	look(box, 0.7 if won else 1.15, seconds, true)
	if won:
		for cloud: int in 6:
			var spot: Vector3 = Vector3(
				4.0 * sin(float(cloud) * 2.4), 0.8, 6.0 * cos(float(cloud) * 1.7)
			)
			_fx.later(0.26 * float(cloud), _fx.confetti.bind(spot, CONFETTI, 46, 9.0))
			_fx.later(
				0.26 * float(cloud), _fx.ring.bind(Vector3(spot.x, 0.07, spot.z), 2.6, CREAM, 0.7)
			)
		return
	for beat: int in 4:
		_fx.later(0.34 * float(beat), _fx.ring.bind(box, 2.8 - 0.4 * float(beat), BOSS_RED, 0.5))
		_fx.later(
			0.34 * float(beat),
			_fx.burst.bind(box + Vector3.UP * 0.6, Color("6a5a4c"), 10, 3.4, 1.8)
		)
