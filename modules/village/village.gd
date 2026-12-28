class_name Village
extends Node3D
## Деревня племени: костёр в центре, жилища, склад и рабочие станции.
##
## Жители из main.tscn (группа "npc") сами находят деревню по группе "village":
##  - собиратели и работники несут добычу на склад (get_depot());
##  - отдыхают у костра (он всегда поддерживается горящим);
##  - работники встают к станциям (верстак, пилорама).
## Деревня просит спавнер ресурсов не ставить деревья на своей территории
## (группа keep_clear + get_clear_radius()).
##
## Осада: во время осады дикари поджигают хижины (hut_fire.gd). Игрок или жители тушат
## пожар; не успели — хижина сгорает и через несколько дней отстраивается заново.
## Дом по проекту: игрок ПКМ по «Проекту дома» (house_plot) ставит новый дом-жилище
## (только рядом с деревней) — это ещё 2 спальных места и, если места есть, новый житель.
##
## Сохранение: деревня статическая, SaveManager сохраняет её по пути в сцене.

const HUT_FIRE_SCRIPT: String = "res://modules/village/hut_fire.gd"

@export_group("Деревня")
@export var village_name: String = "Племя у Большой скалы"
@export var village_radius: float = 13.0
@export var depot_offset: Vector3 = Vector3(4.6, 0.0, 3.2)
@export var depot_capacity: int = 36

## ВРЕМЕННО (этап «домики убрать»): хижины не строятся и не горят, дома по проекту
## недоступны, спальных мест нет (жители отдыхают у костра), поселенцы не приходят.
## Вернуть дома — поставить huts_enabled = true (и "hidden": false у рецепта house_plot).
@export var huts_enabled: bool = false
@export_group("Осада и дома")
## Сколько секунд горит подожжённая хижина, прежде чем сгорит (игроку — 3 нажатия ПКМ).
@export var hut_burn_time: float = 45.0
## Через сколько секунд после осады сгоревшая хижина отстраивается сама.
@export var rebuild_delay: float = 40.0
## Радиус, в котором можно поставить дом по проекту (от центра деревни).
@export var house_build_radius: float = 26.0
## Как часто (секунд) новый дом может приводить нового жителя (проверка, есть ли место).
@export var resident_join_interval: float = 12.0
## Виды и имена новых жителей, которые приходят в поставленный дом (по кругу).
@export var settler_kinds: Array = [
	{"npc_id": "caveman", "job": "gatherer"},
	{"npc_id": "caveman_hunter", "job": "hunter"},
	{"npc_id": "tribesman", "job": "worker"},
]
@export var settler_names: Array[String] = [
	"Ветер", "Огонёк", "Скала", "Тень", "Ласка", "Корень", "Уголёк", "Быстрый", "Сова", "Бобр",
]

@export_group("Путники")
## Редкие путники приходят к костру колонии: раз в столько дней проверяем лес.
@export var wanderer_every_days: int = 2
## Шанс, что в такой день кто-то забредёт на свет.
@export var wanderer_chance: float = 0.6
## Имена путников (по кругу).
@export var wanderer_names: Array[String] = [
	"Тень", "Кремень", "Хромой", "Тихий", "Рыжий", "Клык", "Сойка", "Корявый",
]

@export_group("Постройки")
## Где стоят жилища относительно центра деревни.
@export var hut_offsets: Array[Vector3] = [
	Vector3(-6.5, 0.0, -4.5),
	Vector3(6.0, 0.0, -5.5),
	Vector3(-4.5, 0.0, 6.0),
]
@export var hut_scale: float = 1.0
## Сколько жителей может спать в одной хижине.
@export var hut_beds: int = 2
## Станции, которые стоят в деревне: путь к сцене и смещение от центра.
@export var station_slots: Array = [
	{"scene": "res://modules/building/workbench.tscn", "offset": Vector3(-8.5, 0.0, 1.5), "rot_y": 90.0},
	{"scene": "res://modules/building/sawmill.tscn", "offset": Vector3(8.5, 0.0, 0.5), "rot_y": -90.0},
	{"scene": "res://modules/building/well.tscn", "offset": Vector3(-12.2, 0.0, -1.5), "rot_y": 90.0},
	{"scene": "res://modules/building/beacon.tscn", "offset": Vector3(11.8, 0.0, 4.6), "rot_y": 0.0},
]

@export_group("Рост деревни по эпохам")
## Деревня растёт сама, когда игрок переходит в новую эпоху:
##   tribal     — печь и ещё два жилища;
##   bronze_age — верстак 2 и ещё одно жилище;
##   iron_age   — кузня-наковальня (печь) и ещё два жилища.
## Всё, что добавляется, ставится рядом с центром и не залезает на склад.
@export var grow_with_epochs: bool = true
## Какую эпоху деревня уже достигла (0 — каменный век, 3 — железо).
@export var grown_epoch: int = 0

