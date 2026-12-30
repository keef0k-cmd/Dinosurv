class_name WaterSource
extends Interactable
## Водоём. Даёт напиться по E. Модель и коллизия строятся скриптом.

@export var restore_thirst: float = 55.0


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Водопой"
	super._ready()
	add_to_group("water_source")
	_build_visual()


func can_interact() -> bool:
	return true


func get_interaction_prompt(_actor: Node = null) -> String:
	return "ПКМ — напиться: Водопой"


func _on_interact(actor: Node) -> void:
	if actor == null:
		return
	var needs_node: Variant = actor.get("needs")
	if needs_node == null:
		Events.action_failed.emit("Нельзя напиться")
		return
	needs_node.drink(restore_thirst)
	Audio.play(&"drink", -6.0, 0.06)
	if actor.has_method("add_xp"):
		actor.add_xp(&"survival", 1.0)
	Events.notice.emit("Вы напились воды")


func _make_material(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	var disc: MeshInstance3D = MeshInstance3D.new()
	var disc_mesh: CylinderMesh = CylinderMesh.new()
	disc_mesh.top_radius = 1.8
	disc_mesh.bottom_radius = 1.8
	disc_mesh.height = 0.06
	disc_mesh.radial_segments = 20
	disc_mesh.rings = 1
	disc.mesh = disc_mesh
	disc.material_override = _make_material(Color("#58A6E0"))
	disc.position = Vector3(0.0, 0.03, 0.0)
	visual.add_child(disc)

	var stone_mat: StandardMaterial3D = _make_material(Color("#8B9098"))
	for i in range(8):
		var ang: float = TAU * float(i) / 8.0
		var stone: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.2
		sm.height = 0.28
		sm.radial_segments = 7
		sm.rings = 3
		stone.mesh = sm
		stone.material_override = stone_mat
		stone.position = Vector3(cos(ang) * 1.85, 0.12, sin(ang) * 1.85)
		visual.add_child(stone)

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 1.6
	shape.height = 0.3
	col.shape = shape
	col.position = Vector3(0.0, 0.15, 0.0)
	add_child(col)
