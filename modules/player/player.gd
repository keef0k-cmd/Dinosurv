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
@export var bow_speed: float = 24.0
@export var bow_lifetime: float = 1.6
@export var bow_interval: float = 0.9
const ARROW_SCRIPT := preload("res://modules/projectiles/arrow.gd")
const DROPPED_ITEM_SCENE := preload("res://modules/items/dropped_item.tscn")
const DROPPED_ITEM_SCRIPT := preload("res://modules/items/dropped_item.gd")
const MERGE_RADIUS_SQ: float = 6.25
const BuildData := preload("res://data/build/build_data.gd")
const StatusEffects := preload("res://core/components/status_effects_component.gd")

@onready var interact_area: Area3D = $InteractArea

var current_target: Node3D = null
var effects: Node = null

var _camera_rig: CameraRig = null
var _hotbar: Hotbar = null
var _spawn_position: Vector3 = Vector3.ZERO
var _placing: bool = false
var _ghost: MeshInstance3D = null
var _ghost_mat: StandardMaterial3D = null
var _place_valid: bool = false
var _build_mode: bool = false
var _build_manager: BuildManager = null
var _interact_cooldown: float = 0.0
var _attack_cooldown: float = 0.0
var _bow_cd: float = 0.0
var _viewmodel: Node3D = null
var _viewmodel_item: StringName = &""
var _viewmodel_camera: Camera3D = null
## Плавное движение: сглаженное направление ввода (чтобы персонаж не дёргался
## при резкой смене клавиш и не «залипал» по диагонали).
var _smoothed_input: Vector3 = Vector3.ZERO
var _sprint_blend: float = 0.0
var _jump_rise_left: float = 0.0
var _footstep_left: float = 0.0
var _pickup_timer: float = 0.0
var _mounted_dino: Node3D = null
var _prev_first_person: bool = true


func _ready() -> void:
	GameInput.ensure_defaults()
	add_to_group("player")
	_spawn_position = Vector3(global_position.x, Terrain.height_at(global_position.x, global_position.z), global_position.z)
	_build_visual()
	_find_camera_rig()
	_find_hotbar()
	_find_build_manager()
	effects = StatusEffects.new()
	effects.name = "Effects"
	add_child(effects)
	if needs != null:
		needs.died.connect(_on_died)
		needs.changed.connect(refresh_health_bar)
	setup_combat_fx(2.0)
	refresh_stats()
	_refresh_held_weapon()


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


func _find_build_manager() -> void:
	_build_manager = get_tree().get_first_node_in_group("build_manager") as BuildManager


func _physics_process(delta: float) -> void:
	if _camera_rig == null or not is_instance_valid(_camera_rig):
		_find_camera_rig()
	if _hotbar == null or not is_instance_valid(_hotbar):
		_find_hotbar()
	if _build_manager == null or not is_instance_valid(_build_manager):
		_find_build_manager()

	if _interact_cooldown > 0.0:
		_interact_cooldown -= delta
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta
	if _bow_cd > 0.0:
		_bow_cd -= delta
	if effects != null and is_instance_valid(effects):
		effects.tick(delta, needs)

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

	# Бег разгоняется плавно: множитель 1.0 → 1.7 за ~0.35 с.
	var want_sprint: bool = not ui_mode and Input.is_action_pressed("sprint") and input_vector.length_squared() > 0.01
	_sprint_blend = move_toward(_sprint_blend, 1.0 if want_sprint else 0.0, delta * 3.2)
	var speed_mult: float = lerpf(1.0, sprint_multiplier, _sprint_blend)
	# В воде движение медленнее — множитель берём у физики воды.
	speed_mult *= get_environment_speed_multiplier()
	if effects != null and is_instance_valid(effects):
		speed_mult *= effects.get_speed_multiplier()

	var want_up: bool = not ui_mode and Input.is_action_pressed("jump")
	var want_down: bool = not ui_mode and Input.is_action_pressed("dive")
	var in_water: bool = is_in_water()

	# Плавный разгон: направление ввода сглаживается, резкие повороты не дёргают скорость.
	var smooth_t: float = clampf(delta * 14.0, 0.0, 1.0)
	if direction.length_squared() > 0.0001:
		_smoothed_input = _smoothed_input.lerp(direction.normalized(), smooth_t)
		if _smoothed_input.length_squared() < 0.0004:
			_smoothed_input = direction.normalized()
	else:
		_smoothed_input = _smoothed_input.move_toward(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))
	var riding: bool = _mounted_dino != null
	if riding and (not is_instance_valid(_mounted_dino) or not _dino_is_alive(_mounted_dino)):
		_try_mount_or_dismount()
		riding = false
	if riding:
		_mounted_dino.call("move_horizontal", _smoothed_input, delta, 1.0)
		global_position = _mounted_dino.global_position + Vector3(0.0, 1.2, 0.0)
		velocity = Vector3.ZERO
	else:
		move_horizontal(_smoothed_input, delta, speed_mult, false)
		# Вода и бой: толчок от удара (в воде — тоже), гравитация и прыжок.
		if in_water:
			apply_physics_vertical(delta, want_up, want_down)
			_jump_rise_left = 0.0
		else:
			apply_gravity(delta)
			# Прыжок «запоминает» нажатие чуть раньше приземления и прощает сход с края.
			if not ui_mode and Input.is_action_just_pressed("jump"):
				try_jump()
				_jump_rise_left = 0.17
			elif _jump_buffer_left > 0.0 and (is_on_floor() or _coyote_left > 0.0):
				_consume_jump()
				_jump_rise_left = 0.17
			# Переменная высота прыжка: держишь пробел — летишь чуть выше,
			# отпустил на подъёме — подъём мягко обрывается (как в современных играх).
			if _jump_rise_left > 0.0:
				_jump_rise_left = maxf(0.0, _jump_rise_left - delta)
				if want_up and velocity.y > 0.0:
					velocity.y += gravity * 0.12 * delta
			elif not want_up and velocity.y > 2.5 and not is_on_floor():
				# Отпустили пробел на подъёме — прыжок мягко «обрывается».
				velocity.y = move_toward(velocity.y, 2.5, gravity * 2.0 * delta)
		apply_knockback(delta)
		move_and_slide()
		update_movement_feel(delta, in_water)

	if _camera_rig != null and not _camera_rig.first_person:
		var aim_point: Vector3 = _camera_rig.get_aim_point()
		var to_aim: Vector3 = aim_point - global_position
		to_aim.y = 0.0
		if to_aim.length_squared() > 0.04:
			rotate_visual_toward(to_aim, delta)

	if _placing:
		_update_ghost()
	if _build_mode and _build_manager != null and _camera_rig != null:
		if ui_mode:
			_build_manager.suspend_preview()
		else:
			_build_manager.update_preview(_camera_rig.get_aim_point())

	_refresh_held_weapon()

	if ui_mode:
		# Пока открыт интерфейс, держим задержку взаимодействия,
		# чтобы после закрытия меню ПКМ не сработала повторно в тот же миг.
		_interact_cooldown = maxf(_interact_cooldown, interact_interval)
		_bow_cd = 0.0
		if current_target != null:
			current_target = null
			Events.interact_target_changed.emit(null)
		return

	_update_target()

	# ЛКМ — атака: лук стреляет, иначе ближний удар (сначала по существу под прицелом, иначе по ближайшему в зоне).
	if not _placing and not _build_mode and Input.is_action_just_pressed("attack"):
		if ItemDB.get_weapon_class(get_selected_item_id()) == &"bow":
			_shoot_bow()
		elif _attack_cooldown <= 0.0:
			_attack()

	# Универсальное взаимодействие: ПКМ (можно удерживать).
	if not _placing and not _build_mode and current_target != null and Input.is_action_pressed("interact") and _interact_cooldown <= 0.0:
		if _viewmodel_item != &"" and _held_kind() != &"":
			_play_attack_anim()
		current_target.interact(self)
		_interact_cooldown = interact_interval
	if not _placing and not _build_mode and current_target != null and Input.is_action_just_released("interact") and current_target.has_method("interact_release"):
		current_target.interact_release(self)

	_update_footsteps(delta, ui_mode, in_water)

	_pickup_timer -= delta
	if _pickup_timer <= 0.0:
		_pickup_timer = 0.15
		_try_pickup_nearby()

