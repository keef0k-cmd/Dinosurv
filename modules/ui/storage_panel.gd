class_name StoragePanel
extends CanvasLayer
## Окно склада: слева содержимое сундука, справа инвентарь игрока.
## Клик по предмету переносит его в другую сторону. «Взять всё» — забрать всё из сундука.
## Закрывается по Esc или Tab. Пока открыто: курсор виден, игрок и камера стоят.

const COLUMNS: int = 6
const SLOT_SIZE: Vector2 = Vector2(124, 66)
const SLOT_MIN_HEIGHT: float = 60.0
const SlotDragButton = preload("res://modules/ui/slot_drag_button.gd")

var _root: Control = null
var _panel: PanelContainer = null
var _left_scroll: ScrollContainer = null
var _right_scroll: ScrollContainer = null
var _title: Label = null
var _chest_info: Label = null
var _player_info: Label = null
var _chest_grid: GridContainer = null
var _player_grid: GridContainer = null

var _open: bool = false
var _chest: Node = null
var _player: Actor = null
var _refresh_queued: bool = false


func _ready() -> void:
	layer = 16
	visible = false
	add_to_group("storage_panel")
	_build_ui()
	Events.inventory_changed.connect(_request_refresh)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor


# ---------------------------------------------------------------- Публичное API

func open_for(chest: Node) -> void:
	if chest == null or not is_instance_valid(chest):
		return
	_chest = chest
	_set_open(true)


func is_open_for(chest: Node) -> bool:
	return _open and _chest == chest


func is_open() -> bool:
	return _open


func close_panel() -> void:
	_set_open(false)


# ---------------------------------------------------------------- UI

func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.42)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(UiTheme.px(1180), UiTheme.px(620))
	center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 16)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var header: HBoxContainer = HBoxContainer.new()
	vbox.add_child(header)

	_title = Label.new()
	_title.text = "Сундук"
	_title.add_theme_font_size_override("font_size", UiTheme.fs(28))
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)

	var take_all: Button = Button.new()
	take_all.text = "Взять всё"
	take_all.custom_minimum_size = Vector2(UiTheme.px(150), UiTheme.px(42))
	take_all.focus_mode = Control.FOCUS_NONE
	take_all.pressed.connect(_on_take_all_pressed)
	header.add_child(take_all)

	var sort_btn: Button = Button.new()
	sort_btn.text = "Сортировать"
	sort_btn.custom_minimum_size = Vector2(UiTheme.px(150), UiTheme.px(42))
	sort_btn.focus_mode = Control.FOCUS_NONE
	sort_btn.pressed.connect(_on_sort_pressed)
	header.add_child(sort_btn)

	var close_btn: Button = Button.new()
	close_btn.text = "Закрыть (Tab)"
	close_btn.custom_minimum_size = Vector2(UiTheme.px(150), UiTheme.px(42))
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(close_panel)
	header.add_child(close_btn)

	var hint: Label = Label.new()
	hint.text = "Клик по предмету — перенести в другую сторону.  Esc или Tab — закрыть."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", UiTheme.fs(16))
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(columns)

	# --- Левая колонка: сундук ---
	var left: VBoxContainer = VBoxContainer.new()
	left.add_theme_constant_override("separation", 8)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)

	_chest_info = Label.new()
	_chest_info.add_theme_font_size_override("font_size", UiTheme.fs(18))
	_chest_info.modulate = Color(0.42, 0.34, 0.26)
	left.add_child(_chest_info)

	_left_scroll = ScrollContainer.new()
	_left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_left_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_left_scroll.custom_minimum_size = Vector2(UiTheme.px(540), UiTheme.px(440))
	left.add_child(_left_scroll)

	_chest_grid = GridContainer.new()
	_chest_grid.columns = COLUMNS
	_chest_grid.add_theme_constant_override("h_separation", 8)
	_chest_grid.add_theme_constant_override("v_separation", 8)
	_left_scroll.add_child(_chest_grid)

	# --- Правая колонка: инвентарь игрока ---
	var right: VBoxContainer = VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(right)

	_player_info = Label.new()
	_player_info.add_theme_font_size_override("font_size", UiTheme.fs(18))
	_player_info.modulate = Color(0.42, 0.34, 0.26)
	right.add_child(_player_info)

	_right_scroll = ScrollContainer.new()
	_right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_right_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_right_scroll.custom_minimum_size = Vector2(UiTheme.px(540), UiTheme.px(440))
	right.add_child(_right_scroll)

	_player_grid = GridContainer.new()
	_player_grid.columns = COLUMNS
	_player_grid.add_theme_constant_override("h_separation", 8)
	_player_grid.add_theme_constant_override("v_separation", 8)
	_right_scroll.add_child(_player_grid)

	UiTheme.apply_window(_root)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size = UiTheme.fit_rect(vp, Vector2(UiTheme.px(1180), UiTheme.px(620)))
	var scroll_size: Vector2 = Vector2(minf(UiTheme.px(540), vp.x * 0.40), UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(440)))
	if _left_scroll != null:
		_left_scroll.custom_minimum_size = scroll_size
	if _right_scroll != null:
		_right_scroll.custom_minimum_size = scroll_size


