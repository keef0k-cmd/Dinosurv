class_name BuildValidator
extends RefCounted
## Статические проверки постановки элемента строительства (читают группы сцены: water, resource_node, keep_clear).
## Возвращает {"ok": bool, "reason": String}; reason — короткая причина отказа для HUD/action_failed.

const BuildData := preload("res://data/build/build_data.gd")
const BuildGridScript := preload("res://modules/build/build_grid.gd")

const PLACE_DISTANCE: float = 8.0
const MAX_AIM_HEIGHT_DELTA: float = 3.0
const MAX_FLAT_DELTA: float = 1.0
const GROUND_FLAT_RADIUS: float = 1.0
const OBSTACLE_DEDUP: float = 0.1
const FOUNDATION_OFFSETS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

## Препятствия XZ от деревень (хижины, станции): {"node": Node, "center": Vector3, "radius": float}.
static var _obstacles: Array[Dictionary] = []


static func register_obstacle(node: Node, center: Vector3, radius: float) -> void:
	if node == null or not is_instance_valid(node):
		return
	var alive: Array[Dictionary] = []
	for entry in _obstacles:
		var existing: Variant = entry.get("node", null)
		if existing == null or not is_instance_valid(existing):
			continue
		alive.append(entry)
	_obstacles = alive
	for entry in _obstacles:
		if Vector2(entry["center"].x - center.x, entry["center"].z - center.z).length() < OBSTACLE_DEDUP:
			return
	_obstacles.append({"node": node, "center": center, "radius": radius})


static func clear_obstacles() -> void:
	_obstacles.clear()


static func obstacle_count() -> int:
	var valid: Array[Dictionary] = []
	for entry in _obstacles:
		var node: Variant = entry.get("node", null)
		if node != null and is_instance_valid(node):
			valid.append(entry)
	_obstacles = valid
	return _obstacles.size()