# ---------------------------------------------------------------- Дроп и подбор

## Выбросить предмет из слота инвентаря (хотбар = слоты 0..8): amount < 0 — весь стак.
func drop_item_from_slot(slot_index: int, amount: int = -1) -> bool:
	if inventory == null:
		return false
	var slot: Dictionary = inventory.get_slot(slot_index)
	if slot.is_empty():
		return false
	var item_id: StringName = slot["id"]
	var slot_count: int = int(slot.get("count", 0))
	if slot_count <= 0:
		return false
	var take: int = slot_count if amount < 0 else mini(amount, slot_count)
	if take <= 0:
		return false
	if not inventory.remove_item(item_id, take):
		return false
	var raw_data: Variant = slot.get("data", {})
	var item_data: Dictionary = raw_data if raw_data is Dictionary else {}
	_spawn_dropped_item(item_id, take, item_data)
	return true


func _spawn_dropped_item(item_id: StringName, take: int, item_data: Dictionary) -> void:
	var parent: Node = get_tree().current_scene
	if parent == null:
		parent = get_parent()
	if parent == null:
		return
	var dir: Vector3 = -global_transform.basis.z
	if _camera_rig != null and is_instance_valid(_camera_rig):
		dir = _camera_rig.get_view_direction()
	else:
		dir = -visual.global_transform.basis.z if visual != null else dir
	dir.y = 0.0
	if dir.length_squared() > 0.0001:
		dir = dir.normalized()
	else:
		dir = Vector3.FORWARD
	var x: float = global_position.x + dir.x * 1.4
	var z: float = global_position.z + dir.z * 1.4
	var stack_limit: int = ItemDB.get_max_stack(item_id)
	for node in get_tree().get_nodes_in_group("items"):
		if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		if String(node.get("item_id")) != String(item_id):
			continue
		if node.get("data") != item_data:
			continue
		var n3: Node3D = node as Node3D
		if n3 == null:
			continue
		if Vector3(x, 0.0, z).distance_squared_to(Vector3(n3.global_position.x, 0.0, n3.global_position.z)) > MERGE_RADIUS_SQ:
			continue
		var free_space: int = stack_limit - int(node.get("count"))
		if free_space <= 0:
			continue
		var add: int = mini(take, free_space)
		node.call("add_count", add)
		take -= add
		if take <= 0:
			return
	var y: float = Terrain.height_at(x, z) + 0.25
	var node: Node3D = DROPPED_ITEM_SCRIPT.acquire()
	if node == null:
		node = DROPPED_ITEM_SCENE.instantiate() as Node3D
		if node == null:
			return
		node.call("setup", item_id, take, item_data)
	if node.get_parent() != parent:
		if node.get_parent() != null:
			node.get_parent().remove_child(node)
		parent.add_child(node)
	node.call("reactivate", item_id, take, item_data)
	node.global_position = Vector3(x, y, z)


