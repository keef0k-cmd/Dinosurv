extends Node
## ColonyManager — новое начало игры (автозагрузка).
##
## Новая игра начинается так: игрок ОДИН в лесу. Ни деревни, ни жителей — никого.
## Этапы (enum Stage):
##   0 ALONE   — «Один в лесу»: в чаще где-то неподалёку живёт одинокий пещерный человек.
##               Подойдите, поговорите (ПКМ), угостите едой или просто поговорите несколько раз.
##   1 FRIEND  — «Дружба»: отношение жителя дошло до друга (40). Значит, колония основана:
##               он согласился идти за вами. Теперь разожгите рядом с ним костёр (дайте огонь!).
##   2 COLONY  — «Первый огонь»: костёр зажжён рядом с другом — вокруг него собирается племя:
##               появляются хижины, склад, станции и остальные жители. Колония растёт!
##   3 VILLAGE — «Поселение»: деревня выросла (первое расширение по эпохе или новые жилища).
##
## Что менеджер делает с миром (main.tscn):
##   - при старте прячет деревню (World/Village) и убирает жителей из мира (они «дремлют»);
##   - спавнит друга-одиночку в лесу (узел ColonyFriend, группа colony_friend);
##   - когда колония основана — переносит деревню к костру друга, возвращает жителей
##     и убирает лишние деревья вокруг;
##   - запоминает этап, центр колонии и список живых жителей для сохранения.
##
## Что даёт другим системам:
##   get_stage() / get_stage_title() / get_status_text() — для HUD и подсказок;
##   get_center() / is_active(); notify_friend_met() — служебное.

enum Stage { ALONE = 0, FRIEND = 1, COLONY = 2, VILLAGE = 3 }

## С какого расстояния от игрока появляется одинокий житель в лесу.
@export var friend_spawn_min: float = 34.0
@export var friend_spawn_max: float = 52.0
## Сколько секунд игрового времени проходит от начала новой игры до появления Ура.
@export var friend_spawn_delay: float = 180.0
## На каком расстоянии костёр считается «рядом с другом» (первый огонь колонии).
@export var fire_radius: float = 11.0
## Радиус, в котором убираются деревья при переносе деревни на новое место.
@export var clear_trees_radius: float = 17.0

const NPC_SCENE: String = "res://modules/npc/npc.tscn"
const POPULATION_DATA: Script = preload("res://data/world/population_data.gd")
const MAX_NPC: int = POPULATION_DATA.MAX_TOTAL_NPCS
const MAX_ACTIVE_NPC: int = POPULATION_DATA.MAX_ACTIVE_NPCS
const LIMIT_TICK: float = 1.0
const SYNC_TTL: float = 2.0

var _stage: int = Stage.ALONE
var _center: Vector3 = Vector3.ZERO
var _friend: Npc = null
var _dormant_npcs: Array = []
var _sleeping_npcs: Array = []
var _npcs: Array = []
var _npcs_synced: bool = false
var _npcs_dirty: bool = true
var _sync_elapsed: float = 0.0
var _population: RefCounted = POPULATION_DATA.new()
var _limit_timer: float = 0.0
var _limit_log_active: int = -1
var _limit_log_total: int = -1
var _limit_log_text: String = ""
var _dormant_village: Node3D = null
var _world_prepared: bool = false
var _poll_timer: float = 0.0
var _loaded_from_save: bool = false
var _begin_attempts: int = 0
var _friend_spawn_elapsed: float = 0.0
var _friend_spawned: bool = false
var _tribe_deaths: int = 0
## Сцена, которую перезапускаем ради нового мира: ждём, пока её сменят.
var _old_scene: Node = null


func _ready() -> void:
	Events.npc_talked.connect(_on_npc_talked)
	Events.npc_died.connect(_on_npc_died)
	Events.village_grew.connect(_on_village_grew)
	Events.campfire_lit.connect(_on_campfire_lit)
	Events.game_loaded.connect(_on_game_loaded)
	_begin_attempts = 0
	call_deferred("_begin_new_game")


## Ждём, пока главная сцена (с узлом World) действительно окажется в дереве.
## Автозагрузки создаются раньше главной сцены, поэтому ждём по кадру.
func _begin_new_game() -> void:
	if _world_prepared or _loaded_from_save:
		return
	if get_tree() == null:
		return
	for i in range(600):
		if _world_prepared or _loaded_from_save:
			return
		var scene: Node = get_tree().current_scene
		# После «Выйти из мира» ждём именно новую сцену, а не старую, которая сейчас закроется.
		var still_old: bool = _old_scene != null and is_instance_valid(_old_scene) and scene == _old_scene
		if scene != null and not still_old and scene.get_node_or_null("World") != null:
			break
		await get_tree().process_frame
	_old_scene = null
	if _world_prepared or _loaded_from_save:
		return
	if get_tree().current_scene == null:
		return
	_prepare_world()
	_friend_spawn_elapsed = 0.0
	_friend_spawned = false
	Events.notice.emit("Вы очнулись в незнакомом лесу. Никого и ничего вокруг — только деревья, камни и птицы.")


