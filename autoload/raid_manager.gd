extends Node
## RaidManager — налёты дикарей на деревню (автозагрузка).
##
## Раз в raid_interval_days дней ночью из леса выходят волны дикарей (npc_id «raider»
## и «raider_brute»). Они идут к деревне и нападают на жителей племени и на игрока.
## Жители племени с работой «guard» (воин, страж) сами бросаются защищать деревню.
## Игрок может помочь: убитые налётчики засчитываются ему в трофеи и в задания.
##
## События:
##   Events.raid_started(raid_index, wave_size) — налёт начался, тревога;
##   Events.raid_wave_started(wave_index, wave_size) — вышла очередная волна;
##   Events.raid_ended(raid_index, repelled, raiders_killed, villagers_lost).
##
## Что даёт другим системам:
##   is_raid_active() / get_raid_index() / get_raiders_alive() / get_raid_summary();
##   start_raid(force_waves = -1) — запустить налёт вручную (отладка, тесты, сюжет);
##   stop_raid() — прекратить налёт.
##
## ОСАДА (отдельно от ночных налётов): раз в siege_interval_days дней днём большая волна
## «дикари жгут деревню». Часть дикарей — поджигатели: добегают до хижины и поджигают её
## (village.gd::ignite_hut → hut_fire.gd). Пожар тушат игрок (ПКМ по огню) и жители
## (состояние FIREFIGHT); не успели — хижина сгорает и потом отстраивается заново.
## Осада идёт только когда колония основана (деревня стоит на месте).
##
## Сохранение: get_save_data() / load_save_data() — номер следующего налёта
## и день, в который он случится. Активный налёт при загрузке сбрасывается.

const RAIDER_SCENE: String = "res://modules/npc/npc.tscn"
const CREATURE_SCENE: String = "res://modules/creatures/creature.tscn"
## Виды зверей из creatures_data.gd: как в игре называются те или иные виды.
const SPECIES_BY_EPOCH: Dictionary = {
	"stone_age": ["deer", "rabbit", "mammoth", "fox", "goose"],
	"tribal": ["deer", "rabbit", "boar", "wolf"],
	"bronze_age": ["wolf", "boar_angry", "cave_bear"],
	"iron_age": ["wolf", "cave_bear"],
}

## Через сколько дней случается налёт.
@export var raid_interval_days: int = 2
## В какой день игры первый налёт (не в первый вечер: сначала колония должна встать на ноги).
@export var first_raid_day: int = 3
## В какой час начинается налёт (ночь).
@export var raid_hour: int = 22
## С какого расстояния от центра деревни выходят налётчики.
@export var spawn_radius: float = 36.0
## Сколько секунд длится налёт, прежде чем налётчики уходят (провал).
@export var raid_timeout: float = 240.0
## Пауза между волнами, секунд.
@export var wave_delay: float = 25.0

@export_group("Осада деревни")
## Через сколько дней случается осада (большая волна с поджогами).
@export var siege_interval_days: int = 5
## В какой день игры первая осада.
@export var first_siege_day: int = 4
## В какой час начинается осада (днём: видно пожар и дым).
@export var siege_hour: int = 14
## Сколько секунд длится осада, прежде чем дикари уйдут (провал).
@export var siege_timeout: float = 300.0
## На сколько поджигателей больше, чем в обычной волне.
@export var siege_extra_burners: int = 2

var _raid_active: bool = false
var _raid_index: int = 0
var _waves_left: int = 0
var _wave_index: int = 0
var _next_wave_timer: float = 0.0
var _elapsed: float = 0.0
var _raiders_killed: int = 0
var _villagers_lost: int = 0
var _next_raid_day: int = 2
var _raid_spawned: Array = []
## Осада: идёт ли сейчас, номер осады, день следующей осады, счётчики.
var _siege_active: bool = false
var _siege_index: int = 0
var _next_siege_day: int = 4
var _siege_waves_left: int = 0
var _siege_wave_index: int = 0
var _siege_next_wave_timer: float = 0.0
var _siege_elapsed: float = 0.0
var _siege_burners_spawned: int = 0
var _siege_burned_start: int = 0


