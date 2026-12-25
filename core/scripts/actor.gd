class_name Actor
extends CharacterBody3D
## Общий предок всех существ: игрока, жителей, животных.

@export var move_speed: float = 6.0
@export var acceleration: float = 30.0
@export var turn_speed: float = 12.0
@export var gravity: float = 20.0
@export var sprint_multiplier: float = 1.7

@export_group("Прыжок")
@export var jump_velocity: float = 6.5

@export_group("Вода")
## В воде человек медленнее и легче: тонет мягко и всплывает по кнопке прыжка.
@export var swim_speed_multiplier: float = 0.55
@export var swim_up_velocity: float = 3.4
@export var sink_speed: float = 1.4
## Глубина, на которой персонаж держится на поверхности.
@export var float_depth: float = 1.2

@export_group("Внешность")
@export var body_color: Color = Color("#4C8FD6")
@export var skin_color: Color = Color("#E8C39A")
@export var build_custom_visual: bool = true

@onready var visual: Node3D = get_node_or_null("Visual") as Node3D
@onready var inventory: InventoryComponent = get_node_or_null("InventoryComponent") as InventoryComponent
@onready var skills: SkillComponent = get_node_or_null("SkillComponent") as SkillComponent
@onready var needs: NeedsComponent = get_node_or_null("NeedsComponent") as NeedsComponent

var facing_direction: Vector3 = Vector3.FORWARD

# --- Боевые эффекты (общие для игрока, жителей и зверей) ---
var _health_bar: HealthBar3D = null
var _arm_pivot: Node3D = null
var _model_root: Node3D = null
var _flash_materials: Array = []
var _flash_gen: int = 0
var _knockback: Vector3 = Vector3.ZERO


func _enter_tree() -> void:
	add_to_group("saveable")


# ---------------------------------------------------------------- Боевые эффекты

## Создаёт полоску здоровья над головой и находит правую руку (для анимации удара).
## Вызывать после того, как модель (Visual) уже построена.
func setup_combat_fx(bar_height: float = 1.95) -> void:
	if _health_bar != null and is_instance_valid(_health_bar):
		_health_bar.queue_free()
	_health_bar = HealthBar3D.new()
	_health_bar.name = "HealthBar"
	_health_bar.position = Vector3(0.0, bar_height, 0.0)
	add_child(_health_bar)
	_arm_pivot = HumanoidVisual.find_arm_pivot(visual)
	_model_root = null
	if visual != null:
		_model_root = visual.find_child("Model", true, false) as Node3D
	refresh_health_bar()


## Текущее здоровье для полоски (у жителей и игрока оно в NeedsComponent).
func get_health_current() -> float:
	if needs != null:
		return needs.health
	return 0.0


func get_health_max() -> float:
	if needs != null:
		return needs.max_health
	return 0.0


## Перерисовать полоску здоровья над головой.
func refresh_health_bar() -> void:
	if _health_bar == null or not is_instance_valid(_health_bar):
		return
	_health_bar.set_value(get_health_current(), get_health_max())


## Короткая вспышка красным по всей модели, когда существо получило урон.
func flash_damage() -> void:
	_restore_flash_now()
	if visual == null or not is_inside_tree():
		return
	# Модель кавмена (шейдер): вспышка через параметр шейдера.
	var cav: Node = visual.find_child("Model", true, false)
	if cav != null and cav.has_method("play_flash"):
		cav.call("play_flash")
		return
	var seen: Dictionary = {}
	for n in visual.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi == null or not (mi.material_override is StandardMaterial3D):
			continue
		var mat: StandardMaterial3D = mi.material_override as StandardMaterial3D
		if mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or mat.emission_enabled:
			continue
		if mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			continue
		if seen.has(mat.get_instance_id()):
			continue
		seen[mat.get_instance_id()] = true
		_flash_materials.append({"mat": mat, "color": mat.albedo_color})
		mat.albedo_color = mat.albedo_color.lerp(Color(1.0, 0.22, 0.18), 0.55)
	if _flash_materials.is_empty():
		return
	_flash_gen += 1
	var gen: int = _flash_gen
	var tw: Tween = create_tween()
	tw.tween_callback(_restore_flash.bind(gen)).set_delay(0.16)


func _restore_flash(gen: int) -> void:
	if gen == _flash_gen:
		_restore_flash_now()


func _restore_flash_now() -> void:
	for entry in _flash_materials:
		var mat: StandardMaterial3D = entry.get("mat", null)
		var base_color: Color = entry.get("color", Color.WHITE)
		if mat != null and is_instance_valid(mat):
			mat.albedo_color = base_color
	_flash_materials.clear()


## Оттолкнуть от точки origin (например, от ударившего). strength — сила толчка.
func push_from(origin: Vector3, strength: float) -> void:
	if strength <= 0.0 or not is_inside_tree():
		return
	var dir: Vector3 = global_position - origin
	dir.y = 0.0
	if dir.length_squared() < 0.0001:
		dir = Vector3.RIGHT
	_knockback += dir.normalized() * strength


## Добавить толчок в скорость перед move_and_slide (вызывать каждый физический кадр).
func apply_knockback(delta: float) -> void:
	if _knockback.length_squared() <= 0.0025:
		_knockback = Vector3.ZERO
		return
	velocity.x += _knockback.x
	velocity.z += _knockback.z
	_knockback = _knockback.move_toward(Vector3.ZERO, 26.0 * delta)


