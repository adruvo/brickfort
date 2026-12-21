class_name RoomView
extends Node3D
## The 3D toy room: scenery, camera, light and the layers that draw a TdSim. The camera
## is fixed and tilted; fit() frames the rug inside the part of the screen the HUD
## leaves free, in portrait and in landscape.

const FOV: float = 30.0
const PITCH: float = deg_to_rad(57.0)
const RUG_CELLS: Rect2i = Rect2i(0, 0, TdGrid.WIDTH, TdGrid.HEIGHT)
const HUSH_SPEED: float = 2.0
const SHAKE_SCALE: float = 0.006
## Bugs worth less pop without a number, a line of ants would drown the rug in them.
const NUMBER_FROM_COINS: float = 10.0
## Share of the effects in landscape without a crowd (calm()).
const CALM_LANDSCAPE: float = 0.75
## A pop never gets weaker than this share, however full the rug is.
const POP_FLOOR: float = 0.7
## Colors of the confetti for a cleared wave, a felled boss and an upgrade.
const CONFETTI: Array[Color] = [
	Color("ff5fa2"), Color("53d3ff"), Color("ffcf3a"), Color("7be36b"), Color("b98cff")
]
## Golden sparks of an upgrade.
const SPARKS: Array[Color] = [Color("ffd84a"), Color("fff3c4"), Color("ffb52e")]
const BOSS_RED: Color = Color("ff3d2e")
## Seconds between the two drum hits of the boss_arrive sound.
const BOSS_DRUM_GAP: float = 0.42
## A punch narrows the view by this many degrees and lets it go again.
const PUNCH_DEGREES: float = 2.6
const PUNCH_FADE: float = 2.4
## Color and strength of the sun and the color of the shade, per room.
const SUN: Array[Color] = [
	Color("fff0d6"), Color("fff8ee"), Color("f4fbff"), Color("ffd9a8"), Color("fff6e0")
]
const SUN_ENERGY: PackedFloat32Array = [0.95, 0.9, 0.9, 0.95, 0.88]
const SHADE: Array[Color] = [
	Color("aab4d8"), Color("c3cfd8"), Color("c6d6e0"), Color("a59cc8"), Color("b4cfe0")
]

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
var path: PathLayer = PathLayer.new(Color("5a3a22"), 0.5)
## The way once the wagon with the toy box rolled on.
var later: PathLayer = PathLayer.new(Color("e0631a"), 0.42)
## A golden star at the toy box, for a house full of golden windows.
var trophy: MeshInstance3D = MeshInstance3D.new()
var preview: PathLayer = PathLayer.new(Color("1d6fe0"), 0.95)
## Where the bugs come in.
var doors: EntryLayer = EntryLayer.new()
var camera: Camera3D = Camera3D.new()

var _sim: TdSim
## False until the first bind, so the markers of a loaded run do not pop in.
var _bound: bool = false
var _yaw: float = 0.0
var _target: Vector3 = Vector3.ZERO
var _distance: float = 30.0
var _aspect: float = 1.0
## 0 while building, 1 while a wave runs.
var _calm: float = 0.0
## 1 right after a punch, back to 0 over a moment.
var _punch: float = 0.0
var _sun: DirectionalLight3D = DirectionalLight3D.new()


func _ready() -> void:
	hush(1.0, false)
	RoomDecor.build(self, room)
	for layer: Node3D in [
		belts, pipes, path, later, preview, doors, ground, wagon, bricks, toys, enemies, fx
	]:
		add_child(layer)
	trophy.mesh = WagonLayer.trophy_mesh()
	trophy.material_override = GameMaterials.plastic()
	trophy.visible = false
	add_child(trophy)
	preview.position.y = 0.01
	later.position.y = -0.008
	camera.fov = FOV
	camera.near = 1.0
	camera.far = 140.0
	add_child(camera)
	camera.make_current()
	_sun.rotation = Vector3(deg_to_rad(-40.0), deg_to_rad(-128.0), 0.0)
	_sun.light_color = SUN[room]
	_sun.light_energy = SUN_ENERGY[room]
	_sun.shadow_enabled = true
	_sun.shadow_blur = 1.6
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 60.0
	add_child(_sun)
	var world: WorldEnvironment = WorldEnvironment.new()
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("2a2238")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = SHADE[room]
	environment.ambient_light_energy = 0.5
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_white = 2.2
	world.environment = environment
	add_child(world)
	add_child(_dust_motes())
	_apply_camera()


