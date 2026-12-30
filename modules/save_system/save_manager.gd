extends Node
## SaveManager — сохранение и загрузка игры в JSON.
##
## Что сохраняется:
##  - игрок (позиция, поворот, точка возрождения) через player.get_save_data();
##  - его компоненты: InventoryComponent, SkillComponent, NeedsComponent;
##  - все статические объекты в группе "saveable" (деревья, камни, кусты, водоёмы);
##  - поставленные объекты с меткой "origin_dynamic" (костры и будущие постройки)
##    вместе с путём к сцене, позицией и данными объекта.
##
## Клавиши: F6 — сохранить, F9 — загрузить (слот 1).

signal saved(slot: int)
signal loaded(slot: int)
signal save_failed(slot: int, reason: String)
signal load_failed(slot: int, reason: String)

const SAVE_VERSION: int = 3
const SAVE_DIR: String = "user://saves"
const DEFAULT_SLOT: int = 1
const SLOT_COUNT: int = 3
const AUTOSAVE_INTERVAL: float = 300.0
const DYNAMIC_META: String = "origin_dynamic"
const SCENE_META: String = "origin_scene_path"
const ITEM_META: String = "origin_item_id"
const COMPONENT_NAMES: Array = ["inventory", "skills", "needs", "effects"]

## Последний загруженный раздел «колония» — из него ColonyManager восстанавливает этап.
var _last_colony_data: Dictionary = {}
var _last_foreign_data: Dictionary = {}
var _current_slot: int = DEFAULT_SLOT
var _autosave_elapsed: float = 0.0

func get_last_colony_data() -> Dictionary:
	return _last_colony_data


## Последний загруженный раздел «чужие деревни» — из него ForeignVillages восстанавливает себя.
func get_last_foreign_data() -> Dictionary:
	return _last_foreign_data


func get_current_slot() -> int:
	return _current_slot


func reset_for_new_world() -> void:
	_last_colony_data = {}
	_last_foreign_data = {}
	_current_slot = DEFAULT_SLOT
	_autosave_elapsed = 0.0


func _ready() -> void:
	Events.request_save.connect(_on_request_save)
	Events.request_load.connect(_on_request_load)
	Events.player_slept.connect(_on_player_slept)
	set_process(true)
	print("SaveManager: готов. F6 — сохранить, F9 — загрузить")


func _process(delta: float) -> void:
	_autosave_elapsed += delta
	if _autosave_elapsed >= AUTOSAVE_INTERVAL:
		_autosave_elapsed = 0.0
		_try_autosave()


func _on_player_slept(_hours: int = 0) -> void:
	_try_autosave()


func autosave_now() -> void:
	_try_autosave()


func _try_autosave() -> void:
	if get_tree() == null:
		return
	if get_tree().get_first_node_in_group("player") == null:
		return
	var mm: Node = get_tree().get_first_node_in_group("main_menu")
	if mm != null and (mm as CanvasLayer).visible:
		return
	if get_tree().get_first_node_in_group("terrain") == null:
		return
	if save_game(_current_slot):
		_autosave_elapsed = 0.0


# ---------------------------------------------------------------- Ввод

func _unhandled_input(event: InputEvent) -> void:
	if _is_ui_mode():
		return
	if InputMap.has_action("quick_save") and event.is_action_pressed("quick_save"):
		save_game(_current_slot)
		get_viewport().set_input_as_handled()
		return
	if InputMap.has_action("quick_load") and event.is_action_pressed("quick_load"):
		# Загрузку откладываем на следующий кадр, чтобы не менять сцену внутри обработки ввода.
		call_deferred("_deferred_load", _current_slot)
		get_viewport().set_input_as_handled()
		return


func _deferred_load(slot: int) -> void:
	load_game(slot)


func _is_ui_mode() -> bool:
	var rig: Variant = get_tree().get_first_node_in_group("camera_rig")
	if rig != null and rig.has_method("is_ui_mode"):
		return bool(rig.call("is_ui_mode"))
	return false


