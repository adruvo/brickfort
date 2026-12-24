class_name EnemyLayer
extends Node3D
## Draws every enemy from the sim arrays with one MultiMesh per model and one for the
## health bars. No node per enemy. A bug in a crowd has no health bar, so a crowd does not disappear
## behind its own bars, and one behind a toy or a brick shines through it (xray.gdshader).

const CAPACITY: int = 420
const BOSS_CAPACITY: int = 6
const BAR_CAPACITY: int = 190
## The kinds with a model of their own (dustlings are small dust bunnies).
const MESH_KINDS: Array[int] = [
	EnemyCatalog.Kind.ANT,
	EnemyCatalog.Kind.SPIDER,
	EnemyCatalog.Kind.BUNNY,
	EnemyCatalog.Kind.BEETLE,
	EnemyCatalog.Kind.WASP,
	EnemyCatalog.Kind.QUEEN,
	EnemyCatalog.Kind.ROACH,
	EnemyCatalog.Kind.FRUIT_FLY,
	EnemyCatalog.Kind.SNAIL,
	EnemyCatalog.Kind.ROACH_KING,
	EnemyCatalog.Kind.SILVERFISH,
	EnemyCatalog.Kind.WOODLOUSE,
	EnemyCatalog.Kind.CENTIPEDE,
	EnemyCatalog.Kind.CENTI_PART,
	EnemyCatalog.Kind.FIREFLY,
	EnemyCatalog.Kind.LONGLEGS,
	EnemyCatalog.Kind.STAG,
	EnemyCatalog.Kind.EARWIG,
	EnemyCatalog.Kind.CATERPILLAR,
	EnemyCatalog.Kind.BUTTERFLY,
	EnemyCatalog.Kind.DUNG_BEETLE,
	EnemyCatalog.Kind.DRUMMER,
	EnemyCatalog.Kind.THIEF,
	EnemyCatalog.Kind.MOTH,
	EnemyCatalog.Kind.MOLE,
	EnemyCatalog.Kind.LOCKSMITH,
	EnemyCatalog.Kind.WEAVER,
	EnemyCatalog.Kind.TWIN,
	EnemyCatalog.Kind.LAMP_MOTH,
]
## The models after the last of MESH_KINDS: a snail whose shell broke, a rolled woodlouse.
const BARE_SNAIL: int = 29
const ROLLED: int = 30
const ROLL_SPEED: float = 0.35
const POSED: int = -1
const HIDDEN: int = -2
const POSES_A_SECOND: float = 30.0
const MOST_PARTS: int = 8
## A hit makes a bug a little lighter and lets it fade back. Bugs under constant fire stay light:
## a crowd that blinked white with every hit was the wildest flicker of the whole picture.
const FLASH_TICKS: float = 8.0
const FLASH: float = 0.34
## Bugs show their health only this long after a hit and only once they lost a good part of it:
## a crowd stays a crowd of bugs and not one of bars.
const BAR_TICKS: float = 26.0
const BAR_FROM: float = 0.7
## Champions show it from the first hit on.
const BAR_FROM_CHAMPION: float = 0.97
## How much of a crowd a bug may stand in (_narrow) before its bar fades away.
const BAR_CROWD: float = 0.45
## A boss drops in: ticks until it lands (the second drum of its call), and from how high.
const BOSS_DROP_TICKS: float = 13.0
const BOSS_DROP: float = 3.2
const MAX_BOW: float = 1.5
const CHAMPION_SIZE: float = 1.35
## Sideways distance of a wide bug from the middle of the path, in cells.
const LANE_OFFSET: float = 0.22
## A crowd is drawn as single bugs: in a full cell each one is this much smaller, and they walk
## in two files, light and dark ones in turns like the fields of a chess board, so no bug has the
## tone of the one beside it or before it. Only the picture changes,
## the sim keeps its own distances.
const CROWD_SIZE: float = 0.76
## Ants and roaches come in the thickest rows and get smaller, or their bodies would touch. So do
## long-legs, or their legs would close to one dark net.
const CROWD_SMALL: float = 0.6
const THICK: Array[int] = [
	EnemyCatalog.Kind.ANT, EnemyCatalog.Kind.ROACH, EnemyCatalog.Kind.LONGLEGS
]
const FILE_OFFSET: float = 0.23
## Share of the offset without a crowd. Bugs that come in long rows keep their files always, or
## one would hide the next.
const FILE_LOOSE: float = 0.45
const FILE_SWARM: float = 0.95
const SWARM: Array[int] = [
	EnemyCatalog.Kind.ROACH, EnemyCatalog.Kind.SILVERFISH, EnemyCatalog.Kind.EARWIG
]
## Long-legs step over the bricks, so they have the room beside the way too: four files instead of
## two, the far ones this many times farther out.
const STRIDE_FILES: Array[float] = [1.9, 1.9, 0.65, 0.65]
## The bug closest to the toy box stands before the others: this much nearer to the camera.
const FRONT_LIFT: float = 0.45
const BAR_SIZE: float = 0.95
const BAR_BOSS_SIZE: float = 2.4
## A bug on a balloon hangs this high, and falls this fast once it burst.
const BALLOON_HIGH: float = 1.0
const FALL_SPEED: float = 3.4
## Bugs dance on the spot: how far they turn and how high they hop.
const DANCE_TURN: float = 0.7
const DANCE_HOP: float = 0.16

