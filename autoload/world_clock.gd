extends Node
## WorldClock — часы мира и смена дня и ночи (автозагрузка).
##
## Время идёт само: сутки длятся day_length_seconds реальных секунд
## (по умолчанию 1200 с = 20 минут игры на полные сутки).
## Внутри суток time_of_day от 0.0 (полночь) до 1.0 (следующая полночь);
## 0.25 — 6 утра, 0.5 — полдень, 0.75 — 18 вечера.
##
## Что делает:
##   - крутит солнце, меняет его цвет и силу;
##   - меняет цвет неба, тумана и света окружения (утро, день, вечер, ночь);
##   - считает дни: Events.day_started(day) и Events.day_ended(day);
##   - сообщает, когда наступает ночь и утро: Events.night_began / Events.day_began;
##   - умеет проспать до утра: sleep_until_morning().
##
## Что даёт другим системам:
##   is_night() / is_day() / get_time_of_day() / get_hour() / get_day() / get_time_text()
##
## Сохранение: get_save_data() / load_save_data() (день и время суток).

signal hour_changed(hour: int)

## Сколько реальных секунд длится один игровой день.
@export var day_length_seconds: float = 1200.0
## С какого часа начинается новая игра (8 — утро).
@export var start_hour: float = 8.0
## Идёт ли время. Можно выключить для отладки.
@export var running: bool = true

## Границы ночи по времени суток: с 21:00 до 5:00.
const NIGHT_START_HOUR: float = 21.0
const NIGHT_END_HOUR: float = 5.0

var _time_of_day: float = 0.0
var _day: int = 1
var _was_night: bool = false
var _last_hour: int = -1
var _light_accum: float = 0.0
const LIGHT_UPDATE_SECONDS: float = 0.1

var _sun: DirectionalLight3D = null
var _env: Environment = null
var _sky_mat: ShaderMaterial = null
var _sun_base_energy: float = 1.25
var _binding: bool = false

var _camera: Camera3D = null
var _sky_bodies: Node3D = null
var _stars: MultiMeshInstance3D = null
var _moon: MeshInstance3D = null
var _moon_shade: MeshInstance3D = null
const MOON_DISTANCE: float = 190.0
const MOON_PHASE_DAYS: float = 8.0
const STARS_COUNT: int = 160

## Цвета неба и света по времени суток. Ключ — время 0..1.
const SKY_TOP_NIGHT: Color = Color(0.07, 0.10, 0.22)
const SKY_TOP_DAWN: Color = Color(0.42, 0.32, 0.42)
const SKY_TOP_DAY: Color = Color(0.36, 0.59, 0.84)
const SKY_HORIZON_NIGHT: Color = Color(0.13, 0.17, 0.32)
const SKY_HORIZON_DAWN: Color = Color(1.0, 0.70, 0.48)
const SKY_HORIZON_DAY: Color = Color(0.85, 0.93, 1.0)
const GROUND_NIGHT: Color = Color(0.13, 0.16, 0.19)
const GROUND_DAWN: Color = Color(0.44, 0.40, 0.28)
const GROUND_DAY: Color = Color(0.43, 0.55, 0.31)
const SUN_NIGHT: Color = Color(0.55, 0.66, 0.95)
const SUN_DAWN: Color = Color(1.0, 0.68, 0.44)
const SUN_DAY: Color = Color(1.0, 0.945, 0.84)
const AMBIENT_NIGHT: Color = Color(0.36, 0.43, 0.62)
const AMBIENT_DAWN: Color = Color(0.78, 0.72, 0.70)
const AMBIENT_DAY: Color = Color(0.80, 0.85, 0.80)


func _ready() -> void:
	_time_of_day = fposmod(start_hour / 24.0, 1.0)
	_was_night = is_night()
	Events.game_loaded.connect(_on_game_loaded)
	call_deferred("_bind_scene")
	print("WorldClock: сутки %.0f с, старт %s, день %d" % [
		day_length_seconds, get_time_text(), _day
	])


## Найти солнце и окружение в текущей сцене (сцена появляется позже автозагрузки).
func _bind_scene() -> void:
	if _binding:
		return
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	_binding = true
	if _sun == null:
		_sun = scene.find_child("Sun", true, false) as DirectionalLight3D
	if _env == null:
		var world_env: WorldEnvironment = scene.find_child("WorldEnvironment", true, false) as WorldEnvironment
		if world_env != null:
			_env = world_env.environment
			if _env != null and _env.sky != null and _env.sky.sky_material is ShaderMaterial:
				_sky_mat = _env.sky.sky_material as ShaderMaterial
	if _sun != null:
		_sun_base_energy = maxf(0.3, _sun.light_energy)
	_bind_camera()
	_binding = false
	if _sun != null or _env != null:
		_apply_lighting()


