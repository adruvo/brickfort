class_name ToyLayer
extends Node3D
## The toys standing on the bricks: turning heads, recoil, idle wobble, a pop when one
## is placed or upgraded, the range ring and the ghost of a toy about to be bought.

const TURN_SPEED: float = 14.0
## Toys are the stars of the room: a little bigger than the cell they stand on asks for.
const DRAW_SIZE: float = 1.16
## How flat a toy ducks when a bug walks behind it, and how long it stays down.
const DUCK: float = 0.5
const DUCK_SECONDS: float = 0.5
## Toys side by side leave each other room: smaller by this much for every neighbour.
const NEIGHBOUR: float = 0.045
const TOP: float = RoomSpace.BRICK_HEIGHT + 0.1
## An upgraded toy jumps and turns once around: how long and how high.
const TWIRL_SECONDS: float = 0.55
const TWIRL_HOP: float = 0.55

static var _bases: Dictionary[int, ArrayMesh] = {}
static var _heads: Dictionary[int, ArrayMesh] = {}

## Cells of the last sync() whose toy was upgraded, not new.
var upgraded: Array[Vector2i] = []

## Extra size on small screens (RoomView).
var size: float = 1.0

var _nodes: Dictionary[int, Node3D] = {}
var _levels: Dictionary[int, int] = {}
var _recoil: Dictionary[int, float] = {}
var _pop: Dictionary[int, float] = {}
var _twirl: Dictionary[int, float] = {}
var _yaw: Dictionary[int, float] = {}
var _spin: Dictionary[int, float] = {}
## Size of every toy by its neighbours.
var _room: Dictionary[int, float] = {}
var _lying: Dictionary[int, float] = {}
## Seconds until a toy stands up again, and how far down it is.
var _hiding: Dictionary[int, float] = {}
var _ducked: Dictionary[int, float] = {}
## Cells with a bug on the floor.
var _busy: PackedByteArray = PackedByteArray()
## A toy at rest only breathes: it is posed in every second frame, one half of them each time.
var _half: int = 0
var _time: float = 0.0
## After the run: 1 the toys jump for joy, -1 they fall over one after the other, 0 before.
var _ending: int = 0
var _ending_time: float = 0.0
var _ring: MeshInstance3D = MeshInstance3D.new()
var _ring_material: ShaderMaterial = GameMaterials.ring(Color.WHITE)
var _ghost: Node3D
var _ghost_material: ShaderMaterial = GameMaterials.ghost(Color.WHITE, 0.6)
var _cursor: MeshInstance3D = MeshInstance3D.new()


func _ready() -> void:
	_busy.resize(TdGrid.SIZE)
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	_ring.mesh = plane
	_ring_material.set_shader_parameter("outline", 1.0)
	_ring_material.set_shader_parameter("fill", 0.16)
	_ring.material_override = _ring_material
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.visible = false
	add_child(_ring)
	var square: PlaneMesh = PlaneMesh.new()
	square.size = Vector2(1.04, 1.04)
	_cursor.mesh = square
	_cursor.material_override = _cursor_material()
	_cursor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cursor.visible = false
	add_child(_cursor)


static func base_mesh(toy: int, variant: int) -> ArrayMesh:
	var key: int = toy * 10 + variant
	if not _bases.has(key):
		_bases[key] = ToyModels.base(toy, variant)
	return _bases[key]


static func head_mesh(toy: int, variant: int) -> ArrayMesh:
	var key: int = toy * 10 + variant
	if not _heads.has(key):
		_heads[key] = ToyModels.head(toy, variant)
	return _heads[key]


## A toy as a small scene: the root, with children "Base" and "Head".
static func build(toy: int, variant: int, material: Material) -> Node3D:
	var root: Node3D = Node3D.new()
	var base: MeshInstance3D = MeshInstance3D.new()
	base.name = "Base"
	base.mesh = base_mesh(toy, variant)
	base.material_override = material
	root.add_child(base)
	var head: MeshInstance3D = MeshInstance3D.new()
	head.name = "Head"
	head.mesh = head_mesh(toy, variant)
	head.material_override = material
	root.add_child(head)
	return root


