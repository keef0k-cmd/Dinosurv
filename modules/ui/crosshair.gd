class_name Crosshair
extends CanvasLayer
## Прицел. Летит не в центре экрана, а там, где стоит точка прицела на земле —
## то есть перед персонажем на уровне его глаз. Поэтому он никогда не наезжает
## на модель героя. Скрывается, когда открыт интерфейс.

var _root: Control = null
var _marker: Control = null
var _camera_rig: CameraRig = null


func _ready() -> void:
	layer = 12
	add_to_group("crosshair")
	_build()


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Отдельный контейнер для перекрестия, чтобы двигать его целиком.
	_marker = Control.new()
	_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_marker)

	# Тёмная подложка — чтобы прицел был виден и на светлом небе, и на траве.
	_add_rect(_marker, Vector2(30, 4), Color(0.0, 0.0, 0.0, 0.55))
	_add_rect(_marker, Vector2(4, 30), Color(0.0, 0.0, 0.0, 0.55))
	# Белые линии прицела.
	_add_rect(_marker, Vector2(24, 2), Color(1.0, 1.0, 1.0, 0.95))
	_add_rect(_marker, Vector2(2, 24), Color(1.0, 1.0, 1.0, 0.95))
	# Точка в центре.
	_add_rect(_marker, Vector2(6, 6), Color(0.0, 0.0, 0.0, 0.55))
	_add_rect(_marker, Vector2(4, 4), Color(1.0, 1.0, 1.0, 0.95))


## Добавляет линию крестика и центрирует её относительно контейнера.
func _add_rect(parent: Control, rect_size: Vector2, color: Color) -> void:
	var rect: ColorRect = ColorRect.new()
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.size = rect_size
	rect.position = -rect_size * 0.5
	parent.add_child(rect)


func _process(_delta: float) -> void:
	if _camera_rig == null or not is_instance_valid(_camera_rig):
		_camera_rig = get_tree().get_first_node_in_group("camera_rig") as CameraRig

	if _camera_rig == null:
		visible = false
		return

	visible = not _camera_rig.is_ui_mode()
	if not visible:
		return

	# Ставим перекрестие туда, где на экране точка прицела на земле.
	if _marker != null:
		_marker.position = _camera_rig.get_aim_screen_position()
