extends Node3D

const SCAN_SEC: float = 0.15
const PIVOT_BUDGET: int = 6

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
var _pivot_ready: bool = false

static var _pivot_cache: Dictionary = {}
static var _pivot_frame: int = -1
static var _pivot_used: int = 0


func _ready() -> void:
	_base_basis = basis
	_base_pos = position
	_try_pivot()
	phase = fposmod(global_position.x * 0.37 + global_position.z * 0.53, TAU)
	if is_inside_tree():
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var parent_node: Node = get_parent()
	if parent_node != null and parent_node.get_parent() is Node3D:
		_host = parent_node.get_parent() as Node3D
	else:
		_host = self


func _pivot_key() -> int:
	var h: int = 17
	for c in get_children():
		if not (c is MeshInstance3D):
			continue
		var mi: MeshInstance3D = c as MeshInstance3D
		var mesh_id: int = 0
		if mi.mesh != null:
			mesh_id = mi.mesh.get_instance_id()
		var t: Transform3D = mi.transform
		h = hash([h, mesh_id, t.basis.x, t.basis.y, t.basis.z, t.origin])
	return h


func _try_pivot() -> void:
	var key: int = _pivot_key()
	if _pivot_cache.has(key):
		_pivot = _pivot_cache[key]
		_pivot_ready = true
		return
	var frame: int = Engine.get_process_frames()
	if frame != _pivot_frame:
		_pivot_frame = frame
		_pivot_used = 0
	if _pivot_used >= PIVOT_BUDGET:
		return
	_pivot_used += 1
	_pivot = _compute_pivot()
	_pivot_cache[key] = _pivot
	_pivot_ready = true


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
	_scan_t = 0.0
	if _at_rest and _w == 0.0:
		return
	transform = Transform3D(_base_basis, _base_pos)
	_at_rest = true
	_w = 0.0


func _process(delta: float) -> void:
	if not _pivot_ready:
		_try_pivot()
	if not is_visible_in_tree():
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null or not is_instance_valid(_player):
		return
	_scan_t += delta
	if _scan_t >= SCAN_SEC:
		_scan_t = 0.0
		if _host != null and is_instance_valid(_host):
			if _host.global_position.distance_to(_player.global_position) < max_dist:
				_target = 1.0
			else:
				_target = 0.0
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
