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
const PITCH_TALL: float = deg_to_rad(54.0)
## Share of the free height above the rug that shows the room, at least.
const HEADROOM: float = 0.27
const HEADROOM_TALL: float = 0.12
const RUG_CELLS: Rect2i = Rect2i(0, 0, TdGrid.WIDTH, TdGrid.HEIGHT)
## Toys are drawn bigger on the small rug of a phone.
const PORTRAIT_TOYS: float = 1.04
const HUSH_SPEED: float = 2.0
## Bugs worth less pop without a number, a line of ants would drown the rug in them.
const NUMBER_FROM_COINS: float = 10.0
## Share of the effects in landscape without a crowd (calm()).
const CALM_LANDSCAPE: float = 0.75
## A pop never gets weaker than this share, however full the rug is.
const POP_FLOOR: float = 0.7
## Golden sparks of an upgrade.
const SPARKS: Array[Color] = [Color("ffd84a"), Color("fff3c4"), Color("ffb52e")]
## Bugs closer to the toy box than this many cells make it glow red.
const ALARM_CELLS: float = 7.0
const ALARM: Color = Color("ff3d2e")

## RoomCatalog.Room to build; set it before the view enters the tree.
var room: int = RoomCatalog.Room.BEDROOM
var belts: BeltLayer = BeltLayer.new()
var pipes: PipeLayer = PipeLayer.new()
var ground: GroundLayer = GroundLayer.new()
var wagon: WagonLayer = WagonLayer.new()
var bricks: BrickLayer = BrickLayer.new()
var toys: ToyLayer = ToyLayer.new()
var enemies: EnemyLayer = EnemyLayer.new()
var fx: FxLayer = FxLayer.new()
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
var _sun: DirectionalLight3D = DirectionalLight3D.new()
var _environment: Environment = Environment.new()
## A pulsing ring around the toy box while bugs come close.
var _alarm: MeshInstance3D = MeshInstance3D.new()
var _alarm_material: ShaderMaterial = GameMaterials.ring(ALARM, 0.3)
var _alarm_level: float = 0.0
var _alarm_wanted: float = 0.0
var _watch_turn: int = 0
var _time: float = 0.0
## Light that falls through the windows, only on high quality.
var _shafts: Node3D
var _map: Image = GameMaterials.empty_map()


func _ready() -> void:
	GameMaterials.use(room)
	hush(1.0, false)
	RoomDecor.build(self, room)
	for layer: Node3D in [
		belts, pipes, path, later, preview, doors, ground, wagon, bricks, toys, enemies, fx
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
	_sun.rotation = Vector3(
		deg_to_rad(RoomLight.SUN_PITCH[room]), deg_to_rad(RoomLight.SUN_YAW[room]), 0.0
	)
	_sun.light_color = RoomLight.SUN[room]
	_sun.light_energy = RoomLight.SUN_ENERGY[room]
	_sun.shadow_enabled = true
	_sun.shadow_opacity = 0.72
	_sun.shadow_blur = 2.2
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 60.0
	add_child(_sun)
	var world: WorldEnvironment = WorldEnvironment.new()
	_environment.background_mode = Environment.BG_COLOR
	_environment.background_color = RoomLight.DEPTH[room]
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = RoomLight.SKY[room]
	_environment.ambient_light_energy = RoomLight.SKY_ENERGY[room]
	_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_environment.tonemap_white = 2.4
	world.environment = _environment
	add_child(world)
	_add_alarm()
	_shafts = RoomAir.shafts(room)
	set_quality(Settings.data.high_quality)
	Events.setting_changed.connect(_on_setting)
	add_child(RoomAir.motes())
	add_child(_shafts)
	_apply_camera()


## The ring around the toy box, hidden while nothing is near.
func _add_alarm() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	_alarm.mesh = plane
	_alarm.material_override = _alarm_material
	_alarm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_alarm.visible = false
	add_child(_alarm)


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
	return 1.0 - minf(ALARM_CELLS, least) / ALARM_CELLS


## The closer the first bug is to the toy box, the faster and redder its ring beats.
func _watch_box(box: Vector3, delta: float) -> void:
	_watch_turn = (_watch_turn + 1) % 4
	if _watch_turn == 1:
		_alarm_wanted = _find_front()
	_alarm_level = move_toward(_alarm_level, _alarm_wanted, delta * 2.0)
	_alarm.visible = _alarm_level > 0.02
	if not _alarm.visible:
		return
	_time += delta * (4.0 + 5.0 * _alarm_level)
	var beat: float = 0.5 if Juice.reduced_motion else 0.5 + 0.5 * sin(_time)
	var size: float = 1.35 + 0.2 * beat
	_alarm.position = box + Vector3(0.0, 0.045, 0.0)
	_alarm.scale = Vector3(size, 1.0, size)
	_alarm_material.set_shader_parameter("fade", _alarm_level * (0.55 + 0.45 * beat))


## Writes where bricks and toys stand, for the soft dark around their feet.
func _draw_map() -> void:
	_map.fill(Color(0.0, 0.0, 0.0, 1.0))
	for index: int in TdGrid.SIZE:
		if _sim.grid.brick[index] != 0:
			_map.set_pixelv(TdGrid.cell_of(index), Color(1.0, 0.0, 0.0, 1.0))
	for tower: TdTower in _sim.combat.towers:
		_map.set_pixelv(tower.cell, Color(1.0, 1.0, 0.0, 1.0))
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
	show_current_path()
	_bound = true


## Redraws bricks and toys after the sim changed. New bricks get a dust puff.
## Returns how many brick cells and toys are new, as Vector2i(bricks, toys).
func refresh() -> Vector2i:
	GameMaterials.use(room)
	_draw_map()
	belts.sync(_sim.grid)
	var fresh: Array[Vector2i] = bricks.sync(_sim.grid)
	for cell: Vector2i in fresh:
		fx.burst(RoomSpace.cell_center(cell, 0.1), Color("e9dcc0"), 7, 2.0)
	if not fresh.is_empty():
		_snapped(fresh)
	var changed: Array[Vector2i] = toys.sync(_sim.combat)
	for cell: Vector2i in changed:
		fx.burst(RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT + 0.3), GameColors.GOLD, 8, 2.6)
	for cell: Vector2i in toys.upgraded:
		_upgraded(cell)
	wagon.sync(_sim.grid, _sim.plan.box_stays(_sim.wave) == 1)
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


