class_name CameraRig
extends Node3D
## Камера от третьего лица.
## Мышь вращает камеру без нажатий. Для интерфейсов — блокировки UI:
##   rig.hold_ui(self) / rig.release_ui(self) — кто открыл, тот и закрыл.

@export_group("Обзор")
@export var distance: float = 7.0
@export var min_distance: float = 3.0
@export var max_distance: float = 12.0
@export var zoom_step: float = 0.8
@export var pitch_degrees: float = -24.0
@export var min_pitch_degrees: float = -70.0
@export var max_pitch_degrees: float = 12.0
@export var camera_fov: float = 60.0
## Высота точки обзора над игроком: камера вращается вокруг глаз, а не вокруг пяток.
@export var pivot_height: float = 1.35

@export_group("Управление камерой")
@export var mouse_sensitivity: float = 0.0025
@export var invert_y: bool = false
@export var capture_mouse_on_start: bool = true

@export_group("Прицел")
@export var aim_plane_height: float = 0.0
@export var show_aim_marker: bool = true
@export var aim_marker_color: Color = Color("#8FE3FF")
## Насколько поднять точку прицела (доля высоты экрана). Больше — прицел дальше вперёд.
@export_range(-0.4, 0.6, 0.01) var aim_screen_offset: float = 0.0
## Луч прицела выходит из глаз персонажа, а не из камеры.
## Так крестик показывает то, что видит сам герой, а не то, что видно сверху.
@export var aim_from_eye: bool = true
## Высота глаз над ступнями. Поправка, если прицел стоит чуть высоко или низко.
@export var eye_height: float = 1.12
## Ближе этого прицел не подходит: иначе он падает почти под ноги.
## 5 м — проверено: на меньшем расстоянии крестик наезжает на модель персонажа.
@export var min_aim_distance: float = 5.0
## Дальше этого прицел не уходит, даже если камера почти горизонтальна.
@export var max_aim_distance: float = 18.0
## Во сколько раз модель персонажа выше стандартной (для высоких героев).
@export var player_visual_scale: float = 1.0

@onready var pivot: Node3D = $Pivot
@onready var camera: Camera3D = $Pivot/Camera

var _yaw: float = 0.0
var _pitch: float = 0.0
var _captured: bool = false
var _ui_mode: bool = false
var _ui_holders: Dictionary = {}
var _aim_marker: MeshInstance3D = null


func _ready() -> void:
	add_to_group("camera_rig")
	_yaw = rotation.y
	_pitch = deg_to_rad(pitch_degrees)
	position.y = pivot_height
	camera.position = Vector3(0.0, 0.0, distance)
	camera.fov = camera_fov
	camera.far = 200.0
	camera.current = true
	_apply_rotation()
	_ensure_aim_marker()
	_apply_mouse_mode()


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

func _process(_delta: float) -> void:
	_follow_target_height()
	_update_aim_marker()


## Камера вращается вокруг точки на уровне глаз игрока, а не вокруг пяток.
## Так персонаж оказывается ниже центра экрана, и прицел не наезжает на ноги.
func _follow_target_height() -> void:
	if is_equal_approx(position.y, pivot_height):
		return
	position.y = pivot_height


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not _ui_mode:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_distance(distance - zoom_step)
			get_viewport().set_input_as_handled()
			return
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_distance(distance + zoom_step)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseMotion and not _ui_mode:
		_rotate_by_motion(event as InputEventMouseMotion)
		get_viewport().set_input_as_handled()


func _rotate_by_motion(motion: InputEventMouseMotion) -> void:
	_yaw -= motion.relative.x * mouse_sensitivity
	var dy: float = motion.relative.y * mouse_sensitivity
	if invert_y:
		dy = -dy
	_pitch = clampf(
		_pitch - dy,
		deg_to_rad(min_pitch_degrees),
		deg_to_rad(max_pitch_degrees)
	)
	_apply_rotation()


func _apply_rotation() -> void:
	rotation.y = _yaw
	pivot.rotation.x = _pitch


func _set_distance(value: float) -> void:
	distance = clampf(value, min_distance, max_distance)
	camera.position = Vector3(0.0, 0.0, distance)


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


func get_aim_point(plane_height: float = -1.0) -> Vector3:
	var y: float = aim_plane_height if plane_height < 0.0 else plane_height

	# В интерфейсе прицел — это курсор мыши.
	if _ui_mode:
		return _aim_from_screen(get_viewport().get_mouse_position(), y)

	# В игре прицел идёт от глаз персонажа: пересечение луча взгляда
	# с плоскостью земли. Камера только задаёт направление.
	if aim_from_eye:
		return _aim_from_eye(y)

	return _aim_from_screen(_screen_aim_position(), y)