func _ready() -> void:
	_next_raid_day = first_raid_day
	_next_siege_day = first_siege_day
	Events.npc_died.connect(_on_npc_died)
	Events.game_loaded.connect(_on_game_loaded)
	Events.epoch_changed.connect(_on_epoch_changed)
	call_deferred("_apply_epoch_animals_deferred")
	print("RaidManager: налёты каждые %d дн., первый в день %d" % [raid_interval_days, first_raid_day])
	if GameRules != null and GameRules.is_peaceful():
		print("RaidManager: мирный режим — налёты и осады по расписанию выключены")


func _on_epoch_changed(_epoch_id: String, _epoch_index: int, _epoch_name: String) -> void:
	call_deferred("apply_epoch_animals")


func _apply_epoch_animals_deferred() -> void:
	await get_tree().process_frame
	apply_epoch_animals()


# ---------------------------------------------------------------- Вопросы

func is_raid_active() -> bool:
	return _raid_active


func is_siege_active() -> bool:
	return _siege_active


func get_siege_index() -> int:
	return _siege_index


func get_next_siege_day() -> int:
	return _next_siege_day


func get_raid_index() -> int:
	return _raid_index


func get_report() -> Dictionary:
	return {
		"active": _raid_active,
		"index": _raid_index,
		"killed": _raiders_killed,
		"lost": _villagers_lost,
		"alive": get_raiders_alive(),
		"waves_left": _waves_left,
	}


func get_raiders_alive() -> int:
	var n: int = 0
	for node in get_tree().get_nodes_in_group("raid_raider"):
		if is_instance_valid(node) and node.get("_alive") != false:
			n += 1
	return n


func _alive_spawned() -> int:
	var n: int = 0
	for node in _raid_spawned:
		if is_instance_valid(node) and node.get("_alive") != false:
			n += 1
	return n


func get_raid_summary() -> String:
	if not _raid_active:
		return "Налётов нет"
	return "Налёт: налётчиков живо %d, убито %d, жителей погибло %d" % [
		get_raiders_alive(), _raiders_killed, _villagers_lost
	]


func get_next_raid_day() -> int:
	return _next_raid_day


# ---------------------------------------------------------------- Запуск и ход налёта

## Запустить налёт. force_waves > 0 — ровно столько волн (отладка/тесты).
func start_raid(force_waves: int = -1) -> bool:
	if _raid_active:
		return false
	if get_tree() == null:
		return false
	_raid_active = true
	_raid_index += 1
	_raiders_killed = 0
	_villagers_lost = 0
	_elapsed = 0.0
	_wave_index = 0
	_raid_spawned.clear()
	var waves: int = force_waves if force_waves > 0 else _waves_for_epoch()
	_waves_left = waves
	_next_wave_timer = 0.0
	var size: int = _wave_size(_wave_index)
	Events.raid_started.emit(_raid_index, size)
	Events.notice.emit("ТРЕВОГА! Дикари идут на деревню! (налёт %d)" % _raid_index)
	Events.action_failed.emit("Дикари идут на деревню! Помоги воинам!")
	_spawn_wave()
	return true


func stop_raid() -> void:
	if not _raid_active:
		return
	_clear_raiders()
	_finish(false)