## Adds, removes and re-levels toy nodes to match the sim. Returns the cells that are
## new or were upgraded (for sounds and sparkles).
func sync(combat: TdCombat, animate: bool = true) -> Array[Vector2i]:
	var changed: Array[Vector2i] = []
	upgraded.clear()
	var alive: Dictionary[int, bool] = {}
	for tower: TdTower in combat.towers:
		var key: int = TdGrid.index_of(tower.cell)
		alive[key] = true
		if _nodes.has(key) and _levels[key] == tower.toy * 10 + tower.variant():
			continue
		var better: bool = _nodes.has(key) and _levels[key] - _levels[key] % 10 == tower.toy * 10
		if _nodes.has(key):
			_nodes[key].queue_free()
		var node: Node3D = build(tower.toy, tower.variant(), GameMaterials.toy())
		node.position = RoomSpace.cell_center(tower.cell, TOP)
		add_child(node)
		_nodes[key] = node
		_levels[key] = tower.toy * 10 + tower.variant()
		if not _yaw.has(key):
			_yaw[key] = 0.0
		if animate:
			_pop[key] = 0.0
			changed.append(tower.cell)
			if better:
				upgraded.append(tower.cell)
				_twirl[key] = 0.0
	for tower: TdTower in combat.towers:
		var close: int = 0
		for way: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next: Vector2i = tower.cell + way
			close += int(TdGrid.in_bounds(next) and alive.has(TdGrid.index_of(next)))
		_room[TdGrid.index_of(tower.cell)] = 1.0 - NEIGHBOUR * float(close)
	for key: int in _nodes.keys():
		if not alive.has(key):
			_nodes[key].queue_free()
			_nodes.erase(key)
			_levels.erase(key)
			_yaw.erase(key)
			_recoil.erase(key)
			_pop.erase(key)
			_twirl.erase(key)
			_spin.erase(key)
			_lying.erase(key)
			_hiding.erase(key)
			_ducked.erase(key)
	return changed


func fire(tower: TdTower) -> void:
	_recoil[TdGrid.index_of(tower.cell)] = 1.0


## The run is over: the toys cheer, or fall over.
func run_over(won: bool) -> void:
	_ending = 1 if won else -1
	_ending_time = 0.0


## yaw is the turn of the camera: a toy between it and a bug ducks.
func update(combat: TdCombat, enemies: TdEnemies, camera_yaw: float, delta: float) -> void:
	_time += delta
	_ending_time += delta
	_half = 1 - _half
	if _half == 0 or enemies.alive_count == 0:
		_look_for_bugs(enemies)
	var behind: Vector2i = Vector2i(-roundi(sin(camera_yaw)), -roundi(cos(camera_yaw)))
	var still: bool = Juice.reduced_motion
	for tower: TdTower in combat.towers:
		var key: int = TdGrid.index_of(tower.cell)
		if not _nodes.has(key):
			continue
		var before: float = _recoil[key] if _recoil.has(key) else 0.0
		var step: float = delta
		if before <= 0.0 and _ending == 0 and not (_pop.has(key) or _twirl.has(key)):
			if (key + tower.cell.y) % 2 == _half and _ducked.has(key):
				continue
			step = delta * 2.0
		var node: Node3D = _nodes[key]
		var head: Node3D = node.get_child(1)
		var to_aim: Vector2 = tower.aim - tower.center()
		var wanted: float = atan2(to_aim.x, to_aim.y)
		var yaw: float = lerp_angle(_yaw[key], wanted, minf(step * TURN_SPEED, 1.0))
		_yaw[key] = yaw
		var recoil: float = maxf(before - delta * 6.0, 0.0)
		_recoil[key] = recoil
		var wobble: float = 0.0 if still else sin(_time * 1.6 + float(key)) * 0.02
		if not still and recoil <= 0.0 and enemies.alive_count == 0:
			# Nothing to do: it looks around the room.
			wanted = (
				sin(_time * 0.3 + float(key) * 1.7) * 0.6 + sin(_time * 0.17 + float(key)) * 0.5
			)
			yaw = lerp_angle(_yaw[key], wanted, minf(step * 2.0, 1.0))
			_yaw[key] = yaw
		_pose_head(tower, head, key, recoil, wobble, step)
		# A toy the roach king knocked over lies on its side.
		var tilt: float = _lying.get(key, 0.0)
		var lying: float = move_toward(tilt, 1.0 if _falls(tower, key) else 0.0, step * 5.0)
		_lying[key] = lying
		node.rotation.z = lying * 1.35
		var scale_now: float = (0.94 + float(tower.level) * 0.06) * DRAW_SIZE * size * _room[key]
		if _pop.has(key):
			var t: float = _pop[key] + delta * 3.4
			if t >= 1.0 or still:
				_pop.erase(key)
			else:
				_pop[key] = t
				scale_now *= 1.0 + sin(t * PI) * 0.5 * (1.0 - t)
				scale_now *= minf(t * 4.0, 1.0)
		_turn_once(node, key, delta)
		if _ending > 0:
			node.position.y = TOP + 0.5 * absf(sin(_ending_time * 5.5 + float(key) * 0.7))
			node.rotation.y = 0.5 * sin(_ending_time * 5.5 + float(key))
		if tower.toy == ToyCatalog.Toy.DOLL:
			scale_now *= 0.82 + 0.034 * float(mini(tower.age, ToyCatalog.DOLL_LOOK_MAX))
		# It breathes, and every shot squeezes it for a moment.
		var squash: float = 0.0 if still else recoil * recoil * 0.16
		if not still:
			squash += sin(_time * 1.8 + float(key) * 0.9) * 0.008
		var wide: float = scale_now * (1.0 + squash * 0.6)
		var high: float = scale_now * (1.0 - squash) * _duck(key, tower.cell + behind, step)
		node.scale = Vector3(wide, high, wide)


