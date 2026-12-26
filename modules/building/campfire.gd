class_name Campfire
extends Interactable
## Костёр. Строит модель, огонь, свет и коллизию сам.
## E — разжечь или подкинуть дров (тратит 1 древесину). Горит, пока есть топливо.

@export var fuel_per_wood: float = 60.0
@export var max_fuel: float = 300.0
@export var burn_per_second: float = 1.0
@export var heat_radius: float = 6.0
## Радиус, на котором слышно костёр (метры). Дальше звука нет.
@export var sound_radius: float = 18.0

var lit: bool = false
var fuel: float = 0.0

var _flame: MeshInstance3D = null
var _light: OmniLight3D = null
var _sound: AudioStreamPlayer3D = null


func _ready() -> void:
	if display_name == "Объект":
		display_name = "Костёр"
	super._ready()
	add_to_group("campfire")
	_build_visual()
	_update_visual()


func _process(delta: float) -> void:
	if not lit:
		return
	fuel = maxf(0.0, fuel - burn_per_second * delta)
	if fuel <= 0.0:
		lit = false
		_update_visual()


func is_lit() -> bool:
	return lit


func get_heat_radius() -> float:
	return heat_radius


## Можно ли сейчас поспать у этого костра: ночь и огонь ещё горит.
func can_sleep_here() -> bool:
	if not lit or fuel < max_fuel * 0.25:
		return false
	if WorldClock == null or not WorldClock.is_night():
		return false
	return true


func get_interaction_prompt(actor: Node = null) -> String:
	if can_sleep_here():
		return "ПКМ — спать до утра у костра (%s)" % WorldClock.get_time_text()
	var wood: int = 0
	if actor != null and actor.inventory != null:
		wood = actor.inventory.get_count(&"wood")
	if wood > 0 and fuel < max_fuel:
		if lit:
			return "ПКМ — подкинуть дров: Костёр (дров в инвентаре: %d)" % wood
		return "ПКМ — разжечь: Костёр (дров в инвентаре: %d)" % wood
	if lit:
		return "Костёр горит. Нужна древесина, чтобы поддерживать огонь"
	return "Нужна древесина, чтобы разжечь костёр"


func _on_interact(actor: Node) -> void:
	if actor == null or actor.inventory == null:
		return
	if can_sleep_here() and actor.is_in_group("player"):
		_sleep_until_morning(actor)
		return
	if fuel >= max_fuel:
		Events.action_failed.emit("Костёр уже полон")
		return
	if not actor.inventory.has_item(&"wood", 1):
		Events.action_failed.emit("Нужна древесина для костра")
		return
	actor.inventory.remove_item(&"wood", 1)
	fuel = minf(max_fuel, fuel + fuel_per_wood)
	if not lit:
		lit = true
		if actor.has_method("add_xp"):
			actor.add_xp(&"survival", 2.0)
		Events.notice.emit("Костёр разожжён")
	_update_visual()
	if lit:
		Events.campfire_lit.emit(self)


## Сон у костра: время летит до 7 утра, здоровье и силы восстанавливаются.
func _sleep_until_morning(actor: Node) -> void:
	if WorldClock == null:
		return
	var hours: int = WorldClock.sleep_until_morning()
	if hours <= 0:
		Events.action_failed.emit("Ещё рано спать")
		return
	if actor.get("needs") != null:
		var n = actor.get("needs")
		n.heal(n.max_health)
		n.hunger = clampf(n.hunger - 12.0, 0.0, n.max_hunger)
		n.thirst = clampf(n.thirst - 15.0, 0.0, n.max_thirst)
		n.warmth = clampf(n.max_warmth, 0.0, n.max_warmth)
	if actor.has_method("add_xp"):
		actor.add_xp(&"survival", 6.0)
	Events.player_slept.emit(hours)
	Events.notice.emit("Вы поспали у костра %d ч. Здоровье восстановлено." % hours)