## ОСАДА: большая волна «дикари жгут деревню». force_waves > 0 — ровно столько волн.
func start_siege(force_waves: int = -1) -> bool:
	if _raid_active:
		return false
	if get_tree() == null:
		return false
	if get_tree().get_first_node_in_group("village") == null:
		return false
	_raid_active = true
	_siege_active = true
	_siege_index += 1
	_raid_index += 1
	_raiders_killed = 0
	_villagers_lost = 0
	_elapsed = 0.0
	_siege_elapsed = 0.0
	_wave_index = 0
	_siege_wave_index = 0
	_siege_burners_spawned = 0
	_raid_spawned.clear()
	var waves: int = force_waves if force_waves > 0 else 1
	_waves_left = waves
	_siege_waves_left = waves
	_next_wave_timer = 0.0
	_siege_next_wave_timer = 0.0
	var v: Node = get_tree().get_first_node_in_group("village")
	if v != null and v.has_method("reset_siege_counters"):
		v.call("reset_siege_counters")
	_siege_burned_start = int(v.call("get_burned_total")) if v != null and v.has_method("get_burned_total") else 0
	var size: int = _siege_wave_size(0)
	Events.siege_started.emit(_siege_index, size)
	Events.raid_started.emit(_raid_index, size)
	Events.notice.emit("ОСАДА! Дикари идут жечь деревню! (осада %d)" % _siege_index)
	Events.action_failed.emit("Дикари жгут хижины! Туши пожар (ПКМ) и защити племя!")
	_spawn_siege_wave()
	return true


func _siege_wave_size(wave_index: int) -> int:
	var base: int = 5
	if EpochManager != null:
		base += EpochManager.get_current_index()
	base += wave_index
	return clampi(base, 3, 12)


func _spawn_siege_wave() -> void:
	if not ResourceLoader.exists(RAIDER_SCENE):
		return
	var packed: PackedScene = load(RAIDER_SCENE) as PackedScene
	if packed == null:
		return
	var center: Vector3 = _village_center()
	var size: int = _siege_wave_size(_siege_wave_index)
	_siege_wave_index += 1
	_wave_index += 1
	_siege_waves_left -= 1
	_waves_left = _siege_waves_left
	var burners: int = mini(size, 1 + siege_extra_burners + _siege_wave_index - 1)
	var base_angle: float = randf() * TAU
	var has_brute: bool = EpochManager != null and EpochManager.get_current_index() >= 1
	for i in range(size):
		var ang: float = base_angle + TAU * float(i) / float(size) + randf_range(-0.2, 0.2)
		var pos: Vector3 = center + Vector3(cos(ang), 0.0, sin(ang)) * spawn_radius
		if Vector2(pos.x, pos.z).length() > 360.0:
			pos = center + (center - pos).limit_length(spawn_radius)
		var npc: Node3D = packed.instantiate() as Node3D
		if npc == null:
			continue
		var is_brute: bool = has_brute and i == 0
		var is_burner: bool = (not is_brute) and i < burners
		npc.set("npc_id", &"raider_brute" if is_brute else &"raider")
		var nm: String = "Дикарь-громила" if is_brute else "Дикарь-налётчик"
		if is_burner:
			nm += "-поджигатель"
		npc.set("display_name", nm)
		npc.set("home_position", pos)
		npc.set("fears_fire", false)
		npc.set("work_radius", 70.0)
		npc.set("home_radius", 70.0)
		npc.set("raid_burner", is_burner)
		npc.name = "Siege_%d_%d_%d" % [_siege_index, _siege_wave_index, i]
		var parent: Node = get_tree().current_scene
		if parent == null:
			parent = get_tree().root
		parent.add_child(npc)
		npc.global_position = pos
		npc.set_meta("origin_raid", true)
		npc.set_meta("origin_siege", true)
		npc.set_meta("origin_scene_path", RAIDER_SCENE)
		npc.add_to_group("raid_raider")
		npc.set("raid_target_point", center)
		_raid_spawned.append(npc)
		if is_burner:
			_siege_burners_spawned += 1
	Events.raid_wave_started.emit(_wave_index, size)


func _waves_for_epoch() -> int:
	if EpochManager == null:
		return 1
	match EpochManager.get_current_id():
		"stone_age":
			return 1
		"tribal":
			return 2
		"bronze_age":
			return 2
		"iron_age":
			return 3
	return 1


func _wave_size(wave_index: int) -> int:
	var base: int = 3
	if EpochManager != null:
		base += EpochManager.get_current_index()
	base += wave_index
	return clampi(base, 1, 9)


func _village_center() -> Vector3:
	var v: Node = get_tree().get_first_node_in_group("village")
	if v != null and v.has_method("get_center"):
		var c: Variant = v.call("get_center")
		if c is Vector3:
			return c as Vector3
	if v is Node3D:
		return (v as Node3D).global_position
	return Vector3(13.0, 0.0, 13.0)