## Сброс к новому миру («Выйти из мира»): всё как при первом запуске игры.
## Старые «спящие» жители при этом переводятся в менеджере — их убираем,
## а новый мир собирается заново после перезапуска сцены (`_begin_new_game`).
func reset_for_new_world() -> void:
	for entry in _dormant_npcs:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var node_raw: Variant = (entry as Dictionary).get("node")
		var node: Node = _alive_node(node_raw)
		if node != null:
			var parent: Node = node.get_parent()
			if parent != null:
				parent.remove_child(node)
			node.queue_free()
	_dormant_npcs = []
	for entry in _sleeping_npcs:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var slept_raw: Variant = (entry as Dictionary).get("node")
		var slept: Node = _alive_node(slept_raw)
		if slept != null:
			var slept_parent: Node = slept.get_parent()
			if slept_parent != null:
				slept_parent.remove_child(slept)
			slept.queue_free()
	_sleeping_npcs = []
	_npcs = []
	_npcs_synced = false
	_npcs_dirty = true
	_limit_timer = 0.0
	_limit_log_active = -1
	_limit_log_total = -1
	_limit_log_text = ""
	_old_scene = get_tree().current_scene if get_tree() != null else null
	_dormant_village = null
	_friend = null
	_world_prepared = false
	_loaded_from_save = false
	_stage = Stage.ALONE
	_center = Vector3.ZERO
	_poll_timer = 0.0
	_begin_attempts = 0
	_friend_spawn_elapsed = 0.0
	_friend_spawned = false
	_tribe_deaths = 0
	call_deferred("_begin_new_game")


# ---------------------------------------------------------------- Вопросы

func get_stage() -> int:
	return _stage


func get_stage_title() -> String:
	match _stage:
		Stage.ALONE:
			return "Один в лесу"
		Stage.FRIEND:
			return "Дружба"
		Stage.COLONY:
			return "Первый огонь"
		Stage.VILLAGE:
			return "Поселение"
	return ""


## Строка-подсказка «что делать сейчас» (показывается в HUD вместо строки деревни).
func get_status_text() -> String:
	match _stage:
		Stage.ALONE:
			return "Вы один в лесу. Найдите в чаще человека (ПКМ — поговорить) и подружитесь: угощайте его ягодами"
		Stage.FRIEND:
			return "Друг найден! Научите его добывать огонь (ПКМ по Уру: палочки 4 + древесина 2) — он сам сложит костёр. Или поставьте свой (Tab → Крафт, B) и разожгите (ПКМ)"
		Stage.COLONY:
			return "Колония основана: огонь горит, племя собирается. Поговорите с Уром у костра (ПКМ)"
		Stage.VILLAGE:
			return "Поселение растёт"
	return ""


func get_center() -> Vector3:
	return _center


func get_friend() -> Npc:
	if _friend != null and is_instance_valid(_friend):
		return _friend
	return null


func is_colony_founded() -> bool:
	return _stage >= Stage.COLONY


# ---------------------------------------------------------------- Новое начало

## Прячет деревню и убирает жителей из мира (они «дремлют» до основания колонии).
func _prepare_world() -> void:
	_world_prepared = true
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var scene: Node = tree.current_scene
	if scene == null:
		return

	# --- Деревня ---
	var village: Node3D = scene.get_node_or_null("World/Village") as Node3D
	if village != null:
		_dormant_village = village
		village.remove_from_group("village")
		village.remove_from_group("keep_clear")
		village.visible = false
		village.process_mode = Node.PROCESS_MODE_DISABLED
		village.set("grow_with_epochs", false)

	# --- Жители ---
	var v_center: Vector3 = scene.global_position if scene is Node3D else Vector3.ZERO
	if village != null:
		v_center = village.global_position
	_dormant_npcs.clear()
	var npcs_root: Node = scene.get_node_or_null("World/Npcs")
	if npcs_root != null:
		for child in npcs_root.get_children():
			if not (child is Node3D):
				continue
			var node: Node3D = child as Node3D
			if node.is_queued_for_deletion():
				continue
			var offset: Vector3 = node.global_position - v_center
			node.visible = false
			node.process_mode = Node.PROCESS_MODE_DISABLED
			node.remove_from_group("npc")
			node.remove_from_group("npc_" + String(node.get("faction")))
			node.remove_from_group("keep_clear")
			node.collision_layer = 0
			node.collision_mask = 0
			node.set_physics_process(false)
			npcs_root.remove_child(node)
			# Держим «спящих» жителей при менеджере (в дереве, но невидимыми), пока не основана колония.
			add_child(node)
			_dormant_npcs.append({"node": node, "offset": offset})


