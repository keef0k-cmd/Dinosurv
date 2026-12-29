class_name BuildManager
extends Node3D
## Менеджер строительства: режим, призрак, занятые клетки, постановка элементов, связи сокетов.
## Ввод обрабатывает player.gd и зовёт enter/exit/rotate/try_place/update_preview.

const BuildData := preload("res://data/build/build_data.gd")
const BuildGridScript := preload("res://modules/build/build_grid.gd")

const GROUND_SCENES: Dictionary = {&"shalash": &"shelter", &"campfire": &"campfire", &"workbench": &"workbench", &"bed": &"bed"}
const BUILD_ID_META: String = "origin_build_id"
const BUILD_MANAGED_META: String = "origin_build_managed"
const DYNAMIC_META: String = "origin_dynamic"
const SCENE_META: String = "origin_scene_path"
const ITEM_META: String = "origin_item_id"

var _active_id: StringName = &""
var _rot_steps: int = 0
var _occupied: Dictionary = {}
var _pieces_by_cell: Dictionary = {}
var _last_reason: String = ""
var _last_valid: bool = false
var _pieces: Array[Node] = []
var _links: Dictionary = {}
var _piece_sockets: Dictionary = {}
var _preview_cell: Vector2i = Vector2i.ZERO
var _preview_valid: bool = false
var _preview_pos: Vector3 = Vector3.ZERO
var _valid_id: StringName = &""
var _valid_cell: Vector2i = Vector2i.ZERO
var _valid_rot: int = 0
var _ghost: BuildGhost = null


func _ready() -> void:
	add_to_group("build_manager")
	_ghost = BuildGhost.new()
	_ghost.name = "Ghost"
	add_child(_ghost)
	_ghost.hide_ghost()


func is_build_mode() -> bool:
	return _active_id != &""


func active_id() -> StringName:
	return _active_id


func is_preview_valid() -> bool:
	return _preview_valid


func preview_rot() -> int:
	return _rot_steps


func enter_build_mode(piece_id: StringName = &"foundation") -> bool:
	if not BuildData.has_element(piece_id):
		return false
	_active_id = piece_id
	_rot_steps = 0
	_preview_valid = false
	_last_reason = ""
	_last_valid = false
	if _ghost != null:
		_ghost.rotate_to(_rot_steps)
		_ghost.hide_ghost()
	return true


func suspend_preview() -> void:
	if _ghost != null:
		_ghost.hide_ghost()


func exit_build_mode() -> void:
	_active_id = &""
	_rot_steps = 0
	_preview_valid = false
	_last_reason = ""
	_last_valid = false
	if _ghost != null:
		_ghost.hide_ghost()


func rotate_preview() -> void:
	if _active_id == &"":
		return
	_rot_steps = (_rot_steps + 1) % 4
	_preview_valid = false
	_last_reason = ""
	_last_valid = false
	if _ghost != null:
		_ghost.rotate_to(_rot_steps)
		_ghost.set_preview(false)


func update_preview(aim_point: Vector3) -> void:
	if _active_id == &"" or _ghost == null:
		return
	if not aim_point.is_finite():
		_preview_valid = false
		_last_reason = ""
		_last_valid = false
		_ghost.hide_ghost()
		return
	var element: Dictionary = BuildData.get_element(_active_id)
	_preview_cell = BuildGridScript.cell_of(aim_point.x, aim_point.z)
	if _is_ground_piece(_active_id):
		_preview_pos = Vector3(aim_point.x, Terrain.height_at(aim_point.x, aim_point.z), aim_point.z)
	else:
		var footprint: Vector2i = element.get("footprint", Vector2i.ONE)
		var cells: Array[Vector2i] = BuildGridScript.cells_for(footprint, _preview_cell, _rot_steps)
		_preview_pos = _center_of_cells(cells)
	_ghost.global_position = _preview_pos
	if not _ghost.visible:
		_ghost.show_piece(element, _active_id)
	_ghost.rotate_to(_rot_steps)
	_preview_valid = _check_valid(_active_id, _preview_cell, _rot_steps, aim_point)
	_valid_id = _active_id
	_valid_cell = _preview_cell
	_valid_rot = _rot_steps
	_ghost.set_preview(_preview_valid)