func _on_request_save(slot: int) -> void:
	save_game(slot)


func _on_request_load(slot: int) -> void:
	call_deferred("_deferred_load", slot)


# ---------------------------------------------------------------- Публичное API

func get_save_path(slot: int = DEFAULT_SLOT) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]


func get_backup_path(slot: int = DEFAULT_SLOT) -> String:
	return get_save_path(slot) + ".bak"


func has_save(slot: int = DEFAULT_SLOT) -> bool:
	return FileAccess.file_exists(get_save_path(slot))


func delete_save(slot: int = DEFAULT_SLOT) -> bool:
	var path: String = get_save_path(slot)
	var removed: bool = false
	if FileAccess.file_exists(path):
		removed = DirAccess.remove_absolute(path) == OK
	var backup_path: String = get_backup_path(slot)
	if FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(backup_path)
	var tmp_path: String = backup_path + ".tmp"
	if FileAccess.file_exists(tmp_path):
		DirAccess.remove_absolute(tmp_path)
	return removed


## Краткая информация о сохранении (для будущего меню загрузки).
func get_slot_info(slot: int = DEFAULT_SLOT) -> Dictionary:
	var path: String = get_save_path(slot)
	if not FileAccess.file_exists(path):
		return {"exists": false}

	var parsed: Variant = _read_json(path)
	if typeof(parsed) == TYPE_DICTIONARY:
		var main_payload: Dictionary = parsed
		var main_version: Variant = _version_value(main_payload)
		if main_version == null:
			return {"exists": true, "valid": false, "backup": false}
		return _slot_info_dict(main_payload, int(main_version), false)

	var backup_payload: Variant = _read_backup(slot)
	if typeof(backup_payload) == TYPE_DICTIONARY:
		var backup_dict: Dictionary = backup_payload
		var backup_version: Variant = _version_value(backup_dict)
		if backup_version != null:
			return _slot_info_dict(backup_dict, int(backup_version), true)
	return {"exists": true, "valid": false, "backup": false}


func _slot_info_dict(payload: Dictionary, version: int, backup: bool) -> Dictionary:
	return {
		"exists": true,
		"valid": version <= SAVE_VERSION,
		"backup": backup,
		"version": version,
		"saved_at": String(payload.get("saved_at", "")),
		"unix": float(payload.get("unix", 0.0)),
	}


func _version_value(payload: Dictionary) -> Variant:
	if not payload.has("version"):
		return 0
	var raw: Variant = payload.get("version")
	if raw == null:
		return 0
	if not (raw is float or raw is int):
		return null
	return int(raw)


# ---------------------------------------------------------------- Сохранение