## Одинокий пещерный человек в лесу неподалёку от точки появления игрока.
func _spawn_friend() -> void:
	if _friend != null and is_instance_valid(_friend):
		return
	if not ResourceLoader.exists(NPC_SCENE):
		return
	var packed: PackedScene = load(NPC_SCENE) as PackedScene
	if packed == null:
		return
	var player: Node = get_tree().get_first_node_in_group("player")
	var origin: Vector3 = Vector3.ZERO
	if player is Node3D:
		origin = (player as Node3D).global_position
	# Случайное направление, но не в море: держимся в 320 м от центра континента.
	var pos: Vector3 = origin
	var px: float = origin.x
	var pz: float = origin.z
	var accepted: bool = false
	var max_dist: float = maxf(friend_spawn_max, 70.0)
	for attempt in range(100):
		var ang: float = randf() * TAU
		var dist: float = randf_range(friend_spawn_min, max_dist)
		px = origin.x + cos(ang) * dist
		pz = origin.z + sin(ang) * dist
		# Ровная и сухая площадка: иначе друг встанет на склоне или у воды.
		if not Terrain.is_flat(px, pz, 8.0):
			continue
		if Vector2(px, pz).length() < 320.0:
			accepted = true
			break
	if accepted:
		pos = Vector3(px, Terrain.height_at(px, pz), pz)
	else:
		var spot: Vector3 = Terrain.find_flat_spot(px, pz, 8.0, 1.0, 80.0)
		if not spot.is_finite():
			print("ColonyManager: не найдено место для Ура")
			return
		pos = spot
	var npc: Npc = packed.instantiate() as Npc
	if npc == null:
		return
	npc.name = "ColonyFriend"
	npc.set("npc_id", &"caveman")
	npc.set("display_name", "Ур")
	npc.set("faction", "tribe")
	npc.set("fears_fire", true)
	npc.set("attitude_override", 30)
	npc.set("home_position", pos)
	npc.set("home_radius", 9.0)
	npc.add_to_group("colony_friend")
	var parent: Node = get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	parent.add_child(npc)
	npc.global_position = pos
	npc.set_meta("origin_dynamic", true)
	npc.set_meta("origin_scene_path", NPC_SCENE)
	_friend = npc
	_center = pos
	_stage = Stage.ALONE
	_friend_spawned = true


# ---------------------------------------------------------------- Дружба и огонь

func _on_npc_talked(npc: Node, _player: Node) -> void:
	if npc == null or not is_instance_valid(npc):
		return
	if _friend == null or not is_instance_valid(_friend):
		_adopt_friend_from_tree()
	if npc == _friend and _stage == Stage.ALONE:
		_check_friendship()


func _process(delta: float) -> void:
	_limit_timer -= delta
	_sync_elapsed += delta
	if _limit_timer <= 0.0:
		_limit_timer = LIMIT_TICK
		apply_npc_limits()
	if _stage == Stage.FRIEND:
		# Друг рядом с горящим костром — первый огонь колонии засчитывается и сам.
		_poll_timer -= delta
		if _poll_timer <= 0.0:
			_poll_timer = 0.5
			_check_lit_campfires()
		return
	if _stage != Stage.ALONE:
		return
	_poll_timer -= delta
	if _friend == null and _world_prepared and not _friend_spawned:
		_friend_spawn_elapsed += delta
	if _poll_timer > 0.0:
		return
	_poll_timer = 0.4
	if _friend == null and _world_prepared and not _friend_spawned and _friend_spawn_elapsed >= friend_spawn_delay:
		_spawn_friend()
		if _friend != null and is_instance_valid(_friend):
			Events.action_failed.emit("Найдите в чаще живого человека и подружитесь с ним")
	if _friend == null or not is_instance_valid(_friend):
		_adopt_friend_from_tree()
	if _friend != null and is_instance_valid(_friend):
		_check_friendship()


