class_name WaterMarks
extends Node3D
## What the water does to those who stand in it: rings around every bug that wades and a sign over
## every toy that is silent. One draw call each.

const RINGS: int = 96
const SIGNS: int = 48
const RING_SIZE: float = 1.25
const SIGN_SIZE: float = 0.78
const SIGN_HIGH: float = 1.75

var rings: MultiMesh
var signs: MultiMesh


func _ready() -> void:
	var flat: PlaneMesh = PlaneMesh.new()
	flat.size = Vector2.ONE * RING_SIZE
	rings = _many(flat, RINGS, GameMaterials.wake(), 1)
	var card: QuadMesh = QuadMesh.new()
	card.size = Vector2.ONE * SIGN_SIZE
	signs = _many(card, SIGNS, GameMaterials.wet_sign(), 4)


## Over the head of every toy under water, and while there is time to carry it away a drop without
## the stroke over every toy that the next tide will cover.
func show_silent(sim: TdSim) -> void:
	var shown: int = 0
	var building: bool = sim.phase == TdSim.Phase.BUILD
	for tower: TdTower in sim.combat.towers:
		var soon: bool = building and not tower.wet and TdBotTide.drowns(sim, tower)
		if (tower.wet or soon) and shown < SIGNS:
			var at: Vector3 = RoomSpace.cell_center(tower.cell, SIGN_HIGH)
			signs.set_instance_transform(shown, Transform3D(Basis.IDENTITY, at))
			signs.set_instance_custom_data(shown, Color(float(tower.wet), 0.0, 0.0))
			shown += 1
	signs.visible_instance_count = shown


func follow(sim: TdSim) -> void:
	var shown: int = 0
	var bugs: TdEnemies = sim.enemies
	if sim.grid.has_water and bugs.alive_count > 0:
		for slot: int in bugs.alive.size():
			if bugs.alive[slot] == 0 or bugs.air[slot] != 0 or shown >= RINGS:
				continue
			if WaterLayer.lift(sim.grid, bugs.x[slot], bugs.y[slot]) <= 0.0:
				continue
			var at: Vector3 = RoomSpace.world(bugs.x[slot], bugs.y[slot], WaterLayer.HIGH + 0.04)
			rings.set_instance_transform(shown, Transform3D(Basis.IDENTITY, at))
			rings.set_instance_custom_data(shown, Color(float(slot % 7) / 7.0, 0.0, 0.0))
			shown += 1
	if rings.visible_instance_count != shown:
		rings.visible_instance_count = shown


func _many(mesh: Mesh, count: int, material: Material, order: int) -> MultiMesh:
	var many: MultiMesh = MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = mesh
	many.instance_count = count
	many.visible_instance_count = 0
	material.render_priority = order
	var shape: MultiMeshInstance3D = MultiMeshInstance3D.new()
	shape.multimesh = many
	shape.material_override = material
	shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shape.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(shape)
	return many