func get_selected_slot_index() -> int:
	if _hotbar == null or not is_instance_valid(_hotbar):
		_find_hotbar()
	if _hotbar == null or inventory == null:
		return 0
	return _hotbar.get_selected_index()


func _drop_slot_index() -> int:
	var panel: Node = get_tree().get_first_node_in_group("inventory_panel")
	if panel != null and panel is CanvasLayer and (panel as CanvasLayer).visible and panel.has_method("get_hovered_slot"):
		var slot: int = int(panel.call("get_hovered_slot"))
		if slot >= 0:
			return slot
	return get_selected_slot_index()


func _try_pickup_nearby() -> void:
	if inventory == null:
		return
	for node in get_tree().get_nodes_in_group("items"):
		if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		var n3: Node3D = node as Node3D
		if n3 == null:
			continue
		var radius: Variant = node.get("pickup_radius")
		var r: float = float(radius) if radius != null else 2.2
		if n3.global_position.distance_squared_to(global_position) > r * r:
			continue
		node.call("try_pickup", self)


func _drop_key_pressed(event: InputEvent) -> bool:
	if not (event is InputEventKey):
		return false
	var key: InputEventKey = event as InputEventKey
	if not key.pressed or key.echo:
		return false
	var code: int = key.physical_keycode
	if code == 0:
		code = key.keycode
	return code == KEY_Q


# ---------------------------------------------------------------- Шаги

## Шаг звучит через равные промежутки, пока персонаж идёт по земле.
## По траве — footstep_grass_N, по блокам и постройкам — footstep_wood_N.
func _update_footsteps(delta: float, ui_mode: bool, in_water: bool) -> void:
	if ui_mode or in_water or not is_on_floor():
		_footstep_left = 0.0
		return
	var speed: float = Vector2(velocity.x, velocity.z).length()
	if speed < 0.8:
		_footstep_left = 0.0
		return
	if _footstep_left > 0.0:
		_footstep_left -= delta
		return
	_footstep_left = clampf(1.15 - speed * 0.1, 0.32, 0.75)
	Audio.play(_footstep_key(), -14.0, 0.09)


## Ключ шага по поверхности под ногами: на постройках — дерево, иначе трава.
func _footstep_key() -> StringName:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space != null:
		var from: Vector3 = global_position + Vector3.UP * 0.4
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 1.1)
		query.exclude = [get_rid()]
		var hit: Dictionary = space.intersect_ray(query)
		if not hit.is_empty():
			var collider: Variant = hit.get("collider")
			if collider is PlaceableBlock:
				return &"footstep_wood"
	return &"footstep_grass"


# ---------------------------------------------------------------- Бой

## Урон выбранного в хотбаре оружия; без оружия — кулак (attack_damage).
## Сила прибавляет 0.4 урона за очко (экипировка и оружие в руке).
func get_attack_damage() -> float:
	var base: float = attack_damage
	var selected: StringName = get_selected_item_id()
	if selected != &"" and ItemDB.is_weapon(selected):
		var d: float = ItemDB.get_weapon_damage(selected)
		if d > 0.0:
			base = d
	return base + get_total_stat("strength") * 0.4


func _attack() -> void:
	var target: Node3D = _find_attack_target()
	if target == null:
		return
	_attack_cooldown = attack_interval
	# Взгляд от первого лица: взмах оружием в руке. Модель для других тоже машет рукой.
	_play_attack_anim()
	play_attack_anim()
	if target.is_in_group("npc") and not bool(target.call("is_hostile_now")):
		Events.notice.emit("Зачем бить своих? Отношение упало.")

	var damage: float = get_attack_damage()
	damage *= 1.0 + float(get_modifier_total("kill_xp_bonus"))
	# Критический удар: шанс от ловкости и вещей.
	var crit: bool = randf() < get_crit_chance()
	if crit:
		damage *= 1.8

	if target.has_method("take_damage"):
		var was_alive: bool = true
		if target.has_method("is_alive"):
			was_alive = bool(target.is_alive())
		target.take_damage(damage, self)
		Audio.play(&"hit_flesh", -4.0, 0.1)
		if crit:
			Events.notice.emit("Критический удар!")
		# Оружие тупится: тратится 1 единица прочности.
		var selected: StringName = get_selected_item_id()
		var sel_class: StringName = ItemDB.get_tool_class(selected) if selected != &"" else &""
		if sel_class != &"" and inventory != null:
			inventory.use_tool(sel_class, 1, 1)
		if target.has_method("is_alive") and not bool(target.is_alive()):
			if was_alive:
				add_xp(&"combat", 6.0)
		else:
			add_xp(&"combat", 1.0)
	else:
		Events.action_failed.emit("Этого нельзя ударить")