## An upgraded toy: a golden ring on its brick and golden sparks that rise around it. A
## beam of light was tried: the side view of landscape lays it flat across the bricks.
## The piece hits the floor: a flat ring runs out from it, sparks fly and it clicks into place.
func _snapped(cells: Array[Vector2i]) -> void:
	var middle: Vector3 = Vector3.ZERO
	for cell: Vector2i in cells:
		middle += RoomSpace.cell_center(cell, 0.07) / float(cells.size())
	var wide: float = minf(0.8 + 0.22 * float(cells.size()), 2.0)
	fx.later(
		BrickLayer.DROP_SECONDS * 0.45,
		func() -> void:
			fx.ring(middle, wide, Color(Color("fff6dc"), 0.6 * calm()), 0.3)
			for cell: Vector2i in cells:
				var top: Vector3 = RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT + 0.12)
				fx.hit(top, 0.36 * calm(), Color("fff3c4"), FxLayer.Hit.SPARKS, 0.26)
	)


func _upgraded(cell: Vector2i) -> void:
	var top: Vector3 = RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT + 0.16)
	fx.ring(top, 1.4, GameColors.GOLD, 0.7)
	fx.ring(top, 0.85, Color("fff3c4"), 0.45)
	fx.confetti(top + Vector3(0.0, 0.3, 0.0), SPARKS, 34, 4.8)
	fx.burst(top + Vector3(0.0, 0.5, 0.0), GameColors.GOLD, 14, 3.4)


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
			var color: Color = Color("5f86ff") if marble else Color("ffe28a")
			if shot == TdCombat.Shot.JAM:
				color = Color("ff4d7a")
			elif shot == TdCombat.Shot.BOMBER:
				color = Color("ff9d3c")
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
				fx.later(EnemyLayer.BOSS_GONE_SECONDS, _pop_bug.bind(kind, Vector2(x, y), full))
				moments.boss_swells(RoomSpace.world(x, y, 0.07), EnemyLayer.BOSS_GONE_SECONDS)
			else:
				_pop_bug(kind, Vector2(x, y), full)
			if d >= NUMBER_FROM_COINS:
				var at: Vector3 = RoomSpace.world(x, y, height + 0.7)
				var pay: Callable = fx.number.bind(at, "+%d" % int(d), GameColors.GOLD, boss)
				# The pay of a boss comes with the bang, or it would hide its face.
				if boss and not Juice.reduced_motion:
					fx.later(EnemyLayer.BOSS_GONE_SECONDS, pay)
				else:
					pay.call()
		TdEvents.Kind.LEAKED:
			fx.ring(RoomSpace.world(x, y, 0.7), 1.3, Color("ff5a5a"), 0.45)
			fx.number(RoomSpace.world(x, y, 1.5), "-%d" % int(d), Color("ff6b6b"), true)
		TdEvents.Kind.STUD_COINS:
			fx.burst(RoomSpace.world(x, y, RoomSpace.BRICK_HEIGHT + 0.4), GameColors.GOLD, 5, 2.2)
		TdEvents.Kind.SHELL_BROKE:
			fx.burst(RoomSpace.world(x, y, 0.5), GameColors.SNAIL_SHELL, 8, 2.8)
		TdEvents.Kind.STOMP:
			fx.ring(RoomSpace.world(x, y, 0.1), d * 1.1, Color("ff7a3c"), 0.6)
			fx.ring(RoomSpace.world(x, y, 0.75), d, Color("ffe0a0"), 0.45)
			fx.burst(RoomSpace.world(x, y, 0.3), Color("d8c9a8"), 18, 3.4)
		TdEvents.Kind.BANG:
			fx.ring(RoomSpace.world(x, y, 0.1), d, Color("ffb13c"), 0.35)
			if a > 0.5:
				for color: Color in [Color("ff5fa2"), Color("53d3ff"), Color("ffcf3a")]:
					fx.burst(RoomSpace.world(x, y, 0.7), color, roundi(8.0 * full), 3.2)
			else:
				fx.burst(RoomSpace.world(x, y, 0.4), Color("ff8a1f"), roundi(12.0 * full), 3.4)
		TdEvents.Kind.BOING:
			fx.ring(RoomSpace.world(x, y, 0.08), d, Color("ff6b6b"), 0.45)
			fx.number(RoomSpace.world(x, y, 2.0), tr("BOING_SHOUT"), Color("ffb13c"))
		TdEvents.Kind.PIPE, TdEvents.Kind.LUMP, TdEvents.Kind.GLOW:
			_play_ground(events.kind_at(index), int(a), Vector2(x, y), d)
		TdEvents.Kind.CHARGE, TdEvents.Kind.CURL, TdEvents.Kind.RAM:
			_play_ground(events.kind_at(index), int(a), Vector2(x, y), d)
		TdEvents.Kind.GUARDED:
			fx.ring(RoomSpace.world(x, y, 0.7), 1.2, Color("53d3ff"), 0.45)
			fx.burst(RoomSpace.world(x, y, 0.8), Color("53d3ff"), 10, 3.0)
		TdEvents.Kind.KICK:
			wagon.kick()
			fx.number(RoomSpace.world(x, y, 2.4), "!", Color("ff5a3c"), true)
			fx.burst(wagon.middle(), Color("e9d3a0"), 16, 3.2)
		TdEvents.Kind.ROLLED:
			wagon.sync(_sim.grid, _sim.plan.box_stays(_sim.wave) == 1)
			show_current_path()
			fx.ring(RoomSpace.world(x, y, 0.08), EnemyCatalog.WAGON_RADIUS, Color("ffd23e"), 0.7)
		TdEvents.Kind.SPLAT:
			var wet: Color = GameColors.GOLD if int(a) == ToyCatalog.Branch.B else Color("ff3f9a")
			fx.ring(RoomSpace.world(x, y, 0.07), d, Color(wet, full), 0.4)
			fx.hit(RoomSpace.world(x, y, 0.4), 0.7, wet, FxLayer.Hit.SPLAT, 0.3)
		TdEvents.Kind.GULP:
			fx.burst(RoomSpace.world(x, y, 0.5), GameColors.bug(int(d)), roundi(6.0 * full), 1.6)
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
	var puff: Color = Color("fff4e2").lerp(color, 0.12)
	if not boss:
		fx.pop(high, color, roundi(10.0 * strength), size, 0.62 + 0.12 * strength, puff)
		return
	fx.pop(high, color, 26, size * 1.4, 2.2, puff)
	moments.boss_bursts(high)