func save_game(slot: int = DEFAULT_SLOT) -> bool:
	slot = clampi(slot, 1, SLOT_COUNT)
	if not _ensure_dir():
		_fail_save(slot, "Не удалось создать папку сохранений")
		return false

	var scene: Node = get_tree().current_scene
	if scene == null:
		_fail_save(slot, "Нет активной сцены")
		return false

	var player: Node = get_tree().get_first_node_in_group("player")

	var payload: Dictionary = {
		"version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"unix": Time.get_unix_time_from_system(),
		"scene": scene.name,
		"player": {},
		"player_components": {},
		"static_nodes": {},
		"dynamic_nodes": [],
		"world": {
			"name": WorldGenConfig.world_name,
			"type": WorldGenConfig.world_type,
			"seed": Terrain.world_seed,
			"spawn": [Terrain.spawn_center.x, Terrain.spawn_center.z],
		},
	}

	# --- Задания: что взято, что сдано, прогресс условий ---
	if QuestManager != null and QuestManager.has_method("get_save_data"):
		payload["quests"] = QuestManager.call("get_save_data")
	# --- Часы мира и налёты ---
	if WorldClock != null and WorldClock.has_method("get_save_data"):
		payload["world_clock"] = WorldClock.call("get_save_data")
	if RaidManager != null and RaidManager.has_method("get_save_data"):
		payload["raids"] = RaidManager.call("get_save_data")
	if DinoManager != null and DinoManager.has_method("get_save_data"):
		payload["dinosaurs"] = DinoManager.call("get_save_data")
	if CaveManager != null and CaveManager.has_method("get_save_data"):
		payload["caves"] = CaveManager.call("get_save_data")

	# --- Профессии (изученные ремёсла и навык) ---
	if ProfessionDB != null and ProfessionDB.has_method("get_save_data"):
		payload["professions"] = ProfessionDB.call("get_save_data")
	# --- Колония (этап нового начала) ---
	if ColonyManager != null and ColonyManager.has_method("get_save_data"):
		payload["colony"] = ColonyManager.call("get_save_data")

	# --- Чужие деревни и репутация у них ---
	if ForeignVillages != null and ForeignVillages.has_method("get_save_data"):
		payload["foreign_villages"] = ForeignVillages.call("get_save_data")

	# --- Карта мира: метки и туман войны ---
	var world_map: Node = get_tree().root.find_child("WorldMap", true, false)
	if world_map != null and world_map.has_method("get_save_data"):
		var wm_data: Variant = world_map.call("get_save_data")
		if typeof(wm_data) == TYPE_DICTIONARY:
			payload["world_map"] = wm_data

	# --- Эпоха и тема интерфейса ---
	if EpochManager != null and EpochManager.has_method("get_save_data"):
		payload["epoch"] = EpochManager.call("get_save_data")
	if UiTheme.current != "":
		payload["ui"] = {"theme": UiTheme.current}

	# --- Игрок и его компоненты ---
	if player != null and is_instance_valid(player):
		if player.has_method("get_save_data"):
			payload["player"] = player.call("get_save_data")

		var comps: Dictionary = {}
		for comp_name in COMPONENT_NAMES:
			var comp: Variant = player.get(String(comp_name))
			if comp == null:
				continue
			if not is_instance_valid(comp):
				continue
			if comp.has_method("get_save_data"):
				comps[String(comp_name)] = comp.call("get_save_data")
		payload["player_components"] = comps

	# --- Мир: статические и поставленные объекты ---
	var static_nodes: Dictionary = {}
	var dynamic_nodes: Array = []

	for node in get_tree().get_nodes_in_group("saveable"):
		if not is_instance_valid(node):
			continue
		if node == player:
			continue
		if node.has_meta("origin_build_managed"):
			continue
		if node.has_meta("origin_chunk"):
			continue
		if not node.has_method("get_save_data"):
			continue

		var node_data: Variant = node.call("get_save_data")
		var safe_data: Dictionary = {}
		if typeof(node_data) == TYPE_DICTIONARY:
			safe_data = node_data as Dictionary

		if node.has_meta(DYNAMIC_META):
			var scene_path: String = String(node.get_meta(SCENE_META, ""))
			if scene_path == "":
				continue
			var pos: Vector3 = Vector3.ZERO
			var rot_y: float = 0.0
			if node is Node3D:
				pos = (node as Node3D).global_position
				rot_y = (node as Node3D).global_rotation.y
			dynamic_nodes.append({
				"scene_path": scene_path,
				"item_id": String(node.get_meta(ITEM_META, "")),
				"position": _vec3_to_array(pos),
				"rotation_y": rot_y,
				"data": safe_data,
			})
		else:
			var rel_path: String = _relative_path(scene, node)
			if rel_path == "":
				continue
			static_nodes[rel_path] = safe_data

	payload["static_nodes"] = static_nodes
	payload["dynamic_nodes"] = dynamic_nodes

	# --- Запись файла ---
	_backup_slot(slot)
	var text: String = JSON.stringify(payload, "\t")
	var file: FileAccess = FileAccess.open(get_save_path(slot), FileAccess.WRITE)
	if file == null:
		_fail_save(slot, "Не удалось открыть файл для записи")
		return false
	file.store_string(text)
	file.close()

	_current_slot = slot
	_autosave_elapsed = 0.0
	Events.game_saved.emit(slot)
	saved.emit(slot)
	Events.notice.emit("Игра сохранена (слот %d) — объектов в мире: %d" % [
		slot, static_nodes.size() + dynamic_nodes.size()
	])
	print("SaveManager: сохранено в %s" % get_save_path(slot))
	return true