func _shoot_bow() -> void:
	if _bow_cd > 0.0 or inventory == null:
		return
	var selected: StringName = get_selected_item_id()
	if selected == &"" or ItemDB.get_weapon_class(selected) != &"bow":
		return
	if inventory.get_count(&"arrow") < 1:
		Events.action_failed.emit("Нет стрел")
		return
	_bow_cd = bow_interval
	inventory.remove_item(&"arrow", 1)
	inventory.use_tool(&"bow", 1, 1)
	var damage: float = ItemDB.get_weapon_damage(selected) + get_total_stat("strength") * 0.4
	damage *= 1.0 + float(get_modifier_total("kill_xp_bonus"))
	if randf() < get_crit_chance():
		damage *= 1.8
	var dir: Vector3 = Vector3.ZERO
	var start: Vector3 = Vector3.ZERO
	if _camera_rig != null and is_instance_valid(_camera_rig):
		dir = _camera_rig.get_view_direction()
		start = _camera_rig.get_eye_position() + dir * 0.6
	if dir.length_squared() < 0.0001:
		dir = -global_transform.basis.z
		start = global_position + Vector3.UP * 1.5 + dir * 0.6
	dir = dir.normalized()
	var parent: Node = get_tree().current_scene
	if parent == null:
		parent = get_parent()
	if parent == null:
		return
	var arrow: Node3D = ARROW_SCRIPT.acquire()
	if arrow == null:
		arrow = ARROW_SCRIPT.new()
		if arrow == null:
			return
	else:
		var old_parent: Node = arrow.get_parent()
		if old_parent != null and old_parent != parent:
			old_parent.remove_child(arrow)
	if arrow.get_parent() != parent:
		parent.add_child(arrow)
	arrow.call("reactivate", self, dir, damage, bow_speed, bow_lifetime)
	arrow.global_position = start
	_play_attack_anim()
	Audio.play(&"bow_shot", -6.0, 0.08)


# ---------------------------------------------------------------- Оружие в руке (вид от первого лица)

## Показывает в руке выбранный в хотбаре инструмент или оружие.
func _refresh_held_weapon() -> void:
	if _camera_rig == null or not is_instance_valid(_camera_rig):
		return
	var cam: Camera3D = _camera_rig.camera
	if cam == null or not is_instance_valid(cam):
		return
	if cam != _viewmodel_camera:
		if _viewmodel != null and is_instance_valid(_viewmodel):
			_viewmodel.queue_free()
		_viewmodel = null
		_viewmodel_item = &""
		_viewmodel_camera = cam
		_build_viewmodel()

	var selected: StringName = get_selected_item_id()
	var want: StringName = &""
	if selected != &"" and ItemDB.is_tool(selected) and ItemDB.get_weapon_class(selected) != &"":
		want = selected
	if want == _viewmodel_item:
		return
	_viewmodel_item = want
	_fill_viewmodel(want)


func _build_viewmodel() -> void:
	if _viewmodel_camera == null:
		return
	_viewmodel = Node3D.new()
	_viewmodel.name = "ViewModel"
	_viewmodel_camera.add_child(_viewmodel)
	_viewmodel.position = Vector3(0.36, -0.34, -0.62)
	_viewmodel.rotation_degrees = Vector3(8.0, -18.0, -10.0)
	_viewmodel_item = &""
	_fill_viewmodel(&"")


func _fill_viewmodel(item_id: StringName) -> void:
	if _viewmodel == null or not is_instance_valid(_viewmodel):
		return
	for child in _viewmodel.get_children():
		_viewmodel.remove_child(child)
		child.queue_free()
	if item_id == &"":
		return
	# Кулак-кубик не рисуем: в руке только оружие (модель или примитив).
	# for_player = true: грубый топор берёт свою модель (у NPC остаётся примитив).
	WeaponVisual.build(item_id, _viewmodel, 0.9, true)


## Взмах оружием в руке при ударе.
func _play_attack_anim() -> void:
	var root: Node3D = _viewmodel_root()
	if root == null:
		return
	ViewmodelAnim.swing(root, _held_kind())


## Анимация модели в руке по запросу (удочка: заброс, подсечка, подмотка).
func play_view_anim(kind: StringName) -> void:
	var root: Node3D = _viewmodel_root()
	if root == null:
		return
	match kind:
		&"rod_cast":
			ViewmodelAnim.cast_rod(root)
		&"rod_hook":
			ViewmodelAnim.hook(root)
		&"rod_reel":
			ViewmodelAnim.reel(root)
		&"rod_stop":
			ViewmodelAnim.stop(root)
		_:
			ViewmodelAnim.swing(root, kind)


func _viewmodel_root() -> Node3D:
	if _viewmodel == null or not is_instance_valid(_viewmodel):
		return null
	for child in _viewmodel.get_children():
		if child is Node3D:
			return child as Node3D
	return null


