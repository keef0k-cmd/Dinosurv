class_name BuildGrid
extends RefCounted
## Сетка строительства 2 м: привязка точки прицела к клеткам и поворот клеток.

const BuildData := preload("res://data/build/build_data.gd")

const GRID: float = 2.0
const MAX_CONNECT_DY: float = 1.0


static func snap(world_pos: Vector3) -> Vector3:
	var sx: float = roundf(world_pos.x / GRID) * GRID
	var sz: float = roundf(world_pos.z / GRID) * GRID
	return Vector3(sx, Terrain.height_at(sx, sz), sz)


static func cell_of(x: float, z: float) -> Vector2i:
	return Vector2i(roundi(x / GRID), roundi(z / GRID))


static func cell_center(cell: Vector2i) -> Vector3:
	var x: float = float(cell.x) * GRID
	var z: float = float(cell.y) * GRID
	return Vector3(x, Terrain.height_at(x, z), z)


static func rotate_cell(offset: Vector2i, steps: int) -> Vector2i:
	var result: Vector2i = offset
	for i in posmod(steps, 4):
		result = Vector2i(-result.y, result.x)
	return result


static func cells_for(footprint: Vector2i, cell: Vector2i, rot_steps: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var ex: int = footprint.x if posmod(rot_steps, 2) == 0 else footprint.y
	var ey: int = footprint.y if posmod(rot_steps, 2) == 0 else footprint.x
	var start_x: int = -(ex / 2)
	var start_y: int = -(ey / 2)
	for ix in ex:
		for iz in ey:
			result.append(cell + Vector2i(start_x + ix, start_y + iz))
	return result


static func sockets_of(footprint: Vector2i, cell: Vector2i, rot_steps: int, socket_kind: String) -> Array[Dictionary]:
	var cells: Array[Vector2i] = cells_for(footprint, cell, rot_steps)
	var result: Array[Dictionary] = []
	if cells.is_empty():
		return result
	if socket_kind == "edge":
		var local_axis: Vector2i = Vector2i(1, 0) if footprint.x >= footprint.y else Vector2i(0, 1)
		var axis: Vector2i = rotate_cell(local_axis, rot_steps)
		if local_axis.x != 0:
			result.append(_make_socket(&"socket_left", cells, -axis))
			result.append(_make_socket(&"socket_right", cells, axis))
		else:
			result.append(_make_socket(&"socket_front", cells, -axis))
			result.append(_make_socket(&"socket_back", cells, axis))
		return result
	if socket_kind == "center":
		result.append({"name": &"center", "cell": cell, "pos": _center_of_cells(cells)})
		return result
	if footprint.x * footprint.y >= 4:
		result.append(_make_socket(&"socket_left", cells, rotate_cell(Vector2i(-1, 0), rot_steps)))
		result.append(_make_socket(&"socket_right", cells, rotate_cell(Vector2i(1, 0), rot_steps)))
		result.append(_make_socket(&"socket_front", cells, rotate_cell(Vector2i(0, -1), rot_steps)))
		result.append(_make_socket(&"socket_back", cells, rotate_cell(Vector2i(0, 1), rot_steps)))
		result.append({"name": &"center", "cell": cell, "pos": _center_of_cells(cells)})
		return result
	result.append({"name": &"center", "cell": cells[0], "pos": cell_center(cells[0])})
	return result


static func _make_socket(socket_name: StringName, cells: Array[Vector2i], dir: Vector2i) -> Dictionary:
	var face: Array[Vector2i] = _extreme_cells(cells, dir)
	var pos: Vector3 = _center_of_cells(face)
	return {"name": socket_name, "cell": _extreme_cell(cells, dir), "pos": pos}


static func socket_dir(socket_name: StringName, rot_steps: int = 0) -> Vector2i:
	var base: Vector2i = Vector2i.ZERO
	match socket_name:
		&"socket_left":
			base = Vector2i(-1, 0)
		&"socket_right":
			base = Vector2i(1, 0)
		&"socket_front":
			base = Vector2i(0, -1)
		&"socket_back":
			base = Vector2i(0, 1)
		_:
			return Vector2i.ZERO
	return rotate_cell(base, rot_steps)


static func _extreme_cell(cells: Array[Vector2i], dir: Vector2i) -> Vector2i:
	var best: Vector2i = cells[0]
	var best_proj: int = best.x * dir.x + best.y * dir.y
	for c in cells:
		var proj: int = c.x * dir.x + c.y * dir.y
		if proj > best_proj or (proj == best_proj and (c.y < best.y or (c.y == best.y and c.x < best.x))):
			best = c
			best_proj = proj
	return best


static func _extreme_cells(cells: Array[Vector2i], dir: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if cells.is_empty():
		return result
	var best_proj: int = cells[0].x * dir.x + cells[0].y * dir.y
	for c in cells:
		var proj: int = c.x * dir.x + c.y * dir.y
		if proj > best_proj:
			best_proj = proj
	for c in cells:
		if c.x * dir.x + c.y * dir.y == best_proj:
			result.append(c)
	return result


static func _center_of_cells(cells: Array[Vector2i]) -> Vector3:
	var sum: Vector2 = Vector2.ZERO
	for c in cells:
		var center: Vector3 = cell_center(c)
		sum += Vector2(center.x, center.z)
	var avg: Vector2 = sum / float(cells.size())
	return Vector3(avg.x, Terrain.height_at(avg.x, avg.y), avg.y)


static func edge_key(pos: Vector3, rot_steps: int) -> Vector4i:
	return Vector4i(roundi(pos.x / GRID * 2.0), roundi(pos.z / GRID * 2.0), posmod(rot_steps, 2), roundi(pos.y * 2.0))


static func top_key(cell: Vector2i, y: float) -> Vector4i:
	return Vector4i(cell.x, cell.y, 2, roundi(y * 2.0))


static func anchor_faces(piece_key: StringName, cell: Vector2i, rot_steps: int, origin: Vector3 = Vector3.INF) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var element: Dictionary = BuildData.get_element(piece_key)
	if element.is_empty():
		return result
	var footprint: Vector2i = element.get("footprint", Vector2i.ONE)
	var cells: Array[Vector2i] = cells_for(footprint, cell, rot_steps)
	if cells.is_empty():
		return result
	var center: Vector3 = origin if origin.is_finite() else _center_of_cells(cells)
	var base_y: float = origin.y if origin.is_finite() else Terrain.height_at(center.x, center.z)
	var top_y: float = base_y + float(element.get("size", Vector3.ZERO).y)
	var ex: int = footprint.x if posmod(rot_steps, 2) == 0 else footprint.y
	var ey: int = footprint.y if posmod(rot_steps, 2) == 0 else footprint.x
	var half_x: float = float(ex) * GRID * 0.5
	var half_z: float = float(ey) * GRID * 0.5
	var faces: Array[Dictionary] = [
		{"rot_steps": 0, "normal": Vector3(0.0, 0.0, 1.0), "axis": Vector3(1.0, 0.0, 0.0), "pos": Vector3(center.x, top_y, center.z + half_z)},
		{"rot_steps": 1, "normal": Vector3(1.0, 0.0, 0.0), "axis": Vector3(0.0, 0.0, 1.0), "pos": Vector3(center.x + half_x, top_y, center.z)},
		{"rot_steps": 2, "normal": Vector3(0.0, 0.0, -1.0), "axis": Vector3(1.0, 0.0, 0.0), "pos": Vector3(center.x, top_y, center.z - half_z)},
		{"rot_steps": 3, "normal": Vector3(-1.0, 0.0, 0.0), "axis": Vector3(0.0, 0.0, 1.0), "pos": Vector3(center.x - half_x, top_y, center.z)},
	]
	for face in faces:
		var face_pos: Vector3 = face["pos"]
		face["support_cell"] = cell
		face["key"] = edge_key(face_pos, int(face["rot_steps"]))
		result.append(face)
	return result


static func edge_sockets_of(footprint: Vector2i, rot_steps: int, origin: Vector3) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var local_axis: Vector2i = Vector2i(1, 0) if footprint.x >= footprint.y else Vector2i(0, 1)
	var half: float = float(maxi(footprint.x, footprint.y)) * GRID * 0.5
	var names: Array[StringName] = []
	if local_axis.x != 0:
		names.append(&"socket_left")
		names.append(&"socket_right")
	else:
		names.append(&"socket_front")
		names.append(&"socket_back")
	var step: Vector2i = Vector2i.ZERO
	if local_axis.x != 0:
		step = rotate_cell(Vector2i(1, 0), rot_steps) * int(half / GRID)
	else:
		step = rotate_cell(Vector2i(0, 1), rot_steps) * int(half / GRID)
	for sock_name in names:
		var d: Vector2i = socket_dir(sock_name, rot_steps)
		if d == Vector2i.ZERO:
			continue
		var pos: Vector3 = origin + Vector3(float(d.x), 0.0, float(d.y)) * half
		result.append({"name": sock_name, "cell": cell_of(origin.x, origin.z) + step, "pos": pos})
	return result


static func top_anchor_faces(piece_key: StringName, cell: Vector2i, rot_steps: int, base_y: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var element: Dictionary = BuildData.get_element(piece_key)
	if element.is_empty():
		return result
	var footprint: Vector2i = element.get("footprint", Vector2i.ONE)
	var cells: Array[Vector2i] = cells_for(footprint, cell, rot_steps)
	if cells.is_empty():
		return result
	var center: Vector3 = _center_of_cells(cells)
	result.append({"rot_steps": 0, "normal": Vector3.UP, "axis": Vector3.RIGHT, "pos": Vector3(center.x, base_y, center.z), "support_cell": cell, "key": top_key(cell, base_y)})
	return result
