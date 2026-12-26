extends Interactable
## Пожар на хижине во время осады деревни.
##
## Горит burn_time секунд: не потушили — хижина сгорает (деревня убирает её и потом
## отстраивает заново). Тушат: игрок (ПКМ по огню, 3 нажатия) или жители племени
## (подбегают сами и тушат медленнее). Кто стоит вплотную к пламени — обжигается.
##
## Создаёт пожар деревня (village.gd::ignite_hut), она же получает on_fire_finished.

var village: Node3D = null
var hut: Node3D = null
var burn_time: float = 45.0
var burn_left: float = 45.0
var doused: float = 0.0
var burning: bool = true
## Кого обжигает огонь: радиус и урон в секунду.
var damage_radius: float = 2.2
var damage_per_second: float = 5.0

var _flames: Array = []
var _light: OmniLight3D = null
var _t: float = 0.0
var _hurt_timer: float = 0.0
var _warn_timer: float = 0.0


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Пожар"
	super._ready()
	add_to_group("hut_fire")
	# Пожар — временный объект: в сохранение не пишем (после загрузки сгоревшая хижина не горит).
	remove_from_group("saveable")
	# Слой 2: игрок сквозь огонь проходит (не упирается), а луч прицела его видит.
	collision_layer = 2
	collision_mask = 0
	burn_left = burn_time
	_build_visual()


func _process(delta: float) -> void:
	if not burning:
		return
	_t += delta
	burn_left -= delta
	_animate_flames()
	_hurt_timer -= delta
	if _hurt_timer <= 0.0:
		_hurt_timer = 0.4
		_burn_around(0.4)
	if burn_left <= 0.0:
		_burn_down()


# ---------------------------------------------------------------- Вопросы и тушение

func is_burning() -> bool:
	return burning


func can_interact() -> bool:
	return burning


func get_interaction_prompt(_actor: Node = null) -> String:
	if not burning:
		return ""
	return "ПКМ — тушить пожар: осталось %d%%" % int(round((1.0 - doused) * 100.0))


func _on_interact(actor: Node) -> void:
	if not burning:
		return
	douse(0.34, actor != null and actor.is_in_group("player"))


## Плеснуть воды в огонь: amount — доля (игрок 0.34 за нажатие, житель льёт по капле).
func douse(amount: float, by_player: bool = false) -> void:
	if not burning or amount <= 0.0:
		return
	doused = clampf(doused + amount, 0.0, 1.0)
	if doused >= 1.0:
		_extinguish(by_player)


func _extinguish(by_player: bool) -> void:
	if not burning:
		return
	burning = false
	_switch_off()
	if village != null and is_instance_valid(village) and village.has_method("on_fire_finished"):
		village.call("on_fire_finished", self, true, by_player)
	else:
		Events.hut_extinguished.emit(hut, by_player)
		queue_free()


func _burn_down() -> void:
	if not burning:
		return
	burning = false
	_switch_off()
	if village != null and is_instance_valid(village) and village.has_method("on_fire_finished"):
		village.call("on_fire_finished", self, false, false)
	else:
		Events.hut_burned.emit(hut)
		queue_free()


func _switch_off() -> void:
	for f in _flames:
		if f != null and is_instance_valid(f):
			(f as Node3D).visible = false
	if _light != null and is_instance_valid(_light):
		_light.light_energy = 0.0


# ---------------------------------------------------------------- Ожоги

func _burn_around(dt: float) -> void:
	if get_tree() == null:
		return
	var pos: Vector3 = global_position
	for node in get_tree().get_nodes_in_group("npc_tribe"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		var n: Node3D = node as Node3D
		if Vector2(n.global_position.x - pos.x, n.global_position.z - pos.z).length() > damage_radius:
			continue
		var needs_node: Variant = n.get("needs")
		if needs_node != null:
			needs_node.damage(damage_per_second * dt)
	for node in get_tree().get_nodes_in_group("player"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		var p: Node3D = node as Node3D
		if Vector2(p.global_position.x - pos.x, p.global_position.z - pos.z).length() > damage_radius * 0.8:
			continue
		var needs_p: Variant = p.get("needs")
		if needs_p != null:
			needs_p.damage(damage_per_second * dt * 0.6)
		if _warn_timer <= 0.0:
			_warn_timer = 1.0
			Events.action_failed.emit("Огонь! Отойдите от пожара!")


# ---------------------------------------------------------------- Модель

func _animate_flames() -> void:
	for i in range(_flames.size()):
		var f: MeshInstance3D = _flames[i]
		if f == null or not is_instance_valid(f):
			continue
		f.scale = Vector3(1.0, 0.8 + 0.35 * absf(sin(_t * 7.0 + float(i) * 1.3)), 1.0)
	if _light != null and is_instance_valid(_light):
		_light.light_energy = 2.6 + 0.5 * absf(sin(_t * 9.0))


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	var offsets: Array = [
		Vector3(0.0, 2.7, 0.0),
		Vector3(-1.1, 2.1, 0.6),
		Vector3(1.1, 2.2, -0.5),
		Vector3(0.4, 1.9, 1.2),
	]
	for i in range(offsets.size()):
		var f: MeshInstance3D = MeshInstance3D.new()
		var cone: CylinderMesh = CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.6 - 0.09 * float(i)
		cone.height = 1.6 - 0.2 * float(i)
		cone.radial_segments = 7
		cone.rings = 1
		f.mesh = cone
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = Color("#FF9A3C") if i % 2 == 0 else Color("#FFD24A")
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.emission_enabled = true
		mat.emission = Color("#FF6A1A")
		mat.emission_energy_multiplier = 2.4
		SurfaceTextures.make_matte(mat)
		f.material_override = mat
		f.position = offsets[i]
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		visual.add_child(f)
		_flames.append(f)
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, 2.3, 0.0)
	_light.light_color = Color("#FF8A3A")
	_light.light_energy = 3.0
	_light.omni_range = 14.0
	_light.shadow_enabled = false
	visual.add_child(_light)
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 2.6
	shape.height = 3.6
	col.shape = shape
	col.position = Vector3(0.0, 1.8, 0.0)
	add_child(col)
