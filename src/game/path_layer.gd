class_name PathLayer
extends MultiMeshInstance3D
## Chevrons on the floor along a path of cells. They drift slowly along it while the player builds.

const HEIGHT: float = 0.03
## Cells a second.
const DRIFT: float = 0.3

var _capacity: int = TdGrid.SIZE * 2
var _drift: float = 0.0


## threat 1: the lane turns red toward the toy box while a wave runs.
func _init(color: Color, strength: float, threat: float = 0.0) -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(1.0, 1.0)
	multimesh.mesh = plane
	multimesh.instance_count = _capacity
	multimesh.visible_instance_count = 0
	material_override = GameMaterials.path(color, strength, threat)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Shows the paths of the given entries in a distance field. Empty list hides all. Cells
## of the paths in under stay free.
func show_paths(
	grid: TdGrid,
	field: PackedInt32Array,
	entries: Array[int],
	under: PackedInt32Array = PackedInt32Array()
) -> void:
	var slot: int = 0
	var seen: Dictionary[int, bool] = {}
	if not under.is_empty():
		for entry: int in entries:
			for at: int in grid.path_cells(entry, under):
				seen[at] = true
	for entry: int in entries:
		var cells: PackedInt32Array = grid.path_cells(entry, field)
		for step: int in cells.size():
			var at: int = cells[step]
			if seen.has(at) or slot >= _capacity:
				continue
			seen[at] = true
			var here: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(at), HEIGHT)
			var next: Vector3 = here + Vector3(0.0, 0.0, 1.0)
			if step + 1 < cells.size():
				next = RoomSpace.cell_center(TdGrid.cell_of(cells[step + 1]), HEIGHT)
			elif step > 0:
				var before: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(cells[step - 1]), HEIGHT)
				next = here + (here - before)
			var basis: Basis = Basis.looking_at(next - here, Vector3.UP)
			multimesh.set_instance_transform(slot, Transform3D(basis, here))
			var share: float = float(step) / float(maxi(cells.size() - 1, 1))
			multimesh.set_instance_custom_data(slot, Color(share, 0.0, 0.0, 0.0))
			slot += 1
	multimesh.visible_instance_count = slot


## After a loss the way they came lights up red, 0 to 1.
func burn(share: float) -> void:
	var material: ShaderMaterial = material_override
	material.set_shader_parameter("alarm", share)


## calm: 0 while building, 1 while a wave runs and the chevrons stand still.
func drift(delta: float, calm: float) -> void:
	if calm >= 1.0 or multimesh.visible_instance_count == 0 or Juice.reduced_motion:
		return
	_drift = fposmod(_drift + delta * DRIFT * (1.0 - calm), 1.0)
	var material: ShaderMaterial = material_override
	material.set_shader_parameter("drift", _drift)


func hide_paths() -> void:
	multimesh.visible_instance_count = 0