func _held_kind() -> StringName:
	if _viewmodel_item == &"":
		return &""
	return ItemDB.get_weapon_class(_viewmodel_item)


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
	if not _build_mode and not _placing and _drop_key_pressed(event):
		var drop_key: InputEventKey = event as InputEventKey
		drop_item_from_slot(_drop_slot_index(), -1 if drop_key.ctrl_pressed else 1)
		get_viewport().set_input_as_handled()
		return
	if not _build_mode and event.is_action_pressed("eat"):
		_eat_food()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("build"):
		if _placing:
			_toggle_placing()
		elif _build_mode:
			_exit_build_mode()
		elif _build_manager != null:
			_enter_build_mode()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"repair") and not _build_mode and not _placing:
		_try_repair_target()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"mount") and not _build_mode and not _placing:
		_try_mount_or_dismount()
		get_viewport().set_input_as_handled()
		return
	if _build_mode:
		if event.is_action_pressed("ui_cancel"):
			_exit_build_mode()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventKey:
			var build_key: InputEventKey = event as InputEventKey
			if build_key.pressed and not build_key.echo:
				var build_code: int = build_key.physical_keycode
				if build_code == 0:
					build_code = build_key.keycode
				if build_code == KEY_X and _build_manager != null and _camera_rig != null:
					var dem_aim: Vector3 = _camera_rig.get_aim_point()
					if dem_aim.is_finite():
						var dem_cell: Vector2i = BuildGrid.cell_of(dem_aim.x, dem_aim.z)
						if _build_manager.remove_edge_near(dem_aim):
							_build_manager.update_preview(dem_aim)
						elif _build_manager.remove_piece(dem_cell):
							_build_manager.update_preview(dem_aim)
						elif _build_manager.remove_dynamic_near(dem_aim):
							_build_manager.update_preview(dem_aim)
						get_viewport().set_input_as_handled()
						return
				if build_code >= KEY_1 and build_code <= KEY_9 and _build_manager != null:
					var pick_id: StringName = _build_id_by_hotkey(build_code - KEY_0)
					if pick_id != &"" and _build_manager.enter_build_mode(pick_id):
						get_viewport().set_input_as_handled()
						return
		if event is InputEventMouseButton:
			var build_mb: InputEventMouseButton = event as InputEventMouseButton
			if build_mb.pressed and build_mb.button_index == MOUSE_BUTTON_LEFT:
				if _build_manager != null:
					_build_manager.rotate_preview()
				get_viewport().set_input_as_handled()
				return
			if build_mb.pressed and build_mb.button_index == MOUSE_BUTTON_RIGHT:
				if _build_manager != null and _build_manager.try_place():
					_build_manager.update_preview(_camera_rig.get_aim_point() if _camera_rig != null else global_position)
				get_viewport().set_input_as_handled()
				return
			if build_mb.pressed and build_mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_cycle_build_piece(1)
				get_viewport().set_input_as_handled()
				return
			if build_mb.pressed and build_mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_cycle_build_piece(-1)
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


func _try_repair_target() -> void:
	if _build_mode or _placing:
		return
	if _camera_rig != null and _camera_rig.is_ui_mode():
		return
	var t: Node = current_target
	if t == null or not is_instance_valid(t):
		return
	if t.has_method("repair"):
		t.call("repair", self)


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


# ---------------------------------------------------------------- Строительство (сетка)

func _enter_build_mode() -> void:
	if _placing:
		_cancel_placing()
	if _build_manager == null:
		_find_build_manager()
	_build_mode = _build_manager != null and _build_manager.enter_build_mode(&"foundation")


func _exit_build_mode() -> void:
	_build_mode = false
	if _build_manager != null:
		_build_manager.exit_build_mode()


func is_build_mode() -> bool:
	return _build_mode


func _cycle_build_piece(step: int) -> void:
	if _build_manager == null:
		return
	var ids: Array = BuildData.get_ids()
	if ids.is_empty():
		return
	var current: StringName = _build_manager.active_id()
	var index: int = ids.find(current)
	if index < 0:
		index = 0
	var next_index: int = posmod(index + step, ids.size())
	_build_manager.enter_build_mode(ids[next_index])


func _build_id_by_hotkey(number: int) -> StringName:
	if number <= 0:
		return &""
	for id in BuildData.get_ids():
		var element: Dictionary = BuildData.get_element(id)
		if int(element.get("hotkey", 0)) == number:
			return id
	return &""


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


const EQUIP_SLOTS: Array[String] = ["head", "shoulder", "back", "chest", "hands", "legs", "feet", "neck", "finger1", "finger2", "trinket", "offhand"]
const SLOT_TITLES: Dictionary = {
	"head": "Голова", "shoulder": "Плечи", "back": "Спина", "chest": "Грудь",
	"hands": "Кисти", "legs": "Ноги", "feet": "Ступни", "neck": "Шея",
	"finger1": "Кольцо", "finger2": "Кольцо", "trinket": "Амулет", "offhand": "Левая рука",
}

## Броня на игроке (совместимость со старой системой): id предмета или пустая строка.
var equipped_armor: StringName = &""
## Экипировка по ячейкам: "head" → &"iron_helmet", "finger1" → &"bone_ring"…
var equipment: Dictionary = {}
var _base_max_health: float = 0.0


func get_equipped(slot: String) -> StringName:
	return StringName(String(equipment.get(slot, "")))


## Все надетые вещи (включая оружие в выбранном слоте хотбара).
func get_equipped_items() -> Array[StringName]:
	var result: Array[StringName] = []
	for slot in EQUIP_SLOTS:
		var id: StringName = get_equipped(slot)
		if id != &"":
			result.append(id)
	return result


func _slot_for_item(item_id: StringName) -> String:
	var kind: String = ItemDB.get_equip_slot(item_id)
	if kind == "finger":
		if get_equipped("finger1") == &"":
			return "finger1"
		if get_equipped("finger2") == &"":
			return "finger2"
		return "finger1"
	return kind


## Строки для вкладки «Герой»: ячейка, название ячейки и что надето (пусто — ничего).
func get_hero_rows() -> Array:
	var rows: Array = []
	for slot in EQUIP_SLOTS:
		rows.append({
			"slot": slot,
			"title": String(SLOT_TITLES.get(slot, slot)),
			"item": String(get_equipped(slot)),
		})
	var held: StringName = get_selected_item_id()
	if held != &"" and ItemDB.is_tool(held):
		rows.append({"slot": "", "title": "В руке", "item": String(held)})
	return rows


