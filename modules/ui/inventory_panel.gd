class_name InventoryPanel
extends CanvasLayer
## Единое окно на Tab: вкладка «Инвентарь» и вкладка «Крафт».
## Инвентарь: ЛКМ по предмету — использовать (еда съедается, инструмент/постройка
## берутся в руки). Крафт: те же рецепты, что и у станций, плюс кнопка «Создать».
## Закрывается по Tab, Esc или H. Пока окно открыто, камера и мышь отпущены.

const COLUMNS: int = 6
const SLOT_BUTTON_SIZE: Vector2 = Vector2(118, 70)

enum Tab { INVENTORY, CRAFT }

var _root: Control = null
var _grid: GridContainer = null
var _capacity_label: Label = null
var _tab_bar: HBoxContainer = null
var _tab_buttons: Array = []
var _inventory_page: Control = null
var _craft_page: Control = null
var _craft_list: VBoxContainer = null
var _craft_feedback: Label = null
var _open: bool = false
var _tab: Tab = Tab.INVENTORY
var _player: Actor = null


func _ready() -> void:
	layer = 15
	visible = false
	_build_ui()
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.skill_level_changed.connect(_on_skill_level_changed)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor
	if _open:
		_refresh()


# ---------------------------------------------------------------- Построение UI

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
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var header: HBoxContainer = HBoxContainer.new()
	vbox.add_child(header)

	var title: Label = Label.new()
	title.text = "Снаряжение"
	title.add_theme_font_size_override("font_size", 26)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	_capacity_label = Label.new()
	_capacity_label.add_theme_font_size_override("font_size", 18)
	_capacity_label.modulate = Color(0.42, 0.34, 0.26)
	header.add_child(_capacity_label)

	_tab_bar = HBoxContainer.new()
	_tab_bar.add_theme_constant_override("separation", 8)
	vbox.add_child(_tab_bar)
	_add_tab_button("Инвентарь", Tab.INVENTORY)
	_add_tab_button("Крафт", Tab.CRAFT)

	var pages: Control = Control.new()
	pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(pages)

	_inventory_page = _build_inventory_page(pages)
	_craft_page = _build_craft_page(pages)

	var hint: Label = Label.new()
	hint.text = "Tab / Esc / H — закрыть.   ЛКМ по предмету — использовать: еда съедается, инструмент или постройка берутся в руки (слоты 1–9)."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 15)
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	_set_tab(Tab.INVENTORY)
	UiTheme.apply_window(_root, _tab_buttons, _tab_buttons[0] as Button if _tab_buttons.size() > 0 else null)


func _add_tab_button(text: String, tab: Tab) -> void:
	var btn: Button = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(180, 40)
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_set_tab.bind(tab))
	_tab_buttons.append(btn)
	_tab_bar.add_child(btn)


func _build_inventory_page(parent: Control) -> Control:
	var page: VBoxContainer = VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 8)
	parent.add_child(page)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	return page


func _build_craft_page(parent: Control) -> Control:
	var page: VBoxContainer = VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 8)
	parent.add_child(page)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(scroll)

	_craft_list = VBoxContainer.new()
	_craft_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_craft_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_craft_list)

	_craft_feedback = Label.new()
	_craft_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_craft_feedback.add_theme_font_size_override("font_size", 17)
	page.add_child(_craft_feedback)

	return page


# ---------------------------------------------------------------- Вкладки

func _set_tab(tab: Tab) -> void:
	_tab = tab
	if _inventory_page != null:
		_inventory_page.visible = tab == Tab.INVENTORY
	if _craft_page != null:
		_craft_page.visible = tab == Tab.CRAFT
	if _tab_bar != null and _tab_buttons.size() == _tab_bar.get_child_count():
		var active: Button = _tab_buttons[clampi(int(tab), 0, _tab_buttons.size() - 1)] as Button
		UiTheme.refresh_tabs(_tab_buttons, active)
	elif _tab_bar != null:
		for i in range(_tab_bar.get_child_count()):
			var btn: Button = _tab_bar.get_child(i) as Button
			if btn == null:
				continue
			btn.modulate = Color(1.0, 1.0, 1.0) if i == int(tab) else Color(0.7, 0.7, 0.72)


func set_tab_inventory() -> void:
	_set_tab(Tab.INVENTORY)


func set_tab_craft() -> void:
	_set_tab(Tab.CRAFT)


func get_current_tab() -> int:
	return int(_tab)


# ---------------------------------------------------------------- Ввод

func _is_other_menu_open() -> bool:
	for group in ["storage_panel", "crafting_menu", "skills_panel"]:
		for node in get_tree().get_nodes_in_group(group):
			if node is CanvasLayer and (node as CanvasLayer).visible:
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if not _open and _is_other_menu_open():
			return
		_set_open(not _open)
		get_viewport().set_input_as_handled()
		return
	if _open and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("skills")):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _set_open(value: bool) -> void:
	if value and (_is_other_menu_open() or _is_crafting_open()):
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


func _is_crafting_open() -> bool:
	for node in get_tree().get_nodes_in_group("crafting_menu"):
		if node is CanvasLayer and (node as CanvasLayer).visible:
			return true
	return false