# ---------------------------------------------------------------- Ввод

func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory"):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _set_open(value: bool) -> void:
	_open = value
	visible = _open
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if rig != null:
		if _open:
			rig.hold_ui(self)
		else:
			rig.release_ui(self)
	if _open:
		if _player == null:
			_find_player()
		_refresh()
	else:
		_chest = null


# ---------------------------------------------------------------- Обновление

func _request_refresh() -> void:
	if not _open or _refresh_queued:
		return
	_refresh_queued = true
	call_deferred("_do_deferred_refresh")


func _do_deferred_refresh() -> void:
	_refresh_queued = false
	if _open:
		_refresh()


func _refresh() -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _player == null or _player.inventory == null:
		return
	if _chest == null or not is_instance_valid(_chest):
		return
	if not _chest.has_method("get_storage"):
		return
	var chest_inv: InventoryComponent = _chest.call("get_storage") as InventoryComponent
	if chest_inv == null:
		return

	for child in _chest_grid.get_children():
		_chest_grid.remove_child(child)
		child.queue_free()
	for child in _player_grid.get_children():
		_player_grid.remove_child(child)
		child.queue_free()

	_title.text = String(_chest.get("display_name")) if _chest.get("display_name") != null else "Сундук"
	_chest_info.text = "Сундук: занято %d из %d" % [chest_inv.get_slots().size(), chest_inv.get_capacity()]
	_player_info.text = "Инвентарь: занято %d из %d" % [_player.inventory.get_slots().size(), _player.inventory.get_capacity()]

	var chest_cap: int = maxi(chest_inv.get_capacity(), 1)
	for i in range(chest_cap):
		_chest_grid.add_child(_build_slot_button(chest_inv, i, true))

	var player_cap: int = maxi(_player.inventory.get_capacity(), 9)
	for i in range(player_cap):
		_player_grid.add_child(_build_slot_button(_player.inventory, i, false))
	UiTheme.refresh(_root)


func _build_slot_button(inv: InventoryComponent, index: int, from_chest: bool) -> Button:
	var button: SlotDragButton = SlotDragButton.new()
	button.custom_minimum_size = Vector2(UiTheme.px(SLOT_SIZE.x), maxf(UiTheme.px(SLOT_SIZE.y), SLOT_MIN_HEIGHT))
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", UiTheme.fs(13))
	button.drag_payload = func() -> Variant:
		return SlotDragButton.make_payload(inv, index)
	button.drop_checker = func(data: Variant) -> bool:
		return SlotDragButton.can_drop_slot(inv, index, data)
	button.drop_handler = func(data: Variant) -> void:
		_drop_on_slot(inv, index, data)
	button.click_handler = func(action: String, shift: bool) -> void:
		_on_slot_action(action, shift, index, from_chest)

	var slot: Dictionary = inv.get_slot(index)
	if slot.is_empty():
		button.text = "%d\n—" % (index + 1)
		button.disabled = true
		return button

	var id: StringName = slot["id"]
	var item_name: String = ItemDB.get_item_name(id)
	var info: String = ""
	if ItemDB.is_tool(id):
		var data: Dictionary = slot.get("data", {})
		info = "%d/%d  кач. %d%%" % [
			int(data.get("durability", 0)),
			maxi(1, ItemDB.get_max_durability(id)),
			int(data.get("quality", 0)),
		]
	else:
		info = "×%d" % int(slot.get("count", 1))

	button.text = "%s\n%s" % [item_name, info]
	button.tooltip_text = UiTheme.item_tooltip(String(id), ItemDB.get_stats_text(String(id)))
	if from_chest:
		button.pressed.connect(_on_chest_slot_pressed.bind(index))
	else:
		button.pressed.connect(_on_player_slot_pressed.bind(index))
	return button


