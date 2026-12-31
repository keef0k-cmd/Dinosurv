class_name HumanoidVisual
extends RefCounted
## Собирает простую low-poly фигурку человечка из примитивов.
## Одна и та же модель используется для игрока, жителей и монстров:
## меняются только цвета и пропорции.
##
## Ноги стоят на y = 0, лицо смотрит в +Z — так же, как поворачивает Actor.
##
## Руки висят на шарнирах (Node3D), поэтому их можно поворачивать —
## так делается анимация удара: поворот шарнира «ArmRightPivot».
## В правой руке есть пустой узел «HandRight»: к нему цепляется оружие
## (WeaponVisual), и оно двигается вместе с рукой.

const FEET_Y: float = 0.0
const TOTAL_HEIGHT: float = 1.5
## Готовая low-poly модель кавмена (Sketchfab / MadGamesmith): дядька в полосатой
## шкуре с дубиной. Один меш с нарисованной текстурой, лицом смотрит в +Z.
## Ноги, руки и голова двигаются шейдером caveman_anim.gdshader (скрипт caveman_model.gd).
const CAVEMAN_MODEL_PATH: String = "res://assets/models/caveman/Caveman.fbx"
const CAVEMAN_TEXTURE_PATH: String = "res://assets/models/caveman/CavemanTexture_01.png"
const CAVEMAN_ANIM_SCRIPT_PATH: String = "res://core/scripts/caveman_model.gd"
const CAVEMAN_TINT_MASK_PATH: String = "res://assets/models/caveman/CavemanTintMask.png"
## Где находится правый плечевой шарнир (относительно ступней).
const SHOULDER_RIGHT: Vector3 = Vector3(0.27, 1.02, 0.0)
const SHOULDER_LEFT: Vector3 = Vector3(-0.27, 1.02, 0.0)

static var _accessory_cache: Dictionary = {}


static func build(
	parent: Node3D,
	body_color: Color = Color("#4C8FD6"),
	skin_color: Color = Color("#E8C39A"),
	scale_factor: float = 1.0,
	clothes_texture: Texture2D = null
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Model"
	parent.add_child(root)

	var leg_mat: StandardMaterial3D = _new_material(Color("#2F3A4A"))
	var body_mat: StandardMaterial3D = _new_material(body_color)
	var skin_mat: StandardMaterial3D = _new_material(skin_color)
	var hair_mat: StandardMaterial3D = _new_material(Color("#3A2A20"))
	# Текстура одежды/шкуры (например, рисунок кавмена): цвет остаётся оттенком.
	if clothes_texture != null:
		for m in [body_mat, leg_mat, hair_mat]:
			var mat: StandardMaterial3D = m as StandardMaterial3D
			mat.albedo_texture = clothes_texture
			mat.uv1_scale = Vector3(2.0, 2.0, 1.0)
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	# Ноги.
	_add_box(root, Vector3(0.15, 0.52, 0.17), Vector3(-0.11, 0.26, 0.0), leg_mat)
	_add_box(root, Vector3(0.15, 0.52, 0.17), Vector3(0.11, 0.26, 0.0), leg_mat)

	# Туловище.
	_add_box(root, Vector3(0.42, 0.48, 0.25), Vector3(0.0, 0.78, 0.0), body_mat)

	# Левая рука — простая, не двигается.
	_add_box(root, Vector3(0.12, 0.44, 0.13), Vector3(-0.27, 0.80, 0.0), body_mat)
	_add_box(root, Vector3(0.11, 0.11, 0.11), Vector3(-0.27, 0.52, 0.0), skin_mat)

	# Правая рука на шарнире: плечо сверху, кисть снизу.
	var shoulder: Node3D = Node3D.new()
	shoulder.name = "ArmRightPivot"
	shoulder.position = SHOULDER_RIGHT
	root.add_child(shoulder)

	var arm: Node3D = Node3D.new()
	arm.name = "ArmRight"
	shoulder.add_child(arm)
	_add_box(arm, Vector3(0.12, 0.44, 0.13), Vector3(0.0, -0.22, 0.0), body_mat)
	_add_box(arm, Vector3(0.11, 0.11, 0.11), Vector3(0.0, -0.50, 0.0), skin_mat)

	# Точка крепления оружия — в кисти.
	var hand: Node3D = Node3D.new()
	hand.name = "HandRight"
	hand.position = Vector3(0.0, -0.50, 0.0)
	arm.add_child(hand)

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


## Модель кавмена из FBX: «Model» (туда же смотрит lunge-анимация удара).
## Материал — матовый, текстура своя; цвет остаётся как на картинке.
## Если файла модели нет — вернёт null (тогда собирается обычный человечек).
static func build_caveman(
	parent: Node3D,
	scale_factor: float = 1.0,
	skin_tint: Color = Color.WHITE,
	clothes_tint: Color = Color.WHITE,
	accessory: String = ""
) -> Node3D:
	if parent == null or not ResourceLoader.exists(CAVEMAN_MODEL_PATH):
		return null
	var packed: PackedScene = load(CAVEMAN_MODEL_PATH) as PackedScene
	if packed == null:
		return null
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return null
	var root: Node3D = Node3D.new()
	root.name = "Model"
	var tex: Texture2D = null
	if ResourceLoader.exists(CAVEMAN_TEXTURE_PATH):
		tex = load(CAVEMAN_TEXTURE_PATH) as Texture2D
	# Скрипт анимации ставим ДО add_child, чтобы он сразу начал работать.
	if ResourceLoader.exists(CAVEMAN_ANIM_SCRIPT_PATH) and tex != null:
		var anim_script: GDScript = load(CAVEMAN_ANIM_SCRIPT_PATH) as GDScript
		if anim_script != null:
			# Маска тинта нужна только при перекраске (белые тинты — исходный вид).
			var mask: Texture2D = null
			if (skin_tint != Color.WHITE or clothes_tint != Color.WHITE) and ResourceLoader.exists(CAVEMAN_TINT_MASK_PATH):
				mask = load(CAVEMAN_TINT_MASK_PATH) as Texture2D
			root.set_script(anim_script)
			root.call("setup", inst, tex, skin_tint, clothes_tint, mask)
			if not is_equal_approx(scale_factor, 1.0):
				root.scale = Vector3.ONE * scale_factor
			root.position.y = FEET_Y
			_build_accessory(root, accessory)
			parent.add_child(root)
			return root
	# Запасной вариант без скрипта: матовый материал с той же текстурой.
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.albedo_color = Color(1.0, 1.0, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	SurfaceTextures.make_matte(mat)
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi != null:
			mi.material_override = mat
	root.add_child(inst)
	_build_accessory(root, accessory)
	parent.add_child(root)
	if not is_equal_approx(scale_factor, 1.0):
		root.scale = Vector3.ONE * scale_factor
	root.position.y = FEET_Y
	return root


## Найти шарнир правой руки в готовой модели (null, если модели нет).
static func find_arm_pivot(visual: Node3D) -> Node3D:
	if visual == null:
		return null
	return visual.find_child("ArmRightPivot", true, false) as Node3D


## Найти кисть правой руки (куда цепляется оружие).
static func find_hand(visual: Node3D) -> Node3D:
	if visual == null:
		return null
	return visual.find_child("HandRight", true, false) as Node3D


static func _build_accessory(root: Node3D, accessory: String) -> void:
	if root == null or not (accessory in ["reeds", "horns", "leaves", "shells", "bones", "skull"]):
		return
	var holder: Node3D = Node3D.new()
	holder.name = "Accessory_" + accessory
	holder.set_meta("accessory", accessory)
	root.add_child(holder)
	match accessory:
		"reeds":
			var reed_mat: StandardMaterial3D = _material(Color("#6E7A3C"))
			var reed_dark: StandardMaterial3D = _material(Color("#4C5A2A"))
			var r1: MeshInstance3D = _add_box(holder, Vector3(0.03, 0.36, 0.03), Vector3(-0.21, 1.80, 0.02), reed_mat)
			r1.rotation = Vector3(0.08, 0.0, 0.14)
			var r2: MeshInstance3D = _add_box(holder, Vector3(0.03, 0.40, 0.03), Vector3(-0.15, 1.82, 0.00), reed_dark)
			r2.rotation = Vector3(-0.06, 0.0, 0.02)
			var r3: MeshInstance3D = _add_box(holder, Vector3(0.03, 0.34, 0.03), Vector3(-0.09, 1.79, 0.03), reed_mat)
			r3.rotation = Vector3(0.06, 0.0, -0.10)
			_add_sphere(holder, 0.035, Vector3(-0.315, 1.93, 0.04), reed_dark)
		"horns":
			var horn_mat: StandardMaterial3D = _material(Color("#7A6A58"))
			var h1: MeshInstance3D = _add_box(holder, Vector3(0.07, 0.26, 0.07), Vector3(-0.27, 1.66, 0.08), horn_mat)
			h1.rotation = Vector3(0.0, 0.0, 0.52)
			var h2: MeshInstance3D = _add_box(holder, Vector3(0.07, 0.26, 0.07), Vector3(0.13, 1.66, 0.08), horn_mat)
			h2.rotation = Vector3(0.0, 0.0, -0.52)
			_add_sphere(holder, 0.045, Vector3(-0.35, 1.72, 0.08), horn_mat)
			_add_sphere(holder, 0.045, Vector3(0.21, 1.72, 0.08), horn_mat)
		"leaves":
			var leaf_mat: StandardMaterial3D = _material(Color("#4FA03C"))
			var leaf_dark: StandardMaterial3D = _material(Color("#347A2C"))
			var l1: MeshInstance3D = _add_box(holder, Vector3(0.22, 0.03, 0.14), Vector3(-0.17, 1.70, 0.04), leaf_mat)
			l1.rotation = Vector3(0.35, 0.4, 0.2)
			var l2: MeshInstance3D = _add_box(holder, Vector3(0.20, 0.03, 0.12), Vector3(-0.04, 1.73, 0.13), leaf_dark)
			l2.rotation = Vector3(-0.25, -0.5, -0.15)
			var l3: MeshInstance3D = _add_box(holder, Vector3(0.18, 0.03, 0.12), Vector3(0.03, 1.69, 0.00), leaf_mat)
			l3.rotation = Vector3(0.2, 1.1, -0.3)
		"shells":
			var shell_mat: StandardMaterial3D = _material(Color("#EFE3CB"))
			var shell_pink: StandardMaterial3D = _material(Color("#E2B79A"))
			var s1: MeshInstance3D = _add_sphere(holder, 0.075, Vector3(-0.16, 1.14, 0.23), shell_mat)
			s1.scale = Vector3(1.0, 0.9, 0.45)
			var s2: MeshInstance3D = _add_sphere(holder, 0.065, Vector3(0.02, 1.08, 0.22), shell_pink)
			s2.scale = Vector3(1.0, 0.85, 0.45)
			var s3: MeshInstance3D = _add_sphere(holder, 0.06, Vector3(-0.08, 0.98, 0.22), shell_mat)
			s3.scale = Vector3(1.0, 0.9, 0.45)
		"bones":
			var bone_mat: StandardMaterial3D = _material(Color("#E8DFC4"))
			var b1: MeshInstance3D = _add_box(holder, Vector3(0.05, 0.30, 0.05), Vector3(-0.07, 1.12, 0.23), bone_mat)
			b1.rotation = Vector3(0.0, 0.0, 0.72)
			var b2: MeshInstance3D = _add_box(holder, Vector3(0.05, 0.30, 0.05), Vector3(-0.07, 1.12, 0.24), bone_mat)
			b2.rotation = Vector3(0.0, 0.0, -0.72)
			_add_sphere(holder, 0.035, Vector3(-0.169, 1.007, 0.235), bone_mat)
			_add_sphere(holder, 0.035, Vector3(-0.169, 1.233, 0.235), bone_mat)
			_add_sphere(holder, 0.035, Vector3(0.029, 1.007, 0.235), bone_mat)
			_add_sphere(holder, 0.035, Vector3(0.029, 1.233, 0.235), bone_mat)
		"skull":
			var skull_mat: StandardMaterial3D = _material(Color("#D8D2C2"))
			var jaw_mat: StandardMaterial3D = _material(Color("#B8B0A0"))
			var sk: MeshInstance3D = _add_sphere(holder, 0.10, Vector3(-0.07, 1.80, 0.12), skull_mat)
			sk.scale = Vector3(1.0, 1.05, 1.0)
			var jaw: MeshInstance3D = _add_box(holder, Vector3(0.12, 0.06, 0.10), Vector3(-0.07, 1.71, 0.17), jaw_mat)
			jaw.rotation = Vector3(0.15, 0.0, 0.0)
			_add_box(holder, Vector3(0.06, 0.10, 0.08), Vector3(-0.07, 1.86, 0.02), skull_mat)


static func _material(color: Color) -> StandardMaterial3D:
	if _accessory_cache.has(color):
		return _accessory_cache[color] as StandardMaterial3D
	var mat: StandardMaterial3D = _new_material(color)
	_accessory_cache[color] = mat
	return mat


static func _new_material(color: Color) -> StandardMaterial3D:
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
