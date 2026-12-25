extends Actor
## Игрок.
## ПКМ — универсальное взаимодействие с ближайшим объектом:
##   сбор палочек/камней/кустов, рубка, вода, костёр, позже жители.
## Удержание ПКМ повторяет действие через interact_interval.
## F — съесть выбранное в хотбаре (или первую еду), B — режим установки (ЛКМ поставить, Esc отмена).

@export var placement_range: float = 6.0
@export var interact_interval: float = 0.45
@export var attack_damage: float = 12.0
@export var attack_interval: float = 0.5
## Монеты на старте новой игры: чтобы можно было сразу что-то купить у торговца.
@export var starting_coins: int = 25

@onready var interact_area: Area3D = $InteractArea

var current_target: Node3D = null

var _camera_rig: CameraRig = null
var _hotbar: Hotbar = null
var _spawn_position: Vector3 = Vector3.ZERO
var _placing: bool = false
var _ghost: MeshInstance3D = null
var _ghost_mat: StandardMaterial3D = null
var _place_valid: bool = false
var _interact_cooldown: float = 0.0
var _attack_cooldown: float = 0.0


func _ready() -> void:
	GameInput.ensure_defaults()
	add_to_group("player")
	_spawn_position = global_position
	_build_visual()
	_find_camera_rig()
	_find_hotbar()
	if needs != null:
		needs.died.connect(_on_died)
	_give_starting_coins()


## Новый герой приходит в прошлое с горстью ракушек-монет: торговля должна работать
## с первых минут. Если монеты уже есть (загрузка сохранения) — ничего не добавляем.
func _give_starting_coins() -> void:
	if inventory == null or starting_coins <= 0:
		return
	if inventory.get_count(&"coin") > 0:
		return
	inventory.add_item(&"coin", starting_coins)


## Капсулу заменяем человечком. Модель собирается кодом, чтобы её же
## могли использовать жители и монстры.
func _build_visual() -> void:
	if not build_custom_visual or visual == null:
		return
	for child in visual.get_children():
		child.queue_free()
	HumanoidVisual.build(visual, body_color, skin_color)


func _find_camera_rig() -> void:
	_camera_rig = get_tree().get_first_node_in_group("camera_rig") as CameraRig


func _find_hotbar() -> void:
	_hotbar = get_tree().get_first_node_in_group("hotbar") as Hotbar


func _physics_process(delta: float) -> void:
	if _camera_rig == null or not is_instance_valid(_camera_rig):
		_find_camera_rig()
	if _hotbar == null or not is_instance_valid(_hotbar):
		_find_hotbar()

	if _interact_cooldown > 0.0:
		_interact_cooldown -= delta
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta

	var ui_mode: bool = _camera_rig != null and _camera_rig.is_ui_mode()
	var input_vector: Vector2 = Vector2.ZERO
	if not ui_mode:
		input_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	var direction: Vector3 = Vector3.ZERO
	if _camera_rig != null:
		direction = (
			_camera_rig.get_flat_right() * input_vector.x
			+ _camera_rig.get_flat_forward() * (-input_vector.y)
		)
	else:
		direction = Vector3(input_vector.x, 0.0, input_vector.y)

	var speed_mult: float = 1.0
	if not ui_mode and Input.is_action_pressed("sprint") and input_vector.length_squared() > 0.01:
		speed_mult = sprint_multiplier
	# В воде движение медленнее — множитель берём у физики воды.
	speed_mult *= get_environment_speed_multiplier()

	var want_up: bool = not ui_mode and Input.is_action_pressed("jump")
	var in_water: bool = is_in_water()

	move_horizontal(direction, delta, speed_mult, false)
	if in_water:
		# На поверхности и в глубине — плавание вместо обычного падения.
		apply_physics_vertical(delta, want_up)
	else:
		apply_gravity(delta)
		if not ui_mode and Input.is_action_just_pressed("jump"):
			try_jump()
	move_and_slide()

	if _camera_rig != null and not _camera_rig.first_person:
		var aim_point: Vector3 = _camera_rig.get_aim_point()
		var to_aim: Vector3 = aim_point - global_position
		to_aim.y = 0.0
		if to_aim.length_squared() > 0.04:
			rotate_visual_toward(to_aim, delta)

	if _placing:
		_update_ghost()

	if ui_mode:
		# Пока открыт интерфейс, держим задержку взаимодействия,
		# чтобы после закрытия меню ПКМ не сработала повторно в тот же миг.
		_interact_cooldown = maxf(_interact_cooldown, interact_interval)
		if current_target != null:
			current_target = null
			Events.interact_target_changed.emit(null)
		return

	_update_target()

	# ЛКМ — атака: сначала по существу под прицелом, иначе по ближайшему в зоне.
	if not _placing and Input.is_action_just_pressed("attack") and _attack_cooldown <= 0.0:
		_attack()

	# Универсальное взаимодействие: ПКМ (можно удерживать).
	if not _placing and current_target != null and Input.is_action_pressed("interact") and _interact_cooldown <= 0.0:
		current_target.interact(self)
		_interact_cooldown = interact_interval


