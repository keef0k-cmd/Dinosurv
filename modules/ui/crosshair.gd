class_name Crosshair
extends CanvasLayer
## Прицел в центре экрана. Скрывается, когда открыт интерфейс
## (инвентарь, крафт и любые будущие меню, которые вызывают hold_ui).

var _root: Control = null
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

	# Тёмная подложка — чтобы прицел был виден и на светлом небе, и на траве.
	_add_center_rect(Vector2(30, 4), Color(0.0, 0.0, 0.0, 0.55))
	_add_center_rect(Vector2(4, 30), Color(0.0, 0.0, 0.0, 0.55))
	# Белые линии прицела.
	_add_center_rect(Vector2(24, 2), Color(1.0, 1.0, 1.0, 0.95))
	_add_center_rect(Vector2(2, 24), Color(1.0, 1.0, 1.0, 0.95))
	# Точка в центре.
	_add_center_rect(Vector2(6, 6), Color(0.0, 0.0, 0.0, 0.55))
	_add_center_rect(Vector2(4, 4), Color(1.0, 1.0, 1.0, 0.95))


func _add_center_rect(rect_size: Vector2, color: Color) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.anchor_left = 0.5
	rect.anchor_right = 0.5
	rect.anchor_top = 0.5
	rect.anchor_bottom = 0.5
	rect.offset_left = -rect_size.x * 0.5
	rect.offset_right = rect_size.x * 0.5
	rect.offset_top = -rect_size.y * 0.5
	rect.offset_bottom = rect_size.y * 0.5
	_root.add_child(rect)
	return rect


func _process(_delta: float) -> void:
	if _camera_rig == null or not is_instance_valid(_camera_rig):
		_camera_rig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	visible = not (_camera_rig != null and _camera_rig.is_ui_mode())