var _depot: Node3D = null
var _campfire: Node3D = null
var _huts: Array = []
## Кто в какой хижине спит: имя жителя -> хижина.
var _sleep_assign: Dictionary = {}
var _stations: Array = []
var _grown_stations: Array = []
var _epoch_listener: bool = false
## Что сгорело в осаде и ждёт отстройки: {"offset": Vector3, "timer": float}.
var _burned: Array = []
## Счётчики для осады и домов.
var _fires_today: int = 0
var _huts_burned_total: int = 0
var _huts_rebuilt_total: int = 0
var _houses_built: int = 0
var _settler_join_timer: float = 0.0
var _settler_index: int = 0
## Поселенцы, пришедшие в новые дома: {"npc_id", "name", "job", "offset": Vector3}.
var _settlers: Array = []
## Редкий путник: когда в следующий раз проверять лес и кого уже звали.
var _wanderer_day: int = -1
var _wanderer_index: int = 0


func _enter_tree() -> void:
	add_to_group("keep_clear")
	# Деревня сохраняется как статический объект сцены (SaveManager: статические "saveable").
	add_to_group("saveable")


func _ready() -> void:
	add_to_group("village")
	_build_campfire()
	_build_depot()
	_build_huts()
	_build_stations()
	_connect_epochs()


func _connect_epochs() -> void:
	if _epoch_listener:
		return
	_epoch_listener = true
	Events.epoch_changed.connect(_on_epoch_changed)
	Events.game_loaded.connect(_on_game_loaded)
	if grow_with_epochs and EpochManager != null:
		var idx: int = EpochManager.get_current_index()
		if idx > grown_epoch:
			_grow_to(idx, false)


func _on_epoch_changed(_epoch_id: String, epoch_index: int, _epoch_name: String) -> void:
	if grow_with_epochs and epoch_index > grown_epoch:
		_grow_to(epoch_index, true)


func _on_game_loaded(_slot: int) -> void:
	if grow_with_epochs and EpochManager != null:
		var idx: int = EpochManager.get_current_index()
		if idx > grown_epoch:
			_grow_to(idx, false)
	# После загрузки (в т.ч. с нуля) добираем то, что деревня получила с ростом и домами:
	# станции, жителей, поселенцев. Уже стоящие на месте не дублируются.
	_ensure_grown_content()
	_restore_settlers()


# ---------------------------------------------------------------- Рост деревни

## Что появляется в деревне на каждой эпохе: жилища (смещения), станции (сцена, смещение, поворот)
## и новые жители (npc_id, имя, точка, работа).
func _growth_plan(epoch_index: int) -> Dictionary:
	match epoch_index:
		1:
			return {
				"huts": [Vector3(-7.5, 0.0, 3.0), Vector3(7.0, 0.0, 4.0)],
				"stations": [
					{"scene": "res://modules/building/furnace.tscn", "offset": Vector3(-2.0, 0.0, -9.0), "rot_y": 180.0},
				],
				"residents": [
					{"npc_id": "tribesman", "name": "Кулак", "offset": Vector3(-2.6, 0.0, -7.4), "job": "worker"},
					{"npc_id": "caveman", "name": "Рыжий", "offset": Vector3(7.0, 0.0, 8.5), "job": "gatherer"},
				],
			}
		2:
			return {
				"huts": [Vector3(-9.5, 0.0, -7.5)],
				"stations": [
					{"scene": "res://modules/building/workbench.tscn", "offset": Vector3(9.0, 0.0, -4.5), "rot_y": -90.0},
					{"scene": "res://modules/building/anvil.tscn", "offset": Vector3(11.8, 0.0, 1.2), "rot_y": -90.0},
				],
				"residents": [
					{"npc_id": "warrior", "name": "Щит", "offset": Vector3(0.0, 0.0, -6.0), "job": "guard"},
				],
			}
		3:
			return {
				"huts": [Vector3(9.5, 0.0, -8.0), Vector3(-6.0, 0.0, 8.5)],
				"stations": [
					{"scene": "res://modules/building/furnace.tscn", "offset": Vector3(3.0, 0.0, -10.0), "rot_y": 180.0},
				],
				"residents": [
					{"npc_id": "shaman", "name": "Кремень", "offset": Vector3(-3.0, 0.0, -6.0), "job": "idle"},
					{"npc_id": "tribesman", "name": "Кузнец", "offset": Vector3(3.0, 0.0, -8.0), "job": "worker"},
				],
			}
	return {}


## Добавить в деревню то, что положено за эпоху e (жилища, станции, жителей).
## Возвращает [жилищ, станций, жителей]; уже стоящее на месте пропускается.
func _apply_growth_plan(e: int) -> Array:
	var plan: Dictionary = _growth_plan(e)
	var counts: Array = [0, 0, 0]
	if plan.is_empty():
		return counts
	if not huts_enabled:
		# Домики временно убраны: рост даёт только станции и жителей.
		plan["huts"] = []
	for raw_off in (plan.get("huts", []) as Array):
		var off: Vector3 = raw_off
		if _add_hut(off):
			counts[0] = int(counts[0]) + 1
	for raw_slot in (plan.get("stations", []) as Array):
		if typeof(raw_slot) != TYPE_DICTIONARY:
			continue
		if _add_station(raw_slot as Dictionary):
			counts[1] = int(counts[1]) + 1
	for raw_res in (plan.get("residents", []) as Array):
		if typeof(raw_res) != TYPE_DICTIONARY:
			continue
		if _add_resident(raw_res as Dictionary):
			counts[2] = int(counts[2]) + 1
	# Расширяем радиус деревни под новые постройки.
	village_radius = maxf(village_radius, 15.0 + float(e) * 1.5)
	return counts