func bind(sim: TdSim) -> void:
	_sim = sim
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
	belts.sync(_sim.grid)
	var fresh: Array[Vector2i] = bricks.sync(_sim.grid)
	for cell: Vector2i in fresh:
		fx.burst(RoomSpace.cell_center(cell, 0.1), Color("e9dcc0"), 7, 2.0)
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
func _upgraded(cell: Vector2i) -> void:
	var top: Vector3 = RoomSpace.cell_center(cell, RoomSpace.BRICK_HEIGHT + 0.16)
	fx.ring(top, 1.4, GameColors.GOLD, 0.7)
	fx.ring(top, 0.85, Color("fff3c4"), 0.45)
	fx.confetti(top + Vector3(0.0, 0.3, 0.0), SPARKS, 34, 4.8)
	fx.burst(top + Vector3(0.0, 0.5, 0.0), GameColors.GOLD, 14, 3.4)


## Confetti and a golden ring at the toy box: a wave is cleared. Bigger after a boss.
func celebrate(big: bool) -> void:
	var box: Vector3 = wagon.middle() if wagon.visible else RoomSpace.cell_center(_sim.grid.goal)
	fx.ring(box + Vector3(0.0, 0.06, 0.0), 2.6 if big else 1.8, GameColors.GOLD, 0.7)
	fx.confetti(box + Vector3(0.0, 0.9, 0.0), CONFETTI, 70 if big else 40, 7.5 if big else 6.0)
	if big:
		fx.ring(box + Vector3(0.0, 0.08, 0.0), 4.0, Color("fff3c4"), 1.0)
		# A second cloud on the chord of the boss fanfare.
		var again: Callable = fx.confetti.bind(box + Vector3(0.0, 0.9, 0.0), CONFETTI, 50, 8.5)
		fx.later(0.36, again)
		punch(0.7)


## A boss steps onto the rug: a red ring and dark dust where it comes in, on each drum.
func boss_arrives(door: Vector3) -> void:
	_drum(door, 1.0)
	fx.later(BOSS_DRUM_GAP, _drum.bind(door, 1.3))


func _drum(door: Vector3, strength: float) -> void:
	fx.ring(door, 2.2 * strength, BOSS_RED, 0.75)
	fx.ring(door, 1.3 * strength, Color("ffe0a0"), 0.5)
	fx.burst(door + Vector3(0.0, 0.3, 0.0), Color("7a6650"), 18, 4.2, 2.2)
	punch(strength * 0.8)


## A short narrowing of the view, for heavy moments. Off with reduced motion.
func punch(strength: float) -> void:
	if Juice.reduced_motion:
		return
	_punch = maxf(_punch, strength)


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
			_play_fire(int(a), x, y, d > 0.5)
		TdEvents.Kind.IMPACT:
			var shot: int = int(a)
			var marble: bool = shot == TdCombat.Shot.MARBLE or shot == TdCombat.Shot.JAM
			var color: Color = Color("9db8ff") if marble else Color("fff3c4")
			if shot == TdCombat.Shot.JAM:
				color = Color("ff4d7a")
			elif shot == TdCombat.Shot.BOMBER:
				color = Color("ff9d3c")
			color.a = full
			fx.ring(RoomSpace.world(x, y, 0.06 if marble else 1.3), d, color)
			fx.burst(RoomSpace.world(x, y, 0.2 if marble else 1.3), color, roundi(6.0 * full), 2.4)
		TdEvents.Kind.DIED:
			var kind: int = int(a)
			var height: float = EnemyModels.DRAW_HEIGHT[kind] + 0.2
			var boss: bool = EnemyCatalog.is_boss(kind)
			# A pop is the reward of a hit: the crowd calms the hits around it but not the pop
			# itself, and on a phone its pieces are bigger so they read on a small rug.
			var strength: float = maxf(full / CALM_LANDSCAPE, POP_FLOOR)
			var bits: int = 22 if boss else roundi(10.0 * strength)
			var size: float = (1.7 if _aspect < 1.0 else 1.2) * (1.0 if not boss else 1.3)
			var puff: Color = Color("fffaf0", 0.85 * strength)
			fx.pop(
				RoomSpace.world(x, y, height),
				GameColors.bug(kind),
				bits,
				size,
				(1.0 if _aspect < 1.0 else 0.8) if not boss else 2.2,
				puff
			)
			if boss:
				fx.confetti(RoomSpace.world(x, y, height + 0.4), CONFETTI, 60, 7.0)
				fx.ring(RoomSpace.world(x, y, 0.06), 3.4, GameColors.GOLD, 0.8)
				punch(1.0)
			if d >= NUMBER_FROM_COINS:
				var coins: String = "+%d" % int(d)
				var at: Vector3 = RoomSpace.world(x, y, height + 0.7)
				fx.number(at, coins, GameColors.GOLD, EnemyCatalog.is_boss(kind))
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
			fx.burst(RoomSpace.world(x, y, 0.4), wet, roundi(10.0 * full), 2.6)
		TdEvents.Kind.GULP:
			fx.burst(RoomSpace.world(x, y, 0.5), GameColors.bug(int(d)), roundi(6.0 * full), 1.6)
		TdEvents.Kind.BOSS_IN:
			boss_arrives(RoomSpace.world(x, y, 0.08))


