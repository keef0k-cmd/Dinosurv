extends Interactable
## Кровать для сна. Ночью можно поспать до утра.


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Кровать"
	super._ready()
	add_to_group("bed")
	_build_visual()


## Можно ли сейчас поспать: только ночью.
func can_sleep_here() -> bool:
	if WorldClock == null or not WorldClock.is_night():
		return false
	return true


func get_interaction_prompt(actor: Node = null) -> String:
	if can_sleep_here():
		return "ПКМ — спать до утра в кровати (%s)" % WorldClock.get_time_text()
	return "Кровать. Спать в ней можно ночью"


func _on_interact(actor: Node) -> void:
	if actor == null or not actor.is_in_group("player"):
		return
	if WorldClock == null:
		return
	if not can_sleep_here():
		Events.action_failed.emit("Ещё рано спать")
		return
	_sleep_until_morning(actor)


## Сон в кровати: время летит до 7 утра, здоровье и силы восстанавливаются.
func _sleep_until_morning(actor: Node) -> void:
	if WorldClock == null:
		return
	var hours: int = WorldClock.sleep_until_morning()
	if hours <= 0:
		Events.action_failed.emit("Ещё рано спать")
		return
	if actor.get("needs") != null:
		var n = actor.get("needs")
		n.heal(n.max_health)
		n.hunger = clampf(n.hunger - 12.0, 0.0, n.max_hunger)
		n.thirst = clampf(n.thirst - 15.0, 0.0, n.max_thirst)
		n.warmth = clampf(n.max_warmth, 0.0, n.max_warmth)
	if actor.has_method("add_xp"):
		actor.add_xp(&"survival", 6.0)
	Events.player_slept.emit(hours)
	Events.notice.emit("Вы поспали в кровати %d ч. Здоровье восстановлено." % hours)


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.4, 0.3)
	SurfaceTextures.make_matte(mat)

	var bed: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(1.0, 0.5, 2.0)
	bed.mesh = mesh
	bed.material_override = mat
	bed.position = Vector3(0.0, 0.25, 0.0)
	visual.add_child(bed)

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(1.0, 0.5, 2.0)
	col.shape = shape
	col.position = Vector3(0.0, 0.25, 0.0)
	add_child(col)