## После загрузки: станции и жители, которые появлялись с ростом (если их ещё нет).
func _ensure_grown_content() -> void:
	for e in range(1, grown_epoch + 1):
		_apply_growth_plan(e)


## Вырастить деревню до указанной эпохи. announce — показать сообщение игроку.
func _grow_to(epoch_index: int, announce: bool) -> void:
	var added_huts: int = 0
	var added_stations: int = 0
	var added_residents: int = 0
	for e in range(grown_epoch + 1, epoch_index + 1):
		var counts: Array = _apply_growth_plan(e)
		added_huts += int(counts[0])
		added_stations += int(counts[1])
		added_residents += int(counts[2])
	grown_epoch = epoch_index
	if added_huts + added_stations + added_residents <= 0:
		return
	var summary: String = "Деревня выросла: жилищ +%d, станций +%d, жителей +%d" % [
		added_huts, added_stations, added_residents
	]
	Events.village_grew.emit(EpochManager.get_current_id() if EpochManager != null else "", summary)
	if announce:
		Events.notice.emit(summary)


func _add_hut(offset: Vector3) -> bool:
	if not huts_enabled:
		return false
	for z in _huts:
		if is_instance_valid(z) and Vector2((z as Node3D).position.x - offset.x, (z as Node3D).position.z - offset.z).length() < 2.0:
			return false
	var hut: StaticBody3D = StaticBody3D.new()
	hut.name = "Hut%d" % (_huts.size() + 1)
	add_child(hut)
	hut.position = Vector3(offset.x, Terrain.height_at(global_position.x + offset.x, global_position.z + offset.z) - global_position.y, offset.z)
	hut.rotation.y = atan2(-offset.x, -offset.z)
	_build_hut_mesh(hut)
	_register_hut_obstacle(hut)
	_huts.append(hut)
	return true


func _register_hut_obstacle(hut: Node3D) -> void:
	if hut == null or not is_instance_valid(hut):
		return
	BuildValidator.register_obstacle(hut, hut.global_position, 2.0 * hut_scale + 0.5)


func _register_station_obstacle(station: Node3D) -> void:
	if station == null or not is_instance_valid(station):
		return
	BuildValidator.register_obstacle(station, station.global_position, 2.0)


func _add_station(slot: Dictionary) -> bool:
	var path: String = String(slot.get("scene", ""))
	if path == "" or not ResourceLoader.exists(path):
		return false
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return false
	var off: Vector3 = slot.get("offset", Vector3.ZERO)
	for s in _stations:
		if is_instance_valid(s) and Vector2((s as Node3D).position.x - off.x, (s as Node3D).position.z - off.z).length() < 2.5:
			return false
	var station: Node3D = packed.instantiate() as Node3D
	if station == null:
		return false
	station.name = "Station_%s_%d" % [station.name, _stations.size() + 1]
	add_child(station)
	station.position = Vector3(off.x, Terrain.height_at(global_position.x + off.x, global_position.z + off.z) - global_position.y, off.z)
	station.rotation.y = deg_to_rad(float(slot.get("rot_y", 0.0)))
	_register_station_obstacle(station)
	_stations.append(station)
	_grown_stations.append(station)
	return true


func _add_resident(info: Dictionary) -> bool:
	var path: String = "res://modules/npc/npc.tscn"
	if not ResourceLoader.exists(path):
		return false
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return false
	var npc: Node3D = packed.instantiate() as Node3D
	if npc == null:
		return false
	var off: Vector3 = info.get("offset", Vector3.ZERO)
	var wx: float = global_position.x + off.x
	var wz: float = global_position.z + off.z
	var world_pos: Vector3 = Vector3(wx, Terrain.height_at(wx, wz), wz)
	npc.name = "Resident_%s" % String(info.get("name", "Житель"))
	var parent: Node = get_parent()
	if parent == null:
		parent = self
	# Если такой житель уже есть (например, после загрузки) — второго не создаём.
	if parent.get_node_or_null(NodePath(npc.name)) != null:
		npc.free()
		return false
	npc.set("npc_id", StringName(String(info.get("npc_id", "tribesman"))))
	npc.set("display_name", String(info.get("name", "Житель")))
	npc.set("job", String(info.get("job", "idle")))
	npc.set("home_position", world_pos)
	parent.add_child(npc)
	npc.global_position = world_pos
	npc.set_meta("origin_village_grown", true)
	npc.add_to_group("village_resident")
	return true


func _process(delta: float) -> void:
	_process_house_and_rebuild(delta)
	_process_wanderer()
	# Племя следит за огнём: костёр в центре деревни не должен погаснуть.
	if _campfire == null or not is_instance_valid(_campfire):
		return
	if not _campfire.has_method("is_lit"):
		return
	var max_fuel: float = 300.0
	if _campfire.get("max_fuel") != null:
		max_fuel = float(_campfire.get("max_fuel"))
	var fuel: float = 0.0
	if _campfire.get("fuel") != null:
		fuel = float(_campfire.get("fuel"))
	if fuel < max_fuel * 0.6:
		_campfire.set("fuel", max_fuel)
		_campfire.set("lit", true)
		if _campfire.has_method("_update_visual"):
			_campfire.call("_update_visual")


# ---------------------------------------------------------------- Осада: пожары и отстройка