func _check_lit_campfires() -> void:
	if not is_inside_tree() or get_tree() == null:
		return
	var anchor: Vector3 = _center
	if _friend != null and is_instance_valid(_friend):
		anchor = _friend.global_position
	for node in get_tree().get_nodes_in_group("campfire"):
		if not (node is Node3D) or not is_instance_valid(node):
			continue
		if not node.has_method("is_lit") or not bool(node.call("is_lit")):
			continue
		var p: Vector3 = (node as Node3D).global_position
		if Vector2(p.x - anchor.x, p.z - anchor.z).length() <= fire_radius:
			_raise_colony(p, node)
			return


func _is_adoptable_friend(node: Node) -> bool:
	if node == null or not is_instance_valid(node) or not (node is Npc):
		return false
	if node.is_queued_for_deletion():
		return false
	var npc: Npc = node as Npc
	if not npc.is_alive():
		return false
	if npc.is_in_group("raid_raider") or npc.is_in_group("foreign_npc") or npc.has_meta("origin_raid"):
		return false
	return npc.faction == "tribe"


func _adopt_friend_from_tree() -> void:
	if not is_inside_tree() or get_tree() == null:
		return
	for node in get_tree().get_nodes_in_group("colony_friend"):
		if _is_adoptable_friend(node):
			_friend = node as Npc
			_friend_spawned = true
			return
	if _stage >= Stage.COLONY:
		return
	# После загрузки сохранения друг мог пересоздаться как обычный «поставленный» житель сцены.
	# Если копий несколько (старая в памяти + восстановленная из сохранения) — лишние убираем.
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	if not _npcs_synced:
		_sync_npcs()
	var candidates: Array = []
	for candidate in _npcs:
		if not is_instance_valid(candidate) or candidate.is_queued_for_deletion():
			continue
		if candidate.get_parent() != scene:
			continue
		if _is_adoptable_friend(candidate):
			candidates.append(candidate)
	if candidates.is_empty():
		return
	_friend = candidates[0] as Npc
	_friend_spawned = true
	_friend.add_to_group("colony_friend")
	for i in range(1, candidates.size()):
		var extra: Node = candidates[i] as Node
		if extra.has_meta("origin_dynamic"):
			var ep: Node = extra.get_parent()
			if ep != null:
				ep.remove_child(extra)
			extra.queue_free()


func _check_friendship() -> void:
	if _friend == null or not is_instance_valid(_friend) or _stage != Stage.ALONE:
		return
	if not _friend.is_alive():
		return
	if _friend.attitude >= Npc.ATTITUDE_FRIEND:
		_found_colony()


## Друг согласился идти за игроком — колония основана (нужен только первый огонь).
func _found_colony() -> void:
	if _stage >= Stage.FRIEND:
		return
	_stage = Stage.FRIEND
	_center = _friend.global_position
	Events.colony_founded.emit(_friend.display_name)
	Events.colony_stage_changed.emit(_stage, get_stage_title())
	Events.notice.emit("%s теперь ваш друг! Колония основана. Покажите ему огонь — разожгите костёр рядом." % _friend.display_name)


func _on_campfire_lit(campfire: Node) -> void:
	if campfire == null or not is_instance_valid(campfire) or not (campfire is Node3D):
		return
	if _stage < Stage.FRIEND or _stage >= Stage.COLONY:
		return
	var pos: Vector3 = (campfire as Node3D).global_position
	var anchor: Vector3 = _center
	if _friend != null and is_instance_valid(_friend):
		anchor = _friend.global_position
	if Vector2(pos.x - anchor.x, pos.z - anchor.z).length() > fire_radius:
		return
	_raise_colony(pos, campfire)