func _spawn_wave() -> void:
	if not ResourceLoader.exists(RAIDER_SCENE):
		return
	var packed: PackedScene = load(RAIDER_SCENE) as PackedScene
	if packed == null:
		return
	var center: Vector3 = _village_center()
	var size: int = _wave_size(_wave_index)
	_wave_index += 1
	_waves_left -= 1
	var base_angle: float = randf() * TAU
	var has_brute: bool = _wave_index >= 2 or (EpochManager != null and EpochManager.get_current_index() >= 2)
	for i in range(size):
		var ang: float = base_angle + TAU * float(i) / float(size) + randf_range(-0.2, 0.2)
		var pos: Vector3 = center + Vector3(cos(ang), 0.0, sin(ang)) * spawn_radius
		if Vector2(pos.x, pos.z).length() > 360.0:
			# Не за морем: подтягиваем к центру континента.
			pos = center + (center - pos).limit_length(spawn_radius)
		var npc: Node3D = packed.instantiate() as Node3D
		if npc == null:
			continue
		var is_brute: bool = has_brute and i == 0
		npc.set("npc_id", &"raider_brute" if is_brute else &"raider")
		npc.set("display_name", ("Дикарь-громила" if is_brute else "Дикарь-налётчик"))
		npc.set("home_position", pos)
		npc.set("fears_fire", false)
		npc.set("work_radius", 60.0)
		npc.set("home_radius", 60.0)
		npc.name = "Raid_%d_%d_%d" % [_raid_index, _wave_index, i]
		var parent: Node = get_tree().current_scene
		if parent == null:
			parent = get_tree().root
		parent.add_child(npc)
		npc.global_position = pos
		npc.set_meta("origin_raid", true)
		npc.set_meta("origin_scene_path", RAIDER_SCENE)
		npc.add_to_group("raid_raider")
		npc.set("raid_target_point", center)
		_raid_spawned.append(npc)
	Events.raid_wave_started.emit(_wave_index, size)


func _process(delta: float) -> void:
	if not _raid_active:
		_check_schedule()
		_check_siege_schedule()
		return
	_elapsed += delta
	if _siege_active:
		_siege_elapsed += delta
	if _alive_spawned() <= 0:
		if _waves_left > 0:
			_next_wave_timer -= delta
			if _next_wave_timer <= 0.0:
				if _siege_active:
					_spawn_siege_wave()
				else:
					_spawn_wave()
				_next_wave_timer = wave_delay
		else:
			_finish(true)
			return
	if _siege_active:
		if _siege_elapsed >= siege_timeout:
			_finish(false)
	else:
		if _elapsed >= raid_timeout:
			_finish(false)


## Осада по расписанию: днём, раз в siege_interval_days дней, когда колония основана.
func _check_siege_schedule() -> void:
	# Мирный режим: осады по расписанию не начинаются (ручной start_siege() работает).
	if GameRules != null and GameRules.is_peaceful():
		return
	if WorldClock == null:
		return
	if WorldClock.is_night():
		return
	var v: Node = get_tree().get_first_node_in_group("village")
	if v == null:
		return
	if ColonyManager != null and not ColonyManager.is_colony_founded():
		return
	var day: int = WorldClock.get_day()
	if day < _next_siege_day:
		return
	if day == _next_siege_day and WorldClock.get_hour() < siege_hour:
		return
	_next_siege_day = day + maxi(1, siege_interval_days)
	start_siege()


func _check_schedule() -> void:
	# Мирный режим: налёты по расписанию не начинаются (ручной start_raid() работает).
	if GameRules != null and GameRules.is_peaceful():
		return
	if WorldClock == null:
		return
	if not WorldClock.is_night():
		return
	if get_tree().get_first_node_in_group("village") == null:
		return
	var day: int = WorldClock.get_day()
	if day < _next_raid_day:
		return
	if WorldClock.get_hour() < raid_hour and day == _next_raid_day:
		return
	_next_raid_day = day + maxi(1, raid_interval_days)
	start_raid()