## The same by kind: read for every bug in every frame.
static var _mesh_of_kind: PackedInt32Array = PackedInt32Array()
static var _loose_of_kind: PackedFloat32Array = PackedFloat32Array()
static var _small_of_kind: PackedFloat32Array = PackedFloat32Array()
static var _boss_of_kind: PackedByteArray = PackedByteArray()
static var _scale_of_kind: PackedFloat32Array = PackedFloat32Array(EnemyModels.DRAW_SCALE)
static var _height_of_kind: PackedFloat32Array = PackedFloat32Array(EnemyModels.DRAW_HEIGHT)
static var _flash_of_kind: PackedFloat32Array = PackedFloat32Array(EnemyModels.FLASH_OF_KIND)
static var _speed_of_kind: PackedFloat32Array = PackedFloat32Array(EnemyCatalog.SPEED)

## Slot of the bug closest to the toy box, -1 without one, and the way to the camera (RoomView).
var front: int = -1
var eye: Vector3 = Vector3.UP
## Heaps of one kind as one big bug, and the numbers over them.
var gangs: BugGangs = BugGangs.new()
var badges: GangBadges = GangBadges.new()
## Bugs that popped a moment ago.
var last_moments: GoneBugs = GoneBugs.new()
## Slots of the bugs that walk on the thread of the weaver, high over the bricks (CardLayer).
var on_thread: Dictionary[int, bool] = {}

var _multis: Array[MultiMesh] = []
var _bars: MultiMesh = MultiMesh.new()
var _used: PackedInt32Array = PackedInt32Array()
var _yaw: PackedFloat32Array = PackedFloat32Array()
var _yaw_born: PackedInt32Array = PackedInt32Array()
## The place in the chess board every slot walks on, 0 to 3, and the one the next bug born in a
## cell gets. Even ones walk on the left.
var _place: PackedInt32Array = PackedInt32Array()
## Where in its step a slot is (_phase), and its small offset: a line of ants is not one ant wide.
var _step: PackedFloat32Array = PackedFloat32Array()
var _wiggle: PackedVector2Array = PackedVector2Array()
## The direction to its right.
var _across: PackedVector2Array = PackedVector2Array()
var _next_place: PackedInt32Array = PackedInt32Array()
## How many cells a thrown bug had to fly when it took off, 0 for who walks.
var _flight: PackedFloat32Array = PackedFloat32Array()
var _bar_count: int = 0
## Who stands with whom, and how small each slot got by it.
var _crowd: BugCrowd = BugCrowd.new()
var _narrow: PackedFloat32Array = PackedFloat32Array()
## Every bug is posed anew about thirty times a second, in a round of two frames at 60 frames a
## second and of more on a faster screen. In between it only walks on with the pose, the look and
## the offset from its place in the sim it had: nobody sees it, and it saves most of the layer.
## Crowds and gangs are counted over a whole round.
var _parts: int = 2
var _part: int = 0
var _rate: float = 60.0
## The model of a bug that may walk on like that, HIDDEN for one inside its gang, POSED for who
## needs a new pose in every frame.
var _model: PackedInt32Array = PackedInt32Array()
var _pose: Array[Transform3D] = []
var _look: PackedColorArray = PackedColorArray()
var _offset: PackedVector3Array = PackedVector3Array()
var _lift: PackedFloat32Array = PackedFloat32Array()
## Where every slot was drawn last, to find the turn of a bug that popped.
var _seen_at: PackedVector3Array = PackedVector3Array()