func _falls(tower: TdTower, key: int) -> bool:
	var lost: bool = _ending < 0 and _ending_time > 0.15 + 0.13 * float(key % 9)
	return tower.stunned > 0 or lost


## An upgraded toy hops up, turns once around and lands.
func _turn_once(node: Node3D, key: int, delta: float) -> void:
	if not _twirl.has(key):
		return
	var t: float = _twirl[key] + delta / TWIRL_SECONDS
	if t >= 1.0 or Juice.reduced_motion:
		_twirl.erase(key)
		node.rotation.y = 0.0
		node.position.y = TOP
		return
	_twirl[key] = t
	node.rotation.y = smoothstep(0.0, 1.0, t) * TAU
	node.position.y = TOP + sin(t * PI) * TWIRL_HOP


func _look_for_bugs(enemies: TdEnemies) -> void:
	_busy.fill(0)
	for slot: int in enemies.count:
		if enemies.alive[slot] == 0 or enemies.air[slot] != 0:
			continue
		var cell: Vector2i = Vector2i(floori(enemies.x[slot]), floori(enemies.y[slot]))
		if TdGrid.in_bounds(cell):
			_busy[TdGrid.index_of(cell)] = 1


## Height of a toy, 1 when nobody walks on the cell it would hide from the camera.
func _duck(key: int, behind: Vector2i, delta: float) -> float:
	var before_left: float = _hiding.get(key, 0.0)
	var left: float = maxf(before_left - delta, 0.0)
	if TdGrid.in_bounds(behind) and _busy[TdGrid.index_of(behind)] != 0:
		left = DUCK_SECONDS
	_hiding[key] = left
	var before: float = _ducked.get(key, 0.0)
	var now: float = move_toward(before, 1.0 if left > 0.0 else 0.0, delta * 4.0)
	_ducked[key] = now
	return lerpf(1.0, DUCK, smoothstep(0.0, 1.0, now))


