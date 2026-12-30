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
@export var start_oxygen: float = 100.0

@export_group("Максимумы")
@export var max_health: float = 100.0
@export var max_hunger: float = 100.0
@export var max_thirst: float = 100.0
@export var max_warmth: float = 100.0
@export var max_oxygen: float = 100.0

@export_group("Скорость расхода")
@export var hunger_drain_per_second: float = 0.35
@export var thirst_drain_per_second: float = 0.5
@export var warmth_drain_per_second: float = 0.4
@export var oxygen_drain_per_second: float = 3.3333
@export var oxygen_regen_per_second: float = 20.0
@export var oxygen_min_depth: float = 1.3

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
var oxygen: float = 100.0

var _dead: bool = false
var _accum: float = 0.0
var _last_health: float = NAN
var _last_hunger: float = NAN
var _last_thirst: float = NAN
var _last_warmth: float = NAN
var _last_oxygen: float = NAN
var _last_max_health: float = NAN
var _last_max_hunger: float = NAN
var _last_max_thirst: float = NAN
var _last_max_warmth: float = NAN
var _last_max_oxygen: float = NAN
var _has_modifiers: bool = false
var _fx: Node = null
var _fx_ms: int = -100000


func _ready() -> void:
	var parent_actor: Node = get_parent()
	if parent_actor != null:
		_has_modifiers = parent_actor.has_method("get_modifier_total")
		var fx: Variant = parent_actor.get("effects")
		if fx != null and is_instance_valid(fx) and fx.has_method("get_hunger_drain_multiplier"):
			_fx = fx as Node
			_fx_ms = Time.get_ticks_msec()
	health = start_health
	hunger = start_hunger
	thirst = max_thirst
	warmth = max_warmth
	oxygen = start_oxygen if start_oxygen > 0.0 else max_oxygen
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
	if _has_modifiers and parent_actor != null:
		hunger_mult = clampf(
			1.0 - float(parent_actor.get_modifier_total("hunger_rate_reduction")),
			0.3, 1.0
		)
	if (_fx == null or not is_instance_valid(_fx)) and Time.get_ticks_msec() - _fx_ms > 1000:
		_resolve_fx(parent_actor)
	if _fx != null and is_instance_valid(_fx):
		hunger_mult *= float(_fx.call("get_hunger_drain_multiplier"))

	hunger = clampf(hunger - hunger_drain_per_second * hunger_mult * dt, 0.0, max_hunger)
	if thirst != max_thirst:
		thirst = max_thirst
	if warmth != max_warmth:
		warmth = max_warmth

	_update_oxygen(parent_actor, dt)

	var empty_count: int = 0
	if hunger <= 0.0:
		empty_count += 1

	if empty_count > 0:
		health -= damage_per_second_when_empty * float(empty_count) * dt
	elif health < max_health and warmth >= regen_minimum_need:
		health += regen_per_second * dt

	health = clampf(health, 0.0, max_health)
	_emit_all()

	if health <= 0.0:
		_die()


func _update_oxygen(parent_actor: Node, dt: float) -> void:
	var under: bool = false
	if parent_actor != null and parent_actor.has_method("is_in_water"):
		if bool(parent_actor.call("is_in_water")):
			var wd: Variant = parent_actor.get("_water_depth")
			var depth: float = float(wd) if wd != null else 0.0
			under = depth >= oxygen_min_depth
	if under:
		oxygen = clampf(oxygen - oxygen_drain_per_second * dt, 0.0, max_oxygen)
	elif oxygen < max_oxygen:
		oxygen = clampf(oxygen + oxygen_regen_per_second * dt, 0.0, max_oxygen)


func _resolve_fx(parent_actor: Node) -> void:
	_fx_ms = Time.get_ticks_msec()
	if parent_actor == null:
		return
	var fx: Variant = parent_actor.get("effects")
	if fx != null and is_instance_valid(fx) and fx.has_method("get_hunger_drain_multiplier"):
		_fx = fx as Node


func eat(hunger_gain: float, thirst_gain: float = 0.0, health_gain: float = 0.0) -> void:
	if _dead:
		return
	hunger = clampf(hunger + hunger_gain, 0.0, max_hunger)
	health = clampf(health + health_gain, 0.0, max_health)
	_emit_all()


func drink(thirst_gain: float) -> void:
	if _dead:
		return
	thirst = clampf(thirst + thirst_gain, 0.0, max_thirst)
	_emit_all()


## Урон от монстров и всего остального.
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


func revive(new_health: float, new_hunger: float) -> void:
	_dead = false
	health = clampf(new_health, 1.0, max_health)
	hunger = clampf(new_hunger, 0.0, max_hunger)
	oxygen = max_oxygen
	_emit_all()


func respawn() -> void:
	_dead = false
	health = max_health * 0.5
	hunger = max_hunger * 0.5
	thirst = max_thirst
	warmth = max_warmth
	oxygen = max_oxygen
	_emit_all()


func _emit_all() -> void:
	var same: bool = is_equal_approx(health, _last_health) and is_equal_approx(hunger, _last_hunger) and is_equal_approx(thirst, _last_thirst) and is_equal_approx(warmth, _last_warmth) and is_equal_approx(oxygen, _last_oxygen)
	var same_max: bool = is_equal_approx(max_health, _last_max_health) and is_equal_approx(max_hunger, _last_max_hunger) and is_equal_approx(max_thirst, _last_max_thirst) and is_equal_approx(max_warmth, _last_max_warmth) and is_equal_approx(max_oxygen, _last_max_oxygen)
	if same and same_max:
		return
	_last_health = health
	_last_hunger = hunger
	_last_thirst = thirst
	_last_warmth = warmth
	_last_oxygen = oxygen
	_last_max_health = max_health
	_last_max_hunger = max_hunger
	_last_max_thirst = max_thirst
	_last_max_warmth = max_warmth
	_last_max_oxygen = max_oxygen
	changed.emit()
	Events.health_changed.emit(health, max_health)
	Events.needs_changed.emit(hunger, thirst, warmth)


func get_save_data() -> Dictionary:
	return {"health": health, "hunger": hunger, "thirst": thirst, "warmth": warmth}


func load_save_data(data: Dictionary) -> void:
	health = float(data.get("health", health))
	hunger = float(data.get("hunger", hunger))
	thirst = max_thirst
	warmth = max_warmth
	oxygen = max_oxygen
	_emit_all()
