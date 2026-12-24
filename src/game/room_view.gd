class_name RoomView
extends Node3D
## The 3D toy room: scenery, camera, light and the layers that draw a TdSim. The camera
## is fixed and tilted; fit() frames the rug inside the part of the screen the HUD
## leaves free. Portrait looks down on the rug. Landscape stands lower with a wider lens and
## keeps the top of the screen for the wall of the room, its window and its furniture.

const FOV: float = 30.0
const PITCH: float = deg_to_rad(57.0)
## The same two in landscape.
const FOV_WIDE: float = 40.0
const PITCH_WIDE: float = deg_to_rad(50.0)
## Portrait: steep enough to see behind the bricks, with a lens wide enough for the wall above.
const FOV_TALL: float = 40.0
const PITCH_TALL: float = deg_to_rad(61.0)
## Share of the free height above the rug that shows the room, at least.
const HEADROOM: float = 0.27
const HEADROOM_TALL: float = 0.12
const RUG_CELLS: Rect2i = Rect2i(0, 0, TdGrid.WIDTH, TdGrid.HEIGHT)
## Toys are drawn bigger on the small rug of a phone.
const PORTRAIT_TOYS: float = 1.04
## The whole picture gets quieter with a wave and louder after it: slowly, or it would blink twice
## a wave.
const HUSH_SPEED: float = 0.7
## How far the bricks step back for a few toys, and the number of toys that asks for all of it: a
## young run keeps its colors, a full rug gets out of the way of its toys.
const HUSH_LEAST: float = 0.45
const HUSH_TOYS: float = 14.0
## Bugs worth less pop without a number, a line of ants would drown the rug in them.
const NUMBER_FROM_COINS: float = 10.0
## Share of the effects in landscape without a crowd (calm()).
const CALM_LANDSCAPE: float = 0.75
## A pop never gets weaker than this share, however full the rug is.
const POP_FLOOR: float = 0.7

## RoomCatalog.Room to build; set it before the view enters the tree.
var room: int = RoomCatalog.Room.BEDROOM
var belts: BeltLayer = BeltLayer.new()
var pipes: PipeLayer = PipeLayer.new()
var ground: GroundLayer = GroundLayer.new()
var wagon: WagonLayer = WagonLayer.new()
var bricks: BrickLayer = BrickLayer.new()
var toys: ToyLayer = ToyLayer.new()
var alarm: BoxAlarm = BoxAlarm.new()
var enemies: EnemyLayer = EnemyLayer.new()
var fx: FxLayer = FxLayer.new()
var luggage: LuggageLayer = LuggageLayer.new()
## What the card of the wave puts on the rug.
var cards: CardLayer = CardLayer.new()
var pairs: PairLayer = PairLayer.new()
## The hand of the player, and what the toys did after a wave.
var hand: FlickHand = FlickHand.new()
var tags: ToyTags = ToyTags.new()
var path: PathLayer = PathLayer.new(Color("5a3f34"), 0.55, 1.0)
## The way once the wagon with the toy box rolled on.
var later: PathLayer = PathLayer.new(Color("e0631a"), 0.42)
## A golden star at the toy box, for a house full of golden windows.
var trophy: MeshInstance3D = MeshInstance3D.new()
var preview: PathLayer = PathLayer.new(Color("1d6fe0"), 0.95)
## Where the bugs come in.
var doors: EntryLayer = EntryLayer.new()
var camera: Camera3D = Camera3D.new()
var moments: RoomMoments = RoomMoments.new(fx)

var _sim: TdSim
## False until the first bind, so the markers of a loaded run do not pop in.
var _bound: bool = false
var _yaw: float = 0.0
var _pitch: float = PITCH
var _fov: float = FOV
var _target: Vector3 = Vector3.ZERO
var _distance: float = 30.0
## Where the camera stands when nothing special happens.
var _home: Vector3 = Vector3.ZERO
var _aspect: float = 1.0
## 0 while building, 1 while a wave runs.
var _calm: float = 0.0
## Share of the step back that the toys on the rug ask for.
var _crowd: float = HUSH_LEAST
## What the shaders were told last: every word to them costs a frame a little.
var _quiet: float = -1.0
var _sun: DirectionalLight3D = DirectionalLight3D.new()
var _environment: Environment = Environment.new()
var _watch_turn: int = 0
## The wave whose first BOING was shouted: a word at every jump of every box would cover the bugs.
var _shouted: int = 0
## Light that falls through the windows, only on high quality.
var _shafts: Node3D
var _map: Image = GameMaterials.empty_map()