## Надеть предмет из инвентаря (клик по вещи в инвентаре или по ячейке героя).
func equip_item(item_id: StringName) -> bool:
	if inventory == null or not ItemDB.is_equipment(item_id):
		return false
	if inventory.get_count(item_id) <= 0:
		return false
	var slot: String = _slot_for_item(item_id)
	var old: StringName = get_equipped(slot)
	if not inventory.remove_item(item_id, 1):
		return false
	equipment[slot] = item_id
	if old != &"" and old != item_id:
		inventory.add_item(old, 1)
		if equipped_armor == old and old != item_id:
			equipped_armor = &""
	if String(ItemDB.get_item(item_id).get("type", "")) == "armor":
		equipped_armor = item_id
	refresh_stats()
	Events.inventory_changed.emit()
	Events.notice.emit("Надето: %s (%s)" % [ItemDB.get_item_name(item_id), String(SLOT_TITLES.get(slot, slot))])
	return true


## Снять вещь из ячейки в инвентарь.
func unequip_slot(slot: String) -> bool:
	if inventory == null:
		return false
	var id: StringName = get_equipped(slot)
	if id == &"":
		return false
	if not inventory.add_item(id, 1):
		Events.action_failed.emit("Инвентарь полон")
		return false
	equipment.erase(slot)
	if equipped_armor == id:
		equipped_armor = &""
	refresh_stats()
	Events.inventory_changed.emit()
	Events.notice.emit("Снято: %s" % ItemDB.get_item_name(id))
	return true


## Суммарная характеристика со всей экипировки и оружия в руке.
func get_total_stat(key: String) -> float:
	var total: float = 0.0
	for id in get_equipped_items():
		total += float(ItemDB.get_stats(id).get(key, 0.0))
	var held: StringName = get_selected_item_id()
	if held != &"" and ItemDB.is_tool(held):
		total += float(ItemDB.get_stats(held).get(key, 0.0))
	return total


## Итоговые характеристики для окна героя: [{"key","name","value","text"}].
func get_stat_lines() -> Array:
	var keys: Array[String] = ["armor", "stamina", "strength", "agility", "intellect", "spirit", "crit", "regen"]
	var lines: Array = []
	for key in keys:
		var value: float = get_total_stat(key)
		if key == "armor":
			value = get_total_armor() + get_flat_armor_percent() * 100.0
		if key == "crit":
			value += get_total_stat("agility") * 0.003
		if absf(value) < 0.0001:
			continue
		lines.append({"key": key, "name": ItemDB.stat_display_name(key), "value": value, "text": ItemDB.format_stat(key, value)})
	return lines


func get_total_armor() -> float:
	return get_total_stat("armor")


## Старая доля "armor" надетой брони (шкуры/броня со старой системой) + очки брони.
func get_flat_armor_percent() -> float:
	if equipped_armor == &"":
		return 0.0
	var still_have: bool = (inventory != null and inventory.get_count(equipped_armor) > 0)
	if not still_have:
		for slot in equipment.keys():
			if StringName(String(equipment[slot])) == equipped_armor:
				still_have = true
				break
	if not still_have:
		equipped_armor = &""
		return 0.0
	return clampf(float(ItemDB.get_item(equipped_armor).get("armor", 0.0)), 0.0, 0.5)


## Снижение урона от экипировки (0.0 … 0.6): старая доля + очки брони (0.6% за очко).
func get_armor_reduction() -> float:
	var from_stats: float = get_total_armor() * 0.006
	return clampf(get_flat_armor_percent() + from_stats, 0.0, 0.6)


## Шанс критического удара: ловкость (0.3% за очко) + поле crit у вещей.
func get_crit_chance() -> float:
	return clampf(get_total_stat("crit") + get_total_stat("agility") * 0.003, 0.0, 0.6)


## Урон для игрока: уменьшается на процент брони.
func take_hit(amount: float) -> float:
	if needs == null:
		return amount
	var final_amount: float = amount * (1.0 - get_armor_reduction())
	needs.damage(final_amount)
	return final_amount


## Пересчитать максимум здоровья и реген по экипировке.
func refresh_stats() -> void:
	if needs == null:
		return
	if _base_max_health <= 0.0:
		_base_max_health = needs.max_health
	var new_max: float = _base_max_health + get_total_stat("stamina") * 2.0
	needs.max_health = maxf(1.0, new_max)
	needs.health = minf(needs.health, needs.max_health)
	refresh_health_bar()


func use_inventory_slot(index: int) -> void:
	if inventory == null:
		return
	var slot: Dictionary = inventory.get_slot(index)
	if slot.is_empty():
		return
	var item_id: StringName = slot["id"]

	# Экипировка (шлем, броня, кольца, плащи…): клик — надеть в свою ячейку.
	if ItemDB.is_equipment(item_id):
		equip_item(item_id)
		return

	# Старая броня без ячейки: клик — надеть/снять.
	if ItemDB.get_item(item_id).get("type", "") == "armor":
		if equipped_armor == item_id:
			equipped_armor = &""
			Events.notice.emit("Броня снята: %s" % ItemDB.get_item_name(item_id))
		else:
			equipped_armor = item_id
			Events.notice.emit("Броня надета: %s (урон −%d%%)" % [
				ItemDB.get_item_name(item_id), int(round(get_armor_reduction() * 100.0))
			])
		refresh_stats()
		Events.inventory_changed.emit()
		return

	if ItemDB.is_food(item_id):
		if _try_tame_with_meat(item_id):
			return
		eat_item(item_id)
		return

	if _is_placeable_any(item_id):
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
	# Лечебные зелья и бальзамы: «использовать» — не еда, а лекарство.
	var use_effect: String = String(ItemDB.get_item(item_id).get("use_effect", ""))
	if use_effect == "heal":
		if not inventory.has_item(item_id, 1):
			return false
		if not inventory.remove_item(item_id, 1):
			return false
		var heal_amount: float = float(ItemDB.get_item(item_id).get("heal", 30.0))
		needs.heal(heal_amount)
		Events.notice.emit("Вы использовали: %s (+%d здоровья)" % [ItemDB.get_item_name(item_id), int(heal_amount)])
		_apply_item_effect(item_id)
		return true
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
	Audio.play(&"eat", -4.0, 0.08)
	add_xp(&"survival", 1.0)
	Events.notice.emit("Съедено: %s" % ItemDB.get_item_name(item_id))
	_apply_item_effect(item_id)
	return true