## Точка на земле по лучу из глаз, направленному туда же, куда смотрит камера.
func _aim_from_eye(y: float) -> Vector3:
	var eye: Vector3 = _get_eye_position()
	var dir: Vector3 = _get_view_direction()
	var flat_forward: Vector3 = get_flat_forward()

	# Смотрим вверх или почти горизонтально — держим прицел на комфортном расстоянии.
	if dir.y > -0.02:
		var far: Vector3 = eye + flat_forward * max_aim_distance
		return Vector3(far.x, y, far.z)

	var t: float = (y - eye.y) / dir.y
	if t <= 0.0:
		var far2: Vector3 = eye + flat_forward * max_aim_distance
		return Vector3(far2.x, y, far2.z)

	# Держим прицел в разумных пределах: не под ногами и не за горизонтом.
	var flat_len: float = Vector2(dir.x, dir.z).length()
	var distance: float = clampf(t * flat_len, min_aim_distance, max_aim_distance)
	var target: Vector3 = eye + Vector3(dir.x, 0.0, dir.z).normalized() * distance
	return Vector3(target.x, y, target.z)


## Глаза персонажа. Если игрока нет (например, в тестовой сцене) — берём камеру.
func _get_eye_position() -> Vector3:
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player == null or not is_instance_valid(player):
		return camera.global_position
	return player.global_position + Vector3(0.0, eye_height, 0.0)


## Направление взгляда: через центр экрана, но выровненное по горизонтали,
## чтобы прицел не уезжал в небо при наклоне камеры.
func _get_view_direction() -> Vector3:
	# Направление = от глаз к точке, которую видно в центре экрана.
	var center: Vector2 = get_viewport().get_visible_rect().size * 0.5
	var look_at_point: Vector3 = camera.project_position(center, 40.0)
	var dir: Vector3 = look_at_point - _get_eye_position()
	if dir.length_squared() < 0.0001:
		return Vector3.DOWN
	return dir.normalized()


func _screen_aim_position() -> Vector2:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var pos: Vector2 = view * 0.5
	pos.y -= view.y * aim_screen_offset
	return pos


func _aim_from_screen(screen_pos: Vector2, y: float) -> Vector3:
	var origin: Vector3 = camera.project_ray_origin(screen_pos)
	var dir: Vector3 = camera.project_ray_normal(screen_pos)

	if dir.y > -0.001:
		return _fallback_aim_point(y)

	var t: float = (y - origin.y) / dir.y
	if t < 0.0 or t > 120.0:
		return _fallback_aim_point(y)

	return Vector3(origin.x + dir.x * t, y, origin.z + dir.z * t)


func _fallback_aim_point(y: float) -> Vector3:
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	var from: Vector3 = player.global_position if player != null and is_instance_valid(player) else global_position
	var point: Vector3 = from + get_flat_forward() * 6.0
	point.y = y
	return point


func get_direction_to_aim(from_position: Vector3) -> Vector3:
	var aim: Vector3 = get_aim_point()
	var dir: Vector3 = aim - from_position
	dir.y = 0.0
	if dir.length_squared() < 0.0001:
		return get_flat_forward()
	return dir.normalized()


## Где на экране стоит точка прицела. Нужно прицелу-крестику, чтобы он
## летал по земле перед персонажем, а не висел в центре поверх модели.
## Если камера почти горизонтальна, точка прицела уходит на экране на тело
## персонажа — тогда крестик поднимаем над головой, чтобы он не закрывал героя.
func get_aim_screen_position() -> Vector2:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var aim: Vector3 = get_aim_point()
	if camera.is_position_behind(aim):
		return view * 0.5

	var screen: Vector2 = camera.unproject_position(aim)

	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player == null or not is_instance_valid(player):
		return screen

	var head: Vector3 = player.global_position + Vector3(0.0, 1.5 * player_visual_scale, 0.0)
	if camera.is_position_behind(head):
		return screen
	var head_screen: Vector2 = camera.unproject_position(head)
	var feet_screen: Vector2 = camera.unproject_position(player.global_position)

	# Прицел попал на силуэт персонажа — поднимаем крестик над головой.
	var covers_body: bool = (
		screen.y > head_screen.y - 10.0 and screen.y < feet_screen.y
		and absf(screen.x - head_screen.x) < 80.0
	)
	if covers_body:
		screen.y = head_screen.y - 16.0
	return screen


## --- Кружок-прицел ---

func _ensure_aim_marker() -> void:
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
	_aim_marker.visible = show_aim_marker
	if not _aim_marker.visible:
		return
	var point: Vector3 = get_aim_point()
	_aim_marker.global_position = Vector3(point.x, aim_plane_height + 0.03, point.z)
