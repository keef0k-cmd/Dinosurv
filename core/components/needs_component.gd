class_name NeedsComponent
extends Node
## Потребности и здоровье существа: голод, жажда, тепло, здоровье.
## Вешается на игрока, позже — на жителей и животных.
## Скорости расхода настраиваются в Инспекторе.

signal changed
signal died

@export_group("Старт")
@export var start_health: float = 100.0
@export var start_hunger: float = 75.0
@export var start_thirst: float = 75.0
@export var start_warmth: float = 85.0

@export_group("Максимумы")
@export var max_health: float = 100.0
@export var max_hunger: float = 100.0
@export var max_thirst: float = 100.0
@export var max_warmth: float = 100.0

@export_group("Скорость расхода")
@export var hunger_drain_per_second: float = 0.35
@export var thirst_drain_per_second: float = 0.5
@export var warmth_drain_per_second: float = 0.4

@export_group("Здоровье")
@export var damage_per_second_when_empty: float = 4.0
@export var regen_per_second: float = 1.0
@export var regen_minimum_need: float = 30.0

@export_group("Тепло от костра")
@export var campfire_warmth_gain: float = 8.0

var health: float = 100.0
var hunger: float = 75.0
var thirst: float = 75.0
var warmth: float = 85.0

var _dead: bool = false
var _accum: float = 0.0


func _ready() -> void:
	health = start_health
	hunger = start_hunger
	thirst = start_thirst
	warmth = start_warmth
	_emit_all()


func _process(delta: float) -> void:
	if _dead:
		return
	_accum += delta
	if _accum < 0.1:
		return
	var dt: float = _accum
	_accum = 0.0
	_simulate(dt)


func _simulate(dt: float) -> void:
	var hunger_mult: float = 1.0
	var parent_actor: Node = get_parent()
	if parent_actor != null and parent_actor.has_method("get_modifier_total"):
		hunger_mult = clampf(
			1.0 - float(parent_actor.get_modifier_total("hunger_rate_reduction")),
			0.3, 1.0
		)
	if parent_actor != null:
		var fx: Variant = parent_actor.get("effects")
		if fx != null and is_instance_valid(fx) and fx.has_method("get_hunger_drain_multiplier"):
			hunger_mult *= float(fx.call("get_hunger_drain_multiplier"))

	hunger = clampf(hunger - hunger_drain_per_second * hunger_mult * dt, 0.0, max_hunger)
	thirst = clampf(thirst - thirst_drain_per_second * dt, 0.0, max_thirst)

	if _is_near_heat_source():
		warmth = clampf(warmth + campfire_warmth_gain * dt, 0.0, max_warmth)
	else:
		warmth = clampf(warmth - warmth_drain_per_second * dt, 0.0, max_warmth)

	var empty_count: int = 0
	if hunger <= 0.0:
		empty_count += 1
	if thirst <= 0.0:
		empty_count += 1
	if warmth <= 0.0:
		empty_count += 1

	if empty_count > 0:
		health -= damage_per_second_when_empty * float(empty_count) * dt
	elif health < max_health and hunger >= regen_minimum_need and thirst >= regen_minimum_need and warmth >= regen_minimum_need:
		health += regen_per_second * dt

	health = clampf(health, 0.0, max_health)
	_emit_all()

	if health <= 0.0:
		_die()


## Тепло: горящий костёр или шалаш рядом.
func _is_near_heat_source() -> bool:
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	var self_pos: Vector3 = (get_parent() as Node3D).global_position
	for node in tree.get_nodes_in_group("campfire"):
		if not is_instance_valid(node):
			continue
		if not node.has_method("is_lit") or not node.is_lit():
			continue
		var radius: float = 6.0
		if node.has_method("get_heat_radius"):
			radius = float(node.get_heat_radius())
		if self_pos.distance_to(node.global_position) <= radius:
			return true
	for node in tree.get_nodes_in_group("shelter"):
		if not is_instance_valid(node):
			continue
		var shelter_radius: float = 4.0
		if node.has_method("get_heat_radius"):
			shelter_radius = float(node.get_heat_radius())
		if self_pos.distance_to(node.global_position) <= shelter_radius:
			return true
	return false


func eat(hunger_gain: float, thirst_gain: float = 0.0, health_gain: float = 0.0) -> void:
	if _dead:
		return
	hunger = clampf(hunger + hunger_gain, 0.0, max_hunger)
	thirst = clampf(thirst + thirst_gain, 0.0, max_thirst)
	health = clampf(health + health_gain, 0.0, max_health)
	_emit_all()


func drink(thirst_gain: float) -> void:
	if _dead:
		return
	thirst = clampf(thirst + thirst_gain, 0.0, max_thirst)
	_emit_all()


## Урон от монстров, голода и всего остального.
func damage(amount: float) -> void:
	if _dead or amount <= 0.0:
		return
	health = clampf(health - amount, 0.0, max_health)
	_emit_all()
	if health <= 0.0:
		_die()


func heal(amount: float) -> void:
	if _dead or amount <= 0.0:
		return
	health = clampf(health + amount, 0.0, max_health)
	_emit_all()


func is_dead() -> bool:
	return _dead


func _die() -> void:
	if _dead:
		return
	_dead = true
	died.emit()
	Events.died.emit()


func respawn() -> void:
	_dead = false
	health = max_health * 0.5
	hunger = max_hunger * 0.5
	thirst = max_thirst * 0.5
	warmth = max_warmth * 0.6
	_emit_all()


func _emit_all() -> void:
	changed.emit()
	Events.health_changed.emit(health, max_health)
	Events.needs_changed.emit(hunger, thirst, warmth)


func get_save_data() -> Dictionary:
	return {"health": health, "hunger": hunger, "thirst": thirst, "warmth": warmth}


func load_save_data(data: Dictionary) -> void:
	health = float(data.get("health", health))
	hunger = float(data.get("hunger", hunger))
	thirst = float(data.get("thirst", thirst))
	warmth = float(data.get("warmth", warmth))
	_emit_all()