# ---------------------------------------------------------------- Бой

func _attack() -> void:
	var target: Node3D = _find_attack_target()
	if target == null:
		return
	_attack_cooldown = attack_interval

	var damage: float = attack_damage
	damage *= 1.0 + float(get_modifier_total("kill_xp_bonus"))

	if target.has_method("take_damage"):
		target.take_damage(damage, self)
		if target.has_method("is_alive") and not bool(target.is_alive()):
			add_xp(&"combat", 6.0)
		else:
			add_xp(&"combat", 1.0)
	else:
		Events.action_failed.emit("Этого нельзя ударить")


## Ближайшее живое существо под перекрестием.
func _find_attack_target() -> Node3D:
	var origin: Vector3 = global_position + Vector3.UP * 1.62
	var dir: Vector3 = Vector3.FORWARD
	var reach: float = 5.5
	if _camera_rig != null:
		origin = _camera_rig.get_eye_position()
		dir = _camera_rig.get_view_direction()
		reach = _camera_rig.max_aim_distance

	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + dir * reach)
	query.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty() and hit.has("collider"):
		var collider: Object = hit["collider"]
		if collider is Node3D and (collider as Node3D).has_method("take_damage"):
			var hit_node: Node3D = collider as Node3D
			if not hit_node.has_method("is_alive") or bool(hit_node.is_alive()):
				return hit_node

	# Если луч ушёл в пустоту — бьём ближайшего зверя рядом и по направлению взгляда.
	var best: Node3D = null
	var best_dist: float = INF
	for body in interact_area.get_overlapping_bodies():
		if not (body is Node3D):
			continue
		if not body.has_method("take_damage"):
			continue
		if body.has_method("is_alive") and not bool(body.is_alive()):
			continue
		var to_body: Vector3 = (body as Node3D).global_position - origin
		to_body.y = 0.0
		if to_body.length_squared() > 0.01:
			var flat_dir: Vector3 = dir
			flat_dir.y = 0.0
			if flat_dir.normalized().dot(to_body.normalized()) < 0.5:
				continue
		var dist: float = global_position.distance_squared_to((body as Node3D).global_position)
		if dist < best_dist:
			best_dist = dist
			best = body
	return best


func _unhandled_input(event: InputEvent) -> void:
	if _camera_rig != null and _camera_rig.is_ui_mode():
		return
	if event.is_action_pressed("eat"):
		_eat_food()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("build"):
		_toggle_placing()
		get_viewport().set_input_as_handled()
		return
	if _placing:
		if event.is_action_pressed("ui_cancel"):
			_cancel_placing()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_try_place()
				get_viewport().set_input_as_handled()
				return


func _update_target() -> void:
	var best: Node3D = null
	var best_dist: float = INF

	# Как в Minecraft: смотрим от глаз по перекрестию и берём то, во что попал луч.
	var origin: Vector3 = global_position + Vector3.UP * 1.62
	var dir: Vector3 = Vector3.FORWARD
	var reach: float = 5.5
	if _camera_rig != null:
		origin = _camera_rig.get_eye_position()
		dir = _camera_rig.get_view_direction()
		reach = _camera_rig.max_aim_distance

	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + dir * reach)
	query.exclude = [get_rid()]
	query.collide_with_areas = false
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)

	if not hit.is_empty() and hit.has("collider"):
		var collider: Object = hit["collider"]
		if collider is Node3D:
			var candidate: Node3D = collider as Node3D
			if candidate.has_method("can_interact") and candidate.has_method("interact") and candidate.can_interact():
				best = candidate
				best_dist = origin.distance_to(hit.get("position", origin))

	# Запасной вариант: если луч ни во что не попал, но рядом есть объект,
	# который почти под перекрестием, — берём самый ближний к нему.
	if best == null:
		for body in interact_area.get_overlapping_bodies():
			if not (body is Node3D):
				continue
			if not body.has_method("can_interact") or not body.has_method("interact"):
				continue
			if not body.can_interact():
				continue
			var target_point: Vector3 = (body as Node3D).global_position + Vector3.UP * 0.5
			var angle: float = dir.angle_to((target_point - origin).normalized())
			var dist: float = global_position.distance_to(target_point)
			if angle <= 0.18 and dist < best_dist:
				best_dist = dist
				best = body

	if best != current_target:
		current_target = best
		Events.interact_target_changed.emit(current_target)