func frame(alpha: float, delta: float, shake: Vector2 = Vector2.ZERO) -> void:
	toys.update(_sim.combat, _sim.enemies, _yaw, delta)
	wagon.update(delta)
	var box: Vector3 = wagon.middle() if wagon.visible else RoomSpace.cell_center(_sim.grid.goal)
	trophy.position = box + Vector3(0.0, 0.5, 0.0)
	if not Juice.reduced_motion:
		trophy.rotation.y += delta * 1.2
	enemies.update(_sim.enemies, alpha, delta)
	fx.update(_sim.combat, alpha, delta)
	ground.update(_sim.combat, alpha)
	camera.h_offset = shake.x * SHAKE_SCALE
	camera.v_offset = shake.y * SHAKE_SCALE
	if _punch > 0.0:
		_punch = maxf(_punch - delta * PUNCH_FADE, 0.0)
		camera.fov = FOV - PUNCH_DEGREES * _punch * _punch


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
	RoomDressing.orient(self, not sideways)
	_target = Vector3.ZERO
	_distance = 30.0
	for pass_index: int in 10:
		_apply_camera()
		var box: Rect2 = _projected_bounds()
		var grow: float = maxf(box.size.x / free.size.x, box.size.y / free.size.y)
		_distance *= lerpf(1.0, grow, 0.9)
		_apply_camera()
		box = _projected_bounds()
		var offset: Vector2 = box.get_center() - free.get_center()
		var span: float = 2.0 * _distance * tan(deg_to_rad(FOV) * 0.5)
		var right: Vector3 = camera.global_basis.x
		var ahead: Vector3 = Vector3(-camera.global_basis.z.x, 0.0, -camera.global_basis.z.z)
		_target += right * offset.x * span * _aspect
		_target += ahead.normalized() * -offset.y * span / sin(PITCH)
	_distance /= zoom
	_sun.directional_shadow_max_distance = _distance + 14.0
	_apply_camera()


## Where a world point lands on the screen, as fractions (0 to 1).
func screen_fraction(point: Vector3) -> Vector2:
	var local: Vector3 = camera.global_transform.affine_inverse() * point
	var depth: float = maxf(-local.z, 0.001)
	var half: float = tan(deg_to_rad(FOV) * 0.5)
	return Vector2(
		0.5 + local.x / depth / (half * _aspect) * 0.5, 0.5 - local.y / depth / half * 0.5
	)


## The cell under a screen point. Brick tops win over the floor behind them.
## Returns (-1, -1) outside the rug.
func pick_cell(fraction: Vector2, brick_tops: bool = true, edge: int = 0) -> Vector2i:
	var half: float = tan(deg_to_rad(FOV) * 0.5)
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


func _apply_camera() -> void:
	var back: Vector3 = Vector3(sin(_yaw) * cos(PITCH), sin(PITCH), cos(_yaw) * cos(PITCH))
	camera.position = _target + back * _distance
	camera.look_at(_target, Vector3.UP)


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