func _drop_on_slot(inv: InventoryComponent, index: int, data: Variant) -> void:
	if inv == null:
		return
	if SlotDragButton.drop_slot(inv, index, data):
		_request_refresh()


func _on_slot_action(action: String, shift: bool, index: int, from_chest: bool) -> void:
	if _player == null or _chest == null:
		return
	if _player.inventory == null:
		return
	if not _chest.has_method("get_storage"):
		return
	var chest_inv: InventoryComponent = _chest.call("get_storage") as InventoryComponent
	if chest_inv == null:
		return
	var inv: InventoryComponent = chest_inv if from_chest else _player.inventory
	var other: InventoryComponent = _player.inventory if from_chest else chest_inv
	var slot: Dictionary = inv.get_slot(index)
	if slot.is_empty():
		return
	var fail_text: String = "Инвентарь полон" if from_chest else "В сундуке нет места"
	if action == "rmb":
		if int(slot.get("count", 0)) > 1:
			if not inv.split_transfer_to(other, index):
				Events.action_failed.emit(fail_text)
		elif not inv.transfer_slot_to(other, index):
			Events.action_failed.emit(fail_text)
	elif action == "dbl":
		if shift:
			if SlotDragButton.transfer_all_of_type(inv, other, slot["id"]) <= 0:
				Events.action_failed.emit(fail_text)
		else:
			SlotDragButton.merge_into_slot(inv, index)
	elif action == "shift":
		if not inv.transfer_slot_to(other, index):
			Events.action_failed.emit(fail_text)
	_request_refresh()


func _on_chest_slot_pressed(index: int) -> void:
	if _player == null or _chest == null:
		return
	if not _chest.has_method("get_storage"):
		return
	var chest_inv: InventoryComponent = _chest.call("get_storage") as InventoryComponent
	if chest_inv == null:
		return
	if Input.is_key_pressed(KEY_SHIFT):
		var slot: Dictionary = chest_inv.get_slot(index)
		if slot.is_empty() or int(slot.get("count", 0)) <= 1:
			chest_inv.transfer_slot_to(_player.inventory, index)
		elif not chest_inv.call("split_transfer_to", _player.inventory, index):
			Events.action_failed.emit("Инвентарь полон")
	else:
		chest_inv.transfer_slot_to(_player.inventory, index)
	_request_refresh()


func _on_player_slot_pressed(index: int) -> void:
	if _player == null or _chest == null:
		return
	if not _chest.has_method("get_storage"):
		return
	var chest_inv: InventoryComponent = _chest.call("get_storage") as InventoryComponent
	if chest_inv == null:
		return
	if Input.is_key_pressed(KEY_SHIFT):
		var slot: Dictionary = _player.inventory.get_slot(index)
		if slot.is_empty() or int(slot.get("count", 0)) <= 1:
			_player.inventory.transfer_slot_to(chest_inv, index)
		elif not _player.inventory.call("split_transfer_to", chest_inv, index):
			Events.action_failed.emit("В сундуке нет места")
	else:
		_player.inventory.transfer_slot_to(chest_inv, index)
	_request_refresh()


func _on_sort_pressed() -> void:
	if _chest == null or not is_instance_valid(_chest):
		return
	if not _chest.has_method("get_storage"):
		return
	var chest_inv: InventoryComponent = _chest.call("get_storage") as InventoryComponent
	if chest_inv == null:
		return
	chest_inv.call("sort_slots")
	_request_refresh()


func _on_take_all_pressed() -> void:
	if _player == null or _chest == null:
		return
	if not _chest.has_method("get_storage"):
		return
	var chest_inv: InventoryComponent = _chest.call("get_storage") as InventoryComponent
	if chest_inv == null:
		return
	var guard: int = 0
	while chest_inv.get_slots().size() > 0 and guard < 64:
		guard += 1
		if not chest_inv.transfer_slot_to(_player.inventory, 0):
			break
	_request_refresh()