func _ready() -> void:
	GameMaterials.use(room)
	hush(1.0, false)
	RoomDecor.build(self, room)
	for layer: Node3D in [
		belts,
		pipes,
		path,
		later,
		preview,
		doors,
		ground,
		wagon,
		bricks,
		toys,
		enemies,
		luggage,
		cards,
		pairs,
		hand,
		tags,
		fx,
	]:
		add_child(layer)
	trophy.mesh = WagonLayer.trophy_mesh()
	trophy.material_override = GameMaterials.icon()
	trophy.visible = false
	add_child(trophy)
	preview.position.y = 0.01
	later.position.y = -0.008
	camera.fov = FOV
	camera.near = 1.0
	camera.far = 140.0
	add_child(camera)
	camera.make_current()
	add_child(_sun)
	var world: WorldEnvironment = WorldEnvironment.new()
	RoomLight.shine(_sun, _environment, room)
	world.environment = _environment
	add_child(world)
	add_child(alarm)
	_shafts = RoomAir.shafts(room)
	set_quality(Settings.data.high_quality)
	Events.setting_changed.connect(_on_setting)
	add_child(RoomAir.motes())
	add_child(_shafts)
	_apply_camera()


## Who is closest to the toy box, and how close, 0 far to 1 there. Asked every fourth frame: it
## goes through all bugs and hardly changes from one frame to the next.
func _find_front() -> float:
	var least: float = INF
	self.enemies.front = -1
	var enemies: TdEnemies = _sim.enemies
	var alive: PackedByteArray = enemies.alive
	var at_x: PackedFloat32Array = enemies.x
	var at_y: PackedFloat32Array = enemies.y
	var way: PackedInt32Array = _sim.grid.dist
	for slot: int in enemies.count:
		if alive[slot] == 0:
			continue
		var x: int = floori(at_x[slot])
		var y: int = floori(at_y[slot])
		if x < 0 or y < 0 or x >= TdGrid.WIDTH or y >= TdGrid.HEIGHT:
			continue
		var left: float = float(way[y * TdGrid.WIDTH + x])
		if left >= 0.0 and left < least:
			least = left
			self.enemies.front = slot
	return 1.0 - minf(BoxAlarm.CELLS, least) / BoxAlarm.CELLS


## Looks for the first bug now and then; the ring around the box shows how close it is.
func _watch_box(box: Vector3, delta: float) -> void:
	_watch_turn = (_watch_turn + 1) % 4
	if _watch_turn == 1:
		alarm.wanted = _find_front()
	alarm.update(box, delta)


## Writes where bricks and toys stand, for the soft dark around their feet.
func _draw_map() -> void:
	_map.fill(Color(0.0, 0.0, 0.0, 1.0))
	for index: int in TdGrid.SIZE:
		if _sim.grid.brick[index] != 0:
			_map.set_pixelv(TdGrid.cell_of(index), Color(1.0, 0.0, 0.0, 1.0))
	for tower: TdTower in _sim.combat.towers:
		_map.set_pixelv(tower.cell, Color(1.0, 1.0, 0.0, 1.0))
	cards.paint(_map)
	GameMaterials.show_map(room, _map)


func bind(sim: TdSim) -> void:
	_sim = sim
	GameMaterials.use(room)
	_draw_map()
	belts.sync(sim.grid)
	pipes.sync(sim.grid)
	bricks.sync(sim.grid, false)
	toys.sync(sim.combat, false)
	wagon.sync(sim.grid, sim.plan.box_stays(sim.wave) == 1, false)
	cards.sync(sim)
	show_current_path()
	if not _bound:
		add_child(FirstDraw.of(self))
	_bound = true