## Поджечь хижину (зовёт RaidManager во время осады). true — загорелась.
func ignite_hut(hut: Node3D = null) -> bool:
	if get_tree() == null:
		return false
	var target: Node3D = hut
	if target == null:
		var alive: Array = []
		for h in _huts:
			if not _is_hut_burning(h) and is_instance_valid(h):
				alive.append(h)
		if alive.is_empty():
			return false
		target = alive[randi() % alive.size()] as Node3D
	if target == null or not is_instance_valid(target) or _is_hut_burning(target):
		return false
	if not ResourceLoader.exists(HUT_FIRE_SCRIPT):
		return false
	var fire: Node3D = (load(HUT_FIRE_SCRIPT) as Script).new() as Node3D
	if fire == null:
		return false
	fire.name = "HutFire_%s" % String(target.name)
	fire.set("village", self)
	fire.set("hut", target)
	fire.set("burn_time", hut_burn_time)
	fire.set("burn_left", hut_burn_time)
	target.add_child(fire)
	fire.position = Vector3.ZERO
	_fires_today += 1
	Events.hut_caught_fire.emit(target)
	return true


func _is_hut_burning(hut: Node3D) -> bool:
	if hut == null or not is_instance_valid(hut):
		return false
	for child in hut.get_children():
		if child.is_in_group("hut_fire") and child.get("burning") == true:
			return true
	return false


## Сколько хижин горит прямо сейчас.
func get_burning_huts() -> int:
	var n: int = 0
	for h in _huts:
		if _is_hut_burning(h):
			n += 1
	return n


## Сколько хижин сгорело за всю игру и сколько отстроено.
func get_burned_total() -> int:
	return _huts_burned_total


func get_rebuilt_total() -> int:
	return _huts_rebuilt_total


## Пожар окончен (зовёт hut_fire.gd). extinguished — потушен, иначе хижина сгорела.
func on_fire_finished(fire: Node3D, extinguished: bool, by_player: bool) -> void:
	var hut: Node3D = null
	if fire != null and is_instance_valid(fire):
		var h: Variant = fire.get("hut")
		if h is Node3D:
			hut = h as Node3D
		fire.queue_free()
	if hut == null or not is_instance_valid(hut):
		return
	if extinguished:
		Events.hut_extinguished.emit(hut, by_player)
		if by_player:
			Events.notice.emit("Пожар потушен! Хижина спасена.")
		return
	# Хижина сгорела: убираем её из деревни и ставим в очередь на отстройку.
	_huts_burned_total += 1
	var off: Vector3 = hut.position
	_huts.erase(hut)
	_sleep_assign.clear()
	for child in hut.get_children():
		if child.is_in_group("hut_fire"):
			child.queue_free()
	var parent: Node = hut.get_parent()
	if parent != null:
		parent.remove_child(hut)
	hut.queue_free()
	_burned.append({"offset": off, "timer": maxf(5.0, rebuild_delay)})
	Events.hut_burned.emit(hut)
	Events.notice.emit("Хижина сгорела! Племя отстроит её заново.")


func _process_house_and_rebuild(delta: float) -> void:
	# Отстройка сгоревших хижин.
	if not _burned.is_empty():
		for i in range(_burned.size() - 1, -1, -1):
			var entry: Dictionary = _burned[i]
			entry["timer"] = float(entry.get("timer", 0.0)) - delta
			if float(entry["timer"]) > 0.0:
				continue
			_burned.remove_at(i)
			var off: Vector3 = entry.get("offset", Vector3.ZERO)
			if _add_hut(off):
				_huts_rebuilt_total += 1
				Events.notice.emit("Племя отстроило сгоревшую хижину.")
	# Новый дом (по проекту): если в деревне есть свободные спальные места — приходит новый житель.
	if _settler_join_timer > 0.0:
		_settler_join_timer -= delta
		if _settler_join_timer <= 0.0:
			_settler_join_timer = 0.0
			_try_settler_join()


## Придёт ли в деревню новый житель прямо сейчас (есть свободные спальные места).
func can_accept_settler() -> bool:
	if not huts_enabled:
		return false
	return get_total_beds() > _count_tribe_residents()


func _count_tribe_residents() -> int:
	var n: int = 0
	if get_tree() == null:
		return 0
	for node in get_tree().get_nodes_in_group("npc"):
		if is_instance_valid(node) and node.get("faction") == "tribe":
			n += 1
	return n


func _try_settler_join() -> bool:
	if not can_accept_settler():
		return false
	if settler_kinds.is_empty():
		return false
	var kind: Dictionary = settler_kinds[_settler_index % settler_kinds.size()]
	var nm: String = "Житель"
	if not settler_names.is_empty():
		nm = settler_names[_settler_index % settler_names.size()]
	# Имя не должно повторяться: ищем свободное.
	if _name_taken(nm):
		for cand in settler_names:
			if not _name_taken(cand):
				nm = cand
				break
	_settler_index += 1
	var info: Dictionary = {
		"npc_id": String(kind.get("npc_id", "caveman")),
		"name": nm,
		"job": String(kind.get("job", "gatherer")),
		"offset": _free_resident_offset(),
	}
	if not _add_resident(info):
		return false
	_settlers.append({
		"npc_id": String(info.get("npc_id", "caveman")),
		"name": nm,
		"job": String(info.get("job", "gatherer")),
		"offset": info.get("offset", Vector3.ZERO),
	})
	Events.notice.emit("В деревне новый житель: %s!" % nm)
	return true