# ---------------------------------------------------------------- Загрузка

func load_game(slot: int = DEFAULT_SLOT) -> bool:
	slot = clampi(slot, 1, SLOT_COUNT)
	var path: String = get_save_path(slot)
	if not FileAccess.file_exists(path):
		_fail_load(slot, "Сохранение не найдено")
		return false

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		_fail_load(slot, "Не удалось открыть файл")
		return false
	var text: String = file.get_as_text()
	file.close()

	var parsed: Variant = _parse_json(text)
	var used_backup: bool = false
	if typeof(parsed) != TYPE_DICTIONARY:
		var backup_payload: Variant = _read_backup(slot)
		if typeof(backup_payload) == TYPE_DICTIONARY:
			parsed = backup_payload
			path = get_backup_path(slot)
			used_backup = true
		else:
			_fail_load(slot, "Файл сохранения повреждён")
			return false

	var payload: Dictionary = parsed
	var version_raw: Variant = _version_value(payload)
	if version_raw == null:
		_fail_load(slot, "Файл сохранения повреждён")
		return false
	var version: int = int(version_raw)
	if version > SAVE_VERSION:
		_fail_load(slot, "Сохранение сделано более новой версией игры")
		return false
	payload = _migrate(payload)
	if payload.is_empty():
		_fail_load(slot, "Файл сохранения повреждён")
		return false

	var scene: Node = get_tree().current_scene
	if scene == null:
		_fail_load(slot, "Нет активной сцены")
		return false

	# 0) Мир: сид, точка спавна, имя и тип (старый сейв без раздела → значения по умолчанию).
	var w: Variant = payload.get("world", null)
	var w_seed: int = WorldGenConfig.DEFAULT_SEED
	var w_spawn: Vector3 = Vector3.ZERO
	WorldGenConfig.world_name = "Новый мир"
	WorldGenConfig.world_type = "standard"
	if w is Dictionary:
		var wd: Dictionary = w
		w_seed = int(wd.get("seed", WorldGenConfig.DEFAULT_SEED))
		if w_seed <= 0:
			w_seed = WorldGenConfig.DEFAULT_SEED
		var arr: Variant = wd.get("spawn", null)
		if arr is Array and (arr as Array).size() >= 2:
			w_spawn = Vector3(float(arr[0]), 0.0, float(arr[1]))
		WorldGenConfig.world_name = str(wd.get("name", "Новый мир"))
		var t: String = str(wd.get("type", "standard"))
		WorldGenConfig.world_type = t if WorldGenConfig.WORLD_TYPES.has(t) else "standard"
	if w_seed != Terrain.world_seed or w_spawn != Terrain.spawn_center:
		Terrain.set_world(w_seed, w_spawn)

	# 1) Удаляем ранее поставленные (динамические) объекты.
	var to_remove: Array = []
	for node in get_tree().get_nodes_in_group("saveable"):
		if is_instance_valid(node) and node.has_meta(DYNAMIC_META) and not node.has_meta("origin_build_managed") and not node.has_meta("origin_chunk"):
			to_remove.append(node)
	for node in to_remove:
		if not is_instance_valid(node):
			continue
		var parent: Node = node.get_parent()
		if parent != null:
			parent.remove_child(node)
		node.queue_free()

	# 2) Восстанавливаем статические объекты сцены по их пути.
	var static_nodes: Dictionary = payload.get("static_nodes", {})
	var restored_static: int = 0
	for path_key in static_nodes.keys():
		var node: Node = scene.get_node_or_null(NodePath(String(path_key)))
		if node == null:
			continue
		if not node.has_method("load_save_data"):
			continue
		var node_data: Variant = static_nodes[path_key]
		if typeof(node_data) == TYPE_DICTIONARY:
			node.call("load_save_data", node_data)
			restored_static += 1

	# 3) Восстанавливаем поставленные объекты (костры и будущие постройки).
	var dynamic_nodes: Array = payload.get("dynamic_nodes", [])
	var restored_dynamic: int = 0
	for entry_raw in dynamic_nodes:
		if typeof(entry_raw) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_raw
		var scene_path: String = String(entry.get("scene_path", ""))
		if scene_path == "" or not ResourceLoader.exists(scene_path):
			continue
		var packed: PackedScene = load(scene_path) as PackedScene
		if packed == null:
			continue
		var inst: Node = packed.instantiate()
		if inst == null:
			continue
		scene.add_child(inst)

		if inst is Node3D:
			var pos_arr: Array = entry.get("position", [0.0, 0.0, 0.0])
			var x: float = float(pos_arr[0]) if pos_arr.size() > 0 else 0.0
			var y: float = float(pos_arr[1]) if pos_arr.size() > 1 else 0.0
			var z: float = float(pos_arr[2]) if pos_arr.size() > 2 else 0.0
			(inst as Node3D).global_position = Vector3(x, y, z)
			(inst as Node3D).global_rotation.y = float(entry.get("rotation_y", 0.0))

		inst.set_meta(DYNAMIC_META, true)
		inst.set_meta(SCENE_META, scene_path)
		var saved_item_id: String = String(entry.get("item_id", ""))
		if saved_item_id != "":
			inst.set_meta(ITEM_META, saved_item_id)

		if inst.has_method("load_save_data"):
			var entry_data: Variant = entry.get("data", {})
			if typeof(entry_data) == TYPE_DICTIONARY:
				inst.call("load_save_data", entry_data)
		restored_dynamic += 1

	# 3.4) Колония: запоминаем раздел до сигнала game_loaded (его читает ColonyManager).
	_last_colony_data = {}
	var colony_data: Variant = payload.get("colony", {})
	if typeof(colony_data) == TYPE_DICTIONARY:
		_last_colony_data = colony_data as Dictionary

	_last_foreign_data = {}
	var foreign_data: Variant = payload.get("foreign_villages", {})
	if typeof(foreign_data) == TYPE_DICTIONARY:
		_last_foreign_data = foreign_data as Dictionary

	# 3.5) Задания и часы мира: восстанавливаем до игрока, чтобы подсказки HUD сразу были верными.
	if ProfessionDB != null and ProfessionDB.has_method("load_save_data"):
		var prof_data: Variant = payload.get("professions", {})
		if typeof(prof_data) == TYPE_DICTIONARY and not (prof_data as Dictionary).is_empty():
			ProfessionDB.call("load_save_data", prof_data)
	if QuestManager != null and QuestManager.has_method("load_save_data"):
		var quest_data: Variant = payload.get("quests", {})
		if typeof(quest_data) == TYPE_DICTIONARY and not (quest_data as Dictionary).is_empty():
			QuestManager.call("load_save_data", quest_data)
	if WorldClock != null and WorldClock.has_method("load_save_data"):
		var clock_data: Variant = payload.get("world_clock", {})
		if typeof(clock_data) == TYPE_DICTIONARY and not (clock_data as Dictionary).is_empty():
			WorldClock.call("load_save_data", clock_data)
	if RaidManager != null and RaidManager.has_method("load_save_data"):
		var raid_data: Variant = payload.get("raids", {})
		if typeof(raid_data) == TYPE_DICTIONARY and not (raid_data as Dictionary).is_empty():
			RaidManager.call("load_save_data", raid_data)
	if DinoManager != null and DinoManager.has_method("load_save_data"):
		var dino_data: Variant = payload.get("dinosaurs", {})
		if typeof(dino_data) == TYPE_DICTIONARY and not (dino_data as Dictionary).is_empty():
			DinoManager.call("load_save_data", dino_data)
	if CaveManager != null and CaveManager.has_method("load_save_data"):
		var cave_data: Variant = payload.get("caves", {})
		if typeof(cave_data) == TYPE_DICTIONARY and not (cave_data as Dictionary).is_empty():
			CaveManager.call("load_save_data", cave_data)

	if ForeignVillages != null and ForeignVillages.has_method("load_save_data") and not _last_foreign_data.is_empty():
		ForeignVillages.call("load_save_data", _last_foreign_data)

	# Метки и туман войны карты (старый сейв без раздела → пустая карта).
	var world_map: Node = get_tree().root.find_child("WorldMap", true, false)
	if world_map != null and world_map.has_method("apply_save_data"):
		var wm_data: Variant = payload.get("world_map", {})
		if typeof(wm_data) == TYPE_DICTIONARY:
			world_map.call("apply_save_data", wm_data)

	# 3.6) Эпоха и тема интерфейса (старый сейв без разделов → пропускаем).
	var epoch_data: Variant = payload.get("epoch", null)
	if epoch_data is Dictionary:
		EpochManager.load_save_data(epoch_data)
	var ui_cfg: Variant = payload.get("ui", null)
	if ui_cfg is Dictionary and (ui_cfg as Dictionary).has("theme"):
		var th: String = str(ui_cfg["theme"])
		if UiTheme.THEMES.has(th):
			UiTheme.set_theme(th)
			var cfg: ConfigFile = ConfigFile.new()
			cfg.load(UiTheme.SETTINGS_PATH)
			cfg.set_value(UiTheme.SETTINGS_SECTION, UiTheme.SETTINGS_KEY, UiTheme.current)
			cfg.save(UiTheme.SETTINGS_PATH)
	if UiTheme.current != "":
		UiTheme.reapply_all(get_tree().root)

	# 4) Восстанавливаем игрока: сначала компоненты, потом позицию.
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null and is_instance_valid(player):
		var comps: Dictionary = payload.get("player_components", {})
		for comp_key in comps.keys():
			var comp: Variant = player.get(String(comp_key))
			if comp == null or not is_instance_valid(comp):
				continue
			if not comp.has_method("load_save_data"):
				continue
			var comp_data: Variant = comps[comp_key]
			if typeof(comp_data) == TYPE_DICTIONARY:
				comp.call("load_save_data", comp_data)

		var player_data: Dictionary = payload.get("player", {})
		if not player_data.is_empty() and player.has_method("load_save_data"):
			player.call("load_save_data", player_data)

		if player is CharacterBody3D:
			(player as CharacterBody3D).velocity = Vector3.ZERO

	_current_slot = slot
	Events.game_loaded.emit(slot)
	loaded.emit(slot)
	Events.notice.emit("Игра загружена (слот %d) — объектов восстановлено: %d" % [
		slot, restored_static + restored_dynamic
	])
	if used_backup:
		Events.notice.emit("Загружена резервная копия (слот %d)" % slot)
	print("SaveManager: загружено из %s" % path)
	return true