func _play_fire(tower_index: int, x: float, y: float, special: bool) -> void:
	if tower_index < 0 or tower_index >= _sim.combat.towers.size():
		return
	var tower: TdTower = _sim.combat.towers[tower_index]
	toys.fire(tower)
	var branch: int = tower.branch if tower.level > 0 else ToyCatalog.Branch.NONE
	var first: bool = branch == ToyCatalog.Branch.A
	var second: bool = branch == ToyCatalog.Branch.B
	var full: float = calm()
	var reach: float = _sim.combat.reach_of(tower)
	var from: Vector3 = RoomSpace.cell_center(tower.cell, RoomSpace.BRICK_HEIGHT + 0.6)
	var to: Vector3 = RoomSpace.world(x, y, 0.2)
	var muzzle: Vector3 = from + (to - from).normalized() * 0.45
	var flat: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z).normalized()
	var floor_at: Vector3 = Vector3(from.x, RoomSpace.BRICK_HEIGHT + 0.12, from.z)
	if special:
		fx.burst(muzzle, Color("ffe14d"), roundi(8.0 * full), 2.6)
	match tower.toy:
		ToyCatalog.Toy.SOLDIER:
			if first:
				var end: Vector3 = Vector3(from.x, 0.3, from.z) + flat * reach
				fx.streak(muzzle, end, Color("bfe9ff"), 0.075, 0.16)
			else:
				var color: Color = Color("ff9d3c") if second else Color("fff3a8")
				fx.streak(muzzle, to, color, 0.05 * (0.6 + 0.4 * full), 0.08)
		ToyCatalog.Toy.ROBOT:
			var high: Vector3 = muzzle + Vector3(0.0, 0.15, 0.0)
			if second:
				_lightning(from + Vector3(0.0, 0.6, 0.0), flat * reach)
				return
			for turn: int in 4 if first else 1:
				var way: Vector3 = flat.rotated(Vector3.UP, float(turn) * PI * 0.5)
				var start: Vector3 = from + way * 0.4 if first else high
				var end: Vector3 = Vector3(from.x, 0.25, from.z) + way * reach
				fx.streak(start, end, Color("ff4d4d"), 0.2 * (0.5 + 0.5 * full), 0.22)
				fx.streak(start, end, Color("ffd6d6"), 0.07, 0.22)
		ToyCatalog.Toy.WATER:
			if second:
				fx.ring(floor_at, reach, Color(Color("63c4ff"), full), 0.4)
			else:
				var color: Color = Color("d8f6ff") if first else Color("7fd0ff")
				fx.streak(muzzle - Vector3(0.0, 0.15, 0.0), to, color, 0.08, 0.12)
		ToyCatalog.Toy.TOP:
			var tone: Color = Color("ff8a3c") if second else Color("ff9ac4")
			fx.ring(floor_at, reach, Color(tone, 0.55 * full), 0.3)
		ToyCatalog.Toy.DRUM:
			fx.ring(floor_at, reach, Color(Color("ffd23e"), full), 0.5)
			fx.ring(floor_at, reach * 0.6, Color(Color("ff8a1f"), full), 0.4)
		ToyCatalog.Toy.CLAY:
			fx.streak(from, to, GameColors.TOYS[ToyCatalog.Toy.CLAY], 0.14, 0.16)
		ToyCatalog.Toy.TRAIN:
			fx.burst(Vector3(to.x, 0.5, to.z), Color("f2f2f2"), roundi(8.0 * calm()), 1.8)
		ToyCatalog.Toy.LENS:
			pass
		ToyCatalog.Toy.PAINT:
			var wet: Color = GameColors.GOLD if second else Color("ff3f9a")
			fx.streak(from + Vector3(0.0, 0.2, 0.0), to, wet, 0.1, 0.14)
		ToyCatalog.Toy.DOLL:
			fx.streak(muzzle, to, Color("ffb36b"), 0.1, 0.12)
		ToyCatalog.Toy.FROG:
			fx.streak(from - Vector3(0.0, 0.1, 0.0), to, Color("ff5f9e"), 0.1, 0.2)
		ToyCatalog.Toy.JACK:
			fx.burst(from + Vector3(0.0, 0.4, 0.0), Color("ffe27a"), 8, 3.0)
			if second:
				for tint: Color in [Color("ff5fa2"), Color("53d3ff"), Color("ffcf3a")]:
					fx.burst(from + Vector3(0.0, 0.6, 0.0), tint, roundi(8.0 * full), 3.4)


## A jagged blue beam for the shock robot.
func _lightning(from: Vector3, way: Vector3) -> void:
	var side: Vector3 = way.cross(Vector3.UP).normalized()
	var last: Vector3 = from
	var pieces: int = 5
	for piece: int in range(1, pieces + 1):
		var t: float = float(piece) / float(pieces)
		var next: Vector3 = from + way * t
		next.y = lerpf(from.y, 0.3, t)
		if piece < pieces:
			next += side * (0.3 if piece % 2 == 0 else -0.3)
		fx.streak(last, next, Color("6fdcff"), 0.13, 0.2)
		last = next


func _dust_motes() -> CPUParticles3D:
	var motes: CPUParticles3D = CPUParticles3D.new()
	motes.amount = 46
	motes.lifetime = 9.0
	motes.preprocess = 9.0
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(6.0, 1.6, 8.0)
	motes.position = Vector3(0.0, 2.6, 0.0)
	motes.gravity = Vector3(0.05, -0.03, 0.04)
	motes.initial_velocity_min = 0.02
	motes.initial_velocity_max = 0.1
	motes.spread = 180.0
	motes.scale_amount_min = 0.5
	motes.scale_amount_max = 1.3
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, Color(1.0, 1.0, 1.0, 0.0))
	gradient.add_point(0.3, Color(1.0, 0.96, 0.82, 0.5))
	gradient.set_color(2, Color(1.0, 1.0, 1.0, 0.0))
	motes.color_ramp = gradient
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.09, 0.09)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.vertex_color_use_as_albedo = true
	var dot: GradientTexture2D = GradientTexture2D.new()
	var falloff: Gradient = Gradient.new()
	falloff.set_color(0, Color.WHITE)
	falloff.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	dot.gradient = falloff
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = 32
	dot.height = 32
	material.albedo_texture = dot
	quad.material = material
	motes.mesh = quad
	motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return motes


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