func _update_visual() -> void:
	if _flame != null:
		_flame.visible = lit
	if _light != null:
		_light.light_energy = 2.2 if lit else 0.0
	_update_sound()


## Петля костра: играет, пока горит, и только пока в радиусе слышимости есть слушатель.
func _update_sound() -> void:
	if _sound == null:
		return
	_sound.max_distance = sound_radius
	if _sound.stream == null:
		return
	if lit and not _sound.playing:
		_sound.play()
	elif not lit and _sound.playing:
		_sound.stop()


## На выходе из дерева останавливаем петлю: иначе поток костра «висит» в памяти.
func _exit_tree() -> void:
	if _sound == null:
		return
	_sound.stop()
	_sound.stream = null


func _make_material(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	var base: MeshInstance3D = MeshInstance3D.new()
	var base_mesh: CylinderMesh = CylinderMesh.new()
	base_mesh.top_radius = 0.62
	base_mesh.bottom_radius = 0.75
	base_mesh.height = 0.14
	base_mesh.radial_segments = 10
	base_mesh.rings = 1
	base.mesh = base_mesh
	base.material_override = _make_material(Color("#6E6E6E"))
	base.position = Vector3(0.0, 0.07, 0.0)
	visual.add_child(base)

	var log_angles: Array = [20.0, 140.0, 260.0]
	for i in range(log_angles.size()):
		var log_mi: MeshInstance3D = MeshInstance3D.new()
		var log_mesh: CylinderMesh = CylinderMesh.new()
		log_mesh.top_radius = 0.08
		log_mesh.bottom_radius = 0.08
		log_mesh.height = 0.9
		log_mesh.radial_segments = 6
		log_mesh.rings = 1
		log_mi.mesh = log_mesh
		log_mi.material_override = _make_material(Color("#6B4423"))
		var ang: float = deg_to_rad(float(log_angles[i]))
		log_mi.position = Vector3(cos(ang) * 0.3, 0.34, sin(ang) * 0.3)
		log_mi.rotation_degrees = Vector3(60.0, rad_to_deg(ang), 0.0)
		visual.add_child(log_mi)

	_flame = MeshInstance3D.new()
	var flame_mesh: CylinderMesh = CylinderMesh.new()
	flame_mesh.top_radius = 0.0
	flame_mesh.bottom_radius = 0.22
	flame_mesh.height = 0.6
	flame_mesh.radial_segments = 8
	flame_mesh.rings = 1
	_flame.mesh = flame_mesh
	var flame_mat: StandardMaterial3D = StandardMaterial3D.new()
	flame_mat.albedo_color = Color("#FF9A3C")
	flame_mat.emission_enabled = true
	flame_mat.emission = Color("#FF7A1A")
	flame_mat.emission_energy_multiplier = 2.2
	SurfaceTextures.make_matte(flame_mat)
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flame.material_override = flame_mat
	_flame.position = Vector3(0.0, 0.62, 0.0)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(_flame)

	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, 0.9, 0.0)
	_light.light_color = Color("#FFB066")
	_light.light_energy = 2.2
	_light.omni_range = 8.0
	_light.omni_attenuation = 1.4
	_light.shadow_enabled = false
	visual.add_child(_light)

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 0.65
	shape.height = 0.8
	col.shape = shape
	col.position = Vector3(0.0, 0.4, 0.0)
	add_child(col)

	_sound = AudioStreamPlayer3D.new()
	_sound.name = "Sound"
	_sound.stream = Audio.get_stream(Audio.CAMPFIRE_KEY, true)
	_sound.bus = &"SFX"
	_sound.volume_db = -4.0
	_sound.unit_size = 4.0
	_sound.max_distance = sound_radius
	_sound.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_sound.position = Vector3(0.0, 0.6, 0.0)
	add_child(_sound)


func get_save_data() -> Dictionary:
	return {"fuel": fuel, "lit": lit}


func load_save_data(data: Dictionary) -> void:
	fuel = float(data.get("fuel", 0.0))
	lit = bool(data.get("lit", false))
	_update_visual()