func _on_npc_died(npc: Node, killer: Node) -> void:
	if not _raid_active or npc == null:
		return
	var is_raider: bool = npc.is_in_group("raid_raider") or npc.is_in_group("npc_wild")
	if is_raider:
		_raiders_killed += 1
		var killer_is_player: bool = killer != null and is_instance_valid(killer) and killer.is_in_group("player")
		if killer_is_player:
			Events.notice.emit("Трофей за налётчика: +%d монет" % 5)
			if killer.get("inventory") != null:
				killer.get("inventory").add_item(&"coin", 5)
		if get_raiders_alive() <= 0 and _waves_left > 0:
			_next_wave_timer = wave_delay
			Events.notice.emit("Волна отбита! Следующая через %d с…" % int(wave_delay))
	else:
		var faction: String = String(npc.get("faction")) if npc.get("faction") != null else ""
		if faction == "tribe":
			_villagers_lost += 1
			Events.action_failed.emit("Житель племени погиб в налёте! (потери: %d)" % _villagers_lost)


func _clear_raiders() -> void:
	for node in get_tree().get_nodes_in_group("raid_raider"):
		if is_instance_valid(node):
			var parent: Node = node.get_parent()
			if parent != null:
				parent.remove_child(node)
			node.queue_free()
	_raid_spawned.clear()


func _finish(repelled: bool) -> void:
	if not _raid_active:
		return
	_raid_active = false
	var was_siege: bool = _siege_active
	_siege_active = false
	var killed: int = _raiders_killed
	var lost: int = _villagers_lost
	var idx: int = _raid_index
	_clear_raiders()
	Events.raid_ended.emit(idx, repelled, killed, lost)
	if was_siege:
		var burned: int = 0
		var v: Node = get_tree().get_first_node_in_group("village")
		if v != null and v.has_method("get_burned_total"):
			burned = maxi(0, int(v.call("get_burned_total")) - _siege_burned_start)
		Events.siege_ended.emit(_siege_index, repelled, killed, burned, lost)
		if repelled:
			Events.notice.emit("Осада отбита! Дикарей побеждено: %d, сгорело хижин: %d" % [killed, burned])
			var p: Node = get_tree().get_first_node_in_group("player")
			if p != null and p.get("inventory") != null:
				var bonus: int = 25 + killed * 4
				p.get("inventory").add_item(&"coin", bonus)
				Events.notice.emit("Награда за оборону деревни: %d монет" % bonus)
		else:
			Events.action_failed.emit("Осада не отбита: дикари ушли, сгорело хижин: %d" % burned)
		return
	if repelled:
		Events.notice.emit("Налёт отбит! Налётчиков побеждено: %d, потери племени: %d" % [killed, lost])
		var player: Node = get_tree().get_first_node_in_group("player")
		if player != null and player.get("inventory") != null:
			player.get("inventory").add_item(&"coin", 10 + killed * 3)
			Events.notice.emit("Награда за оборону: %d монет" % (10 + killed * 3))
	else:
		Events.action_failed.emit("Налёт не отбит: потери племени %d, налётчиков ушло %d" % [lost, get_raiders_alive()])


# ---------------------------------------------------------------- Звери по эпохам