func _ready() -> void:
	if _loose_of_kind.is_empty():
		for kind: int in EnemyCatalog.COUNT:
			var dust: bool = kind == EnemyCatalog.Kind.DUSTLING
			_mesh_of_kind.append(MESH_KINDS.find(EnemyCatalog.Kind.BUNNY if dust else kind))
			_loose_of_kind.append(FILE_SWARM if SWARM.has(kind) else FILE_LOOSE)
			var small: float = CROWD_SMALL if THICK.has(kind) else CROWD_SIZE
			_small_of_kind.append(1.0 if EnemyCatalog.is_single(kind) else small)
			_boss_of_kind.append(int(EnemyCatalog.is_boss(kind)))
	for kind: int in MESH_KINDS:
		var boss: bool = EnemyCatalog.is_boss(kind)
		var few: bool = boss or EnemyCatalog.is_single(kind)
		_add_model(EnemyModels.mesh(kind), BOSS_CAPACITY if few else CAPACITY)
	_add_model(EnemyModels.bare_snail(), CAPACITY)
	_add_model(EnemyModels.rolled_woodlouse(), CAPACITY)
	_used.resize(_multis.size())
	_next_place.resize(TdGrid.SIZE)
	_bars.transform_format = MultiMesh.TRANSFORM_3D
	_bars.use_custom_data = true
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.62, 0.124)
	_bars.mesh = quad
	_bars.instance_count = BAR_CAPACITY
	_bars.visible_instance_count = 0
	var bar_instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	bar_instance.multimesh = _bars
	bar_instance.material_override = GameMaterials.bar()
	bar_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bar_instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(bar_instance)
	add_child(badges)