## How the head moves: guns recoil, the top spins, the drum hops, the box springs open.
func _pose_head(
	tower: TdTower, head: Node3D, key: int, recoil: float, wobble: float, delta: float
) -> void:
	var yaw: float = _yaw[key]
	var back: Vector3 = Vector3(sin(yaw), 0.0, cos(yaw))
	match tower.toy:
		ToyCatalog.Toy.TOP:
			var pace: float = 5.0 + recoil * 14.0 + tower.frenzy * 12.0
			var turned: float = _spin.get(key, 0.0)
			if tower.stunned == 0 and not Juice.reduced_motion:
				turned = fmod(turned + delta * pace, TAU)
				_spin[key] = turned
			head.rotation = Vector3(wobble, turned, wobble * 1.5)
			head.position = Vector3.ZERO
		ToyCatalog.Toy.DRUM:
			var hop: float = absf(sin(_time * 3.0 + float(key)))
			if Juice.reduced_motion:
				hop = 0.0
			head.rotation = Vector3(0.0, 0.0, wobble)
			head.position = Vector3(0.0, hop * 0.02 + recoil * 0.14, 0.0)
			head.scale = Vector3(1.0 + recoil * 0.14, 1.0 - recoil * 0.14, 1.0 + recoil * 0.14)
		ToyCatalog.Toy.TRAIN:
			head.rotation = Vector3(0.0, yaw, 0.0)
			head.position = -back * recoil * 0.06
		ToyCatalog.Toy.JACK:
			# After a jump it sits low in its box and winds up until it can spring again.
			var full: float = clampf(float(tower.cooldown) / 25.0, 0.0, 1.0) * (1.0 - recoil)
			if tower.shots == 0:
				full = 0.0
			var chew: float = 0.0 if Juice.reduced_motion else sin(_time * 9.0 + float(key))
			var wide: float = 1.0 + full * (0.16 + chew * 0.03)
			head.rotation = Vector3(recoil * 0.5, yaw, wobble)
			head.position = back * recoil * 0.12 + Vector3.DOWN * full * 0.1
			head.scale = Vector3(wide, 1.0 + recoil * 0.7 - full * (0.34 + chew * 0.03), wide)
		ToyCatalog.Toy.FROG:
			# Full cheeks while it chews.
			var full: float = clampf(float(tower.cooldown) / 20.0, 0.0, 1.0) * (1.0 - recoil)
			if tower.shots == 0:
				full = 0.0
			var chew: float = 0.0 if Juice.reduced_motion else sin(_time * 11.0 + float(key))
			head.rotation = Vector3(recoil * 0.4, yaw, 0.0)
			head.position = back * recoil * 0.14
			head.scale = Vector3(
				1.0 + full * (0.2 + chew * 0.03),
				1.0 - full * (0.1 + chew * 0.03),
				1.0 + recoil * 0.2
			)
		ToyCatalog.Toy.DOLL:
			var rock: float = 0.0 if Juice.reduced_motion else sin(_time * 1.8 + float(key)) * 0.03
			head.rotation = Vector3(recoil * 0.35, yaw, rock)
			head.position = back * recoil * 0.1
		_:
			head.rotation = Vector3(-recoil * 0.3, yaw, wobble)
			head.position = -back * recoil * 0.13


func show_range(center: Vector2, reach: float, color: Color) -> void:
	_ring.visible = true
	_ring.position = RoomSpace.world(center.x, center.y, RoomSpace.BRICK_HEIGHT + 0.14)
	_ring.scale = Vector3(reach, 1.0, reach)
	_ring_material.set_shader_parameter("color", color)


func hide_range() -> void:
	_ring.visible = false


## Square marker on a cell for keyboard and gamepad play.
func show_cursor(cell: Vector2i, on_brick: bool) -> void:
	_cursor.visible = true
	_cursor.position = RoomSpace.cell_center(
		cell, RoomSpace.BRICK_HEIGHT + 0.16 if on_brick else 0.05
	)


func hide_cursor() -> void:
	_cursor.visible = false


## See-through toy at a cell while choosing where to put it. toy < 0 hides it.
func set_ghost(toy: int, cell: Vector2i, valid: bool) -> void:
	if _ghost != null:
		_ghost.queue_free()
		_ghost = null
	if toy < 0:
		return
	_ghost_material.set_shader_parameter("tint", Color.WHITE if valid else Color("ff6a6a"))
	_ghost = build(toy, 0, _ghost_material)
	var height: float = TOP if valid else 0.1
	_ghost.position = RoomSpace.cell_center(cell, height)
	for child: Node in _ghost.get_children():
		var part: MeshInstance3D = child
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ghost)


func toy_count() -> int:
	return _nodes.size()


static func _cursor_material() -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = GameMaterials.RING
	material.set_shader_parameter("color", Color("ffffff"))
	material.set_shader_parameter("fill", 0.35)
	return material
