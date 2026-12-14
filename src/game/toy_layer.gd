class_name ToyLayer
extends Node3D
## The toys standing on the bricks: turning heads, recoil, idle wobble, a pop when one
## is placed or upgraded, the range ring and the ghost of a toy about to be bought.

const TURN_SPEED: float = 14.0
const TOP: float = RoomSpace.BRICK_HEIGHT + 0.1

static var _bases: Dictionary[int, ArrayMesh] = {}
static var _heads: Dictionary[int, ArrayMesh] = {}

var _nodes: Dictionary[int, Node3D] = {}
var _levels: Dictionary[int, int] = {}
var _recoil: Dictionary[int, float] = {}
var _pop: Dictionary[int, float] = {}
var _yaw: Dictionary[int, float] = {}
var _spin: Dictionary[int, float] = {}
var _lying: Dictionary[int, float] = {}
var _time: float = 0.0
var _ring: MeshInstance3D = MeshInstance3D.new()
var _ring_material: ShaderMaterial = GameMaterials.ring(Color.WHITE)
var _ghost: Node3D
var _ghost_material: ShaderMaterial = GameMaterials.ghost(Color.WHITE, 0.6)
var _cursor: MeshInstance3D = MeshInstance3D.new()


func _ready() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	_ring.mesh = plane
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
	var alive: Dictionary[int, bool] = {}
	for tower: TdTower in combat.towers:
		var key: int = TdGrid.index_of(tower.cell)
		alive[key] = true
		if _nodes.has(key) and _levels[key] == tower.toy * 10 + tower.variant():
			continue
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
	for key: int in _nodes.keys():
		if not alive.has(key):
			_nodes[key].queue_free()
			_nodes.erase(key)
			_levels.erase(key)
			_yaw.erase(key)
			_recoil.erase(key)
			_pop.erase(key)
			_spin.erase(key)
			_lying.erase(key)
	return changed


func fire(tower: TdTower) -> void:
	_recoil[TdGrid.index_of(tower.cell)] = 1.0


func update(combat: TdCombat, delta: float) -> void:
	_time += delta
	var still: bool = Juice.reduced_motion
	for tower: TdTower in combat.towers:
		var key: int = TdGrid.index_of(tower.cell)
		if not _nodes.has(key):
			continue
		var node: Node3D = _nodes[key]
		var head: Node3D = node.get_child(1)
		var to_aim: Vector2 = tower.aim - tower.center()
		var wanted: float = atan2(to_aim.x, to_aim.y)
		var yaw: float = lerp_angle(_yaw[key], wanted, minf(delta * TURN_SPEED, 1.0))
		_yaw[key] = yaw
		var before: float = _recoil[key] if _recoil.has(key) else 0.0
		var recoil: float = maxf(before - delta * 6.0, 0.0)
		_recoil[key] = recoil
		var wobble: float = 0.0 if still else sin(_time * 2.2 + float(key)) * 0.045
		_pose_head(tower, head, key, recoil, wobble, delta)
		# A toy the roach king knocked over lies on its side.
		var tilt: float = _lying.get(key, 0.0)
		var lying: float = move_toward(tilt, 1.0 if tower.stunned > 0 else 0.0, delta * 5.0)
		_lying[key] = lying
		node.rotation.z = lying * 1.35
		var scale_now: float = 0.94 + float(tower.level) * 0.06
		if _pop.has(key):
			var t: float = _pop[key] + delta * 3.4
			if t >= 1.0 or still:
				_pop.erase(key)
			else:
				_pop[key] = t
				scale_now *= 1.0 + sin(t * PI) * 0.35 * (1.0 - t)
				scale_now *= minf(t * 4.0, 1.0)
		node.scale = Vector3.ONE * scale_now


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
			var hop: float = absf(sin(_time * 5.0 + float(key)))
			if Juice.reduced_motion:
				hop = 0.0
			head.rotation = Vector3(0.0, 0.0, wobble)
			head.position = Vector3(0.0, hop * 0.05 + recoil * 0.14, 0.0)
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
			var wide: float = 1.0 + full * (0.16 + chew * 0.08)
			head.rotation = Vector3(recoil * 0.5, yaw, wobble)
			head.position = back * recoil * 0.12 + Vector3.DOWN * full * 0.1
			head.scale = Vector3(wide, 1.0 + recoil * 0.7 - full * (0.34 + chew * 0.07), wide)
		_:
			head.rotation = Vector3(-recoil * 0.22, yaw, wobble)
			head.position = -back * recoil * 0.09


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