## alpha is the share of the current tick that has passed (render interpolation).
func update(enemies: TdEnemies, alpha: float, delta: float) -> void:
	_used.fill(0)
	_bar_count = 0
	_make_room(enemies.count)
	badges.start()
	_part += 1
	if _part >= _parts:
		_start_round(delta)
	var flashes: float = FramePacing.flash
	var tick: int = enemies.tick
	# Local names for what every bug reads: hundreds of them do it in every frame, and going
	# through the object each time cost a third of the layer.
	var at_x: PackedFloat32Array = enemies.x
	var at_y: PackedFloat32Array = enemies.y
	var last_x: PackedFloat32Array = enemies.prev_x
	var last_y: PackedFloat32Array = enemies.prev_y
	var kinds: PackedInt32Array = enemies.kind
	var alive: PackedByteArray = enemies.alive
	var pushed: PackedFloat32Array = enemies.push_left
	var born: PackedInt32Array = enemies.born_tick
	var hit: PackedInt32Array = enemies.hit_tick
	var hp: PackedFloat32Array = enemies.hp
	var max_hp: PackedFloat32Array = enemies.max_hp
	var elite: PackedByteArray = enemies.elite
	var stun: PackedInt32Array = enemies.stun_ticks
	var slow: PackedInt32Array = enemies.slow_ticks
	var dash: PackedInt32Array = enemies.dash_ticks
	var wet_until: PackedInt32Array = enemies.paint.until
	var carry: PackedByteArray = enemies.loads.carry
	var dancing: bool = enemies.loads.dance_until > tick and not Juice.reduced_motion
	var wide: PackedByteArray = enemies.wide
	var following: PackedInt32Array = gangs.ahead
	var shown: PackedFloat32Array = gangs.shown
	var grown: PackedFloat32Array = gangs.grown
	var many: PackedInt32Array = gangs.many
	var full: PackedInt32Array = _crowd.many
	var full_now: PackedInt32Array = _crowd.many_now
	var first_now: PackedInt32Array = _crowd.first_now
	var next_now: PackedInt32Array = _crowd.next_now
	var parts: int = _parts
	for slot: int in enemies.count:
		if alive[slot] == 0:
			continue
		var fresh: bool = _yaw_born[slot] != born[slot]
		var known: int = _model[slot]
		var own: bool = slot % parts == _part
		var alone: bool = fresh or slot == front or pushed[slot] > 0.0
		if not (own or alone or dancing or known == POSED):
			# Between two poses.
			if known == HIDDEN:
				continue
			var went: int = _used[known]
			var model: MultiMesh = _multis[known]
			if went >= CAPACITY:
				continue
			var was_x: float = last_x[slot]
			var was_y: float = last_y[slot]
			var there: Vector3 = _offset[slot]
			there.x += was_x + (at_x[slot] - was_x) * alpha
			there.z += was_y + (at_y[slot] - was_y) * alpha
			_seen_at[slot] = there
			var pose: Transform3D = _pose[slot]
			pose.origin = there
			model.set_instance_transform(went, pose)
			model.set_instance_custom_data(went, _look[slot])
			_used[known] = went + 1
			if many[slot] > 1:
				_badge(kinds[slot], slot, there)
			if tick - hit[slot] < BAR_TICKS:
				_hurt(enemies, slot, there)
			continue
		var kind: int = kinds[slot]
		if fresh:
			gangs.born(slot)
			_lift[slot] = 0.0
		# Who is posed in every frame eases a little in each, the others in one go for their round.
		var passed: float = delta * float(parts if own and known != POSED else 2)
		if known == HIDDEN and not own and not alone:
			continue
		if (own or alone) and (following[slot] >= 0 or shown[slot] < 1.0):
			var leader: int = gangs.walk(enemies, slot, alone, passed)
			if leader >= 0:
				# Gone into its leader: only counted, for the crowd and for the badge.
				if own:
					_crowd.stand(BugCrowd.cell_index(at_x[slot], at_y[slot]), slot)
				_seen_at[slot] = _seen_at[leader]
				_model[slot] = HIDDEN
				continue
		var mesh_slot: int = _mesh_of_kind[kind]
		if kind == EnemyCatalog.Kind.SNAIL and enemies.shell[slot] <= 0:
			mesh_slot = BARE_SNAIL
		var rolled: bool = kind == EnemyCatalog.Kind.WOODLOUSE and enemies.guard[slot] < 1.0
		if rolled:
			mesh_slot = ROLLED
		var used: int = _used[mesh_slot]
		var multi: MultiMesh = _multis[mesh_slot]
		if used >= multi.instance_count:
			continue
		var x: float = last_x[slot]
		var y: float = last_y[slot]
		var dx: float = at_x[slot] - x
		var dy: float = at_y[slot] - y
		x += dx * alpha
		y += dy * alpha
		var boss: bool = _boss_of_kind[kind] != 0
		var turn: float = minf(passed * 10.0, 1.0)
		var settle: float = minf(passed * 4.0, 1.0)
		var yaw: float = _yaw[slot]
		if fresh:
			_yaw_born[slot] = born[slot]
			yaw = atan2(dx, dy) if dx != 0.0 or dy != 0.0 else 0.0
			_narrow[slot] = 0.0
			_crowd.born(slot)
			var home: int = BugCrowd.cell_index(at_x[slot], at_y[slot])
			_place[slot] = _next_place[home]
			_next_place[home] = (_next_place[home] + 1) % 4
			_step[slot] = _phase(slot)
		elif (dx != 0.0 or dy != 0.0) and pushed[slot] <= 0.0:
			yaw = lerp_angle(yaw, atan2(dx, dy), turn)
		if yaw != _yaw[slot] or fresh:
			_yaw[slot] = yaw
			_across[slot] = Vector2(cos(yaw), -sin(yaw))
		var across: Vector2 = _across[slot]
		var size: float = _scale_of_kind[kind]
		var champion: bool = elite[slot] != 0
		var narrow: float = 0.0
		if not boss and kind != EnemyCatalog.Kind.CENTI_PART:
			# How full its cell is, 0 with room around it and 1 in a crowd. It follows slowly, so
			# nobody jumps in size at the edge of a cell. The first bug always keeps its full
			# size.
			var wanted: float = 0.0
			if x >= 0.0 and y >= 0.0 and x < float(TdGrid.WIDTH) and y < float(TdGrid.HEIGHT):
				var cell: int = int(y) * TdGrid.WIDTH + int(x)
				if own:
					full_now[cell] += 1
					next_now[slot] = first_now[cell]
					first_now[cell] = slot
				if slot != front and full[cell] > 1:
					wanted = BugCrowd.fullness(full[cell])
			narrow = _narrow[slot]
			narrow += (wanted - narrow) * settle
			_narrow[slot] = narrow
			if many[slot] == 0 and grown[slot] == 0.0:
				size *= (1.0 + (_small_of_kind[kind] - 1.0) * narrow) * shown[slot]
			else:
				size *= gangs.size(slot, _small_of_kind[kind], narrow, passed)
		if champion:
			size *= CHAMPION_SIZE
		var height: float = _height_of_kind[kind]
		if height > 0.0:
			height += sin(float(tick + slot * 7) * 0.2) * 0.08
		var left: float = pushed[slot]
		var hangs: bool = on_thread.has(slot)
		var carries: bool = carry[slot] != 0 or hangs
		if carries or _lift[slot] > 0.0:
			var item: int = LuggageCatalog.Item.BALLOON if hangs else int(carry[slot])
			height += _hang(slot, item, tick, 0.0 if fresh else delta)
		if left > 0.0:
			# Thrown back: in a bow through the air, the farther the higher.
			_flight[slot] = maxf(_flight[slot], left)
			height += sin(PI * left / _flight[slot]) * minf(_flight[slot] * 0.28, MAX_BOW)
		else:
			_flight[slot] = 0.0
		if dancing and stun[slot] > 0:
			var beat: float = (float(tick) + alpha) * 0.42 + float(slot % 3)
			yaw += sin(beat) * DANCE_TURN
			height += absf(sin(beat)) * DANCE_HOP
			across = Vector2(cos(yaw), -sin(yaw))
		var aside: Vector2 = Vector2.ZERO
		if wide[slot] != 0:
			# Two lanes: the sim keeps the bugs of one lane apart, the other one fills the gaps.
			aside = across * (LANE_OFFSET if enemies.lane[slot] == 0 else -LANE_OFFSET)
		elif kind != EnemyCatalog.Kind.CENTI_PART:
			var file: float = FILE_OFFSET if _place[slot] & 1 == 1 else -FILE_OFFSET
			var loose: float = _loose_of_kind[kind]
			file *= loose + (1.0 - loose) * narrow
			if kind == EnemyCatalog.Kind.LONGLEGS:
				file *= STRIDE_FILES[_place[slot]]
			aside = _wiggle[slot] * (0.2 - 0.12 * narrow) + across * file
		if narrow > 0.0:
			if own and _crowd.is_turn_of(slot):
				_crowd.push_apart(slot, _seen_at, at_x[slot], at_y[slot], across, aside)
				if not champion and slot != front and not carries:
					var cell: int = BugCrowd.cell_index(at_x[slot], at_y[slot])
					gangs.join(enemies, slot, full[cell], _crowd.first[cell], _crowd.next)
			aside += _crowd.eased(slot, settle)
		var origin: Vector3 = Vector3(
			x + aside.x - RoomSpace.HALF.x, height, y + aside.y - RoomSpace.HALF.y
		)
		_seen_at[slot] = origin
		_offset[slot] = origin - Vector3(x, 0.0, y)
		_model[slot] = POSED if boss or rolled or carries or _lift[slot] > 0.0 else mesh_slot
		if slot == front and not boss:
			origin += eye * FRONT_LIFT
		# Turned about the vertical axis and scaled, written out.
		var basis: Basis = Basis(
			Vector3(across.x, 0.0, across.y) * size,
			Vector3(0.0, size, 0.0),
			Vector3(-across.y, 0.0, across.x) * size
		)
		if rolled:
			# About the middle of the ball, not about the floor.
			basis *= Basis(Vector3.RIGHT, float(tick + slot) * ROLL_SPEED)
			origin += (Vector3.UP * size - basis * Vector3.UP) * 0.24
		if boss and not Juice.reduced_motion:
			var age: float = float(tick - born[slot]) + alpha
			origin.y += _drop_height(age)
			basis = basis.scaled(_landing(age))
		var stand: Transform3D = Transform3D(basis, origin)
		_pose[slot] = stand
		multi.set_instance_transform(used, stand)
		var since_hit: float = float(tick - hit[slot])
		var flash: float = 0.0
		if since_hit < FLASH_TICKS:
			flash = (
				minf(1.0 - since_hit / FLASH_TICKS, 1.0) * FLASH * _flash_of_kind[kind] * flashes
			)
		var held: bool = stun[slot] > 0
		var slowed: bool = slow[slot] > 0
		var pace: float = _speed_of_kind[kind] * (0.5 if slowed else 1.0)
		if dash[slot] > 0:
			pace *= 2.0
		var chill: float = 0.0
		if held:
			pace = 0.0
			chill = 1.6
		elif slowed:
			chill = 0.35 if boss else 0.9
		if champion:
			chill += 2.0
		if wet_until[slot] > tick:
			chill += 4.0
		var look: Color = Color(_step[slot], flash, pace, chill)
		_look[slot] = look
		multi.set_instance_custom_data(used, look)
		_used[mesh_slot] = used + 1
		if boss:
			_bar(
				Vector3(origin.x, EnemyModels.BAR_HEIGHT[kind], origin.z),
				BAR_BOSS_SIZE,
				hp[slot] / max_hp[slot]
			)
			continue
		if many[slot] > 1:
			_badge(kind, slot, origin)
		if since_hit < BAR_TICKS:
			_hurt(enemies, slot, origin)
	last_moments.draw(self, delta)
	badges.finish()
	for index: int in _multis.size():
		_multis[index].visible_instance_count = _used[index]
	_bars.visible_instance_count = _bar_count