static func validate(
	piece_id: StringName,
	cell: Vector2i,
	rot_steps: int,
	aim_point: Vector3,
	occupied: Dictionary,
	pieces_by_cell: Dictionary,
	player_pos: Vector3,
	has_item: Callable,
	edge_occupied: Dictionary = {},
	anchor: Dictionary = {}
) -> Dictionary:
	if not aim_point.is_finite():
		return _fail("Нет цели")
	if CaveManager.is_inside() or CaveManager.is_inside_cave(aim_point):
		return _fail("В пещере")
	var groups: Dictionary = {}
	var element: Dictionary = BuildData.get_element(piece_id)
	if element.is_empty():
		return _fail("Нет элемента")
	var attach: String = String(element.get("attach", ""))
	if attach == "top" and anchor.is_empty():
		return _fail("Нет опоры — нужны стены")
	if player_pos.distance_to(aim_point) > PLACE_DISTANCE:
		return _fail("Слишком далеко")
	if attach == "top":
		var top_pos: Vector3 = anchor.get("pos", Vector3.ZERO)
		var top_key_v: Variant = anchor.get("key", null)
		if top_key_v != null and edge_occupied.has(top_key_v):
			return _fail(_busy_edge_reason(edge_occupied[top_key_v]))
		var top_ground: float = Terrain.height_at(top_pos.x, top_pos.z)
		var top_ground_pos: Vector3 = Vector3(top_pos.x, top_ground, top_pos.z)
		if top_ground < Terrain.SEA_LEVEL or _is_underwater(top_ground_pos, _group_lazy(groups, "water")):
			return _fail("Вода")
		if Terrain.river_mask_at(top_pos.x, top_pos.z) > 0.1:
			return _fail("Русло реки")
		if _has_resource_near(top_ground_pos, 1.0, 0.0, _group_lazy(groups, "resource_node")):
			return _fail("Здесь дерево/камень")
		if _is_in_obstacle(top_pos, BuildGridScript.GRID * 0.5):
			return _fail("Рядом деревня")
		if _is_in_keep_clear(top_pos, 0.0, _group_lazy(groups, "keep_clear")):
			return _fail("Рядом деревня")
		if not _has_cost(element, has_item):
			return _fail("Не хватает материалов")
		return {"ok": true, "reason": ""}
	if attach != "edge" and attach != "top" and absf(aim_point.y - Terrain.height_at(aim_point.x, aim_point.z)) > MAX_AIM_HEIGHT_DELTA:
		return _fail("Слишком высоко")
	if attach == "edge":
		if anchor.is_empty():
			return _fail("Нет опоры — поставьте на край фундамента")
		var edge_pos: Vector3 = anchor.get("pos", Vector3.ZERO)
		var occupied_at_edge: bool = anchor.has("key") and edge_occupied.has(anchor["key"])
		if occupied_at_edge:
			return _fail(_busy_edge_reason(edge_occupied[anchor["key"]]))
		var edge_ground: float = Terrain.height_at(edge_pos.x, edge_pos.z)
		var edge_ground_pos: Vector3 = Vector3(edge_pos.x, edge_ground, edge_pos.z)
		if edge_ground < Terrain.SEA_LEVEL or _is_underwater(edge_ground_pos, _group_lazy(groups, "water")):
			return _fail("Вода")
		if Terrain.river_mask_at(edge_pos.x, edge_pos.z) > 0.1:
			return _fail("Русло реки")
		if _has_resource_near(edge_pos, 1.0, 0.0, _group_lazy(groups, "resource_node")):
			return _fail("Здесь дерево/камень")
		if _is_in_obstacle(edge_pos, BuildGridScript.GRID * 0.5):
			return _fail("Рядом деревня")
		if _is_in_keep_clear(edge_pos, 0.0, _group_lazy(groups, "keep_clear")):
			return _fail("Рядом деревня")
		if not _has_cost(element, has_item):
			return _fail("Не хватает материалов")
		return {"ok": true, "reason": ""}
	var socket_kind: String = String(element.get("socket", ""))
	var ground_piece: bool = BuildManager.GROUND_SCENES.has(piece_id)
	if ground_piece:
		if occupied.has(cell):
			return _fail("Занято")
		var ground_h: float = Terrain.height_at(aim_point.x, aim_point.z)
		var ground_pos: Vector3 = Vector3(aim_point.x, ground_h, aim_point.z)
		if ground_h < Terrain.SEA_LEVEL or _is_underwater(ground_pos, _group_lazy(groups, "water")):
			return _fail("Вода")
		if Terrain.river_mask_at(aim_point.x, aim_point.z) > 0.1:
			return _fail("Русло реки")
		if not Terrain.is_flat(aim_point.x, aim_point.z, GROUND_FLAT_RADIUS, MAX_FLAT_DELTA):
			return _fail("Слишком крутой склон")
		if _has_resource_near(ground_pos, 1.2, 0.0, _group_lazy(groups, "resource_node")):
			return _fail("Здесь дерево/камень")
		var ground_extra: float = 0.5 * maxf(float(element.get("size", Vector3.ONE).x), float(element.get("size", Vector3.ONE).z))
		if _is_in_obstacle(ground_pos, ground_extra):
			return _fail("Рядом деревня")
		if _is_in_keep_clear(ground_pos, 0.0, _group_lazy(groups, "keep_clear")):
			return _fail("Рядом деревня")
	else:
		var footprint: Vector2i = element.get("footprint", Vector2i.ONE)
		var cells: Array[Vector2i] = BuildGridScript.cells_for(footprint, cell, rot_steps)
		for c in cells:
			if occupied.has(c):
				return _fail("Занято")
		var center: Vector3 = _cells_center(cells)
		if center.y < Terrain.SEA_LEVEL or _is_underwater(center, _group_lazy(groups, "water")):
			return _fail("Вода")
		for c in cells:
			var c_pos: Vector3 = BuildGridScript.cell_center(c)
			if Terrain.river_mask_at(c_pos.x, c_pos.z) > 0.1:
				return _fail("Русло реки")
		var radius: float = maxf(float(footprint.x), float(footprint.y)) * BuildGridScript.GRID * 0.5
		if Terrain.flat_delta(center.x, center.z, radius) > MAX_FLAT_DELTA:
			return _fail("Слишком крутой склон")
		for c in cells:
			var cell_center: Vector3 = BuildGridScript.cell_center(c)
			if _has_resource_near(cell_center, 1.0, 0.6, _group_lazy(groups, "resource_node")):
				return _fail("Здесь дерево/камень")
		var footprint_extra: float = maxf(float(footprint.x), float(footprint.y)) * BuildGridScript.GRID * 0.5
		if _is_in_obstacle(center, footprint_extra):
			return _fail("Рядом деревня")
		for c in cells:
			if _is_in_obstacle(BuildGridScript.cell_center(c), BuildGridScript.GRID * 0.5):
				return _fail("Рядом деревня")
		if _is_in_keep_clear(center, radius, _group_lazy(groups, "keep_clear")):
			return _fail("Рядом деревня")
		if String(element.get("requires", "")) == "foundation" and not _has_foundation(cells, pieces_by_cell):
			return _fail("Нужен фундамент")
		if socket_kind == "edge" and not _has_edge_support(piece_id, cell, rot_steps, pieces_by_cell):
			return _fail("Нужен сосед или опора")
	if not _has_cost(element, has_item):
		return _fail("Не хватает материалов")
	return {"ok": true, "reason": ""}