## После загрузки вернуть поселенцев в их дома (если их ещё нет в мире).
func _restore_settlers() -> void:
	if not huts_enabled or get_tree() == null:
		return
	var existing: Dictionary = {}
	for node in get_tree().get_nodes_in_group("npc"):
		if is_instance_valid(node):
			existing[String(node.get("display_name"))] = true
	for raw in _settlers:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var info: Dictionary = raw as Dictionary
		if existing.has(String(info.get("name", ""))):
			continue
		_add_resident(info)


func _name_taken(nm: String) -> bool:
	if get_tree() == null:
		return false
	for node in get_tree().get_nodes_in_group("npc"):
		if is_instance_valid(node) and String(node.get("display_name")) == nm:
			return true
	return false


func _free_resident_offset() -> Vector3:
	var ang: float = randf() * TAU
	var r: float = randf_range(3.0, 6.0)
	return Vector3(cos(ang) * r, 0.0, sin(ang) * r)


# ---------------------------------------------------------------- Дома по проекту

## Сколько домов поставлено по проекту (house_plot).
func get_houses_built() -> int:
	return _houses_built


## Можно ли поставить дом в этой точке мира (рядом с деревней и не вплотную к другим).
func can_build_house_at(world_pos: Vector3) -> bool:
	if not huts_enabled:
		return false
	var center: Vector3 = get_center()
	var d: Vector2 = Vector2(world_pos.x - center.x, world_pos.z - center.z)
	if d.length() > house_build_radius or d.length() < 3.0:
		return false
	var local: Vector3 = Vector3(world_pos.x - global_position.x, 0.0, world_pos.z - global_position.z)
	var local_xz: Vector2 = Vector2(local.x, local.z)
	for hut in _huts:
		if is_instance_valid(hut):
			var hp: Vector3 = (hut as Node3D).position
			if Vector2(hp.x, hp.z).distance_to(local_xz) < 5.5:
				return false
	for s in _stations:
		if is_instance_valid(s):
			var sp: Vector3 = (s as Node3D).position
			if Vector2(sp.x, sp.z).distance_to(local_xz) < 3.5:
				return false
	if _depot != null and is_instance_valid(_depot):
		var dp: Vector3 = _depot.position
		if Vector2(dp.x, dp.z).distance_to(local_xz) < 4.0:
			return false
	return true


## Поставить новый дом-жилище в точке мира (игрок тратит «Проект дома» — это делает player.gd).
## true — дом поставлен (плюс 2 спальных места, если есть место — придёт новый житель).
func build_house_at(world_pos: Vector3) -> bool:
	if not can_build_house_at(world_pos):
		return false
	var off: Vector3 = world_pos - global_position
	off.y = Terrain.height_at(world_pos.x, world_pos.z) - global_position.y
	if not _add_hut(off):
		return false
	_houses_built += 1
	# Дом сразу даёт место: новый житель придёт через несколько секунд (или при следующей проверке).
	if _settler_join_timer <= 0.0:
		_settler_join_timer = resident_join_interval
	Events.house_built.emit(self, _huts.size())
	Events.notice.emit("Новый дом построен! Спальных мест: %d" % get_total_beds())
	return true


## Сброс счётчиков осады (новая осада начинается с чистого листа).
func reset_siege_counters() -> void:
	_fires_today = 0


# ---------------------------------------------------------------- Редкие путники

## Раз в несколько дней (днём) к костру колонии может забрести чужак.
func _process_wanderer() -> void:
	if get_tree() == null or _campfire == null or not is_instance_valid(_campfire):
		return
	if not is_instance_valid(_campfire) or not _campfire.has_method("is_lit"):
		return
	if not bool(_campfire.call("is_lit")):
		return
	if not _has_wanderer():
		if WorldClock != null and WorldClock.is_night():
			return
		var day: int = 1 if WorldClock == null else WorldClock.get_day()
		if _wanderer_day < 0:
			_wanderer_day = day
			return
		if day - _wanderer_day < maxi(1, wanderer_every_days):
			return
		_wanderer_day = day
		if randf() > clampf(wanderer_chance, 0.0, 1.0):
			return
		spawn_wanderer()


## Стоит ли у костра путник, который ещё не решил свою судьбу.
func _has_wanderer() -> bool:
	if get_tree() == null:
		return false
	for node in get_tree().get_nodes_in_group("wanderer"):
		if is_instance_valid(node) and not node.is_queued_for_deletion():
			return true
	return false


