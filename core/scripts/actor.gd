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


func _enter_tree() -> void:
	add_to_group("saveable")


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