## Звёзды и луна: узел-контейнер вешается на текущую камеру (локально у неё).
func _bind_camera() -> void:
	if _camera != null and not is_instance_valid(_camera):
		if _sky_bodies != null and is_instance_valid(_sky_bodies):
			_sky_bodies.queue_free()
		_sky_bodies = null
		_camera = null
	if _sky_bodies != null and is_instance_valid(_sky_bodies):
		return
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	if cam.is_in_group("sky_camera"):
		return
	_camera = cam
	cam.add_to_group("sky_camera")
	_sky_bodies = Node3D.new()
	_sky_bodies.name = "SkyBodies"
	_sky_bodies.position = Vector3.ZERO
	_camera.add_child(_sky_bodies)
	_sky_bodies.top_level = true
	_sky_bodies.global_position = _camera.global_position
	_sky_bodies.global_rotation = Vector3.ZERO
	_build_stars()
	_build_moon()
	_apply_sky_bodies(0.0, 0.0, get_hour_float())


func _build_stars() -> void:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.9, 0.9)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.albedo_color = Color(0.95, 0.95, 1.0)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = false
	mat.disable_receive_shadows = true
	mat.disable_ambient_light = true
	quad.material = mat
	mm.mesh = quad
	mm.instance_count = STARS_COUNT
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 12345
	var radius: float = MOON_DISTANCE * 1.05
	for i in range(STARS_COUNT):
		var dir: Vector3 = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0))
		if dir.length_squared() < 0.001:
			dir = Vector3(0.0, 1.0, 0.0)
		dir = dir.normalized()
		if dir.y < 0.15:
			dir.y = absf(dir.y) + 0.15
			dir = dir.normalized()
		var sc: float = rng.randf_range(0.6, 1.6)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(sc, sc, sc)), dir * radius))
	_stars = MultiMeshInstance3D.new()
	_stars.name = "Stars"
	_stars.multimesh = mm
	_stars.material_override = mat
	_stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sky_bodies.add_child(_stars)


func _build_moon() -> void:
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 7.0
	sphere.height = 14.0
	sphere.radial_segments = 24
	sphere.rings = 12
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.92, 0.94, 0.88)
	mat.emission_enabled = true
	mat.emission = Color(0.85, 0.88, 0.8)
	mat.emission_energy_multiplier = 0.9
	sphere.material = mat
	_moon = MeshInstance3D.new()
	_moon.name = "Moon"
	_moon.mesh = sphere
	_moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sky_bodies.add_child(_moon)
	var shade_sphere: SphereMesh = SphereMesh.new()
	shade_sphere.radius = 7.05
	shade_sphere.height = 14.1
	shade_sphere.radial_segments = 24
	shade_sphere.rings = 12
	var shade_mat: StandardMaterial3D = StandardMaterial3D.new()
	shade_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shade_mat.albedo_color = Color(0.02, 0.03, 0.06)
	shade_mat.render_priority = 1
	shade_sphere.material = shade_mat
	_moon_shade = MeshInstance3D.new()
	_moon_shade.name = "MoonShade"
	_moon_shade.mesh = shade_sphere
	_moon_shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_moon.add_child(_moon_shade)


func _apply_sky_bodies(day_factor: float, _dusk_factor: float, h: float) -> void:
	if _sky_bodies != null and not is_instance_valid(_sky_bodies):
		_sky_bodies = null
		_stars = null
		_moon = null
		_moon_shade = null
		_camera = null
	if _sky_bodies == null:
		_bind_camera()
	if _sky_bodies == null or not is_instance_valid(_sky_bodies):
		return
	if _camera != null and is_instance_valid(_camera):
		_sky_bodies.global_position = _camera.global_position
		_sky_bodies.global_rotation = Vector3.ZERO
	var night_k: float = clampf(1.0 - day_factor * 2.0, 0.0, 1.0)
	if _stars != null and is_instance_valid(_stars):
		_stars.visible = night_k > 0.15
		_stars.rotation = Vector3(0.0, deg_to_rad(h * 1.5 + float(_day) * 0.6), 0.0)
	if _moon != null and is_instance_valid(_moon):
		_moon.visible = night_k > 0.1
		var hour_moon: float = (h + 6.0) if h < 6.0 else h - 18.0
		var elev: float = deg_to_rad(maxf(hour_moon * 9.0, 5.0))
		var az: float = deg_to_rad(35.0 + (h - 6.0) * 11.0) + PI
		_moon.position = Vector3(cos(elev) * sin(az), sin(elev), cos(elev) * cos(az)) * MOON_DISTANCE
		if _moon_shade != null and is_instance_valid(_moon_shade):
			var phase: float = fposmod(float(_day), MOON_PHASE_DAYS) / MOON_PHASE_DAYS
			var angle: float = phase * TAU
			_moon_shade.position = Vector3(cos(angle) * 7.0 * 2.6, 0.0, 0.0)