## Redraws bricks and toys after the sim changed. New bricks get a dust puff.
## Returns how many brick cells and toys are new, as Vector2i(bricks, toys).
func refresh() -> Vector2i:
	GameMaterials.use(room)
	_draw_map()
	belts.sync(_sim.grid)
	var fresh: Array[Vector2i] = bricks.sync(_sim.grid)
	for cell: Vector2i in fresh:
		fx.burst(RoomSpace.cell_center(cell, 0.1), Color("8f8776"), 7, 2.0)
	if not fresh.is_empty():
		moments.brick_lands(fresh, calm())
	var changed: Array[Vector2i] = toys.sync(_sim.combat)
	for cell: Vector2i in changed:
		fx.burst(RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT + 0.3), GameColors.GOLD, 8, 2.6)
	for cell: Vector2i in toys.upgraded:
		moments.upgraded(cell)
	wagon.sync(_sim.grid, _sim.plan.box_stays(_sim.wave) == 1)
	cards.sync(_sim)
	show_current_path()
	return Vector2i(fresh.size(), changed.size())


func show_current_path() -> void:
	var entries: Array[int] = _open_entries()
	path.show_paths(_sim.grid, _sim.grid.dist, entries)
	doors.sync(_sim.grid, entries, _bound)
	_open_door(entries.has(RoomDecor.DOOR_ENTRY))
	if not _sim.grid.stops.is_empty():
		later.show_paths(_sim.grid, _sim.grid.ahead_dist, entries, _sim.grid.dist)


## The bedroom door is shut until bugs come through it.
func _open_door(open: bool) -> void:
	if room != RoomCatalog.Room.BEDROOM:
		return
	for part: StringName in [RoomDecor.DOOR_GAP, RoomDecor.DOOR_SHUT]:
		var node: Node = get_node_or_null(NodePath(part))
		if node is Node3D:
			var shape: Node3D = node
			shape.visible = open == (part == RoomDecor.DOOR_GAP)


func _open_entries() -> Array[int]:
	var entries: Array[int] = []
	for entry: int in TdGrid.ENTRY_COUNT:
		if _sim.entry_active(entry):
			entries.append(entry)
	return entries


## Path the bugs would take with these extra bricks. Empty list hides the preview.
func show_preview_path(cells: Array[Vector2i]) -> void:
	if cells.is_empty():
		preview.hide_paths()
		return
	preview.show_paths(_sim.grid, _sim.grid.field_with(cells), _open_entries())


