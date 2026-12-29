extends Node3D

var amplitude: float = 0.015
var freq: float = 1.1
var phase: float = 0.0
var max_dist: float = 35.0

var _player: Node3D = null
var _base_basis: Basis = Basis.IDENTITY
var _base_pos: Vector3 = Vector3.ZERO
var _pivot: Vector3 = Vector3.ZERO
var _t: float = 0.0


func _ready() -> void:
	_base_basis = basis
	_base_pos = position
	var mi: MeshInstance3D = null
	for c in get_children():
		if c is MeshInstance3D:
			mi = c as MeshInstance3D
			break
	if mi != null:
		var ab: AABB = mi.get_aabb()
		_pivot = mi.transform * Vector3(ab.position.x + ab.size.x * 0.5, ab.position.y, ab.position.z + ab.size.z * 0.5)
	phase = fposmod(global_position.x * 0.37 + global_position.z * 0.53, TAU)
	if is_inside_tree():
		_player = get_tree().get_first_node_in_group("player") as Node3D


func _rest() -> void:
	transform = Transform3D(_base_basis, _base_pos)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null or not is_instance_valid(_player):
		_rest()
		return
	var host: Node3D = self
	if get_parent() != null and get_parent().get_parent() is Node3D:
		host = get_parent().get_parent() as Node3D
	var d: float = host.global_position.distance_to(_player.global_position)
	if d >= max_dist:
		_rest()
		return
	var w: float = 1.0 - clampf(d / max_dist, 0.0, 1.0)
	var ax: float = sin(_t * freq + phase) * amplitude * w
	var az: float = sin(_t * freq * 0.83 + phase * 1.7) * amplitude * w * 0.7
	var r: Basis = Basis(Vector3.RIGHT, ax) * Basis(Vector3.BACK, az)
	transform = Transform3D(_base_basis * r, _base_pos + _base_basis * (_pivot - r * _pivot))