## The arrays grow with the bugs of the biggest wave.
func _make_room(slots: int) -> void:
	gangs.make_room(slots)
	_crowd.make_room(slots)
	if _yaw.size() >= slots:
		return
	for list: PackedInt32Array in [_place, _model]:
		list.resize(slots)
	for list: PackedFloat32Array in [_yaw, _flight, _narrow, _lift, _step]:
		list.resize(slots)
	for list: PackedVector3Array in [_seen_at, _offset]:
		list.resize(slots)
	_across.resize(slots)
	while _yaw_born.size() < slots:
		var slot: int = _yaw_born.size()
		_yaw_born.append(-1)
		var x: float = float((slot * 37) % 11) / 11.0 - 0.5
		_wiggle.append(Vector2(x, float((slot * 53) % 7) / 7.0 - 0.5))
	_pose.resize(slots)
	_look.resize(slots)


## Every bug was posed: the crowds are known, and as many frames as the screen shows in the time of
## a pose make the next round.
func _start_round(delta: float) -> void:
	_part = 0
	_rate = lerpf(_rate, 1.0 / maxf(delta, 0.001), 0.2)
	_parts = clampi(roundi(_rate / POSES_A_SECOND), 2, MOST_PARTS)
	gangs.start()
	_crowd.start_round()


