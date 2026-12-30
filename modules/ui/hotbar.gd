class_name Hotbar
extends CanvasLayer
## Хотбар на 9 слотов внизу экрана. Клавиши 1–9 — выбор слота.
## Показывает предмет «в руках» и его состояние (количество, прочность, качество).

const SLOT_COUNT: int = 9
const SLOT_WIDTH: float = 72.0
const SLOT_HEIGHT: float = 72.0
const SLOT_SEPARATION: int = 6
const BAR_MARGIN: float = 16.0
const SlotDragButton = preload("res://modules/ui/slot_drag_button.gd")
const SlotDragPanel = preload("res://modules/ui/slot_drag_panel.gd")

var _root: Control = null
var _bar: HBoxContainer = null
var _selected_label: Label = null
var _slots_ui: Array = []
var _selected_index: int = 0
var _player: Actor = null

var _style_normal: StyleBox = null
var _style_selected: StyleBox = null


func _ready() -> void:
	layer = 10
	add_to_group("hotbar")
	_build_styles()
	_build_ui()
	if not get_viewport().size_changed.is_connected(_layout_bar):
		get_viewport().size_changed.connect(_layout_bar)
	Events.inventory_changed.connect(_refresh)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor
	if _player != null and is_instance_valid(_player):
		_refresh()


# ---------------------------------------------------------------- Публичное API

func get_selected_index() -> int:
	return _selected_index


func set_selected_index(index: int) -> void:
	_selected_index = clampi(index, 0, SLOT_COUNT - 1)
	_refresh()


func get_selected_item_id() -> StringName:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _player == null or _player.inventory == null:
		return &""
	var slot: Dictionary = _player.inventory.get_slot(_selected_index)
	if slot.is_empty():
		return &""
	return slot["id"]


# ---------------------------------------------------------------- UI

func _build_styles() -> void:
	_style_normal = UiTheme.slot_style()
	_style_selected = UiTheme.slot_selected_style()


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var slot_base: float = UiTheme.px(SLOT_WIDTH)
	var sep_base: float = UiTheme.px(float(SLOT_SEPARATION))
	var total_width: float = float(SLOT_COUNT) * slot_base + float(SLOT_COUNT - 1) * sep_base
	var half_width: float = total_width * 0.5
	var margin: float = UiTheme.px(BAR_MARGIN)
	var bar_h: float = UiTheme.px(SLOT_HEIGHT)

	_selected_label = Label.new()
	_selected_label.anchor_left = 0.5
	_selected_label.anchor_right = 0.5
	_selected_label.anchor_top = 1.0
	_selected_label.anchor_bottom = 1.0
	_selected_label.offset_left = -half_width
	_selected_label.offset_right = half_width
	_selected_label.offset_top = -(bar_h + margin + UiTheme.px(4.0) + UiTheme.px(30.0))
	_selected_label.offset_bottom = -(bar_h + margin + UiTheme.px(4.0))
	_selected_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_selected_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	_selected_label.add_theme_constant_override("outline_size", 5)
	_selected_label.add_theme_color_override("font_outline_color", Color(0.06, 0.06, 0.07))
	_selected_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_selected_label)

	_bar = HBoxContainer.new()
	_bar.anchor_left = 0.5
	_bar.anchor_right = 0.5
	_bar.anchor_top = 1.0
	_bar.anchor_bottom = 1.0
	_bar.offset_left = -half_width
	_bar.offset_right = half_width
	_bar.offset_top = -(bar_h + margin)
	_bar.offset_bottom = -margin
	_bar.add_theme_constant_override("separation", int(sep_base))
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_bar)

	_slots_ui.clear()
	for i in range(SLOT_COUNT):
		_bar.add_child(_build_slot(i))
	_layout_bar()


func _layout_bar() -> void:
	if _bar == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var margin: float = UiTheme.px(BAR_MARGIN)
	var slot_base: float = UiTheme.px(SLOT_WIDTH)
	var sep_base: float = UiTheme.px(float(SLOT_SEPARATION))
	var n: int = maxi(1, _slots_ui.size())
	var need_full: float = float(n) * slot_base + float(n - 1) * sep_base
	var fit_w: float = UiTheme.fit_rect(vp, Vector2(need_full, 0.0), margin).x
	var slot: float = slot_base
	var sep: float = sep_base
	if need_full > fit_w:
		sep = maxf(0.0, floorf((fit_w - float(n) * slot_base) / float(n - 1))) if n > 1 else 0.0
		if float(n) * slot + float(n - 1) * sep > fit_w:
			slot = maxf(UiTheme.px(16.0), floorf((fit_w - float(n - 1) * sep) / float(n)))
	var need: float = float(n) * slot + float(n - 1) * sep
	var slot_sz: Vector2 = Vector2(slot, slot)
	for i in range(_slots_ui.size()):
		var ui: Dictionary = _slots_ui[i]
		var panel: Panel = ui["panel"]
		panel.custom_minimum_size = slot_sz
		_fit_slot_content(ui, slot)
	_bar.add_theme_constant_override("separation", int(roundf(sep)))
	var half: float = minf(need * 0.5, fit_w * 0.5)
	_bar.offset_left = -half
	_bar.offset_right = half
	_selected_label.offset_left = -half
	_selected_label.offset_right = half


