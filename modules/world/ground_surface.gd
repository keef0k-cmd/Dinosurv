class_name GroundSurface
extends Node
## Подключает готовые текстуры земли, песка и моря (см. SurfaceTextures).
## У Terrain/TerrainMesh свои биом-материалы — GroundSurface их не перезаписывает,
## а пишет в лог «у меша свои материалы, пропуск». Sea и пустой beach_mesh_path
## не трогаются; если файла текстуры нет, остаётся прежний цвет материала.

@export var ground_key: String = "grass"
## Текстура травы повторяется по разу на ~7.3 м (континент 390 м → 107 повторов).
@export var ground_tile: float = 107.0
@export var ground_tint: Color = Color(1.0, 1.0, 1.0)
@export var beach_key: String = "sand"
@export var beach_tile: float = 102.0
## Песок из набора светловат и под светом неба сереет — тёплый оттенок возвращает ему цвет.
@export var beach_tint: Color = Color(1.0, 0.93, 0.78)
@export var sea_key: String = "sea"
@export var sea_tile: float = 117.0
## Интенсивность рельефа (0 — без карты нормалей, 1 — как в файле).
@export var normal_strength: float = 0.8

# Пути от родителя (World) к мешам поверхностей.
@export var ground_mesh_path: String = ""
@export var beach_mesh_path: String = ""
@export var sea_mesh_path: String = "Sea"


func _ready() -> void:
	apply_all()


## Применить все найденные текстуры. Возвращает количество подключённых.
func apply_all() -> int:
	var applied: int = 0
	if _apply_mesh(ground_mesh_path, ground_key, ground_tile, ground_tint):
		applied += 1
	if _apply_mesh(beach_mesh_path, beach_key, beach_tile, beach_tint):
		applied += 1
	if _apply_mesh(sea_mesh_path, sea_key, sea_tile, Color(1.0, 1.0, 1.0)):
		applied += 1
	return applied


## Есть ли готовая текстура для ключа ("grass", "sand", "sea").
func has_texture(key: String) -> bool:
	return SurfaceTextures.has_surface(key)


## Одиночная текстура по базовому имени ("grass_albedo", "sand_normal").
func load_texture(base_name: String) -> Texture2D:
	var key: String = base_name
	if key.ends_with("_albedo"):
		return SurfaceTextures.get_albedo(key.substr(0, key.length() - 7))
	if key.ends_with("_normal"):
		return SurfaceTextures.get_normal(key.substr(0, key.length() - 7))
	return SurfaceTextures.get_albedo(key)


func _apply_mesh(relative_path: String, key: String, tile: float, tint: Color = Color(1.0, 1.0, 1.0)) -> bool:
	if not SurfaceTextures.has_surface(key):
		return false
	if relative_path.is_empty():
		return false
	var mesh_node: MeshInstance3D = _find_mesh(relative_path)
	if mesh_node == null or mesh_node.mesh == null:
		return false
	if _already_textured(mesh_node.mesh):
		mesh_node.material_override = null
		print("GroundSurface: у меша свои материалы, пропуск")
		return false
	# Материал копируем, чтобы не менять общий sub_resource у всех, кто им пользуется.
	var source: Material = mesh_node.mesh.surface_get_material(0)
	if source == null:
		return false
	var mat: StandardMaterial3D = source.duplicate() as StandardMaterial3D
	if mat == null:
		return false
	if not SurfaceTextures.apply_to_material(mat, key, tile, tile, normal_strength, tint):
		return false
	mesh_node.mesh.surface_set_material(0, mat)
	# Материал теперь свой у этого меша — переопределять его не нужно.
	mesh_node.material_override = null
	print("GroundSurface: текстура %s подключена" % key)
	return true


func _already_textured(mesh: ArrayMesh) -> bool:
	if mesh.get_surface_count() > 1:
		return true
	if mesh.get_surface_count() == 1:
		var mat: Material = mesh.surface_get_material(0)
		if mat is StandardMaterial3D:
			return (mat as StandardMaterial3D).albedo_texture != null
	return false


func _find_mesh(relative_path: String) -> MeshInstance3D:
	var parent: Node = get_parent()
	if parent == null:
		return null
	var node: Node = parent.get_node_or_null(NodePath(relative_path))
	if node is MeshInstance3D:
		return node as MeshInstance3D
	return null
