class_name ToyTags
extends Node3D
## After a wave every toy shows for a few seconds how many bugs it popped, the best one in gold:
## while a crowd is on the rug nobody can tell which toy did the work.

const SECONDS: float = 5.0
const FADE: float = 0.6
const HIGH: float = 1.75
const MOST: int = 40
const PLAIN: Color = Color("e2ddd0")
const BEST: Color = Color("e0b356")

## Pops of every toy (RunStats rows) when the wave began.
var _before: PackedInt32Array = PackedInt32Array()
var _labels: Array[Label3D] = []
var _left: float = 0.0


func start_wave(stats: RunStats) -> void:
	_before = stats.pops.duplicate()
	_left = 0.0
	_show(0.0)


## Shows the pops of the wave. Returns the best toy and its pops, Vector2i(-1, 0) without one.
func show_wave(combat: TdCombat) -> Vector2i:
	var best: TdTower = null
	for tower: TdTower in combat.towers:
		if pops_of(combat, tower) > (0 if best == null else pops_of(combat, best)):
			best = tower
	if best == null:
		return Vector2i(-1, 0)
	var used: int = 0
	for tower: TdTower in combat.towers:
		var pops: int = pops_of(combat, tower)
		if pops <= 0 or used >= MOST:
			continue
		var label: Label3D = _label(used)
		label.text = str(pops)
		label.position = RoomSpace.cell_center(tower.cell, HIGH)
		label.set_meta(&"tone", BEST if tower == best else PLAIN)
		label.scale = Vector3.ONE * (1.35 if tower == best else 1.0)
		label.visible = true
		used += 1
	for index: int in range(used, _labels.size()):
		_labels[index].visible = false
	_left = SECONDS
	_show(1.0)
	return Vector2i(best.toy, pops_of(combat, best))


## Bugs this toy popped since the wave began.
func pops_of(combat: TdCombat, tower: TdTower) -> int:
	var before: int = _before[tower.row] if tower.row < _before.size() else 0
	return combat.stats.pops[tower.row] - before


func shown() -> int:
	var count: int = 0
	for label: Label3D in _labels:
		count += int(label.visible)
	return count


func update(delta: float) -> void:
	if _left <= 0.0:
		return
	_left -= delta
	_show(clampf(_left / FADE, 0.0, 1.0))


func _show(solid: float) -> void:
	for label: Label3D in _labels:
		if solid <= 0.0:
			label.visible = false
			continue
		var tone: Color = label.get_meta(&"tone", PLAIN)
		label.modulate = Color(tone, solid)
		label.outline_modulate.a = solid


func _label(index: int) -> Label3D:
	if index < _labels.size():
		return _labels[index]
	var label: Label3D = Label3D.new()
	label.font = ThemeDB.get_project_theme().get_font(&"font", &"StatLabel")
	label.font_size = 64
	label.outline_size = 24
	label.outline_modulate = Color("0e0c0c")
	label.pixel_size = 0.0085
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.render_priority = 6
	label.outline_render_priority = 5
	add_child(label)
	_labels.append(label)
	return label
