class_name Creature
extends Actor
## Зверь. Может быть мирным (олень, мамонт) или враждебным (кабан, волк).
##
## Мирные убегают от игрока и от удара. Враждебные подходят и бьют.
## Всё поведение задано данными вида, поэтому новый зверь — это строка
## в creatures_data.gd плюс сцена с этим скриптом.

@export var species: StringName = &"deer"
@export var display_name: String = "Зверь"

@export_group("Добыча")
## Что падает с туши: {"meat": 2, "hide": 1}.
@export var drops: Dictionary = {"meat": 2}

@export_group("Бой")
@export var max_health: float = 40.0
@export var damage: float = 0.0
@export var attack_interval: float = 1.2
@export var attack_range: float = 1.6

@export_group("Поведение")
@export var hostile: bool = false
@export var sight_radius: float = 12.0
## Радиус, с которого враждебный зверь замечает игрока и бросается в атаку.
## (отдельно от «пугливости» мирных зверей — те пугаются в 2 раза ближе)
@export var aggro_radius: float = 8.0
@export var flee_speed_multiplier: float = 0.95
@export var wander_radius: float = 8.0
@export var beast_length: float = 0.9
@export var beast_height: float = 0.5
@export var beast_width: float = 0.45

signal died(creature: Creature)
signal damaged(creature: Creature, amount: float)

var health: float = 40.0
var _alive: bool = true
var _home: Vector3 = Vector3.ZERO
var _wander_target: Vector3 = Vector3.ZERO
var _wander_timer: float = 0.0
var _attack_timer: float = 0.0
var _target: Actor = null
var _hurt_timer: float = 0.0


func _ready() -> void:
	add_to_group("creature")
	add_to_group("saveable")
	if _is_hostile_now():
		add_to_group("hostile_creature")
	else:
		add_to_group("friendly_creature")
	_home = global_position
	health = max_health
	_build_visual()
	_setup_creature_fx()
	_pick_wander_target()


## Враждебен ли зверь сейчас. В мирном режиме (GameRules.PEACEFUL_TESTING) все звери мирные.
func _is_hostile_now() -> bool:
	if GameRules != null and GameRules.is_peaceful():
		return false
	return hostile


## Полоска здоровья над зверем и ссылка на модель (для выпада при укусе).
func _setup_creature_fx() -> void:
	var bar_height: float = maxf(beast_height, 0.6) + 0.9
	if _health_bar == null or not is_instance_valid(_health_bar):
		_health_bar = HealthBar3D.new()
		_health_bar.name = "HealthBar"
		add_child(_health_bar)
	_health_bar.position = Vector3(0.0, bar_height, 0.0)
	refresh_health_bar()
	if visual != null:
		_model_root = visual.find_child("Model", true, false) as Node3D


func get_health_current() -> float:
	return health


func get_health_max() -> float:
	return max_health


func _build_visual() -> void:
	if visual == null:
		return
	for child in visual.get_children():
		child.queue_free()
	BeastVisual.build(visual, body_color, beast_length, beast_height, beast_width)


# ---------------------------------------------------------------- Состояние

func is_alive() -> bool:
	return _alive


func get_health_ratio() -> float:
	if max_health <= 0.0:
		return 0.0
	return clampf(health / max_health, 0.0, 1.0)


func take_damage(amount: float, from: Node = null) -> void:
	if not _alive or amount <= 0.0:
		return
	health = maxf(0.0, health - amount)
	_hurt_timer = 2.0
	damaged.emit(self, amount)
	refresh_health_bar()
	flash_damage()
	if from is Node3D:
		push_from((from as Node3D).global_position, 2.5)

	# Мирный зверь после удара убегает, враждебный — бросается в ответ.
	if not _is_hostile_now() and is_instance_valid(from) and from is Actor:
		_target = from as Actor
	elif _is_hostile_now() and _target == null and is_instance_valid(from) and from is Actor:
		_target = from as Actor

	if health <= 0.0:
		_die(from)


func _die(killer: Node = null) -> void:
	_alive = false
	if killer != null:
		_grant_rewards(killer)
	died.emit(self)
	if not is_inside_tree():
		return
	var parent: Node = get_parent()
	if parent != null:
		parent.remove_child(self)
	queue_free()