# ---------------------------------------------------------------- Время

func _process(delta: float) -> void:
	if not running:
		return
	_advance(delta / maxf(1.0, day_length_seconds))


## Продвинуть время на долю суток (0..1). Возвращает true, если сменились сутки.
func _advance(delta_fraction: float) -> bool:
	if delta_fraction <= 0.0:
		return false
	var before: float = _time_of_day
	_time_of_day = fposmod(_time_of_day + delta_fraction, 1.0)
	var new_day: bool = _time_of_day < before
	if new_day:
		_day += 1
		Events.day_started.emit(_day)
		Events.day_ended.emit(_day - 1)
	_check_phases()
	_light_accum += delta_fraction * maxf(1.0, day_length_seconds)
	if _light_accum >= LIGHT_UPDATE_SECONDS:
		_light_accum = 0.0
		_apply_lighting()
	var hour: int = get_hour()
	if hour != _last_hour:
		_last_hour = hour
		hour_changed.emit(hour)
	return new_day


func _check_phases() -> void:
	var night: bool = is_night()
	if night == _was_night:
		return
	_was_night = night
	if night:
		Events.night_began.emit(_day)
	else:
		Events.day_began.emit(_day)


func is_night() -> bool:
	var hour: float = get_hour_float()
	return hour >= NIGHT_START_HOUR or hour < NIGHT_END_HOUR


func is_day() -> bool:
	return not is_night()


## «Золотой час» — рассвет и закат: мягкий свет, полезно для атмосферы и зверей.
func is_dawn_or_dusk() -> bool:
	var h: float = get_hour_float()
	return (h >= 4.5 and h < 7.5) or (h >= 17.5 and h < 20.5)


func get_time_of_day() -> float:
	return _time_of_day


func get_hour_float() -> float:
	return _time_of_day * 24.0


func get_hour() -> int:
	return int(floor(get_hour_float())) % 24


func get_minute() -> int:
	return int(floor(fposmod(get_hour_float() * 60.0, 60.0)))


func get_day() -> int:
	return _day


## Строка «08:35» для интерфейса.
func get_time_text() -> String:
	return "%02d:%02d" % [get_hour(), get_minute()]


## «День 3 · 21:40 · ночь» — для HUD.
func get_full_text() -> String:
	var phase: String = "день"
	if is_night():
		phase = "ночь"
	elif is_dawn_or_dusk():
		phase = "рассвет"
	return "День %d · %s · %s" % [_day, get_time_text(), phase]


# ---------------------------------------------------------------- Сон

## Проспать до утра. Возвращает, сколько часов прошло (0 — уже утро).
func sleep_until_morning() -> int:
	var hours: int = 0
	var target_hour: float = 7.0
	var guard: int = 0
	while get_hour_float() < target_hour or get_hour_float() >= 21.0:
		_advance(1.0 / 24.0)
		hours += 1
		guard += 1
		if guard > 48:
			break
	if hours == 0:
		_apply_lighting()
	Events.notice.emit("Вы проснулись. %s" % get_full_text())
	return hours


## Установить время напрямую (отладка и события сюжета). hour 0..24.
func set_hour(hour: float) -> void:
	_time_of_day = fposmod(hour / 24.0, 1.0)
	_check_phases()
	_apply_lighting()
	_last_hour = -1


# ---------------------------------------------------------------- Свет и небо