## Путник приходит к костру: голодный чужак в поисках огня. true — пришёл.
func spawn_wanderer() -> bool:
	if get_tree() == null or _campfire == null or not is_instance_valid(_campfire):
		return false
	if ColonyManager == null or not ColonyManager.is_colony_founded():
		return false
	if _has_wanderer():
		return false
	var path: String = "res://modules/npc/npc.tscn"
	if not ResourceLoader.exists(path):
		return false
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return false
	var npc: Node3D = packed.instantiate() as Node3D
	if npc == null:
		return false
	var nm: String = _pick_wanderer_name()
	var center: Vector3 = get_center()
	var ang: float = randf() * TAU
	var wx: float = center.x + cos(ang) * 8.6
	var wz: float = center.z + sin(ang) * 8.6
	var pos: Vector3 = Vector3(wx, Terrain.height_at(wx, wz), wz)
	npc.name = "Wanderer_%s" % nm
	npc.set("npc_id", &"caveman_wary")
	npc.set("display_name", nm)
	npc.set("faction", "strangers")
	npc.set("fears_fire", true)
	npc.set("job", "idle")
	npc.set("home_position", pos)
	npc.set("home_radius", 5.0)
	var parent: Node = get_parent()
	if parent == null:
		parent = self
	parent.add_child(npc)
	npc.global_position = pos
	npc.add_to_group("wanderer")
	npc.set_meta("origin_dynamic", true)
	npc.set_meta("origin_scene_path", path)
	Events.notice.emit("К костру забрёл чужак: %s. Поговорите с ним (ПКМ) — принять в племя или отпустить." % nm)
	return true


func _pick_wanderer_name() -> String:
	if wanderer_names.is_empty():
		return "Путник"
	for attempt in range(wanderer_names.size()):
		var nm: String = wanderer_names[_wanderer_index % wanderer_names.size()]
		_wanderer_index = (_wanderer_index + 1) % wanderer_names.size()
		if not _name_taken(nm):
			return nm
	return "Путник"


# ---------------------------------------------------------------- Что есть в деревне

func get_village_name() -> String:
	return village_name


func get_clear_radius() -> float:
	return village_radius


func get_radius() -> float:
	return village_radius


## Центр деревни — мировая точка костра.
func get_center() -> Vector3:
	if _campfire != null and is_instance_valid(_campfire):
		return _campfire.global_position
	return global_position


func get_depot() -> Node3D:
	if _depot != null and is_instance_valid(_depot):
		return _depot
	return null


func get_campfire() -> Node3D:
	return _campfire


func get_stations() -> Array:
	var result: Array = []
	for s in _stations:
		if is_instance_valid(s):
			result.append(s)
	return result


func get_station_ids() -> Array[String]:
	var ids: Array[String] = []
	for s in get_stations():
		if s.has_method("get_station_id"):
			var sid: String = String(s.call("get_station_id"))
			if sid != "":
				ids.append(sid)
	return ids


func get_huts() -> Array:
	return _huts


# ---------------------------------------------------------------- Спальни в хижинах

## Сколько всего спальных мест в деревне.
func get_total_beds() -> int:
	if not huts_enabled:
		return 0
	return _huts.size() * maxi(1, hut_beds)


## Сколько спальных мест занято жителями (кто ушёл — место освобождается).
func get_occupied_beds() -> int:
	var taken: int = 0
	for hut in _huts:
		if hut == null or not is_instance_valid(hut):
			continue
		taken += get_sleepers(hut).size()
	return taken


func get_free_beds() -> int:
	return maxi(0, get_total_beds() - get_occupied_beds())


## Кто спит в этой хижине (только живые жители в состоянии сна).
func get_sleepers(hut: Node3D) -> Array:
	var result: Array = []
	if hut == null or get_tree() == null:
		return result
	for node in get_tree().get_nodes_in_group("npc"):
		if node == null or not is_instance_valid(node) or not node.is_inside_tree():
			continue
		var npc_name: String = String(node.name)
		if not _sleep_assign.has(npc_name) or _sleep_assign[npc_name] != hut:
			continue
		if node.has_method("is_sleeping_here") and not bool(node.call("is_sleeping_here")):
			continue
		result.append(node)
	return result


## Дать жителю место в хижине. Возвращает хижину или null, если мест нет.
## Сначала ищет самую свободную хижину; если все заняты — null.
func assign_bed_for(npc: Node3D) -> Node3D:
	if npc == null or not is_instance_valid(npc):
		return null
	var npc_name: String = String(npc.name)
	if _sleep_assign.has(npc_name):
		var old: Node3D = _sleep_assign[npc_name]
		if old != null and is_instance_valid(old) and get_sleepers(old).has(npc):
			return old
		_sleep_assign.erase(npc_name)
	var best: Node3D = null
	var best_free: int = 0
	var limit: int = maxi(1, hut_beds)
	for hut in _huts:
		if hut == null or not is_instance_valid(hut):
			continue
		var used: int = get_sleepers(hut).size()
		var free: int = limit - used
		if free > best_free:
			best_free = free
			best = hut as Node3D
	if best == null:
		return null
	_sleep_assign[npc_name] = best
	return best


func release_bed(npc: Node3D) -> void:
	if npc == null:
		return
	_sleep_assign.erase(String(npc.name))


## Куда идти спать этому жителю: своя хижина, иначе свободная, иначе null (спит у костра).
func get_sleep_spot(npc: Node3D) -> Vector3:
	if npc == null or not is_instance_valid(npc):
		return Vector3.ZERO
	var hut: Node3D = assign_bed_for(npc)
	if hut == null:
		return Vector3.ZERO
	# У входа в хижину (вход смотрит в сторону костра — локальная +Z).
	var to_center: Vector3 = get_center() - hut.global_position
	to_center.y = 0.0
	if to_center.length_squared() < 0.01:
		to_center = Vector3.FORWARD
	var door: Vector3 = hut.global_position + to_center.normalized() * 2.9
	# Двое спящих стоят по разные стороны от входа.
	var sleepers: Array = get_sleepers(hut)
	var slot: int = sleepers.size()
	if sleepers.has(npc):
		slot -= 1
	var side: Vector3 = to_center.normalized().cross(Vector3.UP) * (0.55 if slot % 2 == 0 else -0.55)
	return door + side