func try_place() -> bool:
	if _active_id == &"":
		return false
	if not _preview_valid:
		if _last_reason != "":
			Events.action_failed.emit(_last_reason)
		return false
	if _valid_id != _active_id or _valid_cell != _preview_cell or _valid_rot != _rot_steps:
		if _last_reason != "":
			Events.action_failed.emit(_last_reason)
		return false
	var player: Node = _player()
	if player == null:
		return false
	var element: Dictionary = BuildData.get_element(_active_id)
	var inventory: Variant = player.get("inventory")
	if inventory == null:
		return false
	var cost: Dictionary = element.get("cost", {})
	var ground: bool = _is_ground_piece(_active_id)
	var scene_path: String = ""
	if ground:
		scene_path = ItemDB.get_place_scene(GROUND_SCENES[_active_id])
		if scene_path == "" or not ResourceLoader.exists(scene_path):
			return false
	for raw_id in cost.keys():
		if not bool(inventory.call("has_item", StringName(String(raw_id)), int(cost[raw_id]))):
			if _last_reason != "":
				Events.action_failed.emit(_last_reason)
			return false
	var removed: Array = []
	for raw_id in cost.keys():
		var ok: bool = bool(inventory.call("remove_item", StringName(String(raw_id)), int(cost[raw_id])))
		if not ok:
			_refund_paid(inventory, removed)
			return false
		removed.append({"id": StringName(String(raw_id)), "count": int(cost[raw_id])})
	if ground:
		var scene: PackedScene = load(scene_path) as PackedScene
		if scene == null:
			_refund_paid(inventory, removed)
			return false
		var build_node: Node3D = scene.instantiate() as Node3D
		if build_node == null:
			_refund_paid(inventory, removed)
			return false
		build_node.set_meta(DYNAMIC_META, true)
		build_node.set_meta(SCENE_META, scene_path)
		build_node.set_meta(BUILD_MANAGED_META, true)
		build_node.set_meta(BUILD_ID_META, String(_active_id))
		add_child(build_node)
		build_node.global_position = _preview_pos
		build_node.rotation.y = float(_rot_steps) * PI * 0.5
		_occupied[_preview_cell] = _active_id
		_pieces_by_cell[_preview_cell] = build_node
		_pieces.append(build_node)
		_preview_valid = false
		_ghost.hide_ghost()
		Events.building_placed.emit(build_node)
		return true

	var piece: BuildPiece = BuildPiece.new()
	piece.setup(_active_id, _preview_cell, _rot_steps)
	add_child(piece)
	piece.global_position = _preview_pos
	var cells: Array[Vector2i] = BuildGridScript.cells_for(element.get("footprint", Vector2i.ONE), _preview_cell, _rot_steps)
	for c in cells:
		_occupied[c] = _active_id
		_pieces_by_cell[c] = piece
	_pieces.append(piece)
	_register_sockets(piece)
	_connect_sockets(piece)
	_preview_valid = false
	_ghost.hide_ghost()
	Events.building_placed.emit(piece)
	return true


func _refund_paid(inventory: Variant, removed: Array) -> void:
	for paid in removed:
		if not bool(inventory.call("add_item", paid["id"], int(paid["count"]))):
			push_warning("BuildManager: не удалось вернуть %s x%d" % [String(paid["id"]), int(paid["count"])])


func has_build_at(cell: Vector2i) -> bool:
	return _occupied.has(cell) or _pieces_by_cell.has(cell)


func get_save_data() -> Array:
	var result: Array = []
	for node in _pieces:
		if node == null or not is_instance_valid(node):
			continue
		var id: StringName = &""
		var cell: Vector2i = Vector2i.ZERO
		var rot: int = 0
		if node is BuildPiece:
			var piece: BuildPiece = node as BuildPiece
			id = piece.piece_id
			cell = piece.cell
			rot = posmod(piece.rot_steps, 4)
		elif node is Node3D:
			var n3: Node3D = node as Node3D
			id = StringName(String(node.get_meta(BUILD_ID_META, "")))
			cell = BuildGridScript.cell_of(n3.global_position.x, n3.global_position.z)
			rot = posmod(int(round(n3.rotation.y / (PI * 0.5))), 4)
		if id == &"":
			continue
		var entry: Dictionary = {"id": String(id), "cell": [cell.x, cell.y], "rot": rot}
		if node is BuildPiece:
			var piece: BuildPiece = node as BuildPiece
			entry["hp"] = maxf(0.1, snappedf(piece.hp, 0.1)) if piece.hp > 0.0 else 0.0
			var extra: Dictionary = piece.get_extra_state()
			for key in extra.keys():
				entry[key] = extra[key]
		elif (node as Node).has_method("get_hp"):
			var hp_cur: float = float(node.call("get_hp"))
			entry["hp"] = maxf(0.1, snappedf(hp_cur, 0.1)) if hp_cur > 0.0 else 0.0
		if _is_ground_piece(id) and node is Node3D:
			var n3g: Node3D = node as Node3D
			entry["pos"] = [n3g.global_position.x, n3g.global_position.z]
		result.append(entry)
	return result