## Пересчитывает солнце, небо, туман и свет окружения по текущему времени.
func _apply_lighting() -> void:
	# После перезапуска мира старые солнце/окружение могли освободиться — ищем в новой сцене.
	if _sun != null and not is_instance_valid(_sun):
		_sun = null
	if _env != null and not is_instance_valid(_env):
		_env = null
		_sky_mat = null
	if _sun == null and _env == null and not _binding:
		_bind_scene()
	var h: float = get_hour_float()
	# Высота солнца: 0 — ночь, 1 — полдень.
	var elevation: float = sin(clampf((h - 6.0) / 12.0, 0.0, 1.0) * PI)
	var day_factor: float = clampf(elevation, 0.0, 1.0)
	var dusk_factor: float = clampf(1.0 - absf(h - 6.5) / 1.6, 0.0, 1.0) + clampf(1.0 - absf(h - 19.0) / 1.8, 0.0, 1.0)
	dusk_factor = clampf(dusk_factor, 0.0, 1.0)

	if _sun != null:
		var sun_angle: float = -maxf(0.0, elevation) * 80.0
		_sun.rotation_degrees = Vector3(sun_angle, 35.0 + (h - 6.0) * 11.0, 0.0)
		var energy: float = _sun_base_energy * (0.18 + 0.82 * day_factor)
		_sun.light_energy = energy
		var c: Color = SUN_NIGHT.lerp(SUN_DAY, day_factor)
		c = c.lerp(SUN_DAWN, dusk_factor * 0.85)
		_sun.light_color = c

	if _env != null:
		var ambient: Color = AMBIENT_NIGHT.lerp(AMBIENT_DAY, day_factor)
		ambient = ambient.lerp(AMBIENT_DAWN, dusk_factor * 0.5)
		_env.ambient_light_color = ambient
		_env.ambient_light_energy = 0.26 + 0.16 * day_factor + 0.10 * dusk_factor
		if _env.fog_enabled:
			var fog_c: Color = SKY_HORIZON_NIGHT.lerp(SKY_HORIZON_DAY, day_factor)
			fog_c = fog_c.lerp(SKY_HORIZON_DAWN, dusk_factor * 0.7)
			_env.fog_light_color = fog_c
			_env.fog_density = 0.0009 + 0.0011 * (1.0 - day_factor)

	var cm: Node = get_node_or_null("/root/CaveManager")
	var in_cave: bool = cm != null and bool(cm.call("is_inside"))
	if in_cave:
		if _sun != null:
			_sun.light_energy = 0.0
		if _env != null:
			_env.ambient_light_energy *= 0.12

	if _sky_mat != null:
		var top: Color = SKY_TOP_NIGHT.lerp(SKY_TOP_DAY, day_factor)
		top = top.lerp(SKY_TOP_DAWN, dusk_factor * 0.6)
		var horizon: Color = SKY_HORIZON_NIGHT.lerp(SKY_HORIZON_DAY, day_factor)
		horizon = horizon.lerp(SKY_HORIZON_DAWN, dusk_factor * 0.9)
		var ground: Color = GROUND_NIGHT.lerp(GROUND_DAY, day_factor)
		ground = ground.lerp(GROUND_DAWN, dusk_factor * 0.6)
		_sky_mat.set_shader_parameter("sky_top_color", top)
		_sky_mat.set_shader_parameter("sky_horizon_color", horizon)
		_sky_mat.set_shader_parameter("ground_horizon_color", horizon.lerp(ground, 0.5))
		_sky_mat.set_shader_parameter("ground_bottom_color", ground)
		if dusk_factor > 0.0:
			_sky_mat.set_shader_parameter("sky_horizon_color", horizon.lerp(Color(0.95, 0.62, 0.42), dusk_factor * 0.25))

	_apply_sky_bodies(day_factor, dusk_factor, h)


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	return {"day": _day, "time_of_day": _time_of_day}


func load_save_data(data: Dictionary) -> void:
	_day = maxi(1, int(data.get("day", 1)))
	_time_of_day = fposmod(float(data.get("time_of_day", start_hour / 24.0)), 1.0)
	_was_night = is_night()
	_last_hour = -1
	_apply_lighting()
	Events.notice.emit("Время: %s" % get_full_text())


## Сброс к началу игры: день 1, утро (start_hour), свет ищется заново в новой сцене.
## Старые солнце и окружение забываем: после перезапуска сцены `_apply_lighting`
## сам найдёт Sun и WorldEnvironment новой сцены.
func reset_for_new_world() -> void:
	_day = 1
	_time_of_day = fposmod(start_hour / 24.0, 1.0)
	_was_night = is_night()
	_last_hour = -1
	_sun = null
	_env = null
	_sky_mat = null
	_binding = false
	if _sky_bodies != null and is_instance_valid(_sky_bodies):
		if _camera != null and is_instance_valid(_camera):
			_camera.remove_from_group("sky_camera")
		var parent: Node = _sky_bodies.get_parent()
		if parent != null:
			parent.remove_child(_sky_bodies)
		_sky_bodies.free()
	_sky_bodies = null
	_stars = null
	_moon = null
	_moon_shade = null
	_camera = null


func _on_game_loaded(_slot: int) -> void:
	_sun = null
	_env = null
	_sky_mat = null
	_bind_scene()
	if _sun != null or _env != null:
		_apply_lighting()
