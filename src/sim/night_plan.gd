class_name NightPlan
extends WavePlan
## One room of a long night (NightCatalog): its six waves come out of the normal run of the room,
## and its bugs heard from the room before which toy to fear (docs/night.md).

## Which night, from 1 on, 0 for the short one, and the place of this room in it.
var night: int = 1
var leg: int = 0
var night_seed: int = 0
var route: Array[int] = []
## Waves cleared in the rooms before this one.
var waves_before: int = 0
## Somebody this player has never met (LateBook.invite), who comes in the middle of a long night, -1
## for nobody.
var stranger: int = -1
## Whims of the house this player has met (WhimBook): they bend rooms of the later nights.
var whims_known: Array[int] = []
## StairsCatalog.Thing that came along from the stairs.
var thing: int = StairsCatalog.Thing.NONE
## The rows of RunStats from here on belong to this room.
var first_row: int = 0


static func of(for_seed: int, for_night: int, for_leg: int, how_soft: int = 0) -> NightPlan:
	var plan: NightPlan = NightPlan.new()
	plan.soft = how_soft
	plan.night_seed = for_seed
	plan.night = maxi(for_night, NightCatalog.SHORT_NIGHT)
	plan.leg = clampi(for_leg, 0, plan.rooms() - 1)
	plan.waves_before = plan.leg * NightCatalog.WAVES
	plan.take(NightCatalog.route(for_seed, plan.night, plan.rooms()))
	return plan


## Goes through the rooms in this order, after a choice between two doors.
func take(way: Array[int]) -> void:
	route = way
	room = route[leg]
	var twist: int = NightCatalog.twists(night_seed, night)[room]
	twists.assign([twist] if twist >= 0 else [])
	_rules = null
	var bent: Array[int] = NightCatalog.twists(night_seed, night)
	var whim: int = WhimCatalog.of_night(night_seed, night, whims_known, bent)[room]
	var found: Array[int] = []
	if whim >= 0:
		found.append(whim)
	whims = found


func is_short() -> bool:
	return night == NightCatalog.SHORT_NIGHT


func rooms() -> int:
	return SoftCatalog.NIGHT_ROOMS if soft > 0 else NightCatalog.rooms_of(night)


## The place of this room in the tables of the night.
func step() -> int:
	return NightCatalog.step(night, leg, rooms())


## Toys that fit into the suitcase.
func pack() -> int:
	return NightCatalog.pack_of(night)


func is_last_room() -> bool:
	return leg == rooms() - 1


func last_wave() -> int:
	return NightCatalog.WAVES


## The wave of a normal run that comes as this one.
func table_wave(wave: int) -> int:
	return NightCatalog.from_wave(night, step()) + wave - 1


func hp_scale(wave: int) -> float:
	return super(table_wave(wave)) * NightCatalog.health(night, step())


func clear_bonus(wave: int) -> float:
	return super(table_wave(wave))


func boss_bounty(wave: int) -> int:
	return super(table_wave(wave))


## With something from the stairs the bugs carry that instead of their own, and the ones that
## heard of the last room bring caps.
func luggage(wave: int) -> Array[Vector2i]:
	var things: Array[Vector2i] = super(wave)
	var found: Vector2i = StairsCatalog.luggage(thing)
	if found.y > 0:
		things = [found]
	var bugs: int = 0
	for group: Array in groups(wave) if not known.is_empty() else []:
		var many: int = group[1]
		bugs += many
	if StairsCatalog.caps(bugs) > 0:
		things.append(Vector2i(LuggageCatalog.Item.CAP, StairsCatalog.caps(bugs)))
	return things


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
	return NightCatalog.coins(night, step())


func start_bricks() -> int:
	return NightCatalog.bricks(night, step())


func to_dict() -> Dictionary:
	var data: Dictionary = super()
	data["night"] = {
		"number": night,
		"leg": leg,
		"seed": str(night_seed),
		"route": route,
		"known": known,
		"stranger": stranger,
		"whims": whims_known,
		"thing": StairsCatalog.IDS[thing],
		"first_row": first_row,
	}
	return data


## Nights saved before there were stairs go on in the order they had, and nobody knows a toy.
func load_dict(data: Dictionary) -> void:
	var saved: Dictionary = SimJson.dict_of(data.get("night"))
	var way: Array[int] = SimJson.int_list(saved.get("route"), 0, RoomCatalog.HOUSE - 1)
	var whole: bool = way.size() == rooms()
	for place: int in way:
		whole = whole and way.count(place) == 1
	whims_known = SimJson.int_list(saved.get("whims"), 0, WhimCatalog.COUNT - 1)
	if whole:
		take(way)
	super(data)
	known = SimJson.int_list(saved.get("known"), 0, ToyCatalog.COUNT - 1)
	stranger = SimJson.int_of(saved.get("stranger", -1))
	if stranger < EnemyCatalog.Kind.SLUG or stranger >= EnemyCatalog.COUNT:
		stranger = -1
	thing = StairsCatalog.thing_of(str(saved.get("thing", "")))
	first_row = maxi(SimJson.int_of(saved.get("first_row")), 0)


## Has the stranger walked in, when this wave runs or is over?
func met_stranger(wave: int) -> bool:
	var here: bool = leg == stranger_leg() and wave >= NightCatalog.STRANGER_WAVE
	return stranger >= 0 and (here or leg > stranger_leg())


func stranger_leg() -> int:
	return mini(NightCatalog.STRANGER_LEG, rooms() - 1)


func _row(wave: int) -> Array:
	return super(table_wave(wave))


func _groups(wave: int) -> Array:
	var base: Array = super(wave)
	if stranger < 0 or leg != stranger_leg() or wave != NightCatalog.STRANGER_WAVE:
		return base
	if EnemyCatalog.is_guest(stranger):
		return base
	var alone: bool = stranger >= EnemyCatalog.Kind.BEDBUG
	return base + [[stranger, 1 if alone else NightCatalog.STRANGERS, 1.6, 2.0, 0]]