## The camera stands still from the first wave to the last: it only comes closer to the toy box when
## the run is over (RoomMoments.look). A hit is shown by what is hit, never by the whole picture.
func frame(alpha: float, delta: float) -> void:
	toys.update(_sim.combat, _sim.enemies, _yaw, delta)
	wagon.update(delta)
	var box: Vector3 = toy_box()
	_watch_box(box, delta)
	trophy.position = box + Vector3(0.0, 0.5, 0.0)
	if not Juice.reduced_motion:
		trophy.rotation.y += delta * 1.2
	enemies.update(_sim.enemies, alpha, delta)
	fx.update(_sim.combat, alpha, delta)
	ground.update(_sim.combat, alpha)
	moments.update(delta)
	camera.fov = _fov * (1.0 - moments.closer())
	camera.position = _home + moments.look_shift(_target) + moments.slide_shift()
	path.burn(moments.night_share())
	var bright: float = moments.light_share()
	_sun.light_energy = RoomLight.SUN_ENERGY[room] * bright
	_environment.ambient_light_energy = RoomLight.SKY_ENERGY[room] * lerpf(1.0, bright, 0.8)


## Where the toy box stands now, also on its wagon.
func toy_box() -> Vector3:
	return wagon.middle() if wagon.visible else RoomSpace.cell_center(_sim.grid.goal)


