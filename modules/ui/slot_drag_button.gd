extends Button

const PREVIEW_SIZE: float = 48.0
const DRAG_KIND: String = "inv_slot"

var drag_payload: Callable = Callable()
var drop_checker: Callable = Callable()
var drop_handler: Callable = Callable()
var click_handler: Callable = Callable()
var drag_end_handler: Callable = Callable()
var slot_index: int = -1
var _dragging: bool = false


func _gui_input(event: InputEvent) -> void:
	if not click_handler.is_valid():
		return
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed:
		return
	if mb.button_index == MOUSE_BUTTON_RIGHT:
		click_handler.call("rmb", mb.shift_pressed)
		accept_event()
		return
	if mb.button_index == MOUSE_BUTTON_MIDDLE:
		if GameRules.is_creative():
			click_handler.call("mmb", false)
			accept_event()
		return
	if mb.button_index == MOUSE_BUTTON_LEFT and (mb.double_click or mb.shift_pressed):
		click_handler.call("dbl" if mb.double_click else "shift", mb.shift_pressed)
		accept_event()


static func make_payload(inv: InventoryComponent, index: int) -> Variant:
	if inv == null or not is_instance_valid(inv):
		return null
	var slot: Dictionary = inv.get_slot(index)
	if slot.is_empty():
		return null
	return {"kind": DRAG_KIND, "inv": inv, "index": index, "id": slot["id"]}


static func can_drop_slot(dst_inv: InventoryComponent, dst_index: int, data: Variant) -> bool:
	if dst_inv == null or not is_instance_valid(dst_inv):
		return false
	if not (data is Dictionary):
		return false
	var info: Dictionary = data
	if String(info.get("kind", "")) != DRAG_KIND:
		return false
	var src_inv: InventoryComponent = info.get("inv") as InventoryComponent
	if src_inv == null or not is_instance_valid(src_inv):
		return false
	var src_index: int = int(info.get("index", -1))
	if src_index < 0:
		return false
	var src_slot: Dictionary = src_inv.get_slot(src_index)
	if src_slot.is_empty():
		return false
	if StringName(String(info.get("id", ""))) != src_slot.get("id", &""):
		return false
	if src_inv == dst_inv:
		return src_index != dst_index
	return true


static func drop_slot(dst_inv: InventoryComponent, dst_index: int, data: Variant) -> bool:
	if not can_drop_slot(dst_inv, dst_index, data):
		return false
	var info: Dictionary = data
	var src_inv: InventoryComponent = info.get("inv") as InventoryComponent
	var src_index: int = int(info.get("index", -1))
	if src_inv == dst_inv:
		return src_inv.swap_slots(src_index, dst_index)
	return src_inv.transfer_slot_to(dst_inv, src_index)


static func open_chest_inventory(node: Node) -> InventoryComponent:
	if node == null or not is_instance_valid(node):
		return null
	var tree: SceneTree = node.get_tree()
	if tree == null:
		return null
	for panel in tree.get_nodes_in_group("storage_panel"):
		if panel == null or not is_instance_valid(panel):
			continue
		if panel.has_method("is_open") and not bool(panel.call("is_open")):
			continue
		var chest: Variant = panel.get("_chest")
		if chest == null or not is_instance_valid(chest):
			continue
		if not (chest as Node).has_method("get_storage"):
			continue
		var chest_inv: InventoryComponent = (chest as Node).call("get_storage") as InventoryComponent
		if chest_inv != null and is_instance_valid(chest_inv):
			return chest_inv
	return null


static func merge_into_slot(inv: InventoryComponent, index: int) -> bool:
	if inv == null or not is_instance_valid(inv):
		return false
	var target: Dictionary = inv.get_slot(index)
	if target.is_empty():
		return false
	var id: StringName = target["id"]
	var max_stack: int = maxi(ItemDB.get_max_stack(id), 1)
	if max_stack <= 1:
		return false
	var data: Dictionary = (target.get("data", {}) as Dictionary).duplicate(true)
	var changed: bool = false
	var j: int = inv.get_slots().size() - 1
	while j >= 0:
		var cur: Dictionary = inv.get_slot(index)
		if cur.is_empty() or int(cur.get("count", 0)) >= max_stack:
			break
		if j != index:
			var src: Dictionary = inv.get_slot(j)
			if not src.is_empty() and src.get("id", &"") == id and src.get("data", {}) == data:
				var space: int = max_stack - int(cur.get("count", 0))
				var move: int = mini(space, int(src.get("count", 0)))
				if move > 0:
					var src_left: int = int(src.get("count", 0)) - move
					inv.set_slot(index, {"id": id, "count": int(cur.get("count", 0)) + move, "data": data})
					if src_left <= 0:
						inv.clear_slot(j)
						if j < index:
							index -= 1
					else:
						inv.set_slot(j, {"id": id, "count": src_left, "data": src.get("data", {})})
					changed = true
		j -= 1
	return changed


static func transfer_all_of_type(src_inv: InventoryComponent, dst_inv: InventoryComponent, item_id: StringName) -> int:
	if src_inv == null or dst_inv == null:
		return 0
	if not is_instance_valid(src_inv) or not is_instance_valid(dst_inv):
		return 0
	if src_inv == dst_inv:
		return 0
	var moved_slots: int = 0
	var guard: int = 0
	while guard < 512:
		guard += 1
		var slots: Array = src_inv.get_slots()
		var found: int = -1
		for i in range(slots.size()):
			var slot: Dictionary = slots[i]
			if StringName(String(slot.get("id", ""))) == item_id:
				found = i
				break
		if found < 0:
			break
		if not src_inv.transfer_slot_to(dst_inv, found):
			break
		moved_slots += 1
	return moved_slots


static func build_preview(item_id: String) -> Control:
	var holder: Control = Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.custom_minimum_size = Vector2(PREVIEW_SIZE, PREVIEW_SIZE)
	holder.size = Vector2(PREVIEW_SIZE, PREVIEW_SIZE)
	var icon: TextureRect = TextureRect.new()
	icon.texture = UiTheme.item_icon(item_id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_child(icon)
	return holder


func _get_drag_data(_at_position: Vector2) -> Variant:
	if not drag_payload.is_valid():
		return null
	var data: Variant = drag_payload.call()
	if not (data is Dictionary) or (data as Dictionary).is_empty():
		return null
	var info: Dictionary = data
	set_drag_preview(build_preview(String(info.get("id", ""))))
	_dragging = true
	return info


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not drop_checker.is_valid():
		return false
	return bool(drop_checker.call(data))


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not drop_handler.is_valid():
		return
	drop_handler.call(data)


func _notification(what: int) -> void:
	if what != NOTIFICATION_DRAG_END:
		return
	if not _dragging:
		return
	_dragging = false
	if get_viewport().gui_is_drag_successful():
		return
	if drag_end_handler.is_valid():
		drag_end_handler.call(slot_index)