## Visual side of one sim event.
func play_event(events: TdEvents, index: int) -> void:
	var a: float = events.value(index, 0)
	var x: float = events.value(index, 1)
	var y: float = events.value(index, 2)
	var d: float = events.value(index, 3)
	var full: float = calm()
	match events.kind_at(index):
		TdEvents.Kind.FIRE:
			ToyShots.play(self, _sim, int(a), Vector2(x, y), d > 0.5)
		TdEvents.Kind.IMPACT:
			var shot: int = int(a)
			var marble: bool = shot == TdCombat.Shot.MARBLE or shot == TdCombat.Shot.JAM
			var color: Color = Color("4e7197") if marble else Color("dcc292")
			if shot == TdCombat.Shot.JAM:
				color = Color("6f4a8c")
			elif shot == TdCombat.Shot.BOMBER:
				color = Color("d4a64b")
			color.a = full
			var at: Vector3 = RoomSpace.world(x, y, 0.3 if marble else 1.3)
			var kind: FxLayer.Hit = FxLayer.Hit.STAR
			if shot == TdCombat.Shot.JAM:
				kind = FxLayer.Hit.SPLAT
			fx.ring(RoomSpace.world(x, y, 0.06 if marble else 1.3), d, Color(color, 0.6 * full))
			fx.hit(at, clampf(d * 0.6, 0.4, 0.9), color, kind, 0.24)
		TdEvents.Kind.DIED:
			var kind: int = int(a)
			var height: float = EnemyModels.DRAW_HEIGHT[kind] + 0.2
			var boss: bool = EnemyCatalog.is_boss(kind)
			enemies.gone(kind, RoomSpace.world(x, y))
			if boss and not Juice.reduced_motion:
				# It swells first (EnemyLayer.gone), then it goes off.
				fx.later(GoneBugs.BOSS_SECONDS, _pop_bug.bind(kind, Vector2(x, y), full))
				moments.boss_swells(RoomSpace.world(x, y, 0.07), GoneBugs.BOSS_SECONDS)
			else:
				_pop_bug(kind, Vector2(x, y), full)
			if d >= NUMBER_FROM_COINS:
				var at: Vector3 = RoomSpace.world(x, y, height + 0.7)
				var pay: Callable = fx.number.bind(at, "+%d" % int(d), GameColors.GOLD, boss)
				# The pay of a boss comes with the bang, or it would hide its face.
				if boss and not Juice.reduced_motion:
					fx.later(GoneBugs.BOSS_SECONDS, pay)
				else:
					pay.call()
		TdEvents.Kind.LEAKED:
			fx.ring(RoomSpace.world(x, y, 0.7), 1.3, Color("bd4e42"), 0.45)
			fx.number(RoomSpace.world(x, y, 1.5), "-%d" % int(d), Color("bd4e42"), true)
		TdEvents.Kind.STUD_COINS:
			fx.burst(RoomSpace.world(x, y, RoomSpace.BRICK_HEIGHT + 0.4), GameColors.GOLD, 5, 2.2)
		TdEvents.Kind.SHELL_BROKE:
			fx.burst(RoomSpace.world(x, y, 0.5), GameColors.bug(EnemyCatalog.Kind.SNAIL), 8, 2.8)
		TdEvents.Kind.STOMP:
			fx.ring(RoomSpace.world(x, y, 0.1), d * 1.1, Color("cc7744"), 0.6)
			fx.ring(RoomSpace.world(x, y, 0.75), d, Color("dcc292"), 0.45)
			fx.burst(RoomSpace.world(x, y, 0.3), Color("d6cdb8"), 18, 3.4)
		TdEvents.Kind.BANG:
			fx.ring(RoomSpace.world(x, y, 0.1), d, Color("d4a64b"), 0.35)
			if a > 0.5:
				for color: Color in [Color("eae0ca"), Color("5c929d"), Color("d4a64b")]:
					fx.burst(RoomSpace.world(x, y, 0.7), color, roundi(8.0 * full), 3.2)
			else:
				fx.burst(RoomSpace.world(x, y, 0.4), Color("cc7744"), roundi(12.0 * full), 3.4)
		TdEvents.Kind.BOING:
			fx.ring(RoomSpace.world(x, y, 0.08), d, Color("bd4e42"), 0.45)
			if _shouted != _sim.wave:
				_shouted = _sim.wave
				fx.number(RoomSpace.world(x, y, 2.0), tr("BOING_SHOUT"), Color("d4a64b"))
		TdEvents.Kind.PIPE, TdEvents.Kind.LUMP, TdEvents.Kind.GLOW:
			_play_ground(events.kind_at(index), int(a), Vector2(x, y), d)
		TdEvents.Kind.CHARGE, TdEvents.Kind.CURL, TdEvents.Kind.RAM:
			_play_ground(events.kind_at(index), int(a), Vector2(x, y), d)
		TdEvents.Kind.GUARDED:
			fx.ring(RoomSpace.world(x, y, 0.7), 1.2, Color("5c929d"), 0.45)
			fx.burst(RoomSpace.world(x, y, 0.8), Color("5c929d"), 10, 3.0)
		TdEvents.Kind.KICK:
			wagon.kick()
			fx.number(RoomSpace.world(x, y, 2.4), "!", Color("bd4e42"), true)
			fx.burst(wagon.middle(), Color("dfd5c0"), 16, 3.2)
		TdEvents.Kind.ROLLED:
			wagon.sync(_sim.grid, _sim.plan.box_stays(_sim.wave) == 1)
			show_current_path()
			fx.ring(RoomSpace.world(x, y, 0.08), EnemyCatalog.WAGON_RADIUS, Color("d4a64b"), 0.7)
		TdEvents.Kind.SPLAT:
			var wet: Color = GameColors.GOLD if int(a) == ToyCatalog.Branch.B else Color("eae0ca")
			fx.ring(RoomSpace.world(x, y, 0.07), d, Color(wet, full), 0.4)
			fx.hit(RoomSpace.world(x, y, 0.4), 0.7, wet, FxLayer.Hit.SPLAT, 0.3)
		TdEvents.Kind.GULP:
			fx.burst(RoomSpace.world(x, y, 0.5), GameColors.bug(int(d)), roundi(6.0 * full), 1.6)
		TdEvents.Kind.UNPACKED:
			LoadShots.unpack(fx, int(a), Vector2(x, y), int(d))
		TdEvents.Kind.FLICKED:
			LoadShots.flick(self, int(a), Vector2(x, y), d > 0.5)
		TdEvents.Kind.WAVE_STARTED:
			tags.start_wave(_sim.combat.stats)
		TdEvents.Kind.BOSS_IN:
			moments.boss_arrives(RoomSpace.world(x, y, 0.08))