## How high a bug hangs under its balloon, or is still in the air once that burst.
func _hang(slot: int, item: int, tick: int, delta: float) -> float:
	if item == LuggageCatalog.Item.BALLOON:
		_lift[slot] = minf(_lift[slot] + delta * 1.2, 1.0)
		return _lift[slot] * BALLOON_HIGH + sin(float(tick + slot * 7) * 0.1) * 0.06
	_lift[slot] = maxf(_lift[slot] - delta * FALL_SPEED, 0.0)
	return _lift[slot] * _lift[slot] * BALLOON_HIGH


## A bug that was hit a moment ago shows its health once it lost a good part of it, unless it walks
## in a crowd. A champion always does.
func _hurt(enemies: TdEnemies, slot: int, at: Vector3) -> void:
	var share: float = enemies.hp[slot] / enemies.max_hp[slot]
	var champion: bool = enemies.elite[slot] != 0
	if share >= (BAR_FROM_CHAMPION if champion else BAR_FROM):
		return
	var left: float = BAR_TICKS - float(enemies.tick - enemies.hit_tick[slot])
	var shown: float = clampf(left / 8.0, 0.0, 1.0)
	if not champion:
		shown *= clampf((BAR_CROWD - _narrow[slot]) * 5.0, 0.0, 1.0)
	if shown > 0.02:
		var high: float = EnemyModels.BAR_HEIGHT[enemies.kind[slot]]
		_bar(Vector3(at.x, high, at.z), BAR_SIZE, share, shown)


