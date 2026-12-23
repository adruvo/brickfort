class_name SfxGate
extends RefCounted
## Decides whether a sound of the fight may start now and how loud. The same sound waits its
## gap; all of them together get a budget of starts in a short window, of which the shots and
## hits may use only a part so that pops always find room; the sounds of a fight turn each
## other down while many play (the crowd). Time comes in as milliseconds, so the rules can be
## tested and measured without a clock (tools/sfx_probe.gd).
##
## Measured with the probe: 50 bugs popping over a second at 3x with eight toys firing asked
## for 304 sounds. Without a budget 103 started, 14 in the busiest 100 ms, and eight players
## had to cut 55 of them off early, the pop of a boss as well.

## Every sound of the fight adds this much to the crowd, which fades by itself.
const CROWD_STEP: float = 0.11
const CROWD_FADE: float = 1.3
const CROWD_DB: float = -11.0
## Starts of fight sounds in one window, and how many of them may be shots and hits.
const WINDOW_MSEC: int = 100
const BUDGET: int = 5
const SHOT_BUDGET: int = 3

## Sound name to the shortest gap between two starts of it, in milliseconds.
var gaps: Dictionary[StringName, int] = {}
## How loud it is already, 0 to 1.
var crowd: float = 0.0
var _crowd_msec: int = 0
var _last_msec: Dictionary[StringName, int] = {}
var _window_msec: int = -100000
var _window_all: int = 0
var _window_shots: int = 0


func _init(gap_msec: Dictionary[StringName, int] = {}) -> void:
	gaps = gap_msec


## Whether the sound may start at this time; a start is booked when it may. Sounds without a
## gap (moments, building, the end of a run) and a leak always may.
func admit(sound: StringName, now: int) -> bool:
	if not gaps.has(sound):
		return true
	var last: int = _last_msec.get(sound, -100000)
	if now - last < gaps[sound]:
		return false
	if sound != &"leak":
		if now - _window_msec >= WINDOW_MSEC:
			_window_msec = now
			_window_all = 0
			_window_shots = 0
		var shot: bool = not is_pop(sound)
		if _window_all >= BUDGET or (shot and _window_shots >= SHOT_BUDGET):
			return false
		_window_all += 1
		_window_shots += int(shot)
	_last_msec[sound] = now
	return true


## Decibels taken off a sound that starts now; a sound of the fight adds to the crowd.
func volume_db(sound: StringName, now: int) -> float:
	crowd = maxf(crowd - float(now - _crowd_msec) * 0.001 * CROWD_FADE, 0.0)
	_crowd_msec = now
	if not gaps.has(sound) or sound == &"leak":
		return 0.0
	var quieter: float = CROWD_DB * crowd
	crowd = minf(crowd + CROWD_STEP, 1.0)
	return quieter


## A sound that must not be cut off by the fight: everything without a gap.
func keeps(sound: StringName) -> bool:
	return not gaps.has(sound)


static func is_pop(sound: StringName) -> bool:
	return str(sound).begins_with("pop_")


## The player for the next sound: the first free one from next on. When all are busy, a sound of
## the fight (keep is false) is left out, -1: a sound cut off in its middle clicks, and many of
## them crackle. A moment takes the first player that holds no other moment, else next itself.
static func pick(busy: Array[bool], kept: Array[bool], next: int, keep: bool = false) -> int:
	var count: int = busy.size()
	for step: int in count:
		var index: int = (next + step) % count
		if not busy[index]:
			return index
	if not keep:
		return -1
	for step: int in count:
		var index: int = (next + step) % count
		if not kept[index]:
			return index
	return next % maxi(count, 1)