## A pop is the reward of a hit: the crowd calms the hits around it but not the pop itself, and
## on a phone its pieces are bigger so they read on a small rug.
func _pop_bug(kind: int, at: Vector2, full: float) -> void:
	var boss: bool = EnemyCatalog.is_boss(kind)
	var high: Vector3 = RoomSpace.world(at.x, at.y, EnemyModels.DRAW_HEIGHT[kind] + 0.2)
	var strength: float = maxf(full / CALM_LANDSCAPE, POP_FLOOR)
	var size: float = 1.7 if _aspect < 1.0 else 1.2
	var color: Color = GameColors.bug(kind)
	var puff: Color = Color("eae0ca").lerp(color, 0.12)
	# In a crowd the cloud is small and thin: the bugs behind it walk on.
	puff.a = lerpf(0.45, 1.0, clampf(full / CALM_LANDSCAPE, 0.0, 1.0))
	if not boss:
		fx.pop(high, color, roundi(10.0 * strength), size, 0.3 + 0.44 * strength, puff)
		return
	fx.pop(high, color, 26, size * 1.4, 2.2, puff)
	moments.boss_bursts(high)


## The camera stands still from the first wave to the last: it only comes closer to the toy box when
## the run is over (RoomMoments.look). A hit is shown by what is hit, never by the whole picture.
func frame(alpha: float, delta: float) -> void:
	toys.update(_sim.combat, _sim.enemies, delta)
	wagon.update(delta)
	belts.run(delta, _calm)
	for lane: PathLayer in [path, later, preview]:
		lane.drift(delta, _calm)
	doors.count(_sim)
	var box: Vector3 = toy_box()
	_watch_box(box, delta)
	trophy.position = box + Vector3(0.0, 0.5, 0.0)
	if not Juice.reduced_motion:
		trophy.rotation.y += delta * 1.2
	enemies.update(_sim.enemies, alpha, delta)
	cards.update(_sim, enemies, delta)
	if cards.shade(_sim, _map, delta):
		GameMaterials.show_map(room, _map)
	luggage.update(_sim.enemies, enemies, delta)
	hand.update(_sim.enemies, enemies, delta)
	tags.update(delta)
	fx.update(_sim.combat, alpha, delta)
	ground.update(_sim.combat, alpha)
	if pairs.update(_sim, alpha, delta):
		show_current_path()
	moments.update(delta)
	camera.fov = _fov * (1.0 - moments.closer())
	camera.position = _home + moments.look_shift(_target) + moments.slide_shift()
	path.burn(moments.night_share())
	var bright: float = moments.light_share()
	RoomLight.dim(_sun, _environment, room, bright)


## Where the toy box stands now, also on its wagon.
func toy_box() -> Vector3:
	return wagon.middle() if wagon.visible else RoomSpace.cell_center(_sim.grid.goal)


## Bricks, shadows and the floor step back while a wave runs, and come back after it.
func hush(delta: float, fighting: bool) -> void:
	_calm = move_toward(_calm, 1.0 if fighting else 0.0, delta * HUSH_SPEED)
	# The first call comes before there is a run.
	var toys_out: int = _sim.combat.towers.size() if _sim != null else 0
	var share: float = clampf(float(toys_out) / HUSH_TOYS, 0.0, 1.0)
	_crowd = move_toward(_crowd, lerpf(HUSH_LEAST, 1.0, share), delta * HUSH_SPEED * 0.3)
	doors.update(delta, fighting)
	if _calm * _crowd == _quiet:
		return
	_quiet = _calm * _crowd
	RenderingServer.global_shader_parameter_set(&"calm", _quiet)
	_sun.shadow_opacity = lerpf(RoomLight.SHADE, RoomLight.SHADE_CALM, _quiet)


