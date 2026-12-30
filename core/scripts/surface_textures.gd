class_name SurfaceTextures
extends RefCounted
## Готовые текстуры мира (травы, песка, камня, коры и т.д.) — один вход для всех систем.
##
## Файлы лежат в res://assets/textures/:
##   grass_albedo.jpg  + grass_normal.jpg  — газон
##   sand_albedo.jpg   + sand_normal.jpg   — песок
##   dirt_albedo.jpg                       — земля (пока не используется на острове)
##   stone_albedo.jpg  + stone_normal.jpg  — камни, валуны
##   bark_albedo.jpg   + bark_normal.jpg   — кора деревьев
##   snow_albedo.jpg   + snow_normal.jpg   — снег (запас на зиму)
##
## Расширения можно менять (.png/.jpg/.jpeg/.webp) — ищется по порядку.
## Если файла нет — get_* вернёт null, и остаётся прежний цвет материала.

const TEX_DIR: String = "res://assets/textures/"
const EXTENSIONS: Array[String] = [".png", ".jpg", ".jpeg", ".webp"]
## Землистые поверхности: PBR при наличии карт rough/ao (бликов и отражений нет, roughness из карты), иначе матовые.
const MATTE_KEYS: Array[String] = ["grass", "sand", "dirt", "stone", "bark", "snow"]
const FOLIAGE_KEYS: Array[String] = ["leaves", "needles"]
const DRY_SPECULAR: float = 0.18
const WET_SPECULAR: float = 0.6

static var _cache: Dictionary = {}
static var wetness: float = 0.0
static var _pbr_refs: Array = []

## Рисунок «шкуры кавмена» из атласа caveman_albedo.png (полосатый мех).
## Атлас — палитра квадратиков + мех в правой нижней половине; берём только мех.
static func get_caveman_skin() -> Texture2D:
	var key: String = "_caveman_skin"
	if _cache.has(key):
		return _cache[key]
	var atlas: Texture2D = get_albedo("caveman")
	if atlas == null:
		return null
	var region: AtlasTexture = AtlasTexture.new()
	region.atlas = atlas
	region.region = Rect2(atlas.get_width() * 0.27, atlas.get_height() * 0.27, atlas.get_width() * 0.73, atlas.get_height() * 0.72)
	_cache[key] = region
	return region


## Цветная картинка поверхности: "grass", "sand", "stone", "bark", "dirt", "snow".
static func get_albedo(key: String) -> Texture2D:
	return _load_texture(key + "_albedo")


## Карта рельефа поверхности (может отсутствовать — вернётся null).
static func get_normal(key: String) -> Texture2D:
	return _load_texture(key + "_normal")


static func get_roughness(key: String) -> Texture2D:
	return _load_texture(key + "_rough")


static func get_ao(key: String) -> Texture2D:
	return _load_texture(key + "_ao")


static func has_surface(key: String) -> bool:
	return get_albedo(key) != null


## Полностью убирает блики и отражения у любого материала: поверхность становится матовой.
## Блики в игре не нужны нигде — это low-poly с плоскими цветами.
static func make_matte(mat: StandardMaterial3D) -> StandardMaterial3D:
	if mat == null:
		return null
	mat.metallic = 0.0
	mat.roughness = 1.0
	mat.metallic_specular = 0.0
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return mat


static func make_pbr(mat: StandardMaterial3D) -> StandardMaterial3D:
	if mat == null:
		return null
	mat.metallic = 0.0
	mat.roughness = 1.0
	mat.metallic_specular = 0.5
	mat.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	return mat


static func _prune_pbr() -> void:
	var alive: Array = []
	for r in _pbr_refs:
		var m: Variant = r.get_ref() if r != null else null
		if m != null and is_instance_valid(m):
			alive.append(r)
	_pbr_refs = alive


## Влажность мира 0..1: сильнее намокание — сильнее блики у PBR-материалов.
static func set_wetness(w: float) -> void:
	wetness = clampf(w, 0.0, 1.0)
	_prune_pbr()
	var spec: float = lerpf(DRY_SPECULAR, WET_SPECULAR, wetness)
	for r in _pbr_refs:
		var m: Variant = r.get_ref()
		if m is StandardMaterial3D:
			(m as StandardMaterial3D).metallic_specular = spec


## Карту рельефа нормалей можно приглушить (0 — без рельефа, 1 — как в файле).
static func _load_texture(base_name: String) -> Texture2D:
	if _cache.has(base_name):
		return _cache[base_name] as Texture2D
	var found: Texture2D = null
	# Сначала — обычная загрузка ресурса (файл уже импортирован редактором Godot).
	for ext in EXTENSIONS:
		var file_path: String = TEX_DIR + base_name + ext
		if ResourceLoader.exists(file_path):
			var res: Resource = load(file_path)
			if res is Texture2D:
				found = res as Texture2D
				break
	# Запасной путь: файл лежит в папке, но ещё не импортирован — читаем картинку напрямую.
	if found == null:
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
				found = tex
			break
	_cache[base_name] = found
	return found


