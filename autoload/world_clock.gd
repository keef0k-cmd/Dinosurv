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

var _sun: DirectionalLight3D = null
var _env: Environment = null
var _sky_mat: ProceduralSkyMaterial = null
var _sun_base_energy: float = 1.25
var _binding: bool = false

## Цвета неба и света по времени суток. Ключ — время 0..1.
const SKY_TOP_NIGHT: Color = Color(0.05, 0.07, 0.16)
const SKY_TOP_DAWN: Color = Color(0.42, 0.32, 0.42)
const SKY_TOP_DAY: Color = Color(0.36, 0.59, 0.84)
const SKY_HORIZON_NIGHT: Color = Color(0.10, 0.13, 0.24)
const SKY_HORIZON_DAWN: Color = Color(0.95, 0.66, 0.45)
const SKY_HORIZON_DAY: Color = Color(0.85, 0.93, 1.0)
const GROUND_NIGHT: Color = Color(0.10, 0.13, 0.15)
const GROUND_DAWN: Color = Color(0.44, 0.40, 0.28)
const GROUND_DAY: Color = Color(0.43, 0.55, 0.31)
const SUN_NIGHT: Color = Color(0.55, 0.66, 0.95)
const SUN_DAWN: Color = Color(1.0, 0.62, 0.38)
const SUN_DAY: Color = Color(1.0, 0.945, 0.84)
const AMBIENT_NIGHT: Color = Color(0.30, 0.36, 0.52)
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
			if _env != null and _env.sky != null and _env.sky.sky_material is ProceduralSkyMaterial:
				_sky_mat = _env.sky.sky_material as ProceduralSkyMaterial
	if _sun != null:
		_sun_base_energy = maxf(0.3, _sun.light_energy)
	_binding = false
	if _sun != null or _env != null:
		_apply_lighting()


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
	var phase: String = "ночь" if is_night() else ("рассвет" if is_dawn_or_dusk() else "день")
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
		var energy: float = _sun_base_energy * (0.06 + 0.94 * day_factor)
		_sun.light_energy = energy
		var c: Color = SUN_NIGHT.lerp(SUN_DAY, day_factor)
		c = c.lerp(SUN_DAWN, dusk_factor * 0.85)
		_sun.light_color = c

	if _env != null:
		var ambient: Color = AMBIENT_NIGHT.lerp(AMBIENT_DAY, day_factor)
		ambient = ambient.lerp(AMBIENT_DAWN, dusk_factor * 0.5)
		_env.ambient_light_color = ambient
		_env.ambient_light_energy = 0.20 + 0.22 * day_factor + 0.10 * dusk_factor
		if _env.fog_enabled:
			var fog_c: Color = SKY_HORIZON_NIGHT.lerp(SKY_HORIZON_DAY, day_factor)
			fog_c = fog_c.lerp(SKY_HORIZON_DAWN, dusk_factor * 0.7)
			_env.fog_light_color = fog_c
			_env.fog_density = 0.0009 + 0.0011 * (1.0 - day_factor)

	if _sky_mat != null:
		var top: Color = SKY_TOP_NIGHT.lerp(SKY_TOP_DAY, day_factor)
		top = top.lerp(SKY_TOP_DAWN, dusk_factor * 0.6)
		var horizon: Color = SKY_HORIZON_NIGHT.lerp(SKY_HORIZON_DAY, day_factor)
		horizon = horizon.lerp(SKY_HORIZON_DAWN, dusk_factor * 0.9)
		var ground: Color = GROUND_NIGHT.lerp(GROUND_DAY, day_factor)
		ground = ground.lerp(GROUND_DAWN, dusk_factor * 0.6)
		_sky_mat.sky_top_color = top
		_sky_mat.sky_horizon_color = horizon
		_sky_mat.ground_horizon_color = horizon.lerp(ground, 0.5)
		_sky_mat.ground_bottom_color = ground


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


func _on_game_loaded(_slot: int) -> void:
	_sun = null
	_env = null
	_sky_mat = null
	_bind_scene()
	if _sun != null or _env != null:
		_apply_lighting()