## Опыт и добыча достаются убийце.
func _grant_rewards(killer: Node) -> void:
	if killer == null:
		return
	var loot_bonus: float = 1.0
	if killer.has_method("get_modifier_total"):
		loot_bonus += float(killer.get_modifier_total("loot_bonus"))
	if killer.has_method("add_xp"):
		var skill: StringName = &"combat" if hostile else &"hunting"
		var xp: float = maxf(1.0, max_health * 0.08)
		if killer.has_method("get_modifier_total"):
			xp *= 1.0 + float(killer.get_modifier_total("kill_xp_bonus"))
		killer.add_xp(skill, xp)
	if killer.has_method("collect_resource"):
		for item in drops.keys():
			var count: int = int(round(float(drops[item]) * loot_bonus))
			if count > 0:
				killer.collect_resource(StringName(String(item)), count)
	var killed_id: StringName = species
	Events.notice.emit("Добыто: %s" % display_name)
	Events.creature_killed.emit(killed_id, killer)


# ---------------------------------------------------------------- Мозги

func _physics_process(delta: float) -> void:
	if not _alive:
		return
	if _hurt_timer > 0.0:
		_hurt_timer -= delta
	if _attack_timer > 0.0:
		_attack_timer -= delta

	var player: Actor = _find_player()
	var dist_to_player: float = INF
	if player != null:
		dist_to_player = global_position.distance_to(player.global_position)

	if player == null or not is_instance_valid(player):
		_wander(delta)
		move_and_slide()
		return

	if _is_hostile_now():
		_act_hostile(player, dist_to_player, delta)
	else:
		_act_peaceful(player, dist_to_player, delta)

	apply_knockback(delta)
	apply_gravity(delta)
	move_and_slide()
	update_movement_feel(delta)


func _act_hostile(player: Actor, dist: float, delta: float) -> void:
	# Убежал далеко — бросает погоню.
	if _target != null and dist > aggro_radius * 1.8:
		_target = null
	if dist <= aggro_radius or _target != null:
		_target = player
		if dist <= attack_range:
			_face(player.global_position, delta)
			_attack(player)
			move_horizontal(Vector3.ZERO, delta)
			return
		var dir: Vector3 = player.global_position - global_position
		dir.y = 0.0
		move_horizontal(dir.normalized(), delta)
		return
	_target = null
	_wander(delta)


func _act_peaceful(player: Actor, dist: float, delta: float) -> void:
	var scared: bool = dist <= sight_radius * 0.3 or _hurt_timer > 0.0
	if scared:
		var away: Vector3 = global_position - player.global_position
		away.y = 0.0
		if away.length_squared() < 0.01:
			away = Vector3.RIGHT
		move_horizontal(away.normalized(), delta, flee_speed_multiplier)
		return
	_wander(delta)


func _wander(delta: float) -> void:
	_wander_timer -= delta
	if _wander_timer <= 0.0 or global_position.distance_to(_wander_target) < 0.6:
		_pick_wander_target()
	if _wander_target == Vector3.ZERO:
		move_horizontal(Vector3.ZERO, delta)
		return
	var dir: Vector3 = _wander_target - global_position
	dir.y = 0.0
	if dir.length_squared() < 0.01:
		move_horizontal(Vector3.ZERO, delta)
		return
	move_horizontal(dir.normalized(), delta, 0.35)


func _pick_wander_target() -> void:
	var angle: float = randf() * TAU
	var radius: float = randf() * maxf(1.0, wander_radius)
	var tx: float = _home.x + cos(angle) * radius
	var tz: float = _home.z + sin(angle) * radius
	_wander_target = Vector3(tx, Terrain.height_at(tx, tz), tz)
	_wander_timer = randf_range(3.0, 7.0)


func _attack(player: Actor) -> void:
	if damage <= 0.0 or _attack_timer > 0.0:
		return
	_attack_timer = attack_interval
	play_attack_anim()
	if player.needs != null:
		var dealt: float = damage
		if player.has_method("take_hit"):
			dealt = float(player.call("take_hit", damage))
		else:
			player.needs.damage(damage)
		Events.action_failed.emit("%s укусил вас на %d" % [display_name, int(round(dealt))])
		if player.has_method("flash_damage"):
			player.call("flash_damage")
		if player.has_method("push_from"):
			player.call("push_from", global_position, 2.0)


func _face(point: Vector3, delta: float) -> void:
	var dir: Vector3 = point - global_position
	dir.y = 0.0
	if dir.length_squared() > 0.001:
		rotate_visual_toward(dir, delta)


func _find_player() -> Actor:
	var node: Node = get_tree().get_first_node_in_group("player")
	if node is Actor:
		return node as Actor
	return null


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var data: Dictionary = super.get_save_data()
	data["species"] = String(species)
	data["health"] = health
	data["alive"] = _alive
	return data


func load_save_data(data: Dictionary) -> void:
	super.load_save_data(data)
	health = float(data.get("health", max_health))
	_alive = bool(data.get("alive", true))
	refresh_health_bar()
