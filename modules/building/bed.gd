extends Interactable
## Кровать для сна. Ночью можно поспать до утра.

const BuildData := preload("res://data/build/build_data.gd")

var hp: float = 0.0
var max_hp: float = 0.0

var _visual: Node3D = null
var _mats: Array = []


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Кровать"
	super._ready()
	add_to_group("bed")
	add_to_group("build_piece")
	var element: Dictionary = BuildData.get_element(&"bed")
	if not element.is_empty():
		hp = float(element.get("hp", 0.0))
		max_hp = hp
	_build_visual()
	_collect_mats()
	_apply_damage_visual()


func take_damage(amount: float, _source: Node = null) -> void:
	if amount <= 0.0 or hp <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	_apply_damage_visual()
	if hp <= 0.0:
		_break()


func is_alive() -> bool:
	return hp > 0.0


func get_hp() -> float:
	return hp


func set_hp(value: float) -> void:
	hp = clampf(value, 0.0, max_hp) if max_hp > 0.0 else maxf(0.0, value)
	_apply_damage_visual()


func _collect_mats() -> void:
	_mats.clear()
	if _visual == null:
		return
	for node in _visual.get_children():
		if node is MeshInstance3D:
			var mat: StandardMaterial3D = (node as MeshInstance3D).material_override as StandardMaterial3D
			if mat != null:
				_mats.append({"mat": mat, "color": mat.albedo_color})


func _apply_damage_visual() -> void:
	if _mats.is_empty():
		return
	var ratio: float = clampf(hp / max_hp, 0.0, 1.0) if max_hp > 0.0 else 1.0
	var k: float = 0.64 + 0.36 * ratio
	for entry in _mats:
		var mat: StandardMaterial3D = entry["mat"] as StandardMaterial3D
		var c: Color = entry["color"] as Color
		mat.albedo_color = Color(c.r * k, c.g * k, c.b * k, c.a)


func _break() -> void:
	var manager: Node = get_tree().get_first_node_in_group("build_manager") if is_inside_tree() else null
	if manager != null and is_instance_valid(manager) and manager.has_method("destroy_piece"):
		manager.call("destroy_piece", self)
		return
	Events.building_removed.emit(self)
	queue_free()


func get_save_data() -> Dictionary:
	return {"hp": hp}


func load_save_data(data: Dictionary) -> void:
	if data.has("hp"):
		var hp_raw: Variant = data.get("hp")
		if hp_raw is float or hp_raw is int:
			set_hp(float(hp_raw))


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
		n.warmth = clampf(n.max_warmth, 0.0, n.max_warmth)
	if actor.has_method("add_xp"):
		actor.add_xp(&"survival", 6.0)
	Events.player_slept.emit(hours)
	Events.notice.emit("Вы поспали в кровати %d ч. Здоровье восстановлено." % hours)


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	_visual = visual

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