## Число жилищ и спальных мест — для HUD и подсказок.
func get_beds_text() -> String:
	return "жилищ: %d, спальных мест: %d" % [_huts.size(), get_total_beds()]


## Сколько ресурсов сейчас лежит на складе деревни.
func get_storage_total() -> int:
	var depot: Node3D = get_depot()
	if depot == null or not depot.has_method("get_storage"):
		return 0
	var storage: InventoryComponent = depot.call("get_storage") as InventoryComponent
	if storage == null:
		return 0
	return storage.get_total_count()


# ---------------------------------------------------------------- Постройка

func _build_campfire() -> void:
	var path: String = "res://modules/building/campfire.tscn"
	if not ResourceLoader.exists(path):
		return
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return
	var fire: Node3D = packed.instantiate() as Node3D
	if fire == null:
		return
	fire.name = "VillageCampfire"
	add_child(fire)
	fire.position = Vector3(0.0, Terrain.height_at(global_position.x, global_position.z) - global_position.y, 0.0)
	fire.set("fuel", 300.0)
	fire.set("lit", true)
	if fire.has_method("_update_visual"):
		fire.call("_update_visual")
	_campfire = fire


func _build_depot() -> void:
	var path: String = "res://modules/building/chest.tscn"
	if not ResourceLoader.exists(path):
		return
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return
	var depot: Node3D = packed.instantiate() as Node3D
	if depot == null:
		return
	depot.name = "VillageDepot"
	add_child(depot)
	depot.position = Vector3(depot_offset.x, Terrain.height_at(global_position.x + depot_offset.x, global_position.z + depot_offset.z) - global_position.y, depot_offset.z)
	depot.rotation.y = deg_to_rad(20.0)
	depot.set("display_name", "Склад деревни")
	depot.set("capacity", depot_capacity)
	depot.add_to_group("village_storage")
	_depot = depot


func _build_huts() -> void:
	_huts.clear()
	_sleep_assign.clear()
	if not huts_enabled:
		return
	for i in range(hut_offsets.size()):
		var offset: Vector3 = hut_offsets[i]
		var hut: StaticBody3D = StaticBody3D.new()
		hut.name = "Hut%d" % (i + 1)
		add_child(hut)
		hut.position = Vector3(offset.x, Terrain.height_at(global_position.x + offset.x, global_position.z + offset.z) - global_position.y, offset.z)
		hut.rotation.y = atan2(-offset.x, -offset.z)
		_build_hut_mesh(hut)
		_register_hut_obstacle(hut)
		_huts.append(hut)


## Простое жилище: стены из брёвен, крыша-конус, тёмный вход.
func _build_hut_mesh(hut: Node3D) -> void:
	var s: float = hut_scale
	var wall_color: Color = Color("#8B5A2B")
	var dark_color: Color = Color("#5E3B1E")
	var roof_color: Color = Color("#A9743F")

	_add_box(hut, Vector3(0.0, 1.2 * s, 0.0), Vector3(4.0 * s, 2.4 * s, 4.0 * s), wall_color)
	_add_box(hut, Vector3(0.0, 0.15 * s, 0.0), Vector3(4.2 * s, 0.3 * s, 4.2 * s), dark_color)
	# Угловые брёвна.
	for cx in [-1.9, 1.9]:
		for cz in [-1.9, 1.9]:
			_add_cylinder(hut, Vector3(cx * s, 1.35 * s, cz * s), 0.22 * s, 2.7 * s, dark_color, 8)
	# Вход спереди (+Z).
	_add_box(hut, Vector3(0.0, 0.95 * s, 2.02 * s), Vector3(1.1 * s, 1.9 * s, 0.12 * s), Color("#2A1C12"))
	# Перекладина над входом.
	_add_box(hut, Vector3(0.0, 2.0 * s, 2.08 * s), Vector3(1.5 * s, 0.18 * s, 0.2 * s), dark_color)
	# Крыша-конус.
	var roof: MeshInstance3D = MeshInstance3D.new()
	var cone: CylinderMesh = CylinderMesh.new()
	cone.top_radius = 0.15 * s
	cone.bottom_radius = 3.6 * s
	cone.height = 2.0 * s
	cone.radial_segments = 8
	cone.rings = 1
	roof.mesh = cone
	roof.material_override = _mat(roof_color)
	roof.position = Vector3(0.0, 3.3 * s, 0.0)
	hut.add_child(roof)

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(4.0 * s, 2.4 * s, 4.0 * s)
	col.shape = shape
	col.position = Vector3(0.0, 1.2 * s, 0.0)
	hut.add_child(col)
	# Деревянные части получают кору, тёмные — камень (цвет остаётся оттенком).
	SurfaceTextures.apply_auto(hut, 1.6, 0.6)


