extends Node
## Погода ORIGIN: визуал дождя/снега (GPUParticles3D у камеры), туман и ветер.
## Только атмосфера: логику мира, HUD и сохранения не трогает, кроме своей строки.

const WeatherData = preload("res://data/weather/weather_data.gd")
const TYPES: Array[String] = WeatherData.TYPES
const NAMES: Dictionary = WeatherData.NAMES

const FOG_BASE_END: float = 850.0
const FOG_BASE_BEGIN: float = 260.0
const WET_RAIN_RATE: float = 1.0 / 20.0
const WET_DRY_RATE: float = 1.0 / 75.0

var current: String = "clear"
var wind: float = 0.0
var wetness: float = 0.0
var _wet_applied: float = -1.0
var _timer: float = 45.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _rain: GPUParticles3D = null
var _snow: GPUParticles3D = null
var _host: Node3D = null
var _env: Environment = null

var _fog_base_end: float = FOG_BASE_END
var _fog_base_begin: float = FOG_BASE_BEGIN
var _fog_base_ready: bool = false
var _applied_wind: float = NAN


func _ready() -> void:
	_rng.randomize()
	set_process(true)
	_timer = _rng.randf_range(35.0, 90.0)


func _process(delta: float) -> void:
	if current == "rain":
		wetness = minf(1.0, wetness + WET_RAIN_RATE * delta)
	else:
		wetness = maxf(0.0, wetness - WET_DRY_RATE * delta)
	if absf(wetness - _wet_applied) > 0.02:
		_wet_applied = wetness
		Terrain.set_wetness(wetness)
	if _host == null or not is_instance_valid(_host):
		_host = null
		_rain = null
		_snow = null
		_attach()
	else:
		var cam: Camera3D = get_viewport().get_camera_3d()
		if cam != null and cam != _host:
			_rebind_camera(cam)
	if _host == null:
		return
	_timer -= delta
	if _timer <= 0.0:
		_roll()
	_apply_wind()
	_update_cave_hide()


func _update_cave_hide() -> void:
	var cm: Node = get_node_or_null("/root/CaveManager")
	var hidden: bool = cm != null and bool(cm.call("is_inside"))
	for node in [_rain, _snow]:
		if node != null and is_instance_valid(node) and node.visible == hidden:
			node.visible = not hidden


func _rebind_camera(cam: Camera3D) -> void:
	for node in [_rain, _snow]:
		if node != null and is_instance_valid(node):
			node.reparent(cam, false)
	_host = cam
	_find_env()
	_apply_state()


func _attach() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	_host = cam
	_build_particles()
	_find_env()
	_apply_state()


func _find_env() -> void:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	var we: WorldEnvironment = scene.find_child("WorldEnvironment", true, false) as WorldEnvironment
	if we != null and we.environment != null:
		if we.environment != _env:
			_env = we.environment
			_fog_base_ready = false
		if not _fog_base_ready:
			if _env.fog_depth_end > 0.0:
				_fog_base_end = _env.fog_depth_end
			if _env.fog_depth_begin > 0.0:
				_fog_base_begin = _env.fog_depth_begin
			_fog_base_ready = true


func _make_particles(amount: int, life: float, speed: float, size: float, falling_dir: Vector3, billboard: bool) -> GPUParticles3D:
	var node: GPUParticles3D = GPUParticles3D.new()
	node.amount = amount
	node.lifetime = life
	node.emitting = false
	node.local_coords = false
	node.visibility_aabb = AABB(Vector3(-30.0, -30.0, -30.0), Vector3(60.0, 60.0, 60.0))
	node.preprocess = life
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(22.0, 1.0, 22.0)
	pm.direction = falling_dir
	pm.spread = 8.0
	pm.initial_velocity_min = speed
	pm.initial_velocity_max = speed * 1.2
	pm.gravity = Vector3(0.0, -1.5 if billboard else -8.0, 0.0)
	node.process_material = pm
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(size, size if billboard else size * 8.0)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.75, 0.8, 0.9, 0.55)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	quad.material = mat
	node.draw_pass_1 = quad
	return node


func _build_particles() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_rain = _make_particles(260, 1.1, 22.0, 0.03, Vector3(0.0, -1.0, 0.0), false)
	_snow = _make_particles(220, 5.0, 1.2, 0.07, Vector3(0.0, -1.0, 0.0), true)
	_rain.position = Vector3(0.0, 14.0, 0.0)
	_snow.position = Vector3(0.0, 12.0, 0.0)
	_host.add_child(_rain)
	_host.add_child(_snow)


