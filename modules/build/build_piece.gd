class_name BuildPiece
extends StaticBody3D
## Поставленный элемент строительства: геометрия из данных, коллизия, сокеты, id/клетка/поворот.

const BuildData := preload("res://data/build/build_data.gd")
const BuildGridScript := preload("res://modules/build/build_grid.gd")

var piece_id: StringName = &""
var cell: Vector2i = Vector2i.ZERO
var rot_steps: int = 0
var hp: float = 0.0
var sockets: Array[Dictionary] = []

var _visual: Node3D = null
var _base_size: Vector3 = Vector3.ONE
var _conn: Dictionary = {}


func setup(id: StringName, cell_pos: Vector2i, steps: int) -> void:
	piece_id = id
	cell = cell_pos
	rot_steps = posmod(steps, 4)


func _ready() -> void:
	add_to_group("build_piece")
	var element: Dictionary = BuildData.get_element(piece_id)
	_base_size = element.get("size", Vector3.ONE)
	hp = float(element.get("hp", 0.0))
	var footprint: Vector2i = element.get("footprint", Vector2i.ONE)
	sockets = BuildGridScript.sockets_of(footprint, cell, rot_steps, String(element.get("socket", "")))
	var color: Color = element.get("color", Color(0.6, 0.5, 0.4, 1.0))
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)

	_visual = Node3D.new()
	_visual.name = "Visual"
	_visual.rotation.y = float(rot_steps) * PI * 0.5
	add_child(_visual)

	_build_visual(piece_id, mat)
	_build_collision(piece_id)


func _build_visual(id: StringName, mat: StandardMaterial3D) -> void:
	match id:
		&"foundation":
			_add_part(mat, _base_size, Vector3.ZERO)
			var rim_len: float = 4.0
			var rim_h: float = 0.15
			var rim_t: float = 0.15
			var off: float = rim_len * 0.5 - rim_t * 0.5
			_add_part(mat, Vector3(rim_len, rim_h, rim_t), Vector3(0.0, 0.2, off))
			_add_part(mat, Vector3(rim_len, rim_h, rim_t), Vector3(0.0, 0.2, -off))
			_add_part(mat, Vector3(rim_t, rim_h, rim_len), Vector3(off, 0.2, 0.0))
			_add_part(mat, Vector3(rim_t, rim_h, rim_len), Vector3(-off, 0.2, 0.0))
		&"door_wall":
			var post: Vector3 = Vector3(0.4, 2.5, 0.3)
			_add_part(mat, post, Vector3(1.8, 0.0, 0.0))
			_add_part(mat, post, Vector3(-1.8, 0.0, 0.0))
			_add_part(mat, Vector3(4.0, 0.4, 0.3), Vector3(0.0, 1.05, 0.0))
		&"stairs":
			for i in 5:
				var step_y: float = -1.25 + 0.25 + 0.5 * float(i)
				var step_z: float = -2.0 + 0.4 + 0.8 * float(i)
				_add_part(mat, Vector3(2.0, 0.5, 0.8), Vector3(0.0, step_y, step_z))
		&"roof":
			var slope: Vector3 = Vector3(4.0, 0.2, 2.2)
			_add_part(mat, slope, Vector3(0.0, 0.15, -0.9), Vector3(-PI / 6.0, 0.0, 0.0))
			_add_part(mat, slope, Vector3(0.0, 0.15, 0.9), Vector3(PI / 6.0, 0.0, 0.0))
		_:
			_add_part(mat, _base_size, Vector3.ZERO)


func _build_collision(id: StringName) -> void:
	var parts: Array = []
	match id:
		&"door_wall":
			parts.append({"size": Vector3(0.4, 2.5, 0.3), "pos": Vector3(1.8, 0.0, 0.0)})
			parts.append({"size": Vector3(0.4, 2.5, 0.3), "pos": Vector3(-1.8, 0.0, 0.0)})
			parts.append({"size": Vector3(4.0, 0.4, 0.3), "pos": Vector3(0.0, 1.05, 0.0)})
		_:
			parts.append({"size": _base_size, "pos": Vector3.ZERO})
	var index: int = 0
	for part in parts:
		var shape: CollisionShape3D = CollisionShape3D.new()
		shape.name = "Collision" if index == 0 else "Collision%d" % (index + 1)
		var box_shape: BoxShape3D = BoxShape3D.new()
		box_shape.size = part["size"]
		shape.shape = box_shape
		shape.position = _rotate_local(part["pos"], rot_steps)
		shape.rotation.y = float(rot_steps) * PI * 0.5
		add_child(shape)
		index += 1


func _add_part(mat: StandardMaterial3D, size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> void:
	var part: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	part.mesh = box
	part.material_override = mat
	part.position = pos
	part.rotation = rot
	_visual.add_child(part)


func _rotate_local(pos: Vector3, steps: int) -> Vector3:
	var result: Vector3 = pos
	for i in posmod(steps, 4):
		result = Vector3(result.z, result.y, -result.x)
	return result


func set_socket_connected(socket_name: StringName, connected: bool) -> void:
	_conn[socket_name] = connected
	if _visual == null:
		return
	var axis: Vector2i = BuildGridScript.socket_dir(socket_name, 0)
	var sx: float = 1.0
	var sz: float = 1.0
	if axis.x != 0 and _axis_connected(Vector2i(1, 0)):
		sx = (_base_size.x + 0.1) / _base_size.x
	if axis.y != 0 and _axis_connected(Vector2i(0, 1)):
		sz = (_base_size.z + 0.1) / _base_size.z
	if axis == Vector2i.ZERO:
		if _axis_connected(Vector2i(1, 0)):
			sx = (_base_size.x + 0.1) / _base_size.x
		if _axis_connected(Vector2i(0, 1)):
			sz = (_base_size.z + 0.1) / _base_size.z
	_visual.scale = Vector3(sx, 1.0, sz)


func _axis_connected(axis: Vector2i) -> bool:
	for key in _conn.keys():
		if not bool(_conn[key]):
			continue
		var dir: Vector2i = BuildGridScript.socket_dir(key, 0)
		if dir.x != 0 and axis.x != 0:
			return true
		if dir.y != 0 and axis.y != 0:
			return true
	return false
