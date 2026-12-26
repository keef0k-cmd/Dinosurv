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
## Сохранение: деревня статическая, SaveManager сохраняет её по пути в сцене.

@export_group("Деревня")
@export var village_name: String = "Племя у Большой скалы"
@export var village_radius: float = 13.0
@export var depot_offset: Vector3 = Vector3(4.6, 0.0, 3.2)
@export var depot_capacity: int = 36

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


func _enter_tree() -> void:
	add_to_group("keep_clear")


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


## Вырастить деревню до указанной эпохи. announce — показать сообщение игроку.
func _grow_to(epoch_index: int, announce: bool) -> void:
	var added_huts: int = 0
	var added_stations: int = 0
	var added_residents: int = 0
	for e in range(grown_epoch + 1, epoch_index + 1):
		var plan: Dictionary = _growth_plan(e)
		if plan.is_empty():
			continue
		for raw_off in (plan.get("huts", []) as Array):
			var off: Vector3 = raw_off
			if _add_hut(off):
				added_huts += 1
		for raw_slot in (plan.get("stations", []) as Array):
			if typeof(raw_slot) != TYPE_DICTIONARY:
				continue
			if _add_station(raw_slot as Dictionary):
				added_stations += 1
		for raw_res in (plan.get("residents", []) as Array):
			if typeof(raw_res) != TYPE_DICTIONARY:
				continue
			if _add_resident(raw_res as Dictionary):
				added_residents += 1
		# Расширяем радиус деревни под новые постройки.
		village_radius = maxf(village_radius, 15.0 + float(e) * 1.5)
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
	for z in _huts:
		if is_instance_valid(z) and (z as Node3D).position.distance_to(offset) < 2.0:
			return false
	var hut: StaticBody3D = StaticBody3D.new()
	hut.name = "Hut%d" % (_huts.size() + 1)
	add_child(hut)
	hut.position = offset
	hut.rotation.y = atan2(-offset.x, -offset.z)
	_build_hut_mesh(hut)
	_huts.append(hut)
	return true


func _add_station(slot: Dictionary) -> bool:
	var path: String = String(slot.get("scene", ""))
	if path == "" or not ResourceLoader.exists(path):
		return false
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return false
	var off: Vector3 = slot.get("offset", Vector3.ZERO)
	for s in _stations:
		if is_instance_valid(s) and (s as Node3D).position.distance_to(off) < 2.5:
			return false
	var station: Node3D = packed.instantiate() as Node3D
	if station == null:
		return false
	station.name = "Station_%s_%d" % [station.name, _stations.size() + 1]
	add_child(station)
	station.position = off
	station.rotation.y = deg_to_rad(float(slot.get("rot_y", 0.0)))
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
	var world_pos: Vector3 = global_position + off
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


func _process(_delta: float) -> void:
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
	fire.position = Vector3(0.0, 0.0, 0.0)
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
	depot.position = depot_offset
	depot.rotation.y = deg_to_rad(20.0)
	depot.set("display_name", "Склад деревни")
	depot.set("capacity", depot_capacity)
	depot.add_to_group("village_storage")
	_depot = depot


func _build_huts() -> void:
	_huts.clear()
	_sleep_assign.clear()
	for i in range(hut_offsets.size()):
		var offset: Vector3 = hut_offsets[i]
		var hut: StaticBody3D = StaticBody3D.new()
		hut.name = "Hut%d" % (i + 1)
		add_child(hut)
		hut.position = offset
		hut.rotation.y = atan2(-offset.x, -offset.z)
		_build_hut_mesh(hut)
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
		station.position = off
		station.rotation.y = deg_to_rad(float(slot.get("rot_y", 0.0)))
		_stations.append(station)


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
	return {"village": village_name, "radius": village_radius, "grown_epoch": grown_epoch}


func load_save_data(data: Dictionary) -> void:
	if data.has("village"):
		village_name = String(data["village"])
	if data.has("radius"):
		village_radius = float(data["radius"])
	if data.has("grown_epoch"):
		grown_epoch = clampi(int(data["grown_epoch"]), 0, 3)