func _roll_type() -> String:
	var pos: Vector3 = Vector3.ZERO
	var has_pos: bool = false
	var pl: Node = get_tree().get_first_node_in_group("player")
	if pl != null and pl is Node3D:
		pos = (pl as Node3D).global_position
		has_pos = true
	elif _host != null and is_instance_valid(_host):
		pos = _host.global_position
		has_pos = true
	if not has_pos:
		return TYPES[_rng.randi_range(0, TYPES.size() - 1)]
	var biome: String = Terrain.biome_at(pos.x, pos.z)
	var weights: Dictionary = WeatherData.BIOME_WEIGHTS.get(biome, {}) as Dictionary
	var total: float = 0.0
	for t in weights.keys():
		total += float(weights[t])
	if total <= 0.0:
		return TYPES[_rng.randi_range(0, TYPES.size() - 1)]
	var r: float = _rng.randf() * total
	var acc: float = 0.0
	var last: String = ""
	for t in weights.keys():
		var wname: String = String(t)
		acc += float(weights[wname])
		last = wname
		if r < acc:
			return wname
	if last != "":
		return last
	return TYPES[_rng.randi_range(0, TYPES.size() - 1)]


func _roll() -> void:
	current = _roll_type()
	var strong: bool = current in ["wind", "rain", "snow"]
	wind = _rng.randf_range(3.0, 9.0) if strong else _rng.randf_range(-1.0, 1.0)
	_timer = _rng.randf_range(35.0, 90.0)
	_apply_state()


func _apply_state() -> void:
	if _rain != null and is_instance_valid(_rain):
		_rain.emitting = current == "rain"
	if _snow != null and is_instance_valid(_snow):
		_snow.emitting = current == "snow"
	_apply_env()
	_applied_wind = NAN
	_apply_wind()


func _apply_wind() -> void:
	if is_equal_approx(wind, _applied_wind):
		return
	_applied_wind = wind
	for node in [_rain, _snow]:
		if node == null or not is_instance_valid(node):
			continue
		var pm: ParticleProcessMaterial = node.process_material as ParticleProcessMaterial
		if pm == null:
			continue
		var is_rain: bool = node == _rain
		pm.gravity = Vector3(wind * (2.0 if is_rain else 1.5), -8.0 if is_rain else -1.5, 0.0)
		pm.direction = Vector3(wind * 0.08, -1.0, 0.0).normalized()


func _apply_env() -> void:
	if _env == null or not is_instance_valid(_env):
		_find_env()
	if _env == null or not is_instance_valid(_env):
		return
	if current == "fog":
		_env.fog_depth_begin = maxf(_fog_base_begin * 0.25, 20.0)
		_env.fog_depth_end = maxf(_fog_base_end * 0.3, 120.0)
	elif current == "rain":
		_env.fog_depth_begin = _fog_base_begin * 0.6
		_env.fog_depth_end = _fog_base_end * 0.7
	else:
		_env.fog_depth_begin = _fog_base_begin
		_env.fog_depth_end = _fog_base_end


func get_text() -> String:
	return str(NAMES.get(current, "Ясно"))


func get_full_text() -> String:
	return get_text()


func reset_for_new_world() -> void:
	if _env != null and is_instance_valid(_env) and _fog_base_ready:
		_env.fog_depth_begin = _fog_base_begin
		_env.fog_depth_end = _fog_base_end
	for node in [_rain, _snow]:
		if node != null and is_instance_valid(node):
			var parent: Node = node.get_parent()
			if parent != null:
				parent.remove_child(node)
			node.queue_free()
	_rain = null
	_snow = null
	_host = null
	_env = null
	_fog_base_ready = false
	_fog_base_end = FOG_BASE_END
	_fog_base_begin = FOG_BASE_BEGIN
	_applied_wind = NAN
	wetness = 0.0
	_wet_applied = -1.0
	Terrain.set_wetness(0.0)
	current = "clear"
	wind = 0.0
	_timer = _rng.randf_range(35.0, 90.0)


func set_weather(weather_type: String) -> void:
	if not TYPES.has(weather_type):
		return
	current = weather_type
	_timer = _rng.randf_range(35.0, 90.0)
	_apply_state()