static func _busy_edge_reason(occupant: Variant) -> String:
	var occ_node: Variant = occupant
	if occupant is Dictionary:
		occ_node = (occupant as Dictionary).get("node", null)
	if occ_node is BuildPiece:
		var occ_id: StringName = (occ_node as BuildPiece).piece_id
		var occ_el: Dictionary = BuildData.get_element(occ_id)
		var title: String = String(occ_el.get("title", ""))
		if title != "":
			return "Занято: " + title
	return "Занято"


static func _fail(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}


static func _group_nodes(group: String) -> Array:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return []
	return tree.get_nodes_in_group(group)


static func _group_lazy(groups: Dictionary, group: String) -> Array:
	if not groups.has(group):
		groups[group] = _group_nodes(group)
	return groups[group] as Array


static func _has_cost(element: Dictionary, has_item: Callable) -> bool:
	var cost: Dictionary = element.get("cost", {})
	if cost.is_empty():
		return true
	if not has_item.is_valid():
		return false
	for raw_id in cost:
		if not bool(has_item.call(StringName(String(raw_id)), int(cost[raw_id]))):
			return false
	return true


static func _is_underwater(point: Vector3, waters: Array) -> bool:
	for node in waters:
		if node == null or not is_instance_valid(node):
			continue
		if node.has_method("is_point_underwater") and bool(node.call("is_point_underwater", point)):
			return true
	return false


static func _has_resource_near(point: Vector3, factor: float, extra: float, resources: Array) -> bool:
	for node in resources:
		if node == null or not is_instance_valid(node) or not (node is Node3D):
			continue
		var res_node: Node3D = node as Node3D
		var res_scale: Vector3 = res_node.global_transform.basis.get_scale()
		var radius: float = factor * maxf(res_scale.x, res_scale.z) + extra
		if res_node.global_position.distance_squared_to(point) <= radius * radius:
			return true
	return false


static func _is_in_obstacle(point: Vector3, extra: float) -> bool:
	for entry in _obstacles:
		var node: Variant = entry.get("node", null)
		if node == null or not is_instance_valid(node):
			continue
		var c: Vector3 = entry.get("center", Vector3.ZERO)
		var r: float = float(entry.get("radius", 0.0)) + extra
		if Vector2(point.x - c.x, point.z - c.z).length() < r:
			return true
	return false