## Анимация удара: человек замахивается правой рукой, зверь делает выпад вперёд.
func play_attack_anim() -> void:
	if not is_inside_tree():
		return
	if _arm_pivot != null and is_instance_valid(_arm_pivot):
		var tw: Tween = create_tween()
		tw.tween_property(_arm_pivot, "rotation:x", -2.1, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(_arm_pivot, "rotation:x", 0.25, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(_arm_pivot, "rotation:x", 0.0, 0.16)
		return
	if _model_root != null and is_instance_valid(_model_root):
		# Модель кавмена умеет сама махать дубиной (шейдер).
		if _model_root.has_method("play_attack"):
			_model_root.call("play_attack")
			return
		var base_z: float = _model_root.position.z
		var tw2: Tween = create_tween()
		tw2.tween_property(_model_root, "position:z", base_z + 0.28, 0.08)
		tw2.tween_property(_model_root, "position:z", base_z, 0.15)


func apply_gravity(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= gravity * delta


## --- Вода ---

## Ближайшая вода под точкой. null, если сухо.
func get_water_at(point: Vector3) -> Node3D:
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var best: Node3D = null
	var best_depth: float = 0.0
	for node in tree.get_nodes_in_group("water"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		var water: Node3D = node as Node3D
		if not water.has_method("depth_at"):
			continue
		var depth: float = float(water.call("depth_at", point))
		if depth <= 0.0:
			continue
		if depth > best_depth:
			best_depth = depth
			best = water
	return best


func is_in_water() -> bool:
	return get_water_at(global_position) != null


## Умножение скорости для воды: на суше 1.0, в воде всегда медленнее.
func get_environment_speed_multiplier() -> float:
	var water: Node3D = get_water_at(global_position)
	if water == null:
		return 1.0
	var depth: float = float(water.call("depth_at", global_position))
	if depth <= 0.0:
		return 1.0
	# На самой кромке — почти как на суше, дальше сразу переход в плавание.
	var shallow: float = clampf(depth / 0.8, 0.0, 1.0)
	return lerpf(1.0, swim_speed_multiplier, shallow)


## Гравитация с учётом воды. Плавание вверх — по кнопке прыжка.
func apply_physics_vertical(delta: float, want_up: bool = false) -> void:
	var water: Node3D = get_water_at(global_position)
	if water == null:
		apply_gravity(delta)
		return

	var depth: float = float(water.call("depth_at", global_position))
	if want_up:
		velocity.y = swim_up_velocity
		return

	# Без команды воды персонаж медленно всплывает до поверхости и качается на ней.
	if depth > float_depth:
		velocity.y = move_toward(velocity.y, sink_speed * 0.5, 6.0 * delta)
	else:
		velocity.y = move_toward(velocity.y, 0.6, 4.0 * delta)


func is_on_ground() -> bool:
	return is_on_floor()


func try_jump() -> bool:
	if not is_on_floor():
		return false
	velocity.y = jump_velocity
	return true


func move_horizontal(
	direction: Vector3,
	delta: float,
	speed_multiplier: float = 1.0,
	rotate_to_movement: bool = true
) -> void:
	if direction.length_squared() > 0.0:
		var dir: Vector3 = direction.normalized()
		var target_speed: float = move_speed * speed_multiplier
		velocity.x = move_toward(velocity.x, dir.x * target_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, dir.z * target_speed, acceleration * delta)
		if rotate_to_movement:
			rotate_visual_toward(dir, delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)


func rotate_visual_toward(direction: Vector3, delta: float) -> void:
	if visual == null:
		return
	var flat: Vector3 = Vector3(direction.x, 0.0, direction.z)
	if flat.length_squared() < 0.000001:
		return
	flat = flat.normalized()
	facing_direction = flat
	var target_angle: float = atan2(flat.x, flat.z)
	visual.rotation.y = lerp_angle(visual.rotation.y, target_angle, turn_speed * delta)


func collect_resource(resource_id: StringName, amount: int) -> bool:
	if inventory == null:
		return false
	if not inventory.add_item(resource_id, amount):
		return false
	Events.resource_gathered.emit(resource_id, amount)
	return true


func has_tool(tool_class: StringName, min_tier: int = 1) -> bool:
	return inventory != null and inventory.has_tool(tool_class, min_tier)


func use_tool(tool_class: StringName, min_tier: int, durability_cost: int = 1) -> bool:
	return inventory != null and inventory.use_tool(tool_class, min_tier, durability_cost)


func add_xp(skill_id: StringName, amount: float) -> void:
	if skills != null:
		skills.add_xp(skill_id, amount)


func get_modifier_total(modifier_key: String) -> float:
	if skills != null:
		return skills.get_modifier_total(modifier_key)
	return 0.0


func drink(amount: float) -> bool:
	if needs == null:
		return false
	needs.drink(amount)
	return true


func get_save_data() -> Dictionary:
	return {
		"position": [global_position.x, global_position.y, global_position.z],
		"facing": [facing_direction.x, facing_direction.z],
	}


func load_save_data(data: Dictionary) -> void:
	if data.has("position"):
		var p: Array = data["position"]
		global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	if data.has("facing") and visual != null:
		var f: Array = data["facing"]
		facing_direction = Vector3(float(f[0]), 0.0, float(f[1])).normalized()
		visual.rotation.y = atan2(facing_direction.x, facing_direction.z)