func _build_stations() -> void:
	_stations.clear()
	for slot in station_slots:
		if typeof(slot) != TYPE_DICTIONARY:
			continue
		var path: String = String(slot.get("scene", ""))
		if path == "" or not ResourceLoader.exists(path):
			continue
		var packed: PackedScene = load(path) as PackedScene
		if packed == null:
			continue
		var station: Node3D = packed.instantiate() as Node3D
		if station == null:
			continue
		station.name = "Station_%s" % station.name
		add_child(station)
		var off: Vector3 = slot.get("offset", Vector3.ZERO)
		station.position = Vector3(off.x, Terrain.height_at(global_position.x + off.x, global_position.z + off.z) - global_position.y, off.z)
		station.rotation.y = deg_to_rad(float(slot.get("rot_y", 0.0)))
		_register_station_obstacle(station)
		_stations.append(station)


## Пересчитать локальную высоту построек деревни по их смещению от центра (после переноса).
func refresh_ground_heights() -> void:
	var targets: Array = [_campfire, _depot]
	targets.append_array(_huts)
	targets.append_array(_stations)
	for raw in targets:
		if raw == null or not is_instance_valid(raw):
			continue
		var target: Node3D = raw as Node3D
		if target == null:
			continue
		var off: Vector3 = target.position
		target.position.y = Terrain.height_at(global_position.x + off.x, global_position.z + off.z) - global_position.y


func _mat(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	SurfaceTextures.make_matte(m)
	return m


func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, segments: int = 8) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	parent.add_child(mi)
	return mi


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var burned: Array = []
	for entry in _burned:
		var off: Vector3 = entry.get("offset", Vector3.ZERO)
		burned.append({"offset": [off.x, off.y, off.z], "timer": float(entry.get("timer", 0.0))})
	var hut_list: Array = []
	for h in _huts:
		if is_instance_valid(h):
			hut_list.append([h.position.x, h.position.y, h.position.z])
	var settler_list: Array = []
	for raw_s in _settlers:
		if typeof(raw_s) != TYPE_DICTIONARY:
			continue
		var so: Vector3 = (raw_s as Dictionary).get("offset", Vector3.ZERO)
		settler_list.append({
			"npc_id": String((raw_s as Dictionary).get("npc_id", "caveman")),
			"name": String((raw_s as Dictionary).get("name", "Житель")),
			"job": String((raw_s as Dictionary).get("job", "gatherer")),
			"offset": [so.x, so.y, so.z],
		})
	return {
		"settlers": settler_list,
		"village": village_name,
		"radius": village_radius,
		"grown_epoch": grown_epoch,
		"huts": hut_list,
		"burned": burned,
		"huts_burned_total": _huts_burned_total,
		"huts_rebuilt_total": _huts_rebuilt_total,
		"houses_built": _houses_built,
		"settler_index": _settler_index,
		"wanderer_day": _wanderer_day,
		"wanderer_index": _wanderer_index,
	}


func load_save_data(data: Dictionary) -> void:
	if data.has("village"):
		village_name = String(data["village"])
	if data.has("radius"):
		village_radius = float(data["radius"])
	if data.has("grown_epoch"):
		grown_epoch = clampi(int(data["grown_epoch"]), 0, 3)
	_settlers.clear()
	if data.has("settlers") and typeof(data["settlers"]) == TYPE_ARRAY:
		for raw_s2 in (data["settlers"] as Array):
			if typeof(raw_s2) != TYPE_DICTIONARY:
				continue
			var d2: Dictionary = raw_s2 as Dictionary
			var sa: Array = d2.get("offset", [0.0, 0.0, 0.0])
			var so2: Vector3 = Vector3(float(sa[0]), float(sa[1]), float(sa[2])) if sa.size() >= 3 else Vector3.ZERO
			_settlers.append({
				"npc_id": String(d2.get("npc_id", "caveman")),
				"name": String(d2.get("name", "Житель")),
				"job": String(d2.get("job", "gatherer")),
				"offset": so2,
			})
	_huts_burned_total = int(data.get("huts_burned_total", _huts_burned_total))
	_huts_rebuilt_total = int(data.get("huts_rebuilt_total", _huts_rebuilt_total))
	_houses_built = int(data.get("houses_built", _houses_built))
	_settler_index = int(data.get("settler_index", _settler_index))
	_wanderer_day = int(data.get("wanderer_day", _wanderer_day))
	_wanderer_index = int(data.get("wanderer_index", _wanderer_index))
	# Дома, поставленные по проекту (и отстроенные после осады): достраиваем те, которых ещё нет.
	if data.has("huts") and typeof(data["huts"]) == TYPE_ARRAY:
		for raw_hut in (data["huts"] as Array):
			if typeof(raw_hut) != TYPE_ARRAY:
				continue
			var ha: Array = raw_hut
			if ha.size() < 3:
				continue
			_add_hut(Vector3(float(ha[0]), float(ha[1]), float(ha[2])))
	if data.has("burned") and typeof(data["burned"]) == TYPE_ARRAY:
		_burned.clear()
		for raw in (data["burned"] as Array):
			if typeof(raw) != TYPE_DICTIONARY:
				continue
			var arr: Array = (raw as Dictionary).get("offset", [0.0, 0.0, 0.0])
			if arr.size() < 3:
				continue
			var off: Vector3 = Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
			var t: float = float((raw as Dictionary).get("timer", rebuild_delay))
			# Сгоревшая хижина остаётся в очереди: отстроится через оставшееся время.
			_burned.append({"offset": off, "timer": maxf(1.0, t)})