# ---------------------------------------------------------------- Вспомогательное

func _ensure_dir() -> bool:
	if DirAccess.dir_exists_absolute(SAVE_DIR):
		return true
	var err: int = DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	return err == OK or DirAccess.dir_exists_absolute(SAVE_DIR)


func _relative_path(root: Node, node: Node) -> String:
	if root == null or node == null:
		return ""
	if root == node:
		return ""
	if not root.is_ancestor_of(node):
		return ""
	return str(root.get_path_to(node))


func _vec3_to_array(v: Vector3) -> Array:
	return [v.x, v.y, v.z]


func _backup_slot(slot: int) -> void:
	var path: String = get_save_path(slot)
	if not FileAccess.file_exists(path):
		return
	if typeof(_read_json(path)) != TYPE_DICTIONARY:
		return
	var backup_path: String = get_backup_path(slot)
	var tmp_path: String = backup_path + ".tmp"
	if FileAccess.file_exists(tmp_path):
		DirAccess.remove_absolute(tmp_path)
	if DirAccess.copy_absolute(path, tmp_path) != OK:
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)
		return
	if FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(backup_path)
	if DirAccess.rename_absolute(tmp_path, backup_path) != OK:
		DirAccess.copy_absolute(tmp_path, backup_path)
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var text: String = file.get_as_text()
	file.close()
	return _parse_json(text)