# ---------------------------------------------------------------- Хотбар и предметы

func get_selected_item_id() -> StringName:
	if _hotbar == null or not is_instance_valid(_hotbar):
		_find_hotbar()
	if _hotbar == null or inventory == null:
		return &""
	return _hotbar.get_selected_item_id()


func equip_slot(index: int) -> void:
	if _hotbar == null or not is_instance_valid(_hotbar):
		_find_hotbar()
	if _hotbar == null or inventory == null:
		return
	var selected: int = _hotbar.get_selected_index()
	if index == selected:
		_hotbar.set_selected_index(selected)
		return
	if index < 9:
		_hotbar.set_selected_index(index)
		return
	if inventory.move_slot(index, selected):
		_hotbar.set_selected_index(selected)


func use_inventory_slot(index: int) -> void:
	if inventory == null:
		return
	var slot: Dictionary = inventory.get_slot(index)
	if slot.is_empty():
		return
	var item_id: StringName = slot["id"]

	if ItemDB.is_food(item_id):
		eat_item(item_id)
		return

	if ItemDB.is_placeable(item_id):
		equip_slot(index)
		Events.notice.emit("Выбрано: %s — закройте инвентарь и нажмите B" % ItemDB.get_item_name(item_id))
		return

	if ItemDB.is_tool(item_id):
		equip_slot(index)
		Events.notice.emit("В руке: %s" % ItemDB.get_item_name(item_id))
		return

	equip_slot(index)
	Events.notice.emit("Выбрано: %s" % ItemDB.get_item_name(item_id))


func eat_item(item_id: StringName) -> bool:
	if inventory == null or needs == null:
		return false
	if not ItemDB.is_food(item_id):
		return false
	if not inventory.has_item(item_id, 1):
		return false
	var stats: Dictionary = ItemDB.get_food_stats(item_id)
	if not inventory.remove_item(item_id, 1):
		return false
	needs.eat(
		float(stats.get("hunger", 0.0)),
		float(stats.get("thirst", 0.0)),
		float(stats.get("health", 0.0))
	)
	add_xp(&"survival", 1.0)
	Events.notice.emit("Съедено: %s" % ItemDB.get_item_name(item_id))
	return true


func _eat_food() -> void:
	if inventory == null or needs == null:
		return
	var selected: StringName = get_selected_item_id()
	if selected != &"" and ItemDB.is_food(selected):
		if eat_item(selected):
			return
	for slot in inventory.get_slots():
		var id: StringName = slot["id"]
		if ItemDB.is_food(id):
			if eat_item(id):
				return
	Events.action_failed.emit("Нет еды в инвентаре")


# ---------------------------------------------------------------- Установка объектов

func _find_placeable_item() -> StringName:
	var selected: StringName = get_selected_item_id()
	if selected != &"" and ItemDB.is_placeable(selected):
		return selected
	if inventory == null:
		return &""
	for slot in inventory.get_slots():
		var id: StringName = slot["id"]
		if ItemDB.is_placeable(id):
			return id
	return &""


func _toggle_placing() -> void:
	if _placing:
		_cancel_placing()
		return
	var item_id: StringName = _find_placeable_item()
	if item_id == &"":
		Events.action_failed.emit("Нечего устанавливать")
		return
	_placing = true
	_ensure_ghost()
	if _ghost != null:
		_ghost.visible = true
	Events.notice.emit("Установка: %s — ЛКМ поставить, Esc отмена" % ItemDB.get_item_name(item_id))


func _cancel_placing() -> void:
	_placing = false
	if _ghost != null:
		_ghost.visible = false


