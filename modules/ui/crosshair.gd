class_name Crosshair
extends CanvasLayer
## Перекрестие по центру экрана — как в Minecraft.
## Видно всегда, когда играют; скрывается, пока открыт интерфейс.

var _root: Control = null
var _camera_rig: CameraRig = null


func _ready() -> void:
	layer = 12
	add_to_group("crosshair")
	_build()
	_refresh_visibility()
	var timer: Timer = Timer.new()
	timer.wait_time = 0.2
	timer.autostart = true
	timer.timeout.connect(_refresh_visibility)
	add_child(timer)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Тонкий белый крест с тёмной обводкой, чтобы читался на любом фоне.
	# Длина линий и толщина подобраны под 1280×720.
	_add_line(Vector2(22, 2), Color(0.0, 0.0, 0.0, 0.65))
	_add_line(Vector2(2, 22), Color(0.0, 0.0, 0.0, 0.65))
	_add_line(Vector2(18, 1), Color(1.0, 1.0, 1.0, 0.9))
	_add_line(Vector2(1, 18), Color(1.0, 1.0, 1.0, 0.9))


## Линия крестика строго по центру экрана.
func _add_line(size: Vector2, color: Color) -> void:
	var rect: ColorRect = ColorRect.new()
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.anchor_left = 0.5
	rect.anchor_right = 0.5
	rect.anchor_top = 0.5
	rect.anchor_bottom = 0.5
	rect.offset_left = -size.x * 0.5
	rect.offset_right = size.x * 0.5
	rect.offset_top = -size.y * 0.5
	rect.offset_bottom = size.y * 0.5
	_root.add_child(rect)


func _refresh_visibility() -> void:
	if _camera_rig == null or not is_instance_valid(_camera_rig):
		_camera_rig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if _camera_rig == null:
		visible = false
		return
	visible = not _camera_rig.is_ui_mode()