## Frames the rug inside free (fractions of the screen, 0 to 1). In landscape the room
## is seen from the side so the long axis of the rug runs across the screen.
func fit(free: Rect2, aspect: float, sideways: bool, zoom: float = 1.0) -> void:
	_aspect = aspect
	_yaw = PI * 0.5 if sideways else 0.0
	_pitch = PITCH_WIDE if sideways else PITCH_TALL
	_fov = FOV_WIDE if sideways else FOV_TALL
	moments.reach = 1.0 if sideways else 0.4
	RoomDecor.suit(self, room, not sideways, sideways)
	var headroom: float = HEADROOM if sideways else HEADROOM_TALL
	var frame: Rect2 = free.grow_side(SIDE_TOP, -free.size.y * headroom)
	_target = Vector3.ZERO
	_distance = 30.0
	for pass_index: int in 10:
		_apply_camera()
		var box: Rect2 = _projected_bounds()
		var grow: float = maxf(box.size.x / frame.size.x, box.size.y / frame.size.y)
		_distance *= lerpf(1.0, grow, 0.9)
		_apply_camera()
		box = _projected_bounds()
		# What the width leaves over goes to the room behind the rug.
		var offset: Vector2 = Vector2(
			box.get_center().x - frame.get_center().x, box.end.y - frame.end.y
		)
		var span: float = 2.0 * _distance * tan(deg_to_rad(_fov) * 0.5)
		var right: Vector3 = camera.global_basis.x
		var ahead: Vector3 = Vector3(-camera.global_basis.z.x, 0.0, -camera.global_basis.z.z)
		_target += right * offset.x * span * _aspect
		_target += ahead.normalized() * -offset.y * span / sin(_pitch)
	_distance /= zoom
	_sun.directional_shadow_max_distance = _distance + 14.0
	_apply_camera()


## The tray is gone and the room has the whole screen: slides to the new framing.
func reframe(free: Rect2, aspect: float, sideways: bool) -> void:
	var before: Vector3 = _home
	fit(free, aspect, sideways)
	moments.slide(before - _home)


## Where a world point lands on the screen, as fractions (0 to 1).
func screen_fraction(point: Vector3) -> Vector2:
	var local: Vector3 = camera.global_transform.affine_inverse() * point
	var depth: float = maxf(-local.z, 0.001)
	var half: float = tan(deg_to_rad(camera.fov) * 0.5)
	return Vector2(
		0.5 + local.x / depth / (half * _aspect) * 0.5, 0.5 - local.y / depth / half * 0.5
	)


## The line of sight through a screen point: where it starts and which way it goes.
func ray(fraction: Vector2) -> Array[Vector3]:
	var half: float = tan(deg_to_rad(camera.fov) * 0.5)
	var local: Vector3 = Vector3(
		(fraction.x - 0.5) * 2.0 * half * _aspect, (0.5 - fraction.y) * 2.0 * half, -1.0
	)
	return [camera.global_position, (camera.global_basis * local).normalized()]


## The cell under a screen point. Brick tops win over the floor behind them.
## Returns (-1, -1) outside the rug.
func pick_cell(fraction: Vector2, brick_tops: bool = true, edge: int = 0) -> Vector2i:
	var line: Array[Vector3] = ray(fraction)
	var origin: Vector3 = line[0]
	var direction: Vector3 = line[1]
	if direction.y >= -0.001:
		return Vector2i(-1, -1)
	var heights: Array[float] = [0.0]
	if brick_tops:
		heights.push_front(RoomSpace.BRICK_HEIGHT)
	for height: float in heights:
		var point: Vector3 = origin + direction * ((height - origin.y) / direction.y)
		var cell: Vector2i = RoomSpace.cell_of_world(point)
		if RUG_CELLS.grow(edge).has_point(cell):
			cell = cell.clamp(Vector2i.ZERO, RUG_CELLS.size - Vector2i.ONE)
		if not TdGrid.in_bounds(cell):
			continue
		if height == 0.0 or (_sim != null and _sim.grid.is_brick(cell)):
			return cell
	return Vector2i(-1, -1)


