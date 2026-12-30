extends Node3D

const SCAN_SEC: float = 0.15

var amplitude: float = 0.015
var freq: float = 1.1
var phase: float = 0.0
var max_dist: float = 35.0

var _player: Node3D = null
var _host: Node3D = null
var _base_basis: Basis = Basis.IDENTITY
var _base_pos: Vector3 = Vector3.ZERO
var _pivot: Vector3 = Vector3.ZERO
var _t: float = 0.0
var _at_rest: bool = false
var _w: float = 1.0
var _target: float = 0.0
var _scan_t: float = 0.0

static var _pivot_cache: Dictionary = {}


func _ready() -> void:
	_base_basis = basis
	_base_pos = position
	_pivot = _find_pivot()
	phase = fposmod(global_position.x * 0.37 + global_position.z * 0.53, TAU)
	if is_inside_tree():
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var parent_node: Node = get_parent()
	if parent_node != null and parent_node.get_parent() is Node3D:
		_host = parent_node.get_parent() as Node3D
	else:
		_host = self


func _pivot_key() -> String:
	var parts: PackedStringArray = PackedStringArray()
	for c in get_children():
		if not (c is MeshInstance3D):
			continue
		var mi: MeshInstance3D = c as MeshInstance3D
		var mesh_id: int = 0
		if mi.mesh != null:
			mesh_id = mi.mesh.get_instance_id()
		parts.append("%d|%s" % [mesh_id, str(mi.transform)])
	if parts.is_empty():
		return ""
	return ";".join(parts)


func _find_pivot() -> Vector3:
	var key: String = _pivot_key()
	if key != "" and _pivot_cache.has(key):
		return _pivot_cache[key]
	var result: Vector3 = _compute_pivot()
	if key != "":
		_pivot_cache[key] = result
	return result


func _compute_pivot() -> Vector3:
	var pts: PackedVector3Array = PackedVector3Array()
	var box: AABB = AABB()
	var has_box: bool = false
	for c in get_children():
		if not (c is MeshInstance3D):
			continue
		var mi: MeshInstance3D = c as MeshInstance3D
		var mb: AABB = mi.transform * mi.get_aabb()
		if has_box:
			box = box.merge(mb)
		else:
			box = mb
			has_box = true
		if mi.mesh == null:
			continue
		if mi.mesh is ArrayMesh:
			var am: ArrayMesh = mi.mesh as ArrayMesh
			for i in range(am.get_surface_count()):
				var arr: Array = am.surface_get_arrays(i)
				if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
					continue
				var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				for v in verts:
					pts.append(mi.transform * v)
		else:
			for v in mi.mesh.get_faces():
				pts.append(mi.transform * v)
	if pts.is_empty():
		if not has_box:
			return Vector3.ZERO
		return Vector3(box.position.x + box.size.x * 0.5, box.position.y, box.position.z + box.size.z * 0.5)
	var min_y: float = pts[0].y
	var max_y: float = pts[0].y
	for p in pts:
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	var limit: float = min_y + 0.04 * (max_y - min_y)
	var sx: float = 0.0
	var sz: float = 0.0
	var n: int = 0
	for p in pts:
		if p.y <= limit:
			sx += p.x
			sz += p.z
			n += 1
	if n == 0:
		return Vector3(box.position.x + box.size.x * 0.5, min_y, box.position.z + box.size.z * 0.5)
	return Vector3(sx / float(n), min_y, sz / float(n))


func _rest() -> void:
	rest_now()


func rest_now() -> void:
	_target = 0.0
	if _at_rest and _w == 0.0:
		return
	transform = Transform3D(_base_basis, _base_pos)
	_at_rest = true
	_w = 0.0


func _process(delta: float) -> void:
	if _at_rest and _target <= 0.0 and _player != null and is_instance_valid(_player):
		_scan_t += delta
		if _scan_t < SCAN_SEC:
			return
		_scan_t = 0.0
		if _host != null and is_instance_valid(_host):
			if _host.global_position.distance_to(_player.global_position) < max_dist:
				_target = 1.0
			return
	if not is_visible_in_tree():
		return
	_scan_t += delta
	if _scan_t >= SCAN_SEC:
		_scan_t = 0.0
		var target: float = 0.0
		if _player == null or not is_instance_valid(_player):
			_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player != null and is_instance_valid(_player) and _host != null and is_instance_valid(_host):
			if _host.global_position.distance_to(_player.global_position) < max_dist:
				target = 1.0
		_target = target
	if _target <= 0.0 and _w <= 0.001:
		rest_now()
		return
	_t += delta
	_w = move_toward(_w, _target, delta / 0.4)
	if _target <= 0.0 and _w <= 0.001:
		rest_now()
		return
	var w: float = _w
	var ax: float = sin(_t * freq + phase) * amplitude * w
	var az: float = sin(_t * freq * 0.83 + phase * 1.7) * amplitude * w * 0.7
	var r: Basis = Basis(Vector3.RIGHT, ax) * Basis(Vector3.BACK, az)
	transform = Transform3D(_base_basis * r, _base_pos + _base_basis * (_pivot - r * _pivot))
	_at_rest = false