func _ensure_ghost() -> void:
	if _ghost != null:
		return
	_ghost = MeshInstance3D.new()
	_ghost.name = "PlacementGhost"
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = 0.7
	mesh.bottom_radius = 0.7
	mesh.height = 0.08
	mesh.radial_segments = 16
	mesh.rings = 1
	_ghost.mesh = mesh
	_ghost_mat = StandardMaterial3D.new()
	_ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ghost_mat.albedo_color = Color(0.4, 1.0, 0.5, 0.55)
	_ghost_mat.emission_enabled = true
	_ghost_mat.emission = Color(0.4, 1.0, 0.5)
	_ghost_mat.emission_energy_multiplier = 1.0
	_ghost.material_override = _ghost_mat
	_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ghost.top_level = true
	add_child(_ghost)


func _update_ghost() -> void:
	if _ghost == null or _camera_rig == null:
		return
	var point: Vector3 = _camera_rig.get_aim_point()
	_ghost.global_position = Vector3(point.x, 0.06, point.z)
	_place_valid = Vector2(
		point.x - global_position.x,
		point.z - global_position.z
	).length() <= placement_range
	if _ghost_mat != null:
		if _place_valid:
			_ghost_mat.albedo_color = Color(0.4, 1.0, 0.5, 0.55)
			_ghost_mat.emission = Color(0.4, 1.0, 0.5)
		else:
			_ghost_mat.albedo_color = Color(1.0, 0.35, 0.3, 0.55)
			_ghost_mat.emission = Color(1.0, 0.35, 0.3)


func _try_place() -> void:
	if not _place_valid or _ghost == null:
		Events.action_failed.emit("Слишком далеко")
		return
	var item_id: StringName = _find_placeable_item()
	if item_id == &"":
		_cancel_placing()
		return
	var scene_path: String = ItemDB.get_place_scene(item_id)
	if scene_path == "" or not ResourceLoader.exists(scene_path):
		Events.action_failed.emit("Нет сцены для установки")
		return
	var scene: PackedScene = load(scene_path) as PackedScene
	if scene == null:
		Events.action_failed.emit("Не удалось загрузить сцену")
		return
	inventory.remove_item(item_id, 1)
	var node: Node3D = scene.instantiate() as Node3D
	if node == null:
		return
	var parent: Node = get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	parent.add_child(node)
	node.global_position = Vector3(_ghost.global_position.x, 0.0, _ghost.global_position.z)
	# Метка для SaveManager: объект поставлен игроком, его надо сохранять отдельно.
	node.set_meta("origin_dynamic", true)
	node.set_meta("origin_scene_path", scene_path)
	Events.building_placed.emit(node)
	Events.notice.emit("Установлено: %s" % ItemDB.get_item_name(item_id))
	# Постройки и блоки учат строить: навык «Строительство» растёт с каждой установкой.
	add_xp(&"building", 2.0 + (1.0 if node is PlaceableBlock else 0.0))
	if _find_placeable_item() == &"":
		_cancel_placing()


# ---------------------------------------------------------------- Смерть и возрождение

func _on_died() -> void:
	if inventory != null:
		var all_items: Dictionary = inventory.get_all()
		for id in all_items.keys():
			var item_id: StringName = id
			if ItemDB.get_type(item_id) != "resource":
				continue
			var count: int = int(all_items[id])
			if count <= 0:
				continue
			var loss: int = maxi(1, int(ceil(float(count) * 0.25)))
			inventory.remove_item(item_id, mini(loss, count))
	_cancel_placing()
	velocity = Vector3.ZERO
	global_position = _spawn_position
	if needs != null:
		needs.respawn()
	Events.player_respawned.emit()
	Events.notice.emit("Вы потеряли сознание и очнулись на стоянке. Часть ресурсов потеряна.")
# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var data: Dictionary = super.get_save_data()
	data["spawn"] = [_spawn_position.x, _spawn_position.y, _spawn_position.z]
	return data


func load_save_data(data: Dictionary) -> void:
	super.load_save_data(data)
	if data.has("spawn"):
		var s: Array = data["spawn"]
		if s.size() >= 3:
			_spawn_position = Vector3(float(s[0]), float(s[1]), float(s[2]))
	_cancel_placing()
	_interact_cooldown = 0.0
	velocity = Vector3.ZERO
