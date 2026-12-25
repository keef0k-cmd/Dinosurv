class_name OreNode
extends ResourceNode
## Железная руда. Наследует всё поведение ResourceNode (требования, прочность,
## опыт, возрождение, сохранение), но строит собственную модель — валун с прожилками.

func _build_default_visual() -> void:
	visual = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	# Основной валун.
	_add_sphere(Vector3(0.0, 0.42, 0.0), 0.55, Color("#6E737A"))
	_add_sphere(Vector3(0.42, 0.30, 0.18), 0.34, Color("#7A8088"))
	_add_sphere(Vector3(-0.36, 0.26, -0.14), 0.30, Color("#63686F"))
	_add_sphere(Vector3(0.05, 0.72, -0.30), 0.26, Color("#80868E"))

	# Прожилки руды — яркие оранжевые вкрапления.
	_add_sphere(Vector3(0.18, 0.62, 0.36), 0.10, Color("#D9742E"))
	_add_sphere(Vector3(-0.26, 0.50, 0.30), 0.09, Color("#E08A3C"))
	_add_sphere(Vector3(0.48, 0.42, -0.10), 0.08, Color("#C96A28"))
	_add_sphere(Vector3(-0.10, 0.78, 0.05), 0.075, Color("#E0954A"))
	_add_sphere(Vector3(-0.44, 0.34, 0.22), 0.07, Color("#D9742E"))


func _build_default_collision() -> void:
	collision_shape = CollisionShape3D.new()
	collision_shape.name = "CollisionShape3D"
	var shape: SphereShape3D = SphereShape3D.new()
	shape.radius = 0.62
	collision_shape.shape = shape
	collision_shape.position = Vector3(0.0, 0.45, 0.0)
	add_child(collision_shape)