func _fit_slot_content(ui: Dictionary, slot: float) -> void:
	var base: float = UiTheme.px(SLOT_WIDTH)
	var k: float = clampf(slot / base, 0.4, 1.0) if base > 0.0 else 1.0
	var key_label: Label = ui["key"]
	key_label.position = Vector2(UiTheme.px(6.0) * k, UiTheme.px(2.0) * k)
	var icon: TextureRect = ui["icon"]
	icon.offset_left = UiTheme.px(12.0) * k
	icon.offset_top = UiTheme.px(14.0) * k
	icon.offset_right = -UiTheme.px(12.0) * k
	icon.offset_bottom = -UiTheme.px(18.0) * k
	icon.custom_minimum_size = Vector2(UiTheme.px(48.0) * k, UiTheme.px(48.0) * k)
	var count_label: Label = ui["count"]
	count_label.offset_left = UiTheme.px(4.0) * k
	count_label.offset_right = -UiTheme.px(6.0) * k
	count_label.offset_top = -UiTheme.px(20.0) * k
	count_label.offset_bottom = -UiTheme.px(2.0) * k


func _build_slot(index: int) -> Panel:
	var panel: SlotDragPanel = SlotDragPanel.new()
	panel.custom_minimum_size = Vector2(UiTheme.px(SLOT_WIDTH), UiTheme.px(SLOT_HEIGHT))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _style_normal)
	panel.drag_payload = func() -> Variant:
		return _slot_payload(index)
	panel.drop_checker = func(data: Variant) -> bool:
		return _slot_drop_check(index, data)
	panel.drop_handler = func(data: Variant) -> void:
		_drop_on_slot(index, data)
	panel.gui_input.connect(_on_slot_gui_input.bind(index))

	var key_label: Label = Label.new()
	key_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	key_label.position = Vector2(UiTheme.px(6.0), UiTheme.px(2.0))
	key_label.text = str(index + 1)
	key_label.add_theme_font_size_override("font_size", UiTheme.fs(12))
	key_label.add_theme_color_override("font_color", Color(UiTheme.FONT_SOFT))
	key_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(key_label)

	var icon: TextureRect = TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = Vector2(UiTheme.px(48.0), UiTheme.px(48.0))
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = UiTheme.px(12.0)
	icon.offset_top = UiTheme.px(14.0)
	icon.offset_right = -UiTheme.px(12.0)
	icon.offset_bottom = -UiTheme.px(18.0)
	icon.visible = false
	panel.add_child(icon)

	var count_label: Label = Label.new()
	count_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	count_label.offset_left = UiTheme.px(4.0)
	count_label.offset_right = -UiTheme.px(6.0)
	count_label.offset_top = -UiTheme.px(20.0)
	count_label.offset_bottom = -UiTheme.px(2.0)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.add_theme_font_size_override("font_size", UiTheme.fs(12))
	count_label.add_theme_color_override("font_color", Color(UiTheme.FONT))
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(count_label)

	_slots_ui.append({"panel": panel, "icon": icon, "count": count_label, "key": key_label})
	return panel


## Перестроить стили и цвета под текущую тему (вызывает UiTheme.reapply_all).
func apply_theme() -> void:
	_build_styles()
	var pal: Dictionary = UiTheme.palette()
	for i in range(_slots_ui.size()):
		var ui: Dictionary = _slots_ui[i]
		var panel: Panel = ui["panel"]
		panel.add_theme_stylebox_override("panel", _style_selected if i == _selected_index else _style_normal)
		var count_label: Label = ui["count"]
		count_label.add_theme_color_override("font_color", pal["font"])
		var key_label: Label = ui["key"]
		key_label.add_theme_color_override("font_color", pal["font_soft"])


# ---------------------------------------------------------------- Обновление

