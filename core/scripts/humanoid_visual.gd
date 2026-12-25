class_name HumanoidVisual
extends RefCounted
## Собирает простую low-poly фигурку человечка из примитивов.
## Одна и та же модель используется для игрока, жителей и монстров:
## меняются только цвета и пропорции.
##
## Ноги стоят на y = 0, лицо смотрит в +Z — так же, как поворачивает Actor.

const FEET_Y: float = 0.0
const TOTAL_HEIGHT: float = 1.5


static func build(
	parent: Node3D,
	body_color: Color = Color("#4C8FD6"),
	skin_color: Color = Color("#E8C39A"),
	scale_factor: float = 1.0
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Model"
	parent.add_child(root)

	var leg_mat: StandardMaterial3D = _material(Color("#2F3A4A"))
	var body_mat: StandardMaterial3D = _material(body_color)
	var skin_mat: StandardMaterial3D = _material(skin_color)
	var hair_mat: StandardMaterial3D = _material(Color("#3A2A20"))

	# Ноги.
	_add_box(root, Vector3(0.15, 0.52, 0.17), Vector3(-0.11, 0.26, 0.0), leg_mat)
	_add_box(root, Vector3(0.15, 0.52, 0.17), Vector3(0.11, 0.26, 0.0), leg_mat)

	# Туловище.
	_add_box(root, Vector3(0.42, 0.48, 0.25), Vector3(0.0, 0.78, 0.0), body_mat)

	# Руки.
	_add_box(root, Vector3(0.12, 0.44, 0.13), Vector3(-0.27, 0.80, 0.0), body_mat)
	_add_box(root, Vector3(0.12, 0.44, 0.13), Vector3(0.27, 0.80, 0.0), body_mat)

	# Кисти.
	_add_box(root, Vector3(0.11, 0.11, 0.11), Vector3(-0.27, 0.52, 0.0), skin_mat)
	_add_box(root, Vector3(0.11, 0.11, 0.11), Vector3(0.27, 0.52, 0.0), skin_mat)

	# Голова и волосы.
	var head: MeshInstance3D = _add_sphere(root, 0.17, Vector3(0.0, 1.16, 0.0), skin_mat)
	head.name = "Head"
	_add_box(root, Vector3(0.34, 0.10, 0.32), Vector3(0.0, 1.28, 0.0), hair_mat)

	# Нос — показывает, куда смотрит существо.
	_add_box(root, Vector3(0.07, 0.07, 0.09), Vector3(0.0, 1.14, 0.17), skin_mat)

	if not is_equal_approx(scale_factor, 1.0):
		root.scale = Vector3.ONE * scale_factor
		root.position.y = FEET_Y
	return root


static func _material(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


static func _add_box(
	parent: Node3D,
	size: Vector3,
	pos: Vector3,
	mat: StandardMaterial3D
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


static func _add_sphere(
	parent: Node3D,
	radius: float,
	pos: Vector3,
	mat: StandardMaterial3D
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 10
	mesh.rings = 6
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi
