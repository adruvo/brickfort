class_name RoomMoments
extends RefCounted
## The big moments of a run in the room: a boss at the door and its end, the last bug of a wave,
## a cleared wave, the end of a run. They speak with rings, dust, confetti and the light, where they
## happen. The camera stands still while a run goes on: only when it is over it comes slowly closer
## to the toy box, and with reduced motion not even then.

const BOSS_RED: Color = Color("ff3d2e")
const CREAM: Color = Color("fff3c4")
## Colors of the confetti for a cleared wave, a felled boss and an upgrade.
const CONFETTI: Array[Color] = [
	Color("ff5fa2"), Color("53d3ff"), Color("ffcf3a"), Color("7be36b"), Color("b98cff")
]
## Golden sparks of an upgrade.
const SPARKS: Array[Color] = [Color("ffd84a"), Color("fff3c4"), Color("ffb52e")]
## Seconds between the two drum hits of the boss_arrive sound.
const DRUM_GAP: float = 0.42
## Looking at a place narrows the view by this share and moves the camera this far toward it.
const LOOK_ZOOM: float = 0.24
const LOOK_SHIFT: float = 0.5
const LOOK_SECONDS: float = 1.4
## The camera takes this long to a new framing.
const SLIDE_SECONDS: float = 1.2
## Light of the room while a boss steps in, after a win and after a loss (1 is as always).
const DUSK_BOSS: float = 0.88
const DUSK_LOST: float = 0.9
const DAWN_WON: float = 1.06
const LIGHT_SPEED: float = 0.2
## Night falls over a lost room in this many seconds.
const NIGHT_SECONDS: float = 0.9

## How far the camera leans at the end. Less on a tall screen: the rug fills its width there.
var reach: float = 1.0

var _fx: FxLayer
var _look_at: Vector3 = Vector3.ZERO
var _look_power: float = 0.0
var _look_time: float = 0.0
## How far the camera still is from a new framing at the start, and the share of the way left.
var _slide: Vector3 = Vector3.ZERO
var _slide_left: float = 0.0
var _light: float = 1.0
var _light_wanted: float = 1.0
var _light_left: float = 0.0
var _night: float = 0.0
var _night_wanted: float = 0.0


func _init(fx: FxLayer) -> void:
	_fx = fx


## Leans the camera slowly toward a place and keeps it there. Only for the end of a run.
func look(at: Vector3, power: float) -> void:
	if Juice.reduced_motion:
		return
	_look_at = at
	_look_power = power
	_look_time = 0.0


## Changes the light of the room to this share for a while; 0 seconds: until the next change.
func light(share: float, seconds: float) -> void:
	_light_wanted = share
	_light_left = seconds if seconds > 0.0 else INF


func update(delta: float) -> void:
	_look_time += delta
	_light_left -= delta
	_slide_left = maxf(_slide_left - delta / SLIDE_SECONDS, 0.0)
	if _light_left <= 0.0:
		_light_wanted = 1.0
	_light = move_toward(_light, _light_wanted, delta * LIGHT_SPEED)
	_night = move_toward(_night, _night_wanted, delta / NIGHT_SECONDS)


## The share by which the view is narrower now.
func closer() -> float:
	return LOOK_ZOOM * look_weight()


## How far the camera leans now, 0 to the power of the look.
func look_weight() -> float:
	return _look_power * reach * smoothstep(0.0, LOOK_SECONDS, _look_time)


## Where the camera moves from its place, given what it looks at.
func look_shift(target: Vector3) -> Vector3:
	return (_look_at - target) * Vector3(1.0, 0.0, 1.0) * LOOK_SHIFT * look_weight()


## The room was framed anew: the camera slides there from this far away instead of jumping.
func slide(from: Vector3) -> void:
	if not Juice.reduced_motion:
		_slide = from
		_slide_left = 1.0


func slide_shift() -> Vector3:
	return _slide * smoothstep(0.0, 1.0, _slide_left)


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


## A boss steps onto the rug: the light goes down a little, slowly, and on each of the two
## drums a red ring and dark dust burst where it lands.
func boss_arrives(door: Vector3) -> void:
	light(DUSK_BOSS, 1.5)
	_drum(door, 1.0)
	_fx.later(DRUM_GAP, _drum.bind(door, 1.6))


func _drum(door: Vector3, strength: float) -> void:
	_fx.ring(door, 2.4 * strength, BOSS_RED, 0.8)
	_fx.ring(door, 1.4 * strength, Color("ffe0a0"), 0.5)
	for part: int in 5:
		var way: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * float(part) / 5.0)
		_fx.burst(door + way * 0.7 * strength + Vector3.UP * 0.2, Color("8a745a"), 9, 3.6, 2.0)


## Rings run out from a boss that swells up before it bursts.
func boss_swells(at: Vector3, seconds: float) -> void:
	light(DUSK_BOSS, seconds)
	for beat: int in 3:
		var ring: Callable = _fx.ring.bind(at, 1.2 + 0.5 * float(beat), CREAM, 0.3)
		_fx.later(seconds * (0.2 + 0.26 * float(beat)), ring)


## A boss bursts: rings one after the other, sparks, two clouds of confetti and falling coins.
func boss_bursts(at: Vector3) -> void:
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


## The last bug of a wave: a golden ring runs out from it.
func last_bug(at: Vector3) -> void:
	_fx.ring(at + Vector3(0.0, 0.06, 0.0), 1.5, GameColors.GOLD, 0.6)
	_fx.burst(at + Vector3(0.0, 0.6, 0.0), GameColors.GOLD, 12, 3.6, 1.2)


## The run is over. Won: bright light and confetti all over the rug. Lost: the light goes out
## around the toy box and the bugs climb into it.
func run_over(box: Vector3, won: bool) -> void:
	light(DAWN_WON if won else DUSK_LOST, 0.0)
	_night_wanted = 0.0 if won else 1.0
	# After a loss the whole board stays in view: it shows what went wrong.
	look(box, 0.7 if won else 0.3)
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


## A piece hits the floor: a flat ring runs out from it, sparks fly and it clicks into place.
func brick_lands(cells: Array[Vector2i], calm: float) -> void:
	var middle: Vector3 = Vector3.ZERO
	for cell: Vector2i in cells:
		middle += RoomSpace.cell_center(cell, 0.07) / float(cells.size())
	var wide: float = minf(0.8 + 0.22 * float(cells.size()), 2.0)
	_fx.later(
		BrickLayer.DROP_SECONDS * 0.45,
		func() -> void:
			_fx.ring(middle, wide, Color(Color("fff6dc"), 0.6 * calm), 0.3)
			for cell: Vector2i in cells:
				var top: Vector3 = RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT + 0.12)
				_fx.hit(top, 0.36 * calm, Color("fff3c4"), FxLayer.Hit.SPARKS, 0.26)
	)


## An upgraded toy: a golden ring on its brick and golden sparks that rise around it. A beam of
## light was tried: the side view of landscape lays it flat across the bricks.
func upgraded(cell: Vector2i) -> void:
	var top: Vector3 = RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT + 0.16)
	_fx.ring(top, 1.4, GameColors.GOLD, 0.7)
	_fx.ring(top, 0.85, Color("fff3c4"), 0.45)
	_fx.confetti(top + Vector3(0.0, 0.3, 0.0), SPARKS, 34, 4.8)
	_fx.burst(top + Vector3(0.0, 0.5, 0.0), GameColors.GOLD, 14, 3.4)
