class_name BuildGrid
extends RefCounted
## Сетка строительства 2 м: привязка точки прицела к клеткам и поворот клеток.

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