func is_open() -> bool:
	return _open


# ---------------------------------------------------------------- Обновление

func _on_inventory_changed() -> void:
	if _open:
		_refresh()


func _on_skill_level_changed(_skill_id: StringName, _level: int) -> void:
	if _open and _tab == Tab.CRAFT:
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

	_capacity_label.text = "Слотов: %d   Занято: %d   Броня: %s" % [
		inv.get_capacity(), inv.get_slots().size(),
		("−%d%%" % int(round(_player.get_armor_reduction() * 100.0))) if _player.equipped_armor != &"" else "нет"
	]
	_refresh_craft()
	UiTheme.refresh(_root)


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
	elif String(ItemDB.get_item(id).get("type", "")) == "armor":
		var on: bool = _player != null and _player.equipped_armor == id
		info = "НАДЕТА" if on else "надеть (−%d%%)" % int(round(float(ItemDB.get_item(id).get("armor", 0.0)) * 100.0))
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


# ---------------------------------------------------------------- Вкладка крафта

func _refresh_craft() -> void:
	if _craft_list == null or _player == null:
		return
	for child in _craft_list.get_children():
		_craft_list.remove_child(child)
		child.queue_free()
	for r in RecipeDB.get_all():
		_craft_list.add_child(_build_recipe_row(r))


func _build_recipe_row(r: Dictionary) -> Control:
	var row: PanelContainer = PanelContainer.new()
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 7)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 7)
	row.add_child(margin)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	margin.add_child(hbox)

	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(info)

	var out: Dictionary = r["output"]
	var station: String = String(r["station"])
	var station_suffix: String = ""
	if station != "hand":
		station_suffix = "  [%s]" % RecipeDB.get_station_name(station)
	# Показываем эпоху рецепта, если она не самая первая — так видно, что откроется позже.
	var era_id: String = String(r.get("era", "stone_age"))
	var era_suffix: String = ""
	if EpochManager != null and era_id != "stone_age" and EpochManager.get_epoch_index(era_id) >= 0:
		era_suffix = "  ·  эпоха: %s" % EpochManager.get_epoch_name_by_id(era_id)

	var title: Label = Label.new()
	title.text = "%s  →  %s ×%d%s%s" % [
		String(r["name"]), ItemDB.get_item_name(out["item"]), int(out["count"]), station_suffix, era_suffix
	]
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 19)
	info.add_child(title)

	var inputs: Label = Label.new()
	inputs.text = "Нужно: " + _format_inputs(r)
	inputs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inputs.add_theme_font_size_override("font_size", 15)
	info.add_child(inputs)

	var reason: String = RecipeDB.get_block_reason(r["id"], _player.inventory, _player.skills, "hand")
	var status: Label = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 15)
	if reason == "":
		status.text = "Можно создать — ударов: %d" % RecipeDB.get_work_steps(r["id"])
		status.modulate = Color(0.16, 0.45, 0.18)
	else:
		status.text = reason
		status.modulate = Color(0.62, 0.20, 0.14)
	info.add_child(status)

	var button: Button = Button.new()
	button.text = "Создать"
	button.custom_minimum_size = Vector2(110, 42)
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = (reason != "")
	button.pressed.connect(_on_craft_pressed.bind(r["id"]))
	hbox.add_child(button)

	return row


func _format_inputs(r: Dictionary) -> String:
	var parts: Array[String] = []
	for item_id in r["inputs"].keys():
		var need: int = int(r["inputs"][item_id])
		var have: int = 0
		if _player != null and _player.inventory != null:
			have = _player.inventory.get_count(item_id)
		parts.append("%s %d (есть %d)" % [ItemDB.get_item_name(item_id), need, have])
	return ", ".join(parts)


func _on_craft_pressed(recipe_id: StringName) -> void:
	var r: Dictionary = RecipeDB.get_recipe(recipe_id)
	var recipe: Dictionary = r.get("output", {})
	var item_id: StringName = recipe.get("item", &"")

	# Станочные рецепты здесь только показаны — их надо делать у станции.
	var station: String = String(r.get("station", "hand"))
	if station != "hand":
		var menu: Node = get_tree().get_first_node_in_group("crafting_menu")
		_craft_feedback.text = "Нужна станция: %s — подойдите к ней и нажмите ПКМ" % RecipeDB.get_station_name(station)
		_craft_feedback.modulate = Color(0.62, 0.20, 0.14)
		return

	var quality: int = 60
	if _player != null and _player.skills != null:
		quality = clampi(60 + _player.skills.get_level(&"crafting") * 2, 0, 100)

	var ok: bool = RecipeDB.craft_with_quality(recipe_id, _player.inventory, _player.skills, "hand", quality)
	if not ok:
		_craft_feedback.text = RecipeDB.get_block_reason(recipe_id, _player.inventory, _player.skills, "hand")
		_craft_feedback.modulate = Color(0.62, 0.20, 0.14)
		_refresh()
		return
	_craft_feedback.text = "Создано: %s — качество %d%%" % [ItemDB.get_item_name(item_id), quality]
	_craft_feedback.modulate = Color(0.16, 0.45, 0.18)
	_refresh()