## The view of the menu: low over the rug, with the big room behind it.
func stage(portrait: bool, aspect: float) -> void:
	_aspect = aspect
	_fov = FOV
	RoomDecor.suit(self, room, portrait, false)
	_pitch = deg_to_rad(31.0 if portrait else 29.0)
	_yaw = 0.16 if portrait else PI * 0.5 - 0.42
	_target = Vector3(-0.6, 1.0, -1.4) if portrait else Vector3(-3.0, 2.5, 2.6)
	_distance = 39.0 if portrait else 31.0
	_sun.directional_shadow_max_distance = _distance + 20.0
	_apply_camera()


func _on_setting(_key: StringName) -> void:
	set_quality(Settings.data.high_quality)


## Costly extras only where the quality setting asks for them.
func set_quality(high: bool) -> void:
	_shafts.visible = high
	_environment.glow_enabled = high
	_environment.glow_intensity = 0.65
	_environment.glow_bloom = 0.03
	_environment.glow_hdr_threshold = 0.95
	_environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	_environment.ssao_enabled = high
	_environment.ssao_radius = 0.8
	_environment.ssao_intensity = 2.0


func _apply_camera() -> void:
	var back: Vector3 = Vector3(sin(_yaw) * cos(_pitch), sin(_pitch), cos(_yaw) * cos(_pitch))
	camera.fov = _fov
	camera.position = _target + back * _distance
	camera.look_at(_target, Vector3.UP)
	_home = camera.position
	fx.eye = back
	enemies.eye = back
	hand.eye = back
	fx.portrait = _aspect < 1.0
	toys.size = PORTRAIT_TOYS if _aspect < 1.0 else 1.0


func _projected_bounds() -> Rect2:
	var box: Rect2 = Rect2()
	var first: bool = true
	var half: Vector2 = RoomSpace.HALF + Vector2(0.55, 0.6)
	for x: float in [-half.x, half.x]:
		for z: float in [-half.y, half.y + 0.5]:
			for y: float in [0.0, 1.0]:
				var at: Vector2 = screen_fraction(Vector3(x, y, z))
				if first:
					box = Rect2(at, Vector2.ZERO)
					first = false
				else:
					box = box.expand(at)
	return box


## How much of every effect to show: crowds and small screens get calmer ones, so the bugs
## stay the loudest thing on the rug. 1 is everything.
func calm() -> float:
	var crowd: float = clampf(1.15 - float(_sim.enemies.alive_count) / 110.0, 0.4, 1.0)
	return crowd * (0.6 if _aspect < 1.0 else CALM_LANDSCAPE)


## What happens on the way of the bugs: the pipe, clay, fireflies, the stag and trains.
func _play_ground(kind: int, look: int, at: Vector2, radius: float) -> void:
	var full: float = calm()
	var low: Vector3 = RoomSpace.world(at.x, at.y, 0.25)
	match kind:
		TdEvents.Kind.PIPE:
			fx.burst(low, Color("5c929d"), roundi(6.0 * full), 2.0)
		TdEvents.Kind.LUMP:
			var clay: Color = GameColors.TOYS[ToyCatalog.Toy.CLAY]
			if look == ToyCatalog.Branch.B:
				clay = Color("cc7744")
			fx.ring(RoomSpace.world(at.x, at.y, 0.07), radius, Color(clay, full), 0.35)
			fx.burst(low, clay, roundi(9.0 * full), 2.8)
		TdEvents.Kind.GLOW:
			var glow: Color = Color(Color("e2d9c3"), 0.7 * full)
			fx.ring(RoomSpace.world(at.x, at.y, 0.4), radius, glow, 0.5)
		TdEvents.Kind.CHARGE:
			fx.number(RoomSpace.world(at.x, at.y, 2.2), "!", Color("bd4e42"), true)
			fx.burst(low, Color("d6cdb8"), 14, 3.0)
		TdEvents.Kind.CURL:
			fx.burst(low, Color("abb2bc"), roundi(5.0 * full), 1.8)
		TdEvents.Kind.RAM:
			fx.burst(low, Color("dcc292"), roundi(6.0 * full), 3.0)
