class_name NightPlan
extends WavePlan
## One room of a long night (NightCatalog): its six waves come out of the normal run of the room.

## Which night, from 1 on, 0 for the short one, and the place of this room in it.
var night: int = 1
var leg: int = 0
var night_seed: int = 0
var route: Array[int] = []
## Waves cleared in the rooms before this one.
var waves_before: int = 0


static func of(for_seed: int, for_night: int, for_leg: int) -> NightPlan:
	var plan: NightPlan = NightPlan.new()
	plan.night_seed = for_seed
	plan.night = maxi(for_night, NightCatalog.SHORT_NIGHT)
	plan.leg = clampi(for_leg, 0, plan.rooms() - 1)
	plan.route = NightCatalog.route(for_seed, plan.night)
	plan.room = plan.route[plan.leg]
	plan.waves_before = plan.leg * NightCatalog.WAVES
	var twist: int = NightCatalog.twists(for_seed, plan.night)[plan.leg]
	if twist >= 0:
		plan.twists = [twist]
	return plan


func is_short() -> bool:
	return night == NightCatalog.SHORT_NIGHT


func rooms() -> int:
	return NightCatalog.rooms_of(night)


## Toys that fit into the suitcase.
func pack() -> int:
	return NightCatalog.pack_of(night)


func is_last_room() -> bool:
	return leg == rooms() - 1


func last_wave() -> int:
	return NightCatalog.WAVES


## The wave of a normal run that comes as this one.
func table_wave(wave: int) -> int:
	return NightCatalog.from_wave(night, leg) + wave - 1


func hp_scale(wave: int) -> float:
	return super(table_wave(wave)) * NightCatalog.health(night, leg)


func clear_bonus(wave: int) -> float:
	return super(table_wave(wave))


func boss_bounty(wave: int) -> int:
	return super(table_wave(wave))


func boss_is_guest(wave: int) -> bool:
	return super(table_wave(wave))


func gives_sticker(wave: int) -> bool:
	return wave == NightCatalog.STICKER_AFTER


## Every room begins with one: the night grows with the run.
func starts_with_sticker() -> bool:
	return true


func bricks_after(_wave: int) -> int:
	return NightCatalog.BRICKS_AFTER


func start_coins() -> int:
	return NightCatalog.coins(night, leg)


func start_bricks() -> int:
	return NightCatalog.bricks(night, leg)


func to_dict() -> Dictionary:
	var data: Dictionary = super()
	data["night"] = {"number": night, "leg": leg, "seed": str(night_seed)}
	return data


func _row(wave: int) -> Array:
	return super(table_wave(wave))
