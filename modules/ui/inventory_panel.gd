class_name InventoryPanel
extends CanvasLayer
## Инвентарь на Tab. Показывает все слоты (включая добавленные рюкзаком).
## ЛКМ по предмету: еда — съедается, инструмент/постройка — берётся в руки (в хотбар).

const COLUMNS: int = 6
const SLOT_BUTTON_SIZE: Vector2 = Vector2(128, 74)

var _root: Control = null
var _grid: GridContainer = null
var _capacity_label: Label = null
var _open: bool = false
var _player: Actor = null


func _ready() -> void:
	layer = 15
	visible = false
	_build_ui()
	Events.inventory_changed.connect(_on_inventory_changed)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor
	if _open:
		_refresh()


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.38)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(900, 620)
	center.add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var header: HBoxContainer = HBoxContainer.new()
	vbox.add_child(header)

	var title: Label = Label.new()
	title.text = "Инвентарь"
	title.add_theme_font_size_override("font_size", 28)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	_capacity_label = Label.new()
	_capacity_label.add_theme_font_size_override("font_size", 18)
	_capacity_label.modulate = Color(0.85, 0.85, 0.85)
	header.add_child(_capacity_label)

	var hint: Label = Label.new()
	hint.text = "Tab или Esc — закрыть.  ЛКМ по предмету — использовать: еда съедается, инструмент или постройка берутся в руки (слоты 1–9)."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 16)
	hint.modulate = Color(0.8, 0.8, 0.8)
	vbox.add_child(hint)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(840, 430)
	vbox.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	var footer: Label = Label.new()
	footer.text = "Слоты 1–9 — хотбар внизу экрана. Дополнительные слоты открывает скрафченный рюкзак."
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	footer.add_theme_font_size_override("font_size", 15)
	footer.modulate = Color(0.75, 0.75, 0.78)
	vbox.add_child(footer)


# ---------------------------------------------------------------- Ввод

func _is_storage_open() -> bool:
	for node in get_tree().get_nodes_in_group("storage_panel"):
		if node is CanvasLayer and (node as CanvasLayer).visible:
			return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if _is_storage_open():
			return
		_set_open(not _open)
		get_viewport().set_input_as_handled()
		return
	if _open and event.is_action_pressed("ui_cancel"):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _is_crafting_open() -> bool:
	for node in get_tree().get_nodes_in_group("crafting_menu"):
		if node is CanvasLayer and (node as CanvasLayer).visible:
			return true
	return false


func _set_open(value: bool) -> void:
	if value and _is_crafting_open():
		return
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


# ---------------------------------------------------------------- Содержимое

func _on_inventory_changed() -> void:
	if _open:
		_refresh()


func _refresh() -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
		if _player == null:
			return
	var inv: InventoryComponent = _player.inventory
	if inv == null:
		return

	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()

	var cap: int = maxi(inv.get_capacity(), 9)
	for i in range(cap):
		_grid.add_child(_build_slot_button(i))

	_capacity_label.text = "Слотов: %d   Занято: %d" % [inv.get_capacity(), inv.get_slots().size()]


func _build_slot_button(index: int) -> Button:
	var button: Button = Button.new()
	button.custom_minimum_size = SLOT_BUTTON_SIZE
	button.focus_mode = Control.FOCUS_NONE
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 14)

	var slot: Dictionary = _player.inventory.get_slot(index)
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

	button.text = "%d  %s\n%s" % [index + 1, item_name, info]
	button.tooltip_text = String(ItemDB.get_item(id).get("desc", ""))
	button.pressed.connect(_on_slot_pressed.bind(index))
	return button


func _on_slot_pressed(index: int) -> void:
	if _player == null:
		return
	_player.use_inventory_slot(index)
	_refresh()
