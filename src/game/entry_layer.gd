class_name EntryLayer
extends Node3D
## Where the bugs come in: a red ring with a dark rim on the edge of the rug and an arrow that
## nudges onto it, one per open entry, and over it how many bugs still come. Without it the bugs
## walked out of the bed or a door that the tray or the top bar hides, and a new player had to guess
## where the way starts. A door that opens later pops in with the wave that uses it.

const RED: Color = Color("a8402e")
const PALE: Color = Color("e2ddd0")
## How far the marker sits outside the entry cell, in cells.
const OUT: float = 0.95
const NUDGE_SPEED: float = 1.8
## The number stands this high over the door.
const COUNT_HIGH: float = 0.95

## Off in the menu and in the pictures of the rooms: nobody plays there.
var numbered: bool = true

var _marks: Array[Node3D] = []
var _next_wave: PackedInt32Array = PackedInt32Array()
## The run, the wave and its card _next_wave was counted for.
var _counted: Vector3i = Vector3i(-1, -1, -1)
## Bugs of the running wave that were out when the doors were counted last.
var _came: int = -1
var _rings: Array[MeshInstance3D] = []
var _arrows: Array[MeshInstance3D] = []
var _counts: Array[Label3D] = []
var _ways: Array[Vector3] = []
var _shown: Array[bool] = []
var _grow: Array[float] = []
## Do bugs still come through it, and how much of its ring is there.
var _open: Array[bool] = []
var _solid: Array[float] = []
var _time: float = 0.0
## 1 while a wave runs: the markers step back like the bricks.
var _calm: float = 0.0


func _ready() -> void:
	var arrow_mesh: ArrayMesh = _arrow_mesh()
	for entry: int in TdGrid.ENTRY_COUNT:
		var mark: Node3D = Node3D.new()
		mark.visible = false
		add_child(mark)
		var ring: MeshInstance3D = MeshInstance3D.new()
		var plane: PlaneMesh = PlaneMesh.new()
		plane.size = Vector2(1.9, 1.9)
		ring.mesh = plane
		var material: ShaderMaterial = GameMaterials.ring(RED, 0.12, true)
		material.set_shader_parameter("outline", 1.0)
		ring.material_override = material
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.position.y = 0.035
		mark.add_child(ring)
		var arrow: MeshInstance3D = MeshInstance3D.new()
		arrow.mesh = arrow_mesh
		arrow.material_override = GameMaterials.surface()
		arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mark.add_child(arrow)
		_counts.append(_make_count(mark))
		_marks.append(mark)
		_rings.append(ring)
		_arrows.append(arrow)
		_ways.append(Vector3.BACK)
		_shown.append(false)
		_grow.append(1.0)
		_open.append(true)
		_solid.append(1.0)


## Puts a marker on every entry the bugs of this wave use. animate: a new one pops in.
func sync(grid: TdGrid, open: Array[int], animate: bool = true) -> void:
	for entry: int in TdGrid.ENTRY_COUNT:
		var active: bool = open.has(entry) and entry < grid.entries.size()
		var mark: Node3D = _marks[entry]
		if active:
			var cell: Vector2i = grid.entries[entry]
			var out: Vector2i = RoomCatalog.outside(cell)
			var way: Vector3 = Vector3(-float(out.x), 0.0, -float(out.y))
			_ways[entry] = way
			mark.position = RoomSpace.cell_center(cell) - way * OUT
			mark.basis = Basis.looking_at(way, Vector3.UP)
			if not _shown[entry]:
				_grow[entry] = 0.0 if animate and not Juice.reduced_motion else 1.0
		mark.visible = active
		_shown[entry] = active


## How many bugs still come through each door, before a wave all of the next one. A door nobody uses
## any more loses its number, and its ring fades.
func count(sim: TdSim) -> void:
	var left: PackedInt32Array
	if sim.phase == TdSim.Phase.BUILD:
		_came = -1
		# The bugs of the next wave stay the same until it runs.
		var next: Vector3i = Vector3i(
			sim.get_instance_id(), sim.wave, sim.plan.evening.mark(sim.wave)
		)
		if next != _counted:
			_counted = next
			# Nobody knows who comes while two cards wait.
			var coming: Array = [] if sim.cards.is_open(sim) else sim.plan.groups(sim.wave)
			_next_wave = SpawnQueue.doors_of(coming)
		left = _next_wave
	elif sim.queue.next == _came:
		# Nobody came in since the last frame.
		return
	else:
		left = sim.queue.by_entry()
		_came = sim.queue.next
	for entry: int in _counts.size():
		var label: Label3D = _counts[entry]
		label.visible = numbered and left[entry] > 0
		_open[entry] = left[entry] > 0
		var text: String = str(left[entry])
		if label.text != text:
			label.text = text


## The number over a door, "" when none is shown.
func count_text(entry: int) -> String:
	return _counts[entry].text if _counts[entry].is_visible_in_tree() else ""


static func _make_count(mark: Node3D) -> Label3D:
	var label: Label3D = Label3D.new()
	label.font = ThemeDB.get_project_theme().get_font(&"font", &"StatLabel")
	label.font_size = 72
	label.outline_size = 26
	label.modulate = PALE
	label.outline_modulate = Color("120d0b")
	label.pixel_size = 0.0085
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.render_priority = 3
	label.outline_render_priority = 2
	label.position = Vector3(0.0, COUNT_HIGH, 0.0)
	mark.add_child(label)
	return label


## Index of the entries that show a marker, for the playtest.
func shown() -> Array[int]:
	var result: Array[int] = []
	for entry: int in _shown.size():
		if _shown[entry]:
			result.append(entry)
	return result


func update(delta: float, fighting: bool) -> void:
	_time += delta
	_calm = move_toward(_calm, 1.0 if fighting else 0.0, delta)
	var beat: float = 0.0 if Juice.reduced_motion else sin(_time * NUDGE_SPEED)
	for entry: int in _marks.size():
		if not _shown[entry]:
			continue
		_grow[entry] = minf(_grow[entry] + delta * 2.5, 1.0)
		var pop: float = (
			Tween.interpolate_value(0.0, 1.0, _grow[entry], 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)
			if _grow[entry] < 1.0
			else 1.0
		)
		var size: float = lerpf(1.0, 0.8, _calm) * pop
		_rings[entry].scale = Vector3.ONE * size
		var solid: float = move_toward(_solid[entry], 1.0 if _open[entry] else 0.0, delta)
		if solid != _solid[entry]:
			_solid[entry] = solid
			var material: ShaderMaterial = _rings[entry].material_override
			material.set_shader_parameter("fade", solid)
		# The arrow walks onto the rug and fades back while a wave runs.
		_arrows[entry].position = Vector3(0.0, 0.0, -0.18 - 0.16 * beat)
		_arrows[entry].scale = Vector3.ONE * pop * lerpf(1.0, 0.0001, _calm)
		_arrows[entry].visible = _calm < 0.99


## A flat red chevron with a pale edge that points along -z (the way onto the rug).
static func _arrow_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	for side: float in [-1.0, 1.0]:
		var turn: Basis = Basis(Vector3.UP, side * 0.72)
		var center: Vector3 = Vector3(side * 0.27, 0.0, 0.0)
		kit.box(center + Vector3(0.0, 0.06, 0.0), Vector3(0.28, 0.08, 0.84), PALE, turn)
		kit.box(center + Vector3(0.0, 0.11, 0.0), Vector3(0.18, 0.06, 0.74), RED, turn)
	return kit.commit()