func restore(builds: Array) -> void:
	clear_builds()
	for entry_raw in builds:
		if typeof(entry_raw) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_raw
		var saved_hp: float = -1.0
		if entry.has("hp"):
			var hp_raw: Variant = entry.get("hp")
			if hp_raw != null:
				if not (hp_raw is float or hp_raw is int):
					continue
				saved_hp = float(hp_raw)
				if saved_hp <= 0.0:
					continue
		var id: StringName = StringName(String(entry.get("id", "")))
		if not BuildData.has_element(id):
			continue
		var cell_raw: Variant = entry.get("cell", null)
		var parsed: Variant = _parse_cell(cell_raw)
		if parsed == null:
			continue
		var cell: Vector2i = parsed
		if _occupied.has(cell) or _pieces_by_cell.has(cell):
			continue
		var rot: int = posmod(int(entry.get("rot", 0)), 4)
		var element: Dictionary = BuildData.get_element(id)
		var dup_cells: Array[Vector2i] = []
		if not _is_ground_piece(id):
			dup_cells = BuildGridScript.cells_for(element.get("footprint", Vector2i.ONE), cell, rot)
		var overlapped: bool = false
		for c in dup_cells:
			if _occupied.has(c) or _pieces_by_cell.has(c):
				overlapped = true
				break
		if overlapped:
			continue
		if _is_ground_piece(id):
			var scene_path: String = ItemDB.get_place_scene(GROUND_SCENES[id])
			if scene_path == "" or not ResourceLoader.exists(scene_path):
				continue
			var packed: PackedScene = load(scene_path) as PackedScene
			if packed == null:
				continue
			var build_node: Node3D = packed.instantiate() as Node3D
			if build_node == null:
				continue
			build_node.set_meta(DYNAMIC_META, true)
			build_node.set_meta(SCENE_META, scene_path)
			build_node.set_meta(BUILD_MANAGED_META, true)
			build_node.set_meta(BUILD_ID_META, String(id))
			add_child(build_node)
			var spawn_pos: Vector3 = BuildGridScript.cell_center(cell)
			var saved_pos: Variant = entry.get("pos", null)
			if saved_pos is Array and (saved_pos as Array).size() >= 2:
				var arr_pos: Array = saved_pos as Array
				var px: Variant = _to_num(arr_pos[0])
				var pz: Variant = _to_num(arr_pos[1])
				if px != null and pz != null and is_finite(float(px)) and is_finite(float(pz)):
					spawn_pos = Vector3(float(px), Terrain.height_at(float(px), float(pz)), float(pz))
			build_node.global_position = spawn_pos
			build_node.rotation.y = float(rot) * PI * 0.5
			if saved_hp > 0.0 and build_node.has_method("set_hp"):
				build_node.call("set_hp", saved_hp)
			_occupied[cell] = id
			_pieces_by_cell[cell] = build_node
			_pieces.append(build_node)
		else:
			var piece: BuildPiece = BuildPiece.new()
			piece.setup(id, cell, rot)
			add_child(piece)
			piece.global_position = BuildGridScript.cell_center(cell)
			if saved_hp > 0.0:
				piece.set_hp(saved_hp)
			piece.apply_extra_state(entry)
			for c in dup_cells:
				_occupied[c] = id
				_pieces_by_cell[c] = piece
			_pieces.append(piece)
	for node in _pieces:
		if node is BuildPiece:
			_register_sockets(node as BuildPiece)
	for node in _pieces:
		if node is BuildPiece:
			_connect_sockets(node as BuildPiece)
	_preview_valid = false
	_last_reason = ""
	_last_valid = false