## Заменить диких зверей на тех, кто водится в текущую эпоху (список species из
## data/epochs/epochs_data.gd, поле animals). Домашние/стартовые звери возле стоянки
## остаются: заменяются только те, кто в группе "epoch_animal" (ставит спавнер).
func apply_epoch_animals() -> int:
	if get_tree() == null or CreatureDB == null:
		return 0
	var species_list: Array = []
	if EpochManager != null:
		species_list = EpochManager.get_epoch_animals()
	if species_list.is_empty():
		return 0
	var current_epoch: String = EpochManager.get_current_id() if EpochManager != null else "stone_age"
	# Убираем прежних «диких по эпохам» зверей.
	for node in get_tree().get_nodes_in_group("epoch_animal"):
		if is_instance_valid(node):
			node.queue_free()
	var parent: Node3D = _find_animal_parent()
	var spawned: int = 0
	var no_place: int = 0
	var count: int = _epoch_animal_count()
	# Звери появляются на удалённых лугах континента, чтобы не толпиться у стоянки.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(EpochManager.get_current_index()) * 7919 + 13 if EpochManager != null else 13
	for i in range(count):
		var species: String = String(species_list[i % species_list.size()])
		var data: Dictionary = CreatureDB.get_creature(species)
		if data.is_empty():
			continue
		var biomes: Array = data.get("biomes", ["grass", "forest"])
		var pos: Vector3 = _random_meadow(rng, biomes)
		if pos == Vector3.ZERO:
			no_place += 1
			continue
		var node: Node3D = _spawn_animal(CREATURE_SCENE, species, pos, parent)
		if node != null:
			node.name = "EpochAnimal_%s_%d" % [species, spawned + 1]
			node.add_to_group("epoch_animal")
			node.set_meta("origin_epoch_animal", current_epoch)
			spawned += 1
	_sync_scene_creatures(species_list)
	print("RaidManager: зверей эпохи %d/%d, без места %d" % [spawned, count, no_place])
	return spawned


