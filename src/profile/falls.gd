class_name Falls
extends RefCounted
## How often a player lost each kind of goal: a new room, a step, a promise, a whim, a night. After
## two of a kind the same goal comes softer (SoftCatalog), and after two in a row something else
## comes first.

const ROOM: String = "room"
const STEP: String = "step"
const PROMISE: String = "promise"
const WHIM: String = "whim"
const NIGHT: String = "night"
const SHORT_NIGHT: String = "short_night"
const ENOUGH: int = 2
const MOST: int = 9


## The kind of goal of a run, "" for one that cannot be lost: endless, a daily, a puzzle box.
static func kind_of(sim: TdSim) -> String:
	if NightRun.plan_of(sim) != null:
		return SHORT_NIGHT if NightRun.plan_of(sim).is_short() else NIGHT
	if sim.plan.endless or sim.plan.is_puzzle() or not sim.plan.twists.is_empty():
		return ""
	if DeedCatalog.is_valid(sim.plan.deed):
		return PROMISE
	if not sim.plan.whims.is_empty():
		return WHIM
	return STEP if sim.rung > 0 else ROOM


static func count(data: Dictionary, kind: String) -> int:
	return clampi(SimJson.int_of(SimJson.dict_of(data.get("falls")).get(kind)), 0, MOST)


## Books how a goal ended. A win halves the count: who needed help gets it back a little sooner.
static func book(data: Dictionary, kind: String, reached: bool) -> void:
	if kind.is_empty():
		return
	var falls: Dictionary = SimJson.dict_of(data.get("falls")).duplicate()
	@warning_ignore("integer_division")
	falls[kind] = count(data, kind) / 2 if reached else mini(count(data, kind) + 1, MOST)
	data["falls"] = falls
	var row: int = 0
	if not reached:
		row = in_a_row(data, kind) + 1
	data["fall_row"] = {"kind": kind, "times": row}


## So many of the last goals in a row were of this kind and lost.
static func in_a_row(data: Dictionary, kind: String) -> int:
	var row: Dictionary = SimJson.dict_of(data.get("fall_row"))
	return maxi(SimJson.int_of(row.get("times")), 0) if str(row.get("kind")) == kind else 0


## Is it time for something else?
static func is_worn(data: Dictionary, kind: String) -> bool:
	return in_a_row(data, kind) >= ENOUGH


## How soft the next goal of this kind is, 0 for the usual one and for who wants no help.
static func soft(data: Dictionary, kind: String) -> int:
	if MetaProgress.help_off(data):
		return 0
	return clampi(count(data, kind) - ENOUGH + 1, 0, SoftCatalog.MOST)
