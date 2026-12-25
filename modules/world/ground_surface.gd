class_name GroundSurface
extends Node
## Подключает готовые текстуры земли, песка и моря.
##
## Положите картинки (PNG или JPG, 512×512 или 1024×1024, бесшовные) в папку
##   res://assets/textures/
## с такими именами:
##   grass_albedo.png   — трава      (необязательно: grass_normal.png  — рельеф)
##   sand_albedo.png    — песок      (необязательно: sand_normal.png)
##   sea_albedo.png     — море       (необязательно: sea_normal.png)
## Если файла нет — остаётся обычный цвет из main.tscn. Код менять не нужно.
##
## Текстура повторяется по всей поверхности (tile), поэтому картинка должна
## быть бесшовной: её края должны стыковаться друг с другом.

const TEX_DIR: String = "res://assets/textures/"
const EXTENSIONS: Array[String] = [".png", ".jpg", ".jpeg", ".webp"]

## Что на что натягиваем. node — путь от World, key — имя файла, tile — сколько раз
## текстура повторяется по ширине острова.
@export var slots: Array = [
	{"node": "Ground/GroundMesh", "key": "grass", "tile": 18.0},
	{"node": "Beach/BeachMesh", "key": "sand", "tile": 22.0},
	{"node": "Sea", "key": "sea", "tile": 30.0},
]


func _ready() -> void:
	apply_all()


## Применить все найденные текстуры. Возвращает количество подключённых.
func apply_all() -> int:
	var applied: int = 0
	for slot in slots:
		if typeof(slot) != TYPE_DICTIONARY:
			continue
		var path: String = String(slot.get("node", ""))
		var key: String = String(slot.get("key", ""))
		if path == "" or key == "":
			continue
		var mesh_node: MeshInstance3D = _find_mesh(path)
		if mesh_node == null:
			continue
		var albedo: Texture2D = load_texture(key + "_albedo")
		if albedo == null:
			continue
		var normal: Texture2D = load_texture(key + "_normal")
		_apply_to_mesh(mesh_node, albedo, normal, float(slot.get("tile", 16.0)))
		applied += 1
		print("GroundSurface: текстура %s подключена" % key)
	return applied


## Есть ли готовая текстура для ключа ("grass", "sand", "sea").
func has_texture(key: String) -> bool:
	return load_texture(key + "_albedo") != null


## Путь к файлу текстуры на диске (первый найденный) или пустая строка.
func find_texture_file(base_name: String) -> String:
	for ext in EXTENSIONS:
		var file_path: String = TEX_DIR + base_name + ext
		if ResourceLoader.exists(file_path) or FileAccess.file_exists(ProjectSettings.globalize_path(file_path)):
			return file_path
	return ""


func load_texture(base_name: String) -> Texture2D:
	# Сначала — обычная загрузка ресурса (файл уже импортирован редактором Godot).
	for ext in EXTENSIONS:
		var file_path: String = TEX_DIR + base_name + ext
		if ResourceLoader.exists(file_path):
			var res: Resource = load(file_path)
			if res is Texture2D:
				return res as Texture2D
	# Запасной путь: файл лежит в папке, но ещё не импортирован — читаем картинку напрямую.
	for ext in EXTENSIONS:
		var file_path2: String = TEX_DIR + base_name + ext
		var abs_path: String = ProjectSettings.globalize_path(file_path2)
		if not FileAccess.file_exists(abs_path):
			continue
		var img: Image = Image.load_from_file(abs_path)
		if img == null or img.is_empty():
			continue
		img.generate_mipmaps()
		var tex: ImageTexture = ImageTexture.create_from_image(img)
		if tex != null:
			return tex
	return null


func _find_mesh(relative_path: String) -> MeshInstance3D:
	var parent: Node = get_parent()
	if parent == null:
		return null
	var node: Node = parent.get_node_or_null(NodePath(relative_path))
	if node is MeshInstance3D:
		return node as MeshInstance3D
	return null


func _apply_to_mesh(mesh_node: MeshInstance3D, albedo: Texture2D, normal: Texture2D, tile: float) -> void:
	if mesh_node == null or mesh_node.mesh == null:
		return
	# Материал копируем, чтобы не менять общий sub_resource у всех, кто им пользуется.
	var source: Material = mesh_node.mesh.surface_get_material(0)
	if source == null:
		return
	var mat: StandardMaterial3D = source.duplicate() as StandardMaterial3D
	if mat == null:
		return
	mat.albedo_texture = albedo
	# Цвет материала умножается на текстуру: белый — цвет текстуры как есть.
	mat.albedo_color = Color(1.0, 1.0, 1.0, mat.albedo_color.a)
	mat.uv1_scale = Vector3(tile, tile, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if normal != null:
		mat.normal_enabled = true
		mat.normal_texture = normal
		mat.normal_scale = 1.0
	mesh_node.mesh.surface_set_material(0, mat)
	# Материал теперь свой у этого меша — переопределять его не нужно.
	mesh_node.material_override = null