func _refresh() -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
		if _player == null:
			return
	if _player.inventory == null:
		return

	for i in range(_slots_ui.size()):
		var ui: Dictionary = _slots_ui[i]
		var panel: Panel = ui["panel"]
		var icon: TextureRect = ui["icon"]
		var count_label: Label = ui["count"]

		panel.add_theme_stylebox_override(
			"panel",
			_style_selected if i == _selected_index else _style_normal
		)

		var slot: Dictionary = _player.inventory.get_slot(i)
		if slot.is_empty():
			icon.texture = null
			icon.visible = false
			count_label.text = ""
			continue

		var id: StringName = slot["id"]
		icon.texture = UiTheme.item_icon(String(id))
		icon.visible = true
		if ItemDB.is_tool(id):
			var data: Dictionary = slot.get("data", {})
			var dur: int = int(data.get("durability", 0))
			var max_dur: int = maxi(1, ItemDB.get_max_durability(id))
			count_label.text = "%d/%d" % [dur, max_dur]
		else:
			count_label.text = "×%d" % int(slot.get("count", 1))

	_update_selected_label()


func _update_selected_label() -> void:
	if _selected_label == null:
		return
	var idx: int = _selected_index
	if not is_instance_valid(_player) or _player.inventory == null:
		_selected_label.text = "Слот %d пуст" % (idx + 1)
		return
	var slot: Dictionary = _player.inventory.get_slot(idx)
	if slot.is_empty():
		_selected_label.text = "Слот %d пуст  •  1–9 — выбор слота" % (idx + 1)
		return
	var id: StringName = slot["id"]
	if ItemDB.is_tool(id):
		var data: Dictionary = slot.get("data", {})
		var dur: int = int(data.get("durability", 0))
		var max_dur: int = maxi(1, ItemDB.get_max_durability(id))
		var q: int = int(data.get("quality", 0))
		_selected_label.text = "В руке: %s  %d/%d  •  качество %d%%" % [
			ItemDB.get_item_name(id), dur, max_dur, q
		]
	else:
		_selected_label.text = "В руке: %s ×%d" % [
			ItemDB.get_item_name(id), int(slot.get("count", 1))
		]


func _slot_payload(index: int) -> Variant:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _player == null or _player.inventory == null:
		return null
	return SlotDragButton.make_payload(_player.inventory, index)


func _slot_drop_check(index: int, data: Variant) -> bool:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _player == null or _player.inventory == null:
		return false
	return SlotDragButton.can_drop_slot(_player.inventory, index, data)


func _drop_on_slot(index: int, data: Variant) -> void:
	if not is_instance_valid(_player) or _player.inventory == null:
		return
	if SlotDragButton.drop_slot(_player.inventory, index, data):
		_refresh()


func _on_slot_gui_input(event: InputEvent, index: int) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed:
		return
	if mb.button_index == MOUSE_BUTTON_RIGHT:
		_on_slot_action("rmb", mb.shift_pressed, index)
		get_viewport().set_input_as_handled()
	elif mb.button_index == MOUSE_BUTTON_LEFT and (mb.double_click or mb.shift_pressed):
		_on_slot_action("dbl" if mb.double_click else "shift", mb.shift_pressed, index)
		get_viewport().set_input_as_handled()


func _on_slot_action(action: String, shift: bool, index: int) -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _player == null or _player.inventory == null:
		return
	var inv: InventoryComponent = _player.inventory
	var slot: Dictionary = inv.get_slot(index)
	if slot.is_empty():
		return
	if action == "rmb":
		if int(slot.get("count", 0)) > 1:
			if not inv.split_stack(index):
				Events.action_failed.emit("Инвентарь полон")
		elif _player.has_method("use_inventory_slot"):
			_player.call("use_inventory_slot", index)
	elif action == "dbl":
		if shift:
			var chest_inv: InventoryComponent = SlotDragButton.open_chest_inventory(self)
			if chest_inv == null:
				SlotDragButton.merge_into_slot(inv, index)
			elif SlotDragButton.transfer_all_of_type(inv, chest_inv, slot["id"]) <= 0:
				Events.action_failed.emit("В сундуке нет места")
		else:
			SlotDragButton.merge_into_slot(inv, index)
	elif action == "shift":
		var chest_inv: InventoryComponent = SlotDragButton.open_chest_inventory(self)
		if chest_inv != null:
			if not inv.transfer_slot_to(chest_inv, index):
				Events.action_failed.emit("В сундуке нет места")
		elif int(slot.get("count", 0)) > 1:
			if not inv.split_stack(index):
				Events.action_failed.emit("Инвентарь полон")
		elif _player.has_method("use_inventory_slot"):
			_player.call("use_inventory_slot", index)
	_refresh()


# ---------------------------------------------------------------- Ввод

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _player != null and _player.has_method("is_build_mode") and bool(_player.call("is_build_mode")):
		return
	if not (event is InputEventKey):
		return
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if rig != null and rig.is_ui_mode():
		return
	var key: InputEventKey = event as InputEventKey
	if not key.pressed or key.echo:
		return
	var code: int = key.physical_keycode
	if code == 0:
		code = key.keycode
	if code >= KEY_1 and code <= KEY_9:
		set_selected_index(code - KEY_1)
		get_viewport().set_input_as_handled()