## Where in its step a bug is. The fraction says to the shader if it is a light or a dark one.
func _phase(slot: int) -> float:
	var light: bool = _place[slot] == 1 or _place[slot] == 2
	return float(slot % 97) * 2.0 + (0.7 if light else 0.2)


## A bug popped here (GoneBugs).
func gone(kind: int, at: Vector3) -> void:
	var yaw: float = 0.0
	var best: float = 1.0
	for slot: int in _seen_at.size():
		var away: float = Vector2(_seen_at[slot].x - at.x, _seen_at[slot].z - at.z).length()
		if away < best:
			best = away
			yaw = _yaw[slot]
	last_moments.pop(kind, at, yaw)


## Draws one more bug of a kind in this frame.
func put(kind: int, place: Transform3D, white: float) -> void:
	var mesh_slot: int = _mesh_of_kind[kind]
	var used: int = _used[mesh_slot]
	if used >= _multis[mesh_slot].instance_count:
		return
	_multis[mesh_slot].set_instance_transform(used, place)
	_multis[mesh_slot].set_instance_custom_data(used, Color(0.0, white, 0.0, 0.0))
	_used[mesh_slot] = used + 1


func _badge(kind: int, slot: int, at: Vector3) -> void:
	var high: float = EnemyModels.BAR_HEIGHT[kind] + 0.22 + gangs.grown[slot] * 0.05
	badges.put(Vector3(at.x, high, at.z), gangs.many[slot] + 1)


## Is this bug drawn, or is it a part of a gang?
func is_shown(slot: int) -> bool:
	return slot < gangs.shown.size() and gangs.shown[slot] > 0.5


## A boss falls onto the rug and presses itself flat as it lands.
static func _drop_height(age: float) -> float:
	var left: float = clampf(1.0 - age / BOSS_DROP_TICKS, 0.0, 1.0)
	return BOSS_DROP * (1.0 - (1.0 - left) * (1.0 - left)) * left


static func _landing(age: float) -> Vector3:
	var after: float = age - BOSS_DROP_TICKS
	if after < 0.0:
		return Vector3(0.92, 1.12, 0.92)
	var ring: float = exp(-after * 0.16) * cos(after * 0.55) * 0.34
	return Vector3(1.0 + ring * 0.6, 1.0 - ring, 1.0 + ring * 0.6)


## Where a bug was drawn last, and which way it looked.
func spot(slot: int) -> Vector3:
	return _seen_at[slot] if slot < _seen_at.size() else Vector3.ZERO


func turn(slot: int) -> float:
	return _yaw[slot] if slot < _yaw.size() else 0.0


func _add_model(mesh: ArrayMesh, capacity: int) -> void:
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = capacity
	for index: int in multi.instance_count:
		# Neighbours in a crowd differ a little in tone.
		var tone: float = 0.9 + float((index * 7) % 5) * 0.06
		multi.set_instance_color(index, Color(tone, tone, tone))
	multi.visible_instance_count = 0
	_multis.append(multi)
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = GameMaterials.bug(capacity == BOSS_CAPACITY)
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)
	# The same bugs once more, only where something hides them.
	var hidden: MultiMeshInstance3D = MultiMeshInstance3D.new()
	hidden.multimesh = multi
	hidden.material_override = GameMaterials.xray(capacity == BOSS_CAPACITY)
	hidden.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hidden.custom_aabb = instance.custom_aabb
	add_child(hidden)


func _bar(at: Vector3, size: float, share: float, solid: float = 1.0) -> void:
	if _bar_count >= BAR_CAPACITY or share >= 0.995:
		return
	_bars.set_instance_transform(_bar_count, Transform3D(Basis.from_scale(Vector3.ONE * size), at))
	_bars.set_instance_custom_data(_bar_count, Color(share, solid, 0.0, 0.0))
	_bar_count += 1
