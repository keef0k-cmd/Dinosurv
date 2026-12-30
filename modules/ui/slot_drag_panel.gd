extends Panel

const SlotDragButton = preload("res://modules/ui/slot_drag_button.gd")

var drag_payload: Callable = Callable()
var drop_checker: Callable = Callable()
var drop_handler: Callable = Callable()


func _get_drag_data(_at_position: Vector2) -> Variant:
	if not drag_payload.is_valid():
		return null
	var data: Variant = drag_payload.call()
	if not (data is Dictionary) or (data as Dictionary).is_empty():
		return null
	var info: Dictionary = data
	set_drag_preview(SlotDragButton.build_preview(String(info.get("id", ""))))
	return info


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not drop_checker.is_valid():
		return false
	return bool(drop_checker.call(data))


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not drop_handler.is_valid():
		return
	drop_handler.call(data)