func remove_piece(cell: Vector2i) -> bool:
	var node: Node = _pieces_by_cell.get(cell, null) as Node
	if node == null or not is_instance_valid(node):
		return false
	return _detach_node(node, true)


func remove_dynamic_near(point: Vector3, radius: float = 2.0) -> bool:
	var best: Node = null
	var best_id: String = ""
	var best_dist: float = radius
	var ground_y: float = Terrain.height_at(point.x, point.z)
	for raw_node in get_tree().get_nodes_in_group("saveable"):
		if not (raw_node is Node3D):
			continue
		var candidate: Node3D = raw_node as Node3D
		if not is_instance_valid(candidate) or candidate.is_queued_for_deletion():
			continue
		if not candidate.has_meta(DYNAMIC_META) or not bool(candidate.get_meta(DYNAMIC_META)):
			continue
		if candidate.has_meta(BUILD_MANAGED_META) and bool(candidate.get_meta(BUILD_MANAGED_META)):
			continue
		if not candidate.has_meta(SCENE_META):
			continue
		var dist: float = Vector2(candidate.global_position.x - point.x, candidate.global_position.z - point.z).length()
		if dist > best_dist:
			continue
		if absf(candidate.global_position.y - ground_y) > 2.5:
			continue
		var scene_path: String = String(candidate.get_meta(SCENE_META))
		var item_id: String = String(candidate.get_meta(ITEM_META, ""))
		if item_id == "":
			if _is_ground_scene(scene_path):
				continue
			for raw_id in ItemDB.get_all_ids():
				if ItemDB.get_place_scene(StringName(String(raw_id))) == scene_path:
					item_id = String(raw_id)
					break
		if item_id == "":
			continue
		best_dist = dist
		best = candidate
		best_id = item_id
	if best == null:
		Events.action_failed.emit("Нечего сносить")
		return false
	var player: Node = _player()
	if player == null:
		Events.action_failed.emit("Нужен инвентарь для сноса")
		return false
	var inventory: Variant = player.get("inventory")
	if inventory == null:
		Events.action_failed.emit("Нужен инвентарь для сноса")
		return false
	var storage: Variant = null
	if best.has_method("get_storage"):
		storage = best.call("get_storage")
	if storage != null:
		var total: int = 0
		if storage.has_method("get_total_count"):
			total = int(storage.call("get_total_count"))
		elif storage.has_method("get_all"):
			var data: Variant = storage.call("get_all")
			total = (data as Dictionary).size() if data is Dictionary else 0
		if total > 0:
			Events.action_failed.emit("В сундуке есть предметы")
			return false
	if not bool(inventory.call("add_item", StringName(best_id), 1)):
		Events.action_failed.emit("В инвентаре нет места для сноса")
		return false
	Events.building_removed.emit(best)
	best.queue_free()
	return true


func _is_ground_scene(scene_path: String) -> bool:
	for raw_id in GROUND_SCENES.values():
		if ItemDB.get_place_scene(StringName(String(raw_id))) == scene_path:
			return true
	return false