## Настраивает материал: вешает текстуру цвета, рельеф и ставит повторение.
## tile_u / tile_v — сколько раз текстура повторяется по ширине и высоте.
## tint — цветовой множитель (белый — как в файле, тёплый — подкрасить).
static func apply_to_material(
	mat: StandardMaterial3D,
	key: String,
	tile_u: float = 1.0,
	tile_v: float = 1.0,
	normal_strength: float = 1.0,
	tint: Color = Color(1.0, 1.0, 1.0)
) -> bool:
	if mat == null:
		return false
	var albedo: Texture2D = get_albedo(key)
	if albedo == null:
		# У моря нет текстуры: цвет и блеск задаёт сам материал, менять его не нужно.
		return key == "sea"
	mat.albedo_texture = albedo
	# Цвет материала умножается на текстуру: белый — цвет текстуры как есть.
	mat.albedo_color = Color(tint.r, tint.g, tint.b, mat.albedo_color.a)
	mat.uv1_scale = Vector3(tile_u, tile_v, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	# Земля, песок, камень и кора не блестят: ни бликов солнца, ни отражений неба.
	if MATTE_KEYS.has(key):
		var rough: Texture2D = get_roughness(key) if key != "bark" else null
		if rough != null:
			make_pbr(mat)
			mat.metallic_specular = lerpf(DRY_SPECULAR, WET_SPECULAR, wetness)
			if _pbr_refs.size() >= 256:
				_prune_pbr()
			var known: bool = false
			for r in _pbr_refs:
				if r != null and r.get_ref() == mat:
					known = true
					break
			if not known:
				_pbr_refs.append(weakref(mat))
			mat.roughness_texture = rough
			mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			var ao: Texture2D = get_ao(key)
			if ao != null:
				mat.ao_enabled = true
				mat.ao_texture = ao
				mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				mat.ao_light_affect = 0.5
		else:
			make_matte(mat)
	var normal: Texture2D = get_normal(key)
	if normal != null and normal_strength > 0.0:
		mat.normal_enabled = true
		mat.normal_texture = normal
		mat.normal_scale = normal_strength
	return true


## Текстурирует крону дерева: листва/хвоя с рельефом, без бликов и тайлинга атласа.
static func apply_foliage_material(
	mat: StandardMaterial3D,
	key: String,
	tile_u: float = 1.0,
	tile_v: float = 1.0,
	tint: Color = Color(1.0, 1.0, 1.0)
) -> bool:
	if mat == null or not FOLIAGE_KEYS.has(key):
		return false
	var albedo: Texture2D = _load_texture(key + "_albedo")
	if albedo == null:
		return false
	mat.albedo_texture = albedo
	mat.albedo_color = tint
	mat.uv1_scale = Vector3(tile_u, tile_v, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_setup_foliage_alpha(mat, 0.45)
	make_matte(mat)
	var normal: Texture2D = _load_texture(key + "_normal")
	if normal != null:
		mat.normal_enabled = true
		mat.normal_texture = normal
		mat.normal_scale = 0.6
	return true


static func _setup_foliage_alpha(mat: StandardMaterial3D, alpha_threshold: float) -> void:
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = alpha_threshold
	mat.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
	mat.alpha_antialiasing_edge = 0.45


## Материал карточки листвы (RGBA-атлас с прозрачностью, alpha-scissor, двусторонний).
static func make_foliage_card_material(key: String, tint: Color = Color(1.0, 1.0, 1.0), alpha_threshold: float = 0.45) -> StandardMaterial3D:
	if not FOLIAGE_KEYS.has(key):
		return null
	var albedo: Texture2D = _load_texture(key + "_albedo")
	if albedo == null:
		return null
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = albedo
	mat.albedo_color = tint
	_setup_foliage_alpha(mat, alpha_threshold)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	make_matte(mat)
	var normal: Texture2D = _load_texture(key + "_normal")
	if normal != null:
		mat.normal_enabled = true
		mat.normal_texture = normal
		mat.normal_scale = 0.5
	return mat


## Автоматически подбирает текстуру для построек, собранных кодом из цветных
## примитивов: коричнево-деревянные части получают кору, серые — камень.
## Цвет примитива сохраняется как оттенок текстуры (tint).
## Не трогает: уже текстурированное, светящееся (огонь, руда), прозрачное,
## красное (флажки) и всё, что не серое и не деревянное.
## Возвращает, сколько мешей получило текстуру.
static func apply_auto(root: Node, tile: float = 2.0, normal_strength: float = 0.7) -> int:
	if root == null:
		return 0
	var count: int = 0
	for child in root.get_children():
		if child is MeshInstance3D:
			if _auto_one(child as MeshInstance3D, tile, normal_strength):
				count += 1
		else:
			count += apply_auto(child, tile, normal_strength)
	return count


static func _auto_one(mi: MeshInstance3D, tile: float, normal_strength: float) -> bool:
	if mi == null or mi.mesh == null or mi.has_meta("model_mesh"):
		return false
	var source: Material = mi.material_override
	if source == null:
		source = mi.mesh.surface_get_material(0)
	if source == null or not (source is StandardMaterial3D):
		return false
	var m: StandardMaterial3D = source as StandardMaterial3D
	if m.albedo_texture != null:
		return false
	if m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or m.emission_enabled:
		return false
	if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return false
	var c: Color = m.albedo_color
	var key: String = ""
	if c.s < 0.16:
		key = "stone"
	else:
		var h: float = c.h * 360.0
		if h >= 14.0 and h <= 45.0 and c.v >= 0.12:
			key = "bark"
	if key == "" or not has_surface(key):
		return false
	var mx: float = maxf(0.001, maxf(c.r, maxf(c.g, c.b)))
	var tint: Color = Color(
		clampf(c.r / mx * 1.5, 0.0, 1.0),
		clampf(c.g / mx * 1.5, 0.0, 1.0),
		clampf(c.b / mx * 1.5, 0.0, 1.0)
	)
	var mat: StandardMaterial3D = m.duplicate() as StandardMaterial3D
	if mat == null:
		return false
	if not apply_to_material(mat, key, tile, tile, normal_strength, tint):
		return false
	mi.material_override = mat
	return true
