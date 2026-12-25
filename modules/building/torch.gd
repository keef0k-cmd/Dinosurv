class_name Torch
extends Interactable
## Факел — переносной источник света. Горит burn_time секунд, потом гаснет.
## Не взаимодействует (ПКМ не нужна): ставится клавишей B и просто светит.
## Сохраняется автоматически вместе с остальным миром.

@export var burn_time: float = 600.0
@export var light_energy: float = 1.8
@export var light_range: float = 7.0

var lit: bool = true
var time_left: float = 600.0

var _flame: MeshInstance3D = null
var _light: OmniLight3D = null
var _flame_mat: StandardMaterial3D = null


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Факел"
	super._ready()
	add_to_group("torch")
	time_left = burn_time
	_build_visual()
	_update_visual()


func _process(delta: float) -> void:
	if not lit:
		return
	time_left = maxf(0.0, time_left - delta)
	if time_left <= 0.0:
		lit = false
		_update_visual()


func can_interact() -> bool:
	return false


func is_lit() -> bool:
	return lit


func _update_visual() -> void:
	if _flame != null:
		_flame.visible = lit
	if _light != null:
		_light.light_energy = light_energy if lit else 0.0
	if _flame_mat != null:
		_flame_mat.emission_energy_multiplier = 2.2 if lit else 0.0


func _make_material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	# Шест.
	var post: MeshInstance3D = MeshInstance3D.new()
	var post_mesh: CylinderMesh = CylinderMesh.new()
	post_mesh.top_radius = 0.05
	post_mesh.bottom_radius = 0.07
	post_mesh.height = 1.3
	post_mesh.radial_segments = 6
	post_mesh.rings = 1
	post.mesh = post_mesh
	post.material_override = _make_material(Color("#7A4B22"))
	post.position = Vector3(0.0, 0.65, 0.0)
	visual.add_child(post)

	# Обмотка.
	var wrap: MeshInstance3D = MeshInstance3D.new()
	var wrap_mesh: CylinderMesh = CylinderMesh.new()
	wrap_mesh.top_radius = 0.09
	wrap_mesh.bottom_radius = 0.08
	wrap_mesh.height = 0.22
	wrap_mesh.radial_segments = 8
	wrap_mesh.rings = 1
	wrap.mesh = wrap_mesh
	wrap.material_override = _make_material(Color("#4C7A3E"))
	wrap.position = Vector3(0.0, 1.32, 0.0)
	visual.add_child(wrap)

	# Пламя.
	_flame = MeshInstance3D.new()
	var flame_mesh: CylinderMesh = CylinderMesh.new()
	flame_mesh.top_radius = 0.0
	flame_mesh.bottom_radius = 0.15
	flame_mesh.height = 0.42
	flame_mesh.radial_segments = 8
	flame_mesh.rings = 1
	_flame.mesh = flame_mesh
	_flame_mat = StandardMaterial3D.new()
	_flame_mat.albedo_color = Color("#FFB055")
	_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flame_mat.emission_enabled = true
	_flame_mat.emission = Color("#FF8A2A")
	SurfaceTextures.make_matte(_flame_mat)
	_flame_mat.emission_energy_multiplier = 2.2
	_flame.material_override = _flame_mat
	_flame.position = Vector3(0.0, 1.62, 0.0)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(_flame)

	# Свет.
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, 1.65, 0.0)
	_light.light_color = Color("#FFB46A")
	_light.light_energy = light_energy
	_light.omni_range = light_range
	_light.omni_attenuation = 1.6
	_light.shadow_enabled = false
	visual.add_child(_light)

	# Маленькая коллизия, чтобы факел был физическим объектом.
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 0.12
	shape.height = 1.3
	col.shape = shape
	col.position = Vector3(0.0, 0.65, 0.0)
	add_child(col)


func get_save_data() -> Dictionary:
	return {"lit": lit, "time_left": time_left}


func load_save_data(data: Dictionary) -> void:
	lit = bool(data.get("lit", true))
	time_left = float(data.get("time_left", burn_time))
	_update_visual()
