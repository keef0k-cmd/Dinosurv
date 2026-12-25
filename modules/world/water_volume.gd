class_name WaterVolume
extends Area3D
## Область воды. Всё, что в неё вошло, умеет плавать:
##   - игрок медленнее тонет, может плыть вверх по Пробелу,
##   - звери и НПС тоже не тонут.
##
## Область помечена группой "water", чтобы персонажи могли её найти.
## Визуальная вода (MeshInstance3D) живёт отдельно и в физике не участвует.

@export var water_level: float = 0.0
@export var surface_color: Color = Color("#58A6E0")
@export var depth: float = 14.0
@export var radius: float = 200.0
## Рисовать ли блик поверхности. По умолчанию ВЫКЛЮЧЕНО: прозрачный диск на уровне
## земли давал бледную плёнку и блик солнца по всему острову.
@export var draw_surface: bool = false


func _ready() -> void:
	add_to_group("water")
	monitoring = true
	monitorable = true
	_build_visual()


func is_point_underwater(point: Vector3) -> bool:
	return point.y < water_level


## Сколько метров до поверхности. Отрицательное — точка над водой.
func depth_at(point: Vector3) -> float:
	return water_level - point.y


func _build_visual() -> void:
	# Лицо воды строим только по запросу. Толщу воды рисует Sea в main.tscn,
	# а прозрачный диск поверх земли раньше давал бледный блик на траве и песке.
	if draw_surface:
		_build_surface()
	_build_collision()


func _build_surface() -> void:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = "Surface"
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.04
	mesh.radial_segments = 48
	mesh.rings = 1
	mesh_instance.mesh = mesh

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = surface_color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.35
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	# Без блеска и отражений: только цвет.
	mat.metallic = 0.0
	mat.roughness = 1.0
	mat.metallic_specular = 0.0
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mesh_instance.material_override = mat
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh_instance.position = Vector3(0.0, water_level, 0.0)
	add_child(mesh_instance)


func _build_collision() -> void:
	var shape_node: CollisionShape3D = CollisionShape3D.new()
	shape_node.name = "CollisionShape3D"
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = depth
	shape_node.shape = shape
	shape_node.position = Vector3(0.0, water_level - depth * 0.5, 0.0)
	add_child(shape_node)