## Первый огонь колонии: деревня встаёт на месте костра, жители возвращаются.
func _raise_colony(fire_pos: Vector3, campfire: Node) -> void:
	_stage = Stage.COLONY
	var spot: Vector3 = Terrain.find_flat_spot(fire_pos.x, fire_pos.z, 12.0, 1.0, 12.0)
	var center: Vector3 = spot if spot.is_finite() else Vector3(fire_pos.x, Terrain.height_at(fire_pos.x, fire_pos.z), fire_pos.z)
	_center = center

	# Костёр игрока становится сердцем колонии — его заменяет костёр деревни.
	if campfire != null and is_instance_valid(campfire) and campfire != _dormant_village:
		var parent: Node = campfire.get_parent()
		if parent != null:
			parent.remove_child(campfire)
		campfire.queue_free()

	# Деревня встаёт на новом месте.
	if _dormant_village != null and is_instance_valid(_dormant_village):
		var village: Node3D = _dormant_village
		village.remove_from_group("keep_clear")
		village.global_position = center
		if village.has_method("refresh_ground_heights"):
			village.call("refresh_ground_heights")
		village.visible = true
		village.process_mode = Node.PROCESS_MODE_INHERIT
		village.set("grow_with_epochs", true)
		village.add_to_group("village")
		village.add_to_group("keep_clear")

	_clear_generated_around(center, clear_trees_radius)

	# Возвращаем жителей вокруг деревни.
	_return_npcs(center)

	# Друг-основатель переезжает жить в деревню (становится обычным жителем).
	if _friend != null and is_instance_valid(_friend):
		var scene: Node = get_tree().current_scene
		var npcs_root: Node = scene.get_node_or_null("World/Npcs") if scene != null else null
		if npcs_root != null and _friend.get_parent() != npcs_root:
			_friend.remove_from_group("colony_friend")
			if _friend.has_meta("origin_dynamic"):
				_friend.remove_meta("origin_dynamic")
			var old_parent: Node = _friend.get_parent()
			if old_parent != null:
				old_parent.remove_child(_friend)
			npcs_root.add_child(_friend)
			_friend.global_position = Vector3(center.x + 2.4, Terrain.height_at(center.x + 2.4, center.z - 2.0), center.z - 2.0)
			_friend.add_to_group("village_resident")
			if _friend.has_method("set_home"):
				_friend.call("set_home", _friend.global_position)
		_friend = null

	# Задания «дойти до деревни» теперь ведут к новому месту.
	if QuestManager != null and QuestManager.has_method("relocate_reach"):
		QuestManager.call("relocate_reach", Vector2(13.0, 13.0), Vector2(center.x, center.z), 80.0)

	Events.colony_campfire_lit.emit()
	Events.colony_stage_changed.emit(_stage, get_stage_title())
	Events.notice.emit("Огонь горит! Племя увидело свет и собралось у костра. Колония основана!")