static func _is_in_keep_clear(point: Vector3, extra: float, keeps: Array) -> bool:
	for node in keeps:
		if node == null or not is_instance_valid(node) or not (node is Node3D):
			continue
		if not node.has_method("get_clear_radius"):
			continue
		var radius: float = float(node.call("get_clear_radius")) + extra
		var p: Vector3 = (node as Node3D).global_position
		if Vector2(point.x - p.x, point.z - p.z).length() < radius:
			return true
	return false


static func _cells_center(cells: Array[Vector2i]) -> Vector3:
	if cells.is_empty():
		return Vector3.ZERO
	var sum: Vector2 = Vector2.ZERO
	for c in cells:
		var center: Vector3 = BuildGridScript.cell_center(c)
		sum += Vector2(center.x, center.z)
	var avg: Vector2 = sum / float(cells.size())
	return Vector3(avg.x, Terrain.height_at(avg.x, avg.y), avg.y)


static func _has_foundation(cells: Array[Vector2i], pieces_by_cell: Dictionary) -> bool:
	for c in cells:
		var piece: BuildPiece = pieces_by_cell.get(c, null) as BuildPiece
		if piece != null and piece.piece_id == &"foundation":
			return true
	var offsets: Array[Vector2i] = FOUNDATION_OFFSETS
	for c in cells:
		for off in offsets:
			var piece: BuildPiece = pieces_by_cell.get(c + off, null) as BuildPiece
			if piece != null and piece.piece_id == &"foundation":
				return true
	return false


static func _has_edge_support(piece_id: StringName, cell: Vector2i, rot_steps: int, pieces_by_cell: Dictionary) -> bool:
	var element: Dictionary = BuildData.get_element(piece_id)
	var footprint: Vector2i = element.get("footprint", Vector2i.ONE)
	var sockets: Array[Dictionary] = BuildGridScript.sockets_of(footprint, cell, rot_steps, "edge")
	if sockets.is_empty():
		return true
	for sock in sockets:
		var sock_name: StringName = sock.get("name", &"")
		var dir: Vector2i = BuildGridScript.socket_dir(sock_name, rot_steps)
		if dir == Vector2i.ZERO:
			continue
		var sock_cell: Vector2i = sock.get("cell", cell)
		var sock_pos: Vector3 = Vector3.ZERO
		if sock.has("pos"):
			sock_pos = sock["pos"]
		else:
			sock_pos = BuildGridScript.cell_center(sock_cell)
		var neighbor: Variant = pieces_by_cell.get(sock_cell + dir, null)
		if neighbor == null or not (neighbor is BuildPiece):
			continue
		var neighbor_piece: BuildPiece = neighbor as BuildPiece
		if neighbor_piece.piece_id == &"pillar":
			return true
		if _neighbor_has_counter_socket(neighbor_piece, dir, sock_pos):
			return true
	return false


static func _neighbor_has_counter_socket(neighbor: BuildPiece, dir: Vector2i, sock_pos: Vector3) -> bool:
	var n_element: Dictionary = BuildData.get_element(neighbor.piece_id)
	if String(n_element.get("socket", "")) != "edge":
		return false
	var target: Vector3 = sock_pos + Vector3(float(dir.x), 0.0, float(dir.y)) * BuildGridScript.GRID
	for n_sock in neighbor.sockets:
		var n_name: StringName = n_sock.get("name", &"")
		var n_dir: Vector2i = BuildGridScript.socket_dir(n_name, neighbor.rot_steps)
		if n_dir != -dir:
			continue
		var n_pos: Vector3 = n_sock.get("pos", Vector3.ZERO)
		if absf(n_pos.x - target.x) > 0.6 or absf(n_pos.z - target.z) > 0.6:
			continue
		if absf(n_pos.y - sock_pos.y) > BuildGridScript.MAX_CONNECT_DY:
			continue
		return true
	return false