## Bricks, toys and the floor step back while a wave runs, and come back after it.
func hush(delta: float, fighting: bool) -> void:
	_calm = move_toward(_calm, 1.0 if fighting else 0.0, delta * HUSH_SPEED)
	RenderingServer.global_shader_parameter_set(&"calm", _calm)
	doors.update(delta, fighting)


## Frames the rug inside free (fractions of the screen, 0 to 1). In landscape the room
## is seen from the side so the long axis of the rug runs across the screen.
func fit(free: Rect2, aspect: float, sideways: bool, zoom: float = 1.0) -> void:
	_aspect = aspect
	_yaw = PI * 0.5 if sideways else 0.0
	_pitch = PITCH_WIDE if sideways else PITCH_TALL
	_fov = FOV_WIDE if sideways else FOV_TALL
	moments.reach = 1.0 if sideways else 0.4
	RoomDressing.orient(self, not sideways)
	RoomBackdrop.sink(self, room, sideways)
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


## The cell under a screen point. Brick tops win over the floor behind them.
## Returns (-1, -1) outside the rug.
func pick_cell(fraction: Vector2, brick_tops: bool = true, edge: int = 0) -> Vector2i:
	var half: float = tan(deg_to_rad(camera.fov) * 0.5)
	var local: Vector3 = Vector3(
		(fraction.x - 0.5) * 2.0 * half * _aspect, (0.5 - fraction.y) * 2.0 * half, -1.0
	)
	var origin: Vector3 = camera.global_position
	var direction: Vector3 = (camera.global_basis * local).normalized()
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
	RoomDressing.orient(self, not portrait)
	RoomBackdrop.sink(self, room, false)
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
	_environment.glow_intensity = 0.55
	_environment.glow_bloom = 0.04
	_environment.glow_hdr_threshold = 0.95
	_environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	_environment.ssao_enabled = high
	_environment.ssao_radius = 0.7
	_environment.ssao_intensity = 1.6


func _apply_camera() -> void:
	var back: Vector3 = Vector3(sin(_yaw) * cos(_pitch), sin(_pitch), cos(_yaw) * cos(_pitch))
	camera.fov = _fov
	camera.position = _target + back * _distance
	camera.look_at(_target, Vector3.UP)
	_home = camera.position
	fx.eye = back
	enemies.eye = back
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
			fx.burst(low, Color("9fdcf0"), roundi(6.0 * full), 2.0)
		TdEvents.Kind.LUMP:
			var clay: Color = GameColors.TOYS[ToyCatalog.Toy.CLAY]
			if look == ToyCatalog.Branch.B:
				clay = Color("ff8a3c")
			fx.ring(RoomSpace.world(at.x, at.y, 0.07), radius, Color(clay, full), 0.35)
			fx.burst(low, clay, roundi(9.0 * full), 2.8)
		TdEvents.Kind.GLOW:
			var glow: Color = Color(Color("b8f05a"), 0.7 * full)
			fx.ring(RoomSpace.world(at.x, at.y, 0.4), radius, glow, 0.5)
		TdEvents.Kind.CHARGE:
			fx.number(RoomSpace.world(at.x, at.y, 2.2), "!", Color("ff5a3c"), true)
			fx.burst(low, Color("d8c9a8"), 14, 3.0)
		TdEvents.Kind.CURL:
			fx.burst(low, Color("c9d6e6"), roundi(5.0 * full), 1.8)
		TdEvents.Kind.RAM:
			fx.burst(low, Color("ffe27a"), roundi(6.0 * full), 3.0)
