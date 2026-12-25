class_name BeastVisual
extends RefCounted
## Четвероногая фигурка для зверей: туловище, голова, четыре ноги, хвост.
## Масштабируется под размер вида — от кролика до мамонта.

static func build(
	parent: Node3D,
	body_color: Color,
	length: float = 0.9,
	height: float = 0.5,
	width: float = 0.45,
	horn_color: Color = Color("#D9CDB8")
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Model"
	parent.add_child(root)

	var body_mat: StandardMaterial3D = _mat(body_color)
	var dark_mat: StandardMaterial3D = _mat(body_color.darkened(0.25))
	var horn_mat: StandardMaterial3D = _mat(horn_color)

	# Туловище.
	var body_h: float = height * 0.62
	var body_y: float = height * 0.62
	_add_box(root, Vector3(width, body_h, length), Vector3(0.0, body_y, 0.0), body_mat)

	# Голова спереди (+Z) и морда.
	var head_y: float = body_y + body_h * 0.30
	_add_box(root, Vector3(width * 0.62, body_h * 0.62, length * 0.30),
		Vector3(0.0, head_y, length * 0.52), body_mat)
	_add_box(root, Vector3(width * 0.34, body_h * 0.28, length * 0.16),
		Vector3(0.0, head_y - body_h * 0.10, length * 0.70), dark_mat)

	# Уши или рога — зависит от размера.
	if height > 1.0:
		_add_box(root, Vector3(width * 0.16, length * 0.16, width * 0.16),
			Vector3(-width * 0.42, head_y + body_h * 0.42, length * 0.44), horn_mat)
		_add_box(root, Vector3(width * 0.16, length * 0.16, width * 0.16),
			Vector3(width * 0.42, head_y + body_h * 0.42, length * 0.44), horn_mat)
	else:
		_add_box(root, Vector3(width * 0.12, height * 0.22, width * 0.10),
			Vector3(-width * 0.26, head_y + body_h * 0.34, length * 0.48), dark_mat)
		_add_box(root, Vector3(width * 0.12, height * 0.22, width * 0.10),
			Vector3(width * 0.26, head_y + body_h * 0.34, length * 0.48), dark_mat)

	# Ноги.
	var leg_h: float = height * 0.62
	var leg_size: Vector3 = Vector3(width * 0.22, leg_h, width * 0.22)
	var lx: float = width * 0.36
	var lz: float = length * 0.34
	for x in [-lx, lx]:
		for z in [-lz, lz]:
			_add_box(root, leg_size, Vector3(x, leg_h * 0.5, z), dark_mat)

	# Хвост.
	_add_box(root, Vector3(width * 0.14, width * 0.14, length * 0.28),
		Vector3(0.0, body_y + body_h * 0.20, -length * 0.60), dark_mat)

	return root


static func _mat(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


static func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi
