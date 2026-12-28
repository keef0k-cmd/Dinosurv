class_name CameraRig
extends Node3D
## Камера от первого лица, как в Minecraft.
##
## Камера стоит в глазах персонажа, мышь сразу вращает обзор (без нажатий),
## прицел — перекрестие в центре экрана. Модель героя в этом режиме не видна.
##
## Для интерфейсов — блокировки UI:
##   rig.hold_ui(self) / rig.release_ui(self) — кто открыл, тот и закрыл.

@export_group("Обзор")
## Вид от первого лица. Выключите — вернётся камера из-за спины.
@export var first_person: bool = true
## Расстояние от глаз до камеры в режиме от третьего лица.
@export var distance: float = 7.0
@export var min_distance: float = 3.0
@export var max_distance: float = 12.0
@export var zoom_step: float = 0.8
## Стартовый наклон взгляда. 0 — смотрим прямо в горизонт.
@export var pitch_degrees: float = 0.0
@export var min_pitch_degrees: float = -89.0
@export var max_pitch_degrees: float = 89.0
@export var camera_fov: float = 70.0
## Высота глаз над ступнями: камера смотрит ровно оттуда.
@export var eye_height: float = 1.62
## Прятать ли модель героя в виде от первого лица.
@export var hide_own_model: bool = true

@export_group("Управление камерой")
@export var mouse_sensitivity: float = 0.0022
@export var invert_y: bool = false
@export var capture_mouse_on_start: bool = true

@export_group("Прицел")
@export var show_aim_marker: bool = true
@export var aim_marker_color: Color = Color("#8FE3FF")
## Дальность луча прицела и удара.
@export var max_aim_distance: float = 6.0

@onready var pivot: Node3D = $Pivot
@onready var camera: Camera3D = $Pivot/Camera

var _yaw: float = 0.0
var _pitch: float = 0.0
## Целевые углы (куда мышь «хочет» повернуть). Плавный обзор каждый кадр догоняет их.
var _yaw_target: float = 0.0
var _pitch_target: float = 0.0
## Скорость, с которой обзор догоняет мышь (чем больше — тем резче, 0 — отключено).
@export var mouse_smoothing: float = 22.0
var _captured: bool = false
var _ui_mode: bool = false
var _ui_holders: Dictionary = {}
var _aim_marker: MeshInstance3D = null
var _hidden_visual: Node3D = null
## Плавное изменение поля зрения: бег (чуть шире), удар/приземление (чуть уже).
var _fov_current: float = 70.0
var _fov_extra: float = 0.0
var _fov_player: Node3D = null


func _ready() -> void:
	add_to_group("camera_rig")
	_yaw = rotation.y
	_pitch = deg_to_rad(pitch_degrees)
	_yaw_target = _yaw
	_pitch_target = _pitch
	_fov_current = camera_fov
	position.y = eye_height
	_apply_layout()
	_apply_rotation()
	_ensure_aim_marker()
	_apply_mouse_mode()


## Ставит камеру в глаза или за спину — смотря по режиму.
func _apply_layout() -> void:
	if camera == null or pivot == null:
		return
	camera.fov = camera_fov
	camera.far = 1400.0
	camera.current = true
	if first_person:
		position.y = eye_height
		camera.position = Vector3.ZERO
	else:
		position.y = eye_height
		camera.position = Vector3(0.0, 0.0, distance)
	_apply_own_model_visibility()


## В первом лице своя модель мешает обзору — прячем её.
## Прячем через invisible, а не visible: так не теряются настройки узла.
func _apply_own_model_visibility() -> void:
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player == null or not is_instance_valid(player):
		return
	var visual: Node3D = player.get_node_or_null("Visual") as Node3D
	if visual == null:
		return
	visual.visible = not (hide_own_model and first_person)


## --- API для интерфейсов ---

func hold_ui(holder: Object) -> void:
	if holder == null:
		return
	_ui_holders[holder.get_instance_id()] = true
	_ui_mode = true
	_apply_mouse_mode()


func release_ui(holder: Object) -> void:
	if holder == null:
		return
	_ui_holders.erase(holder.get_instance_id())
	if _ui_holders.is_empty():
		_ui_mode = false
	_apply_mouse_mode()


func set_ui_mode(enabled: bool) -> void:
	if enabled:
		_ui_mode = true
	elif _ui_holders.is_empty():
		_ui_mode = false
	_apply_mouse_mode()


func is_ui_mode() -> bool:
	return _ui_mode


func show_cursor() -> void:
	set_ui_mode(true)


func hide_cursor() -> void:
	set_ui_mode(false)


func is_mouse_captured() -> bool:
	return _captured


func is_orbit_dragging() -> bool:
	return false


func set_mouse_captured(captured: bool) -> void:
	_ui_mode = not captured
	_apply_mouse_mode()


func _apply_mouse_mode() -> void:
	if _ui_mode:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_captured = false
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_captured = true


## --- Ввод ---

func _process(delta: float) -> void:
	# Игрок появляется в дереве позже камеры, поэтому видимость модели
	# проверяем каждый кадр, а не только при старте.
	_apply_own_model_visibility()
	_update_aim_marker()
	_update_smooth_view(delta)
	_update_camera_feel(delta)


## Плавный обзор: углы догоняют цель по кадру (а не прыгают за мышью мгновенно).
## В интерфейсе мышь свободна — обзор не двигаем.
func _update_smooth_view(delta: float) -> void:
	if _ui_mode or mouse_smoothing <= 0.0:
		_yaw = _yaw_target
		_pitch = _pitch_target
		_apply_rotation()
		return
	var t: float = clampf(delta * mouse_smoothing, 0.0, 1.0)
	# Поворот по кратчайшей дуге, чтобы не крутило через весь круг.
	var yaw_diff: float = wrapf(_yaw_target - _yaw, -PI, PI)
	_yaw += yaw_diff * t
	_pitch += (_pitch_target - _pitch) * t
	_apply_rotation()


## Плавные штрихи камеры от первого лица: лёгкое покачивание шага, покачивание
## при приземлении и беге, плавное расширение обзора на бегу.
func _update_camera_feel(delta: float) -> void:
	if _fov_player == null or not is_instance_valid(_fov_player):
		_fov_player = get_tree().get_first_node_in_group("player") as Node3D if get_tree() != null else null
	if camera == null:
		return
	var extra_fov: float = 0.0
	var bob: float = 0.0
	var dip: float = 0.0
	if _fov_player != null and _fov_player is CharacterBody3D:
		var body: CharacterBody3D = _fov_player as CharacterBody3D
		var planar_speed: float = Vector2(body.velocity.x, body.velocity.z).length()
		var moving: float = clampf(planar_speed / maxf(0.1, float(_fov_player.get("move_speed"))), 0.0, 1.6)
		if body.is_on_floor():
			# Покачивание шага: чем быстрее идём, тем заметнее (но всегда мягкое).
			_bob_time += delta * (4.0 + planar_speed * 1.25)
			bob = sin(_bob_time) * 0.022 * moving
		if _fov_player.has_method("get_landing_dip"):
			dip = float(_fov_player.call("get_landing_dip"))
		# На беге обзор чуть расширяется (эффект скорости).
		var sprint_f: float = 0.0
		if _fov_player.get("_sprint_blend") != null:
			sprint_f = float(_fov_player.get("_sprint_blend"))
		extra_fov = 6.0 * sprint_f
	else:
		_bob_time = 0.0
	_fov_extra = lerpf(_fov_extra, extra_fov, clampf(delta * 5.0, 0.0, 1.0))
	_fov_current = camera_fov + _fov_extra
	camera.fov = lerpf(camera.fov, _fov_current, clampf(delta * 8.0, 0.0, 1.0))
	# Высота камеры: глаза + покачивание − приседание при приземлении.
	var target_y: float = eye_height + bob - dip
	position.y = lerpf(position.y, target_y, clampf(delta * 14.0, 0.0, 1.0))


var _bob_time: float = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if _ui_mode:
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if not first_person and mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_distance(distance - zoom_step)
			get_viewport().set_input_as_handled()
			return
		if not first_person and mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_distance(distance + zoom_step)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseMotion:
		_rotate_by_motion(event as InputEventMouseMotion)
		get_viewport().set_input_as_handled()


func _rotate_by_motion(motion: InputEventMouseMotion) -> void:
	_yaw_target -= motion.relative.x * mouse_sensitivity
	var dy: float = motion.relative.y * mouse_sensitivity
	if invert_y:
		dy = -dy
	_pitch_target = clampf(
		_pitch_target - dy,
		deg_to_rad(min_pitch_degrees),
		deg_to_rad(max_pitch_degrees)
	)
	if mouse_smoothing <= 0.0:
		_yaw = _yaw_target
		_pitch = _pitch_target
		_apply_rotation()


func _apply_rotation() -> void:
	rotation.y = _yaw
	if pivot != null:
		pivot.rotation.x = _pitch
	_turn_player_to_view()


## В первом лице герой разворачивается туда же, куда смотрит камера.
func _turn_player_to_view() -> void:
	if not first_person:
		return
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player == null or not is_instance_valid(player):
		return
	player.rotation.y = _yaw


func _set_distance(value: float) -> void:
	distance = clampf(value, min_distance, max_distance)
	if camera != null and not first_person:
		camera.position = Vector3(0.0, 0.0, distance)


## Возвращает угол обзора по горизонтали — по нему герой идёт вперёд.
func get_yaw() -> float:
	return _yaw


## --- Направления и прицел ---

func get_flat_forward() -> Vector3:
	var f: Vector3 = -global_transform.basis.z
	f.y = 0.0
	if f.length_squared() < 0.0001:
		return Vector3.FORWARD
	return f.normalized()


func get_flat_right() -> Vector3:
	var r: Vector3 = global_transform.basis.x
	r.y = 0.0
	if r.length_squared() < 0.0001:
		return Vector3.RIGHT
	return r.normalized()


## Направление взгляда камеры — по нему строится прицел и удар.
func get_view_direction() -> Vector3:
	if camera == null:
		return Vector3.FORWARD
	return -camera.global_transform.basis.z.normalized()


## Точка, куда смотрит прицел: пересечение луча взгляда с землёй.
## В интерфейсе — курсор мыши.
func get_aim_point(plane_height: float = 0.0) -> Vector3:
	if _ui_mode:
		return _aim_from_screen(get_viewport().get_mouse_position(), plane_height)

	var origin: Vector3 = _get_eye_position()
	var dir: Vector3 = get_view_direction()

	var hit: Vector3 = _ground_hit(origin, dir, max_aim_distance * 4.0)
	if hit.is_finite():
		return hit

	if dir.y > -0.02:
		# Смотрим в горизонт или вверх — прицела на земле нет.
		var far: Vector3 = origin + dir * max_aim_distance
		return Vector3(far.x, plane_height, far.z)

	var t: float = (plane_height - origin.y) / dir.y
	if t <= 0.0 or t > 600.0:
		var far2: Vector3 = origin + dir * max_aim_distance
		return Vector3(far2.x, plane_height, far2.z)
	return Vector3(origin.x + dir.x * t, plane_height, origin.z + dir.z * t)


## Точка под прицелом на произвольном расстоянии — для удара и установки.
func get_point_in_front(distance_meters: float) -> Vector3:
	return _get_eye_position() + get_view_direction() * distance_meters


func _get_eye_position() -> Vector3:
	if camera != null:
		return camera.global_position
	return global_position


## Глаза персонажа — точка, из которой строятся луч прицела и удар.
func get_eye_position() -> Vector3:
	return _get_eye_position()


func _aim_from_screen(screen_pos: Vector2, plane_height: float) -> Vector3:
	var origin: Vector3 = camera.project_ray_origin(screen_pos)
	var dir: Vector3 = camera.project_ray_normal(screen_pos)
	var hit: Vector3 = _ground_hit(origin, dir, max_aim_distance * 4.0)
	if hit.is_finite():
		return hit
	if dir.y > -0.001:
		return _fallback_aim_point(plane_height)
	var t: float = (plane_height - origin.y) / dir.y
	if t < 0.0 or t > 600.0:
		return _fallback_aim_point(plane_height)
	return Vector3(origin.x + dir.x * t, plane_height, origin.z + dir.z * t)


func _fallback_aim_point(plane_height: float) -> Vector3:
	var point: Vector3 = _get_eye_position() + get_flat_forward() * max_aim_distance
	return Vector3(point.x, plane_height, point.z)


func _ground_hit(origin: Vector3, dir: Vector3, max_dist: float) -> Vector3:
	if dir.y >= -0.01:
		return Vector3.INF
	if origin.y <= Terrain.height_at(origin.x, origin.z):
		return Vector3.INF
	var step: float = 0.25
	var prev: float = 0.0
	var s: float = 0.0
	while s <= max_dist:
		var p: Vector3 = origin + dir * s
		if p.y <= Terrain.height_at(p.x, p.z):
			var lo: float = prev
			var hi: float = s
			for i in 4:
				var mid: float = (lo + hi) * 0.5
				var q: Vector3 = origin + dir * mid
				if q.y <= Terrain.height_at(q.x, q.z):
					hi = mid
				else:
					lo = mid
			var hit: Vector3 = origin + dir * hi
			return Vector3(hit.x, Terrain.height_at(hit.x, hit.z), hit.z)
		prev = s
		s += step
	return Vector3.INF


func get_direction_to_aim(from_position: Vector3) -> Vector3:
	var dir: Vector3 = get_view_direction()
	dir.y = 0.0
	if dir.length_squared() < 0.0001:
		return get_flat_forward()
	return dir.normalized()


## Где на экране перекрестие. В первом лице — строго по центру, как в Minecraft.
func get_aim_screen_position() -> Vector2:
	return get_viewport().get_visible_rect().size * 0.5


## --- Кружок на земле под прицелом ---

func _ensure_aim_marker() -> void:
	if _ui_mode or first_person:
		# В первом лице кружок на земле не нужен: прицел — перекрестие.
		if _aim_marker != null:
			_aim_marker.visible = false
		return

	_aim_marker = get_node_or_null("AimMarker") as MeshInstance3D
	if _aim_marker == null:
		_aim_marker = MeshInstance3D.new()
		_aim_marker.name = "AimMarker"

		var mesh: CylinderMesh = CylinderMesh.new()
		mesh.top_radius = 0.28
		mesh.bottom_radius = 0.28
		mesh.height = 0.03
		mesh.radial_segments = 16
		mesh.rings = 1
		_aim_marker.mesh = mesh

		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = aim_marker_color
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.emission_enabled = true
		mat.emission = aim_marker_color
		mat.emission_energy_multiplier = 1.4
		_aim_marker.material_override = mat
		_aim_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		add_child(_aim_marker)

	_aim_marker.top_level = true
	_aim_marker.visible = show_aim_marker


func _update_aim_marker() -> void:
	if _aim_marker == null:
		return
	var needed: bool = show_aim_marker and not first_person
	_aim_marker.visible = needed
	if not needed:
		return
	var point: Vector3 = get_aim_point()
	_aim_marker.global_position = Vector3(point.x, maxf(0.03, Terrain.height_at(point.x, point.z) + 0.03), point.z)