func _parse_json(text: String) -> Variant:
	var trimmed: String = text.strip_edges()
	if trimmed == "" or not trimmed.begins_with("{"):
		return null
	var parser: JSON = JSON.new()
	if parser.parse(text) != OK:
		return null
	return parser.data


func _read_backup(slot: int) -> Variant:
	return _read_json(get_backup_path(slot))


func _migrate(payload: Variant) -> Dictionary:
	if typeof(payload) != TYPE_DICTIONARY:
		return {}
	var data: Dictionary = payload
	if data.is_empty():
		return {}
	var version_raw: Variant = _version_value(data)
	if version_raw == null:
		return {}
	var version: int = int(version_raw)
	if version > SAVE_VERSION:
		return {}
	if version < SAVE_VERSION:
		var migrated: Dictionary = data.duplicate(true)
		if version < 3:
			_migrate_foreign_v3(migrated)
		migrated["version"] = SAVE_VERSION
		return migrated
	return data


func _migrate_foreign_v3(migrated: Dictionary) -> void:
	var raw_foreign: Variant = migrated.get("foreign_villages", null)
	var foreign: Dictionary = {}
	if typeof(raw_foreign) == TYPE_DICTIONARY:
		foreign = raw_foreign as Dictionary
	else:
		migrated["foreign_villages"] = foreign
	if typeof(foreign.get("villages")) != TYPE_DICTIONARY:
		foreign["villages"] = {}
	if typeof(foreign.get("reputation")) != TYPE_DICTIONARY:
		foreign["reputation"] = {}
	if not foreign.has("last_day"):
		foreign["last_day"] = 0
	if not foreign.has("last_trade_day"):
		foreign["last_trade_day"] = 0
	if typeof(foreign.get("regions")) != TYPE_ARRAY:
		foreign["regions"] = []
	if typeof(foreign.get("caravans")) != TYPE_ARRAY:
		foreign["caravans"] = []
	var villages: Dictionary = foreign["villages"]
	for id in villages.keys():
		if typeof(villages[id]) != TYPE_DICTIONARY:
			continue
		var v: Dictionary = villages[id]
		if not v.has("grown_epoch"):
			v["grown_epoch"] = 0
		if not v.has("radius"):
			v["radius"] = 12.0
		if not v.has("coins"):
			var coins: int = Economy.DEFAULT_TRADER_COINS if Economy != null else 120
			if VillagesDB != null and VillagesDB.has_village(String(id)):
				coins = int(VillagesDB.get_village(String(id)).get("coins", coins))
			v["coins"] = coins
		if typeof(v.get("bought_today")) != TYPE_DICTIONARY:
			v["bought_today"] = {}
		if typeof(v.get("market_stock")) != TYPE_DICTIONARY:
			v["market_stock"] = {}


func _fail_save(slot: int, reason: String) -> void:
	push_warning("SaveManager: сохранение не выполнено — " + reason)
	Events.action_failed.emit("Сохранение не выполнено: " + reason)
	save_failed.emit(slot, reason)


func _fail_load(slot: int, reason: String) -> void:
	push_warning("SaveManager: загрузка не выполнена — " + reason)
	Events.action_failed.emit("Загрузка не выполнена: " + reason)
	load_failed.emit(slot, reason)