## Убирает сгенерированные деревья, камни и кусты вокруг нового центра деревни.
func _clear_generated_around(center: Vector3, radius: float) -> void:
	if get_tree() == null:
		return
	var to_remove: Array = []
	for node in get_tree().get_nodes_in_group("resource_node"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		if not node.has_meta("origin_generated"):
			continue
		var p: Vector3 = (node as Node3D).global_position
		if Vector2(p.x - center.x, p.z - center.z).length() <= radius:
			to_remove.append(node)
	for node in to_remove:
		if not is_instance_valid(node):
			continue
		var parent: Node = node.get_parent()
		if parent != null:
			parent.remove_child(node)
		node.queue_free()


## Возвращает «дремлющих» жителей в мир вокруг центра колонии.
func _return_npcs(center: Vector3) -> void:
	var scene: Node = get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return
	var npcs_root: Node = scene.get_node_or_null("World/Npcs")
	if npcs_root == null:
		npcs_root = scene
	var still_dormant: Array = []
	for entry in _dormant_npcs:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var node_raw: Variant = (entry as Dictionary).get("node")
		var node: Node3D = _alive_n3d(node_raw)
		if node == null:
			continue
		var offset: Vector3 = (entry as Dictionary).get("offset", Vector3.ZERO)
		if node.get_parent() != npcs_root:
			var old_parent: Node = node.get_parent()
			if old_parent != null:
				old_parent.remove_child(node)
			npcs_root.add_child(node)
		node.process_mode = Node.PROCESS_MODE_INHERIT
		node.visible = true
		node.collision_layer = 1
		node.collision_mask = 1
		node.set_physics_process(true)
		node.add_to_group("npc")
		node.add_to_group("npc_" + String(node.get("faction")))
		node.add_to_group("keep_clear")
		node.global_position = Vector3(center.x + offset.x, Terrain.height_at(center.x + offset.x, center.z + offset.z), center.z + offset.z)
		if node.has_method("set_home"):
			node.call("set_home", node.global_position)
	_dormant_npcs = []


func _on_village_grew(_epoch_id: String, _summary: String) -> void:
	if _stage == Stage.COLONY:
		_stage = Stage.VILLAGE
		Events.colony_stage_changed.emit(_stage, get_stage_title())


func _on_npc_died(npc: Node, _killer: Node) -> void:
	if npc == _friend:
		_friend = null
	if npc != null and is_instance_valid(npc):
		var fac: Variant = npc.get("faction")
		if (typeof(fac) == TYPE_STRING or typeof(fac) == TYPE_STRING_NAME) and String(fac) == "tribe":
			_tribe_deaths += 1


## Сколько жителей племени погибло и ещё не восстановлено.
func get_tribe_deaths() -> int:
	return _tribe_deaths


## Учесть восстановленного жителя (не больше одного в день на деревню).
func consume_tribe_death() -> bool:
	if _tribe_deaths <= 0:
		return false
	_tribe_deaths -= 1
	return true


# ---------------------------------------------------------------- Лимиты НПС

func _register_npc(node: Node) -> void:
	if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
		return
	if not (node is Node3D):
		return
	if not node.is_in_group("npc"):
		return
	if not _npcs.has(node):
		_npcs.append(node)
		_npcs_dirty = true


func _sync_npcs(force: bool = false) -> void:
	if not force and _npcs_synced and not _npcs_dirty and _sync_elapsed < SYNC_TTL:
		return
	_npcs_synced = true
	_npcs_dirty = false
	_sync_elapsed = 0.0
	if not is_inside_tree() or get_tree() == null:
		_npcs = []
		return
	var fresh: Array = []
	for node in get_tree().get_nodes_in_group("npc"):
		if not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		if not (node is Node3D):
			continue
		fresh.append(node)
	_npcs = fresh


func get_limit_counts() -> Dictionary:
	if not _npcs_synced or _npcs.is_empty():
		_sync_npcs()
	var active: int = 0
	for node in _npcs:
		if is_instance_valid(node) and not node.is_queued_for_deletion():
			active += 1
	var sleeping: int = 0
	for entry in _sleeping_npcs:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var node2_raw: Variant = (entry as Dictionary).get("node")
		var node2: Node = _alive_node(node2_raw)
		if node2 != null and not node2.is_queued_for_deletion():
			sleeping += 1
	return {"active": active, "sleeping": sleeping, "total": active + sleeping, "cap": get_npc_cap()}


func get_limit_log() -> String:
	return _limit_log_text


func get_npc_cap() -> int:
	var epoch_id: String = ""
	if EpochManager != null:
		epoch_id = String(EpochManager.get_current_id())
	if _population == null:
		_population = POPULATION_DATA.new()
	return mini(int(_population.call("get_cap", epoch_id)), MAX_NPC)


func apply_npc_limits() -> void:
	if not is_inside_tree() or get_tree() == null:
		return
	var cap: int = get_npc_cap()
	var active_count: int = 0
	var total_count: int = 0
	if _npcs_synced and not _npcs_dirty and _sync_elapsed < SYNC_TTL:
		for node in _npcs:
			if is_instance_valid(node) and not node.is_queued_for_deletion():
				active_count += 1
		_prune_sleeping(cap, active_count)
		total_count = active_count + _sleeping_npcs.size()
	else:
		_sync_npcs(true)
		var active_nodes: Array = []
		for node in _npcs:
			if not is_instance_valid(node) or node.is_queued_for_deletion():
				continue
			if not (node is Node3D):
				continue
			active_nodes.append(node)
		_prune_sleeping(cap, active_nodes.size())
		active_count = active_nodes.size()
		if active_count > MAX_ACTIVE_NPC:
			var need: int = active_count - MAX_ACTIVE_NPC
			var victims: Dictionary = {}
			for node in active_nodes:
				if victims.size() >= need:
					break
				if node == _friend or node.is_in_group("colony_friend"):
					continue
				if node.is_in_group("raid_raider") or node.is_in_group("raid_burner") or node.has_meta("origin_raid"):
					continue
				if bool(node.get("trader")):
					continue
				victims[node] = true
			var before_sleep: int = _sleeping_npcs.size()
			if victims.size() < need:
				for node in active_nodes:
					if victims.size() >= need:
						break
					if victims.has(node):
						continue
					if node == _friend or node.is_in_group("colony_friend"):
						continue
					if node.is_in_group("raid_raider") or node.is_in_group("raid_burner") or node.has_meta("origin_raid"):
						continue
					victims[node] = true
			for node in victims.keys():
				if victims.has(node):
					_put_npc_to_sleep(node as Node3D)
			active_count -= _sleeping_npcs.size() - before_sleep
		var free_active: int = MAX_ACTIVE_NPC - active_count
		if free_active > 0 and not _sleeping_npcs.is_empty():
			active_count += _wake_npcs(free_active)
		total_count = active_count + _sleeping_npcs.size()
	_log_npc_limits(active_count, total_count, cap)


func _prune_sleeping(cap: int, active_count: int) -> void:
	if _sleeping_npcs.is_empty():
		return
	var kept: Array = []
	for entry in _sleeping_npcs:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var node_raw: Variant = (entry as Dictionary).get("node")
		var node: Node = _alive_node(node_raw)
		if node == null or node.is_queued_for_deletion():
			continue
		var kept_parent_raw: Variant = (entry as Dictionary).get("parent")
		if kept_parent_raw != null and not is_instance_valid(kept_parent_raw):
			(entry as Dictionary)["parent"] = null
		kept.append(entry)
	_sleeping_npcs = kept
	var excess: int = active_count + _sleeping_npcs.size() - cap
	while excess > 0 and not _sleeping_npcs.is_empty():
		var entry: Variant = _sleeping_npcs.pop_back()
		excess -= 1
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var node2_raw: Variant = (entry as Dictionary).get("node")
		var node2: Node = _alive_node(node2_raw)
		if node2 == null:
			continue
		var parent: Node = node2.get_parent()
		if parent != null:
			parent.remove_child(node2)
		node2.queue_free()


func _put_npc_to_sleep(node: Node3D) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node.is_queued_for_deletion():
		return
	var parent: Node = node.get_parent()
	if parent == null or parent == self:
		return
	var offset: Vector3 = Vector3.ZERO
	if parent is Node3D:
		offset = node.global_position - (parent as Node3D).global_position
	else:
		offset = node.global_position
	var faction: String = String(node.get("faction"))
	var village_id: String = String(node.get("village_id"))
	node.visible = false
	node.process_mode = Node.PROCESS_MODE_DISABLED
	node.remove_from_group("npc")
	node.remove_from_group("npc_" + faction)
	node.remove_from_group("keep_clear")
	node.remove_from_group("village_resident")
	node.remove_from_group("foreign_npc")
	if village_id != "":
		node.remove_from_group("fv_" + village_id)
	node.remove_from_group("saveable")
	_npcs.erase(node)
	_npcs_dirty = true
	if node.has_method("set_physics_process"):
		node.set_physics_process(false)
	node.collision_layer = 0
	node.collision_mask = 0
	parent.remove_child(node)
	add_child(node)
	node.position = offset
	_sleeping_npcs.append({"node": node, "parent": parent, "offset": offset})


func _wake_npcs(count: int) -> int:
	if count > 0:
		_npcs_dirty = true
	var woken: int = 0
	while woken < count and not _sleeping_npcs.is_empty():
		var entry: Variant = _sleeping_npcs.pop_front()
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var node_raw: Variant = (entry as Dictionary).get("node")
		var node: Node3D = _alive_n3d(node_raw)
		if node == null or node.is_queued_for_deletion():
			continue
		var saved_raw: Variant = (entry as Dictionary).get("parent")
		if saved_raw != null and not is_instance_valid(saved_raw):
			saved_raw = null
		var saved_parent: Node = _alive_node(saved_raw)
		var offset: Vector3 = (entry as Dictionary).get("offset", Vector3.ZERO)
		var target_parent: Node = null
		if saved_parent != null and saved_parent.is_inside_tree():
			target_parent = saved_parent
		if target_parent == null:
			var scene: Node = get_tree().current_scene if get_tree() != null else null
			target_parent = scene
		if target_parent == null:
			target_parent = get_tree().root
		var cur_parent: Node = node.get_parent()
		if cur_parent != null and cur_parent != target_parent:
			cur_parent.remove_child(node)
		if node.get_parent() != target_parent:
			target_parent.add_child(node)
		var world_pos: Vector3 = Vector3.ZERO
		if target_parent is Node3D:
			world_pos = (target_parent as Node3D).global_position + offset
		else:
			world_pos = offset
		node.global_position = Vector3(world_pos.x, Terrain.height_at(world_pos.x, world_pos.z), world_pos.z)
		node.process_mode = Node.PROCESS_MODE_INHERIT
		node.visible = true
		node.collision_layer = 1
		node.collision_mask = 1
		if node.has_method("set_physics_process"):
			node.set_physics_process(true)
		var faction: String = String(node.get("faction"))
		node.add_to_group("npc")
		if faction != "":
			node.add_to_group("npc_" + faction)
		node.add_to_group("keep_clear")
		if faction.begins_with("foreign_"):
			node.add_to_group("foreign_npc")
			var vid: String = String(node.get("village_id"))
			if vid != "":
				node.add_to_group("fv_" + vid)
		elif faction == "tribe":
			node.add_to_group("village_resident")
		if not faction.begins_with("foreign_"):
			node.add_to_group("saveable")
		if node.has_method("set_home"):
			node.call("set_home", node.global_position)
		_register_npc(node)
		woken += 1
	return woken


func _log_npc_limits(active_count: int, total: int, cap: int) -> void:
	if active_count == _limit_log_active and total == _limit_log_total:
		return
	_limit_log_active = active_count
	_limit_log_total = total
	_limit_log_text = "ColonyManager: НПС активно %d/%d, всего %d/%d" % [active_count, MAX_ACTIVE_NPC, total, cap]
	print(_limit_log_text)


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var alive: Array = []
	if _world_prepared and _dormant_village != null and is_instance_valid(_dormant_village) and _dormant_village.is_inside_tree():
		var npcs_root: Node = _dormant_village.get_parent().get_node_or_null("Npcs")
		if npcs_root != null:
			for child in npcs_root.get_children():
				if child is Npc and child.is_inside_tree():
					alive.append(String(child.name))
	return {
		"stage": _stage,
		"center": [_center.x, _center.y, _center.z],
		"alive": alive,
	}


func _on_game_loaded(_slot: int) -> void:
	var data: Dictionary = {}
	if SaveManager != null and SaveManager.has_method("get_last_colony_data"):
		var last: Variant = SaveManager.call("get_last_colony_data")
		if typeof(last) == TYPE_DICTIONARY:
			data = last as Dictionary
	_loaded_from_save = true
	_npcs_dirty = true
	_apply_save_data(data)


func _apply_save_data(data: Dictionary) -> void:
	# Если сохранение старое (без колонии) — ведём себя как раньше: всё на месте.
	if not data.has("stage"):
		_restore_classic_world()
		return
	if not _world_prepared:
		_prepare_world()
	_stage = clampi(int(data.get("stage", Stage.ALONE)), 0, Stage.VILLAGE)
	var c: Array = data.get("center", [0.0, 0.0, 0.0])
	if c.size() >= 3:
		_center = Vector3(float(c[0]), float(c[1]), float(c[2]))

	_friend_spawn_elapsed = 0.0
	_friend_spawned = false
	_adopt_friend_from_tree()

	if _stage >= Stage.COLONY:
		# Деревня уже стоит на месте колонии — включаем и возвращаем только выживших.
		_clear_generated_around(_center, clear_trees_radius)
		if _dormant_village != null and is_instance_valid(_dormant_village):
			_dormant_village.global_position = _center
			_dormant_village.visible = true
			_dormant_village.process_mode = Node.PROCESS_MODE_INHERIT
			_dormant_village.set("grow_with_epochs", true)
			if not _dormant_village.is_in_group("village"):
				_dormant_village.add_to_group("village")
		var alive_list: Array = data.get("alive", [])
		_return_npcs_filtered(_center, alive_list)
		_clear_colony_fast_travel()
		Events.colony_stage_changed.emit(_stage, get_stage_title())


## Колония уже поднята до загрузки: объекты, которые сохранялись как «поставленные»,
## могли уехать в новую точку — убираем старые копии деревни, если они разъехались.
func _clear_colony_fast_travel() -> void:
	# Ничего удалять не нужно: деревня — статический объект сцены и переезжает целиком.
	pass


## Возвращает жителей, но только тех, кто был жив в сохранении; остальных отпускаем.
func _return_npcs_filtered(center: Vector3, alive_list: Array) -> void:
	if alive_list.is_empty():
		# Старое сохранение без списка — возвращаем всех.
		_return_npcs(center)
		return
	var keep: Array = []
	for entry in _dormant_npcs:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var node_raw: Variant = (entry as Dictionary).get("node")
		var node: Node3D = _alive_n3d(node_raw)
		if node == null:
			continue
		if alive_list.has(String(node.name)):
			keep.append(entry)
		else:
			node.queue_free()
	_dormant_npcs = keep
	_return_npcs(center)


## Старое сохранение (до колонии): возвращаем деревню и жителей на прежнее место.
func _restore_classic_world() -> void:
	_stage = Stage.VILLAGE
	if _dormant_village != null and is_instance_valid(_dormant_village):
		_dormant_village.visible = true
		_dormant_village.process_mode = Node.PROCESS_MODE_INHERIT
		_dormant_village.set("grow_with_epochs", true)
		if not _dormant_village.is_in_group("village"):
			_dormant_village.add_to_group("village")
		_center = _dormant_village.global_position
	_return_npcs(_center)
	if _friend != null and is_instance_valid(_friend) and _friend.get_parent() == null:
		# Друг-одиночка в старом сохранении не нужен — жители уже есть.
		_friend.queue_free()
		_friend = null


static func _alive_node(raw: Variant) -> Node:
	if raw != null and is_instance_valid(raw):
		return raw as Node
	return null


static func _alive_n3d(raw: Variant) -> Node3D:
	if raw != null and is_instance_valid(raw):
		return raw as Node3D
	return null