## Звери, расставленные в сцене (волки, кабан, медведь у стоянки), тоже подчиняются эпохе:
## в каменном веке они спят, а в своей эпохе снова выходят. Это «доводит до ума» первую эпоху:
## новичок не встретит волка в первый же день.
## в каменном веке они спят, а в своей эпохе снова выходят. Это «доводит до ума» первую эпоху:
## новичок не встретит волка в первый же день.
func _sync_scene_creatures(species_list: Array) -> void:
	if get_tree() == null:
		return
	var listed: Dictionary = {}
	for sp in species_list:
		listed[String(sp)] = true
	for node in get_tree().get_nodes_in_group("creature"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		if node.is_queued_for_deletion():
			continue
		if node.is_in_group("epoch_animal"):
			continue
		var sp_id: String = String(node.get("species")) if node.get("species") != null else ""
		if sp_id == "":
			continue
		_set_creature_awake(node as Node3D, listed.has(sp_id))


func _set_creature_awake(node: Node3D, awake: bool) -> void:
	if node == null or not is_instance_valid(node):
		return
	if awake:
		if node.has_meta("origin_epoch_parked"):
			node.remove_meta("origin_epoch_parked")
			node.visible = true
			node.process_mode = Node.PROCESS_MODE_INHERIT
			node.collision_layer = 1
			node.collision_mask = 1
		return
	if node.has_meta("origin_epoch_parked"):
		return
	node.set_meta("origin_epoch_parked", true)
	node.visible = false
	node.process_mode = Node.PROCESS_MODE_DISABLED
	node.collision_layer = 0
	node.collision_mask = 0


func _find_animal_parent() -> Node3D:
	var scene: Node = get_tree().current_scene
	if scene != null:
		var w: Node = scene.get_node_or_null("World/Creatures")
		if w is Node3D:
			return w as Node3D
	return null


func _epoch_animal_count() -> int:
	# Побольше зверей на большом континенте; растёт с эпохой.
	if EpochManager == null:
		return 12
	return 10 + EpochManager.get_current_index() * 4


func _random_meadow(rng: RandomNumberGenerator, biomes: Array = []) -> Vector3:
	var cx: float = 13.0
	var cz: float = 13.0
	if Terrain.spawn_center != Vector3.ZERO:
		cx = Terrain.spawn_center.x
		cz = Terrain.spawn_center.z
	var waters: Array = []
	if get_tree() != null:
		waters = get_tree().get_nodes_in_group("water")
	for attempt in range(200):
		var ang: float = rng.randf() * TAU
		var r: float = sqrt(rng.randf_range(24.0 * 24.0, 330.0 * 330.0))
		var x: float = cx + cos(ang) * r
		var z: float = cz + sin(ang) * r
		if Vector2(x - cx, z - cz).length() <= 24.0:
			continue
		var mask: float = Terrain.river_mask_at(x, z)
		if mask > 0.1:
			continue
		var h: float = Terrain.height_with_mask(x, z, mask)
		if h <= 0.05:
			continue
		var wet: bool = false
		for w in waters:
			if not is_instance_valid(w) or not w.has_method("depth_at"):
				continue
			if float(w.call("depth_at", Vector3(x, h, z))) >= 0.5:
				wet = true
				break
		if wet:
			continue
		var b: String = Terrain.biome_at_moisture(x, z, h, Terrain.moisture_at(x, z))
		if b == "water" or b == "river":
			continue
		if not biomes.is_empty() and not (b in biomes):
			continue
		return Vector3(x, h, z)
	return Vector3.ZERO


## Спавн одного зверя по species (данные — в creatures_data.gd).
func _spawn_animal(scene_path: String, species: String, pos: Vector3, parent: Node3D = null) -> Node3D:
	if pos == Vector3.ZERO:
		return null
	if not ResourceLoader.exists(scene_path):
		return null
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		return null
	var node: Node3D = packed.instantiate() as Node3D
	if node == null:
		return null
	var d: Dictionary = CreatureDB.get_creature(species)
	node.set("species", StringName(species))
	node.set("display_name", String( d.get("name", species)))
	node.set("hostile", bool(d.get("hostile", false)))
	node.set("max_health", float(d.get("health", 40.0)))
	node.set("damage", float(d.get("damage", 0.0)))
	node.set("sight_radius", float(d.get("sight", 12.0)))
	node.set("body_color", CreatureDB.get_color(species))
	var drops: Dictionary = {}
	var loot_raw: Dictionary = d.get("loot", {})
	for k in loot_raw.keys():
		drops[String(k)] = int(loot_raw[k])
	node.set("drops", drops)
	var sz: float = float(d.get("size", 1.0))
	node.set("beast_length", 0.9 * sz)
	node.set("beast_height", 0.5 * sz)
	node.set("beast_width", 0.45 * sz)
	node.set("wander_radius", 18.0)
	var sp: float = float(d.get("speed", 0.0))
	if sp > 0.0:
		node.set("move_speed", sp)
	var target_parent: Node = parent
	if target_parent == null:
		target_parent = get_tree().current_scene
		if target_parent == null:
			target_parent = get_tree().root
	if target_parent is Node3D:
		node.position = (target_parent as Node3D).global_transform.affine_inverse() * pos
		target_parent.add_child(node)
	else:
		node.position = pos
		target_parent.add_child(node)
	return node


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	return {
		"raid_index": _raid_index,
		"next_raid_day": _next_raid_day,
		"siege_index": _siege_index,
		"next_siege_day": _next_siege_day,
	}


func load_save_data(data: Dictionary) -> void:
	_clear_raiders()
	_raid_active = false
	_siege_active = false
	_raid_index = int(data.get("raid_index", 0))
	_next_raid_day = maxi(1, int(data.get("next_raid_day", first_raid_day)))
	_siege_index = int(data.get("siege_index", 0))
	_next_siege_day = maxi(1, int(data.get("next_siege_day", first_siege_day)))
	_waves_left = 0
	_siege_waves_left = 0
	_raiders_killed = 0
	_villagers_lost = 0


## Сброс к началу игры: расписание налётов и осад как в первый день.
func reset_for_new_world() -> void:
	_clear_raiders()
	_raid_active = false
	_siege_active = false
	_raid_index = 0
	_siege_index = 0
	_next_raid_day = first_raid_day
	_next_siege_day = first_siege_day
	_waves_left = 0
	_siege_waves_left = 0
	_wave_index = 0
	_siege_wave_index = 0
	_elapsed = 0.0
	_siege_elapsed = 0.0
	_raiders_killed = 0
	_villagers_lost = 0
	_siege_burners_spawned = 0
	_siege_burned_start = 0


func _on_game_loaded(_slot: int) -> void:
	_clear_raiders()
	_raid_active = false