func destroy_piece(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	if not _pieces.has(node):
		if node.get_parent() != null:
			node.get_parent().remove_child(node)
		node.queue_free()
		return false
	return _detach_node(node, false)


func _detach_node(node: Node, refund: bool) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	var node_max: float = 0.0
	var node_hp: float = 0.0
	var raw_max: Variant = node.get("max_hp")
	var raw_hp: Variant = node.get("hp")
	if (raw_max is float or raw_max is int) and (raw_hp is float or raw_hp is int):
		node_max = float(raw_max)
		node_hp = float(raw_hp)
	var element_id: StringName = &""
	var cells: Array[Vector2i] = []
	if node is BuildPiece:
		var piece: BuildPiece = node as BuildPiece
		element_id = piece.piece_id
		var element: Dictionary = BuildData.get_element(element_id)
		cells = BuildGridScript.cells_for(element.get("footprint", Vector2i.ONE), piece.cell, piece.rot_steps)
	else:
		element_id = StringName(String(node.get_meta(BUILD_ID_META, "")))
		if element_id == &"" or not BuildData.has_element(element_id):
			push_warning("BuildManager: у постройки без меты %s не найден id (%s)" % [BUILD_ID_META, node.name])
			var scene_path: String = String(node.get_meta(SCENE_META, ""))
			for raw_id in GROUND_SCENES.keys():
				if ItemDB.get_place_scene(GROUND_SCENES[raw_id]) == scene_path:
					element_id = raw_id
					break
		for c in _pieces_by_cell.keys():
			if _pieces_by_cell[c] == node:
				cells.append(c)
	Events.building_removed.emit(node)
	for c in cells:
		_occupied.erase(c)
		if _pieces_by_cell.get(c, null) == node:
			_pieces_by_cell.erase(c)
	for c in _pieces_by_cell.keys():
		if _pieces_by_cell[c] == node and not cells.has(c):
			_pieces_by_cell.erase(c)
	_pieces.erase(node)
	for sock_key in _piece_sockets.keys():
		var info: Dictionary = _piece_sockets[sock_key]
		if info.get("piece", null) == node:
			_piece_sockets.erase(sock_key)
	var prefix: String = str(node.get_instance_id()) + "|"
	var dropped_links: Dictionary = {}
	for link_key in _links.keys():
		var k: String = String(link_key)
		if k.begins_with(prefix):
			dropped_links[String(_links[link_key])] = true
			_links.erase(link_key)
		elif String(_links[link_key]).begins_with(prefix):
			dropped_links[k] = true
			_links.erase(link_key)
	for other_key in dropped_links.keys():
		var parts: PackedStringArray = String(other_key).split("|", true, 1)
		if parts.size() < 2:
			continue
		var other_id: int = int(parts[0])
		for other in _pieces:
			if other is BuildPiece and is_instance_valid(other) and other.get_instance_id() == other_id:
				(other as BuildPiece).set_socket_connected(StringName(parts[1]), false)
				break
	if node.get_parent() != null:
		node.get_parent().remove_child(node)
	node.queue_free()
	if refund and element_id != &"" and BuildData.has_element(element_id):
		var player: Node = _player()
		var inventory: Variant = player.get("inventory") if player != null else null
		if inventory != null:
			var refund_map: Dictionary = BuildData.refund_of(BuildData.get_element(element_id))
			var ratio: float = 1.0
			if node_max > 0.0:
				ratio = clampf(node_hp / node_max, 0.0, 1.0)
			for raw_id in refund_map.keys():
				var n: int = int(floor(float(refund_map[raw_id]) * ratio))
				if n <= 0:
					continue
				if not bool(inventory.call("add_item", StringName(String(raw_id)), n)):
					push_warning("BuildManager: не удалось вернуть %s x%d" % [String(raw_id), n])
	_preview_valid = false
	_last_reason = ""
	_last_valid = false
	return true


func _to_num(raw: Variant) -> Variant:
	if raw is int or raw is float:
		return float(raw)
	if raw is String:
		var text: String = String(raw).strip_edges()
		if text.is_valid_float():
			return float(text)
	return null


func _parse_cell(raw: Variant) -> Variant:
	if raw is Vector2i:
		return raw as Vector2i
	if raw is Vector2:
		var v2: Vector2 = raw as Vector2
		return Vector2i(roundi(v2.x), roundi(v2.y))
	if raw is Array:
		var arr: Array = raw
		if arr.size() >= 2:
			var nx: Variant = _to_num(arr[0])
			var nz: Variant = _to_num(arr[1])
			if nx != null and nz != null and is_finite(float(nx)) and is_finite(float(nz)):
				return Vector2i(roundi(float(nx)), roundi(float(nz)))
	if raw is String:
		var text: String = String(raw).strip_edges()
		text = text.trim_prefix("(").trim_suffix(")")
		var parts: PackedStringArray = text.split(",")
		if parts.size() >= 2:
			var sx: Variant = _to_num(parts[0])
			var sz: Variant = _to_num(parts[1])
			if sx != null and sz != null and is_finite(float(sx)) and is_finite(float(sz)):
				return Vector2i(roundi(float(sx)), roundi(float(sz)))
	return null


func clear_builds() -> void:
	for piece in _pieces:
		if piece != null and is_instance_valid(piece):
			if piece.get_parent() != null:
				piece.get_parent().remove_child(piece)
			piece.queue_free()
	_pieces.clear()
	_occupied.clear()
	_pieces_by_cell.clear()
	_links.clear()
	_piece_sockets.clear()
	_preview_valid = false
	_last_reason = ""
	_last_valid = false


func socket_links_count() -> int:
	return _links.size() >> 1


func last_reason() -> String:
	return _last_reason


func last_valid() -> bool:
	return _last_valid


func _is_ground_piece(piece_id: StringName) -> bool:
	return GROUND_SCENES.has(piece_id)


func _check_valid(piece_id: StringName, cell: Vector2i, rot_steps: int, aim_point: Vector3) -> bool:
	var player: Node = _player()
	var player_pos: Vector3 = Vector3.INF
	var has_item: Callable = Callable()
	if player != null and player is Node3D:
		player_pos = (player as Node3D).global_position
		var inventory: Variant = player.get("inventory")
		if inventory != null and inventory is InventoryComponent:
			has_item = Callable(inventory, "has_item")
	var result: Dictionary = BuildValidator.validate(
		piece_id,
		cell,
		rot_steps,
		aim_point,
		_occupied,
		_pieces_by_cell,
		player_pos,
		has_item
	)
	_last_reason = String(result.get("reason", ""))
	_last_valid = bool(result.get("ok", false))
	return _last_valid


func _register_sockets(piece: BuildPiece) -> void:
	if not _is_edge_piece(piece):
		return
	for sock in piece.sockets:
		var socket_name: StringName = sock.get("name", &"")
		var cell: Vector2i = sock.get("cell", Vector2i.ZERO)
		var index: int = _piece_sockets.size()
		_piece_sockets[Vector3i(cell.x, cell.y, index)] = {
			"piece": piece,
			"name": socket_name,
			"cell": cell,
			"pos": sock.get("pos", BuildGridScript.cell_center(cell)),
			"dir": BuildGridScript.socket_dir(socket_name, piece.rot_steps),
		}


func _is_edge_piece(piece: BuildPiece) -> bool:
	var element: Dictionary = BuildData.get_element(piece.piece_id)
	return String(element.get("socket", "")) == "edge"


func _connect_sockets(piece: BuildPiece) -> void:
	if not _is_edge_piece(piece):
		return
	for sock in piece.sockets:
		var socket_name: StringName = sock.get("name", &"")
		var dir: Vector2i = BuildGridScript.socket_dir(socket_name, piece.rot_steps)
		if dir == Vector2i.ZERO:
			continue
		var sock_pos: Vector3 = sock.get("pos", Vector3.ZERO)
		var target: Vector3 = sock_pos + Vector3(float(dir.x), 0.0, float(dir.y)) * BuildGridScript.GRID
		for key in _piece_sockets.keys():
			var info: Dictionary = _piece_sockets[key]
			var other: BuildPiece = info.get("piece") as BuildPiece
			if other == null or other == piece:
				continue
			var other_pos: Vector3 = info.get("pos", Vector3.ZERO)
			if absf(other_pos.x - target.x) > 0.6 or absf(other_pos.z - target.z) > 0.6:
				continue
			if absf(other_pos.y - sock_pos.y) > BuildGridScript.MAX_CONNECT_DY:
				continue
			var other_dir: Vector2i = info.get("dir", Vector2i.ZERO)
			if other_dir != -dir:
				continue
			var other_name: StringName = info.get("name", &"")
			_connect(piece, socket_name, other, other_name)
			break


func _connect(piece: BuildPiece, socket_name: StringName, other: BuildPiece, other_socket: StringName) -> void:
	var key_a: String = "%s|%s" % [str(piece.get_instance_id()), String(socket_name)]
	var key_b: String = "%s|%s" % [str(other.get_instance_id()), String(other_socket)]
	_links[key_a] = key_b
	_links[key_b] = key_a
	piece.set_socket_connected(socket_name, true)
	other.set_socket_connected(other_socket, true)


func _player() -> Node:
	return get_tree().get_first_node_in_group("player")


func _center_of_cells(cells: Array[Vector2i]) -> Vector3:
	if cells.is_empty():
		return Vector3.ZERO
	var sum: Vector2 = Vector2.ZERO
	for c in cells:
		var center: Vector3 = BuildGridScript.cell_center(c)
		sum += Vector2(center.x, center.z)
	var avg: Vector2 = sum / float(cells.size())
	return Vector3(avg.x, Terrain.height_at(avg.x, avg.y), avg.y)