func _apply_item_effect(item_id: StringName) -> void:
	if effects == null or not is_instance_valid(effects):
		return
	if effects.apply(item_id):
		Events.notice.emit("Эффект: %s" % ItemDB.get_item_name(item_id))


func _eat_food() -> void:
	if inventory == null or needs == null:
		return
	var selected: StringName = get_selected_item_id()
	if selected != &"" and (ItemDB.is_food(selected) or String(ItemDB.get_item(selected).get("use_effect", "")) != ""):
		if _try_tame_with_meat(selected):
			return
		if eat_item(selected):
			return
	for slot in inventory.get_slots():
		var id: StringName = slot["id"]
		if ItemDB.is_food(id) or String(ItemDB.get_item(id).get("use_effect", "")) != "":
			if _try_tame_with_meat(id):
				return
			if eat_item(id):
				return
	Events.action_failed.emit("Нет еды в инвентаре")


func _nearest_dinosaur(max_dist: float = 3.5) -> Node3D:
	if get_tree() == null:
		return null
	var best: Node3D = null
	var best_dist: float = max_dist
	for node in get_tree().get_nodes_in_group("dinosaur"):
		if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		if not (node is Node3D):
			continue
		var dino: Node3D = node as Node3D
		if dino.has_method("is_alive") and not bool(dino.call("is_alive")):
			continue
		if bool(dino.get("tamed")):
			continue
		var dx: float = dino.global_position.x - global_position.x
		var dz: float = dino.global_position.z - global_position.z
		var dist: float = sqrt(dx * dx + dz * dz)
		if dist <= best_dist:
			best_dist = dist
			best = dino
	return best


func _set_camera_first_person(enabled: bool) -> void:
	if _camera_rig == null or not is_instance_valid(_camera_rig):
		return
	_camera_rig.first_person = enabled
	if _camera_rig.has_method("_apply_layout"):
		_camera_rig.call("_apply_layout")


func _dino_is_alive(dino: Node3D) -> bool:
	if dino == null or not is_instance_valid(dino) or dino.is_queued_for_deletion():
		return false
	if dino.has_method("is_alive") and not bool(dino.call("is_alive")):
		return false
	var hp: Variant = dino.get("health")
	if hp != null and float(hp) <= 0.0:
		return false
	return true


func _nearest_tamed_dinosaur(max_dist: float = 3.5) -> Node3D:
	if get_tree() == null:
		return null
	var best: Node3D = null
	var best_dist: float = max_dist
	for node in get_tree().get_nodes_in_group("dinosaur"):
		if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		if not (node is Node3D):
			continue
		var dino: Node3D = node as Node3D
		if not bool(dino.get("tamed")):
			continue
		if not _dino_is_alive(dino):
			continue
		if String(dino.get("_profile")) == "flyer":
			continue
		if absf(dino.global_position.y - global_position.y) > 2.5:
			continue
		var dx: float = dino.global_position.x - global_position.x
		var dz: float = dino.global_position.z - global_position.z
		var dist: float = sqrt(dx * dx + dz * dz)
		if dist <= best_dist:
			best_dist = dist
			best = dino
	return best


func _try_mount_or_dismount() -> void:
	if _mounted_dino != null:
		var dino: Node3D = _mounted_dino
		_mounted_dino = null
		if is_instance_valid(dino):
			dino.set("ridden", false)
			global_position = dino.global_position + Vector3(1.5, 0.1, 0.0)
		velocity = Vector3.ZERO
		_set_camera_first_person(_prev_first_person)
		Events.notice.emit("Спешились")
		return
	var target: Node3D = _nearest_tamed_dinosaur()
	if target == null:
		Events.action_failed.emit("Нет прирученного динозавра рядом")
		return
	if _camera_rig != null and is_instance_valid(_camera_rig):
		_prev_first_person = _camera_rig.first_person
	_mounted_dino = target
	target.set("ridden", true)
	_set_camera_first_person(false)
	Events.notice.emit("Верхом")


func _try_tame_with_meat(item_id: StringName) -> bool:
	if item_id != &"meat" and item_id != &"cooked_meat":
		return false
	if inventory == null:
		return false
	var dino: Node3D = _nearest_dinosaur()
	if dino == null:
		return false
	if not inventory.has_item(item_id, 1):
		return false
	if not inventory.remove_item(item_id, 1):
		return false
	var ok: bool = false
	if dino.has_method("tame_with_meat"):
		ok = bool(dino.call("tame_with_meat", self))
	var title: String = String(dino.get("display_name"))
	if title == "":
		title = String(dino.name)
	if ok:
		Events.notice.emit("%s приручен" % title)
		add_xp(&"taming", 10.0)
	else:
		Events.action_failed.emit("%s злится — мясо не помогло" % title)
	return true


# ---------------------------------------------------------------- Установка объектов

## Что из инвентаря можно поставить клавишей B: обычные постройки и «Проект дома»
## (house_plot — его ставит не игрок, а деревня рядом с собой: village.gd::build_house_at).
func _is_placeable_any(item_id: StringName) -> bool:
	return ItemDB.is_placeable(item_id) or item_id == &"house_plot"


func _find_placeable_item() -> StringName:
	var selected: StringName = get_selected_item_id()
	if selected != &"" and _is_placeable_any(selected):
		return selected
	if inventory == null:
		return &""
	for slot in inventory.get_slots():
		var id: StringName = slot["id"]
		if _is_placeable_any(id):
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
	_ghost.global_position = Vector3(point.x, Terrain.height_at(point.x, point.z) + 0.06, point.z)
	_place_valid = Vector2(
		point.x - global_position.x,
		point.z - global_position.z
	).length() <= placement_range
	# Дом по проекту ставит деревня, поэтому зелёный призрак — если она разрешает место.
	if _place_valid and _find_placeable_item() == &"house_plot":
		var village: Node = get_tree().get_first_node_in_group("village")
		if not _huts_available() or village == null or not is_instance_valid(village) or not village.has_method("can_build_house_at"):
			_place_valid = false
		elif not bool(village.call("can_build_house_at", Vector3(point.x, Terrain.height_at(point.x, point.z), point.z))):
			_place_valid = false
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
	# Дом по проекту (house_plot) — не вещь в поле: его ставит деревня рядом с собой.
	if item_id == &"house_plot":
		_place_house_project()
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
	node.global_position = Vector3(_ghost.global_position.x, Terrain.height_at(_ghost.global_position.x, _ghost.global_position.z), _ghost.global_position.z)
	# Метка для SaveManager: объект поставлен игроком, его надо сохранять отдельно.
	node.set_meta("origin_dynamic", true)
	node.set_meta("origin_scene_path", scene_path)
	node.set_meta("origin_item_id", String(item_id))
	Events.building_placed.emit(node)
	Events.notice.emit("Установлено: %s" % ItemDB.get_item_name(item_id))
	# Постройки и блоки учат строить: навык «Строительство» растёт с каждой установкой.
	add_xp(&"building", 2.0 + (1.0 if node is PlaceableBlock else 0.0))
	if _find_placeable_item() == &"":
		_cancel_placing()


## Поставить дом по проекту (house_plot): только рядом с деревней (village.gd::build_house_at).
## Дом даёт новые спальные места, и в нём может поселиться новый житель.
## Сейчас домики временно убраны (village.huts_enabled = false, рецепт скрыт).
func _place_house_project() -> void:
	if not _huts_available():
		Events.action_failed.emit("Дома пока недоступны")
		_cancel_placing()
		return
	var village: Node = get_tree().get_first_node_in_group("village")
	if village == null or not is_instance_valid(village) or not village.has_method("build_house_at"):
		Events.action_failed.emit("Дом можно поставить только в деревне")
		return
	var pos: Vector3 = Vector3(_ghost.global_position.x, Terrain.height_at(_ghost.global_position.x, _ghost.global_position.z), _ghost.global_position.z)
	if village.has_method("can_build_house_at") and not bool(village.call("can_build_house_at", pos)):
		Events.action_failed.emit("Здесь дом не поставить: нужно место в деревне, подальше от других построек")
		return
	if not bool(village.call("build_house_at", pos)):
		Events.action_failed.emit("Не удалось поставить дом")
		return
	if inventory != null and inventory.has_item(&"house_plot", 1):
		inventory.remove_item(&"house_plot", 1)
	add_xp(&"building", 6.0)
	if _find_placeable_item() == &"":
		_cancel_placing()


## Доступны ли домики (village.huts_enabled; пока временно выключены).
func _huts_available() -> bool:
	var village: Node = get_tree().get_first_node_in_group("village")
	if village == null or not is_instance_valid(village):
		return false
	return village.get("huts_enabled") == true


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
	_exit_build_mode()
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
	data["equipment"] = equipment.duplicate(true)
	data["equipped_armor"] = String(equipped_armor)
	data["builds"] = _build_manager.get_save_data() if _build_manager != null and is_instance_valid(_build_manager) else []
	return data


func load_save_data(data: Dictionary) -> void:
	super.load_save_data(data)
	if data.has("spawn"):
		var s: Array = data["spawn"]
		if s.size() >= 3:
			_spawn_position = Vector3(float(s[0]), float(s[1]), float(s[2]))
	if global_position.y < Terrain.height_at(global_position.x, global_position.z) - 0.5:
		global_position = Vector3(global_position.x, Terrain.height_at(global_position.x, global_position.z), global_position.z)
	if _spawn_position.y < Terrain.height_at(_spawn_position.x, _spawn_position.z) - 0.5:
		_spawn_position = Vector3(_spawn_position.x, Terrain.height_at(_spawn_position.x, _spawn_position.z), _spawn_position.z)
	equipment.clear()
	var saved_equip: Variant = data.get("equipment", {})
	if typeof(saved_equip) == TYPE_DICTIONARY:
		for key in (saved_equip as Dictionary).keys():
			var slot: String = String(key)
			var id_str: String = String((saved_equip as Dictionary)[key])
			if id_str != "" and EQUIP_SLOTS.has(slot):
				equipment[slot] = StringName(id_str)
	equipped_armor = StringName(String(data.get("equipped_armor", "")))
	refresh_stats()
	_cancel_placing()
	_exit_build_mode()
	if _build_manager == null or not is_instance_valid(_build_manager):
		_find_build_manager()
	if _build_manager != null:
		var builds: Variant = data.get("builds", [])
		if builds is Array:
			_build_manager.restore(builds)
	_interact_cooldown = 0.0
	velocity = Vector3.ZERO
