class_name InventoryPanel
extends CanvasLayer
## Единое окно на Tab: вкладка «Инвентарь» и вкладка «Крафт».
## Инвентарь: ЛКМ по предмету — использовать (еда съедается, инструмент/постройка
## берутся в руки). Крафт: те же рецепты, что и у станций, плюс кнопка «Создать».
## Закрывается по Tab, Esc или H. Пока окно открыто, камера и мышь отпущены.

const COLUMNS: int = 6
const SLOT_BUTTON_SIZE: Vector2 = Vector2(118, 70)
const SLOT_MIN_HEIGHT: float = 60.0
const SLOT_ICON_SIZE: float = 52.0
const SlotDragButton = preload("res://modules/ui/slot_drag_button.gd")

enum Tab { INVENTORY, HERO, CRAFT }

var _root: Control = null
var _main_panel: PanelContainer = null
var _inv_scroll: ScrollContainer = null
var _hero_left: VBoxContainer = null
var _craft_scroll: ScrollContainer = null
var _grid: GridContainer = null
var _capacity_label: Label = null
var _tab_bar: HBoxContainer = null
var _tab_buttons: Array = []
var _inventory_page: Control = null
var _hero_page: Control = null
var _equip_grid: GridContainer = null
var _stats_box: VBoxContainer = null
var _hero_title: Label = null
var _craft_page: Control = null
var _craft_tabs_bar: HBoxContainer = null
var _craft_tab_entries: Array = []
## Выбранная вкладка крафта «в руках»: "" — обычные рецепты, иначе id ремесла.
var _craft_group: String = ""
var _craft_list: VBoxContainer = null
var _craft_feedback: Label = null
var _open: bool = false
var _hover_slot: int = -1
var _tab: Tab = Tab.INVENTORY
var _player: Actor = null


func _ready() -> void:
	layer = 15
	visible = false
	add_to_group("inventory_panel")
	_build_ui()
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.skill_level_changed.connect(_on_skill_level_changed)
	if ProfessionDB != null and not ProfessionDB.changed.is_connected(_on_profession_changed):
		ProfessionDB.changed.connect(_on_profession_changed)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor
	if _open and _player != null and is_instance_valid(_player):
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
	panel.custom_minimum_size = Vector2(UiTheme.px(900), UiTheme.px(620))
	center.add_child(panel)
	_main_panel = panel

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
	title.add_theme_font_size_override("font_size", UiTheme.fs(26))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	_capacity_label = Label.new()
	_capacity_label.add_theme_font_size_override("font_size", UiTheme.fs(18))
	_capacity_label.modulate = Color(0.42, 0.34, 0.26)
	header.add_child(_capacity_label)

	_tab_bar = HBoxContainer.new()
	_tab_bar.add_theme_constant_override("separation", 8)
	vbox.add_child(_tab_bar)
	_add_tab_button("Инвентарь", Tab.INVENTORY)
	_add_tab_button("Герой", Tab.HERO)
	_add_tab_button("Крафт", Tab.CRAFT)

	var pages: Control = Control.new()
	pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(pages)

	_inventory_page = _build_inventory_page(pages)
	_hero_page = _build_hero_page(pages)
	_craft_page = _build_craft_page(pages)

	var hint: Label = Label.new()
	hint.text = "Tab / Esc / H — закрыть.   ЛКМ по предмету — использовать или надеть: одежда и украшения встают в свои ячейки, еда съедается, инструмент берётся в руки (слоты 1–9)."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", UiTheme.fs(15))
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	_set_tab(Tab.INVENTORY)
	UiTheme.apply_window(_root, _tab_buttons, _tab_buttons[0] as Button if _tab_buttons.size() > 0 else null)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _main_panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_main_panel.custom_minimum_size = UiTheme.fit_rect(vp, Vector2(UiTheme.px(900), UiTheme.px(620)))
	var scroll_size: Vector2 = Vector2(0.0, UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(430)))
	if _inv_scroll != null:
		_inv_scroll.custom_minimum_size = scroll_size
	if _craft_scroll != null:
		_craft_scroll.custom_minimum_size = scroll_size
	if _hero_left != null:
		_hero_left.custom_minimum_size = Vector2(minf(UiTheme.px(640), vp.x * 0.50), 0.0)


func _add_tab_button(text: String, tab: Tab) -> void:
	var btn: Button = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(UiTheme.px(180), UiTheme.px(40))
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_set_tab.bind(tab))
	_tab_buttons.append(btn)
	_tab_bar.add_child(btn)


func _build_inventory_page(parent: Control) -> Control:
	var page: VBoxContainer = VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 8)
	parent.add_child(page)

	var sort_row: HBoxContainer = HBoxContainer.new()
	page.add_child(sort_row)

	var sort_btn: Button = Button.new()
	sort_btn.text = "Сортировать"
	sort_btn.custom_minimum_size = Vector2(UiTheme.px(150), UiTheme.px(40))
	sort_btn.focus_mode = Control.FOCUS_NONE
	sort_btn.pressed.connect(_on_sort_pressed)
	sort_row.add_child(sort_btn)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	page.add_child(scroll)
	_inv_scroll = scroll

	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	return page


## Вкладка «Герой»: ячейки экипировки слева, характеристики справа (как в окне персонажа WoW).
func _build_hero_page(parent: Control) -> Control:
	var page: HBoxContainer = HBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 20)
	parent.add_child(page)

	var left: VBoxContainer = VBoxContainer.new()
	left.custom_minimum_size = Vector2(UiTheme.px(640), 0)
	_hero_left = left
	left.add_theme_constant_override("separation", 8)
	page.add_child(left)

	_hero_title = Label.new()
	_hero_title.text = "Экипировка"
	_hero_title.add_theme_font_size_override("font_size", UiTheme.fs(22))
	left.add_child(_hero_title)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	left.add_child(scroll)

	_equip_grid = GridContainer.new()
	_equip_grid.columns = 4
	_equip_grid.add_theme_constant_override("h_separation", 8)
	_equip_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_equip_grid)

	var right_box: PanelContainer = PanelContainer.new()
	right_box.custom_minimum_size = Vector2(UiTheme.px(230), 0)
	right_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(right_box)

	var right_margin: MarginContainer = MarginContainer.new()
	right_margin.add_theme_constant_override("margin_left", 10)
	right_margin.add_theme_constant_override("margin_top", 10)
	right_margin.add_theme_constant_override("margin_right", 10)
	right_margin.add_theme_constant_override("margin_bottom", 10)
	right_box.add_child(right_margin)

	_stats_box = VBoxContainer.new()
	_stats_box.add_theme_constant_override("separation", 6)
	right_margin.add_child(_stats_box)

	return page


func _refresh_hero() -> void:
	if _equip_grid == null or _player == null or not is_instance_valid(_player):
		return
	for child in _equip_grid.get_children():
		_equip_grid.remove_child(child)
		child.queue_free()
	for row in _player.get_hero_rows():
		var cell: Button = Button.new()
		cell.custom_minimum_size = Vector2(UiTheme.px(150), UiTheme.px(66))
		cell.focus_mode = Control.FOCUS_NONE
		cell.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cell.add_theme_font_size_override("font_size", UiTheme.fs(13))
		var item_id: StringName = StringName(String(row.get("item", "")))
		if item_id == &"":
			cell.text = "%s\n—" % String(row.get("title", ""))
			cell.disabled = true
		else:
			cell.text = "%s\n%s" % [String(row.get("title", "")), ItemDB.get_item_name(item_id)]
			cell.tooltip_text = "%s" % ItemDB.get_stats_text(item_id)
			cell.pressed.connect(_on_unequip_pressed.bind(String(row.get("slot", ""))))
		_equip_grid.add_child(cell)
	if _stats_box != null:
		for child in _stats_box.get_children():
			_stats_box.remove_child(child)
			child.queue_free()
		var st_title: Label = Label.new()
		st_title.text = "Характеристики"
		st_title.add_theme_font_size_override("font_size", UiTheme.fs(20))
		_stats_box.add_child(st_title)
		var hp_label: Label = Label.new()
		hp_label.text = "Здоровье: %d / %d" % [int(round(_player.get_health_current())), int(round(_player.get_health_max()))]
		hp_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
		_stats_box.add_child(hp_label)
		var dmg_label: Label = Label.new()
		dmg_label.text = "Урон в руке: %.0f   Крит: %d%%" % [_player.get_attack_damage(), int(round(_player.get_crit_chance() * 100.0))]
		dmg_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
		_stats_box.add_child(dmg_label)
		var reduc_label: Label = Label.new()
		reduc_label.text = "Снижение урона бронёй: −%d%%" % int(round(_player.get_armor_reduction() * 100.0))
		reduc_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
		_stats_box.add_child(reduc_label)
		for line in _player.get_stat_lines():
			if String(line.get("key", "")) == "armor" or String(line.get("key", "")) == "crit":
				continue
			var l: Label = Label.new()
			l.text = String(line.get("text", ""))
			l.add_theme_font_size_override("font_size", UiTheme.fs(15))
			_stats_box.add_child(l)
		_stats_box.add_child(_make_separator())
		var hint: Label = Label.new()
		hint.text = "Нажмите на ячейку, чтобы снять вещь. Надеть: ЛКМ по вещи на вкладке «Инвентарь»."
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.add_theme_font_size_override("font_size", UiTheme.fs(13))
		hint.modulate = Color(0.42, 0.34, 0.26)
		_stats_box.add_child(hint)


func _make_separator() -> Control:
	var sep: ColorRect = ColorRect.new()
	sep.color = Color(0.75, 0.68, 0.55, 0.6)
	sep.custom_minimum_size = Vector2(0, 2)
	return sep


func _on_unequip_pressed(slot: String) -> void:
	if _player == null:
		return
	_player.unequip_slot(slot)
	_refresh()


func _build_craft_page(parent: Control) -> Control:
	var page: VBoxContainer = VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 8)
	parent.add_child(page)

	# Вкладки крафта «в руках»: «Обычные» отдельно, ремёсла — каждая на своей вкладке.
	_craft_tabs_bar = HBoxContainer.new()
	_craft_tabs_bar.add_theme_constant_override("separation", 6)
	page.add_child(_craft_tabs_bar)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	page.add_child(scroll)
	_craft_scroll = scroll

	_craft_list = VBoxContainer.new()
	_craft_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_craft_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_craft_list)

	_craft_feedback = Label.new()
	_craft_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_craft_feedback.add_theme_font_size_override("font_size", UiTheme.fs(17))
	page.add_child(_craft_feedback)

	return page


## Пересобрать вкладки крафта «в руках»: «Обычные» + вкладка на каждое изученное ремесло,
## у которого есть рецепты «в руках».
func _rebuild_craft_tabs() -> void:
	if _craft_tabs_bar == null:
		return
	for child in _craft_tabs_bar.get_children():
		_craft_tabs_bar.remove_child(child)
		child.queue_free()
	_craft_tab_entries.clear()
	var learned: Array = ProfessionDB.get_learned_ids() if ProfessionDB != null else []
	var tabs: Array = RecipeDB.get_hand_tabs(learned)
	var active_exists: bool = false
	for tab in tabs:
		var group_id: String = String(tab.get("id", ""))
		if group_id == _craft_group:
			active_exists = true
		var btn: Button = Button.new()
		btn.text = String(tab.get("title", "Обычные"))
		btn.custom_minimum_size = Vector2(UiTheme.px(150), UiTheme.px(36))
		btn.focus_mode = Control.FOCUS_NONE
		btn.disabled = bool(tab.get("locked", false))
		btn.pressed.connect(_on_craft_tab_pressed.bind(group_id))
		_craft_tabs_bar.add_child(btn)
		_craft_tab_entries.append({"id": group_id, "button": btn})
	if not active_exists:
		_craft_group = String((tabs[0] as Dictionary).get("id", "")) if not tabs.is_empty() else ""
	var buttons: Array = []
	var active: Button = null
	for entry in _craft_tab_entries:
		var b: Button = entry.get("button") as Button
		buttons.append(b)
		if String(entry.get("id", "")) == _craft_group:
			active = b
		elif active == null and not b.disabled:
			active = b
	if active != null:
		UiTheme.refresh_tabs(buttons, active)


func _on_craft_tab_pressed(group_id: String) -> void:
	_craft_group = group_id
	_craft_feedback.text = ""
	_refresh_craft()


# ---------------------------------------------------------------- Вкладки

func _set_tab(tab: Tab) -> void:
	_tab = tab
	if _inventory_page != null:
		_inventory_page.visible = tab == Tab.INVENTORY
	if _hero_page != null:
		_hero_page.visible = tab == Tab.HERO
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


func set_tab_hero() -> void:
	_set_tab(Tab.HERO)


func set_tab_craft() -> void:
	_set_tab(Tab.CRAFT)


func get_current_tab() -> int:
	return int(_tab)


# ---------------------------------------------------------------- Ввод

func _is_other_menu_open() -> bool:
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if rig != null and rig.is_ui_mode():
		return true
	for group in ["storage_panel", "crafting_menu", "skills_panel", "pause_menu", "help_panel", "map_panel", "quest_panel", "dialog_panel", "trade_panel", "main_menu"]:
		for node in get_tree().get_nodes_in_group(group):
			if node is CanvasLayer and (node as CanvasLayer).visible:
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and _open and _hover_slot >= 0 and _player != null and _player.has_method("drop_item_from_slot"):
		var key_q: InputEventKey = event as InputEventKey
		var q_code: int = key_q.physical_keycode
		if q_code == 0:
			q_code = key_q.keycode
		if key_q.pressed and not key_q.echo and q_code == KEY_Q:
			_player.call("drop_item_from_slot", _hover_slot, -1 if (key_q.ctrl_pressed or key_q.shift_pressed) else 1)
			get_viewport().set_input_as_handled()
			return
	if _open and GameRules.is_creative() and _hover_slot >= 0 and _player != null and _player.inventory != null and event is InputEventKey:
		var key_num: InputEventKey = event as InputEventKey
		var num_code: int = key_num.physical_keycode
		if num_code == 0:
			num_code = key_num.keycode
		if key_num.pressed and not key_num.echo and num_code >= KEY_1 and num_code <= KEY_9:
			_player.inventory.swap_slots(_hover_slot, num_code - KEY_1)
			get_viewport().set_input_as_handled()
			return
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
	if not _open:
		_hover_slot = -1
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if rig != null:
		if _open:
			rig.hold_ui(self)
		else:
			rig.release_ui(self)
	if _open:
		if _player == null or not is_instance_valid(_player):
			_find_player()
		else:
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


func _on_profession_changed() -> void:
	if _open:
		_refresh()


func _refresh() -> void:
	_hover_slot = -1
	if _player == null or not is_instance_valid(_player):
		_find_player()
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
		("−%d%%" % int(round(_player.get_armor_reduction() * 100.0))) if _player.get_armor_reduction() > 0.0 else "нет"
	]
	_refresh_craft()
	_refresh_hero()
	UiTheme.refresh(_root)


func _build_slot_button(index: int) -> Button:
	var button: SlotDragButton = SlotDragButton.new()
	button.custom_minimum_size = Vector2(UiTheme.px(SLOT_BUTTON_SIZE.x), maxf(UiTheme.px(SLOT_BUTTON_SIZE.y), SLOT_MIN_HEIGHT))
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	var inv: InventoryComponent = _player.inventory
	button.drag_payload = func() -> Variant:
		return SlotDragButton.make_payload(inv, index)
	button.drop_checker = func(data: Variant) -> bool:
		return SlotDragButton.can_drop_slot(inv, index, data)
	button.drop_handler = func(data: Variant) -> void:
		_drop_on_slot(inv, index, data)
	button.click_handler = func(action: String, shift: bool) -> void:
		_on_slot_action(action, shift, index)
	button.slot_index = index
	button.drag_end_handler = func(_idx: int) -> void:
		_on_drag_end(index)
	button.mouse_entered.connect(_on_slot_hover.bind(index))
	button.mouse_exited.connect(_on_slot_unhover.bind(index))

	var slot: Dictionary = inv.get_slot(index)
	if slot.is_empty():
		button.text = "%d\n—" % (index + 1)
		button.disabled = true
		return button

	var id: StringName = slot["id"]
	var info: String = ""
	if ItemDB.is_tool(id):
		var data: Dictionary = slot.get("data", {})
		info = "%d/%d  кач. %d%%" % [
			int(data.get("durability", 0)),
			maxi(1, ItemDB.get_max_durability(id)),
			int(data.get("quality", 0)),
		]
	elif ItemDB.is_equipment(id):
		info = "надеть → %s" % ItemDB.get_slot_name(id)
	elif String(ItemDB.get_item(id).get("type", "")) == "armor":
		var on: bool = _player != null and _player.equipped_armor == id
		info = "НАДЕТА" if on else "надеть (−%d%%)" % int(round(float(ItemDB.get_item(id).get("armor", 0.0)) * 100.0))
	else:
		info = "×%d" % int(slot.get("count", 1))
	var stats_text: String = ItemDB.get_stats_text(String(id))
	var tip_extra: String = (stats_text + "\n" + info) if stats_text != "" else info

	button.text = ""
	button.tooltip_text = UiTheme.item_tooltip(String(id), tip_extra)
	button.pressed.connect(_on_slot_pressed.bind(index))

	var half: float = SLOT_ICON_SIZE * 0.5
	var icon: TextureRect = TextureRect.new()
	icon.texture = UiTheme.item_icon(String(id))
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.set_anchors_preset(Control.PRESET_CENTER)
	icon.offset_left = -half
	icon.offset_top = -half
	icon.offset_right = half
	icon.offset_bottom = half
	button.add_child(icon)

	var num: Label = Label.new()
	num.text = str(index + 1)
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num.add_theme_font_size_override("font_size", UiTheme.fs(11))
	num.modulate = UiTheme.palette()["font_soft"]
	num.offset_left = 4.0
	num.offset_top = 2.0
	num.offset_right = 40.0
	num.offset_bottom = 18.0
	button.add_child(num)

	var badge: String = ""
	if ItemDB.is_tool(id):
		var data: Dictionary = slot.get("data", {})
		badge = "%d/%d" % [int(data.get("durability", 0)), maxi(1, ItemDB.get_max_durability(id))]
	elif int(slot.get("count", 1)) > 1:
		badge = "×%d" % int(slot.get("count", 1))
	var count_label: Label = Label.new()
	count_label.text = badge
	count_label.visible = badge != ""
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	count_label.add_theme_font_size_override("font_size", UiTheme.fs(12))
	count_label.custom_minimum_size = Vector2(UiTheme.px(56), 0)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	count_label.anchor_left = 1.0
	count_label.anchor_top = 1.0
	count_label.anchor_right = 1.0
	count_label.anchor_bottom = 1.0
	count_label.offset_right = -4.0
	count_label.offset_top = -20.0
	count_label.offset_bottom = -2.0
	count_label.offset_left = count_label.offset_right - count_label.custom_minimum_size.x
	button.add_child(count_label)
	return button


func _drop_on_slot(inv: InventoryComponent, index: int, data: Variant) -> void:
	if inv == null or _player == null:
		return
	SlotDragButton.drop_slot(inv, index, data)


func _on_slot_pressed(index: int) -> void:
	if _player == null:
		return
	if Input.is_key_pressed(KEY_SHIFT):
		var slot: Dictionary = _player.inventory.get_slot(index)
		if slot.is_empty() or int(slot.get("count", 0)) <= 1:
			_player.use_inventory_slot(index)
		elif not _player.inventory.split_stack(index):
			Events.action_failed.emit("Инвентарь полон")
	else:
		_player.use_inventory_slot(index)
	_refresh()


func _on_slot_hover(index: int) -> void:
	_hover_slot = index


func _on_slot_unhover(index: int) -> void:
	if _hover_slot == index:
		_hover_slot = -1


func get_hovered_slot() -> int:
	return _hover_slot


func _on_drag_end(index: int) -> void:
	if not _open:
		return
	if _main_panel == null or not is_instance_valid(_main_panel):
		return
	if _main_panel.get_global_rect().has_point(_main_panel.get_global_mouse_position()):
		return
	_on_slot_action("drop", Input.is_key_pressed(KEY_SHIFT), index)


func _on_slot_action(action: String, shift: bool, index: int) -> void:
	if action == "drop":
		if _player != null and _player.has_method("drop_item_from_slot"):
			_player.call("drop_item_from_slot", index, -1 if shift else 1)
		return
	if _player == null:
		return
	var inv: InventoryComponent = _player.inventory
	if inv == null:
		return
	var slot: Dictionary = inv.get_slot(index)
	if slot.is_empty():
		return
	if action == "rmb":
		if int(slot.get("count", 0)) > 1:
			if not inv.split_stack(index):
				Events.action_failed.emit("Инвентарь полон")
		else:
			_player.use_inventory_slot(index)
	elif action == "dbl":
		if shift:
			_on_slot_shift_double(inv, index, slot)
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
		else:
			_player.use_inventory_slot(index)
	elif action == "mmb":
		if GameRules.is_creative():
			inv.add_item(slot["id"], ItemDB.get_max_stack(slot["id"]))
	_refresh()


func _on_slot_shift_double(inv: InventoryComponent, index: int, slot: Dictionary) -> void:
	var chest_inv: InventoryComponent = SlotDragButton.open_chest_inventory(self)
	if chest_inv == null:
		SlotDragButton.merge_into_slot(inv, index)
		return
	var id: StringName = slot["id"]
	if SlotDragButton.transfer_all_of_type(inv, chest_inv, id) <= 0:
		Events.action_failed.emit("В сундуке нет места")


func _on_sort_pressed() -> void:
	if _player == null or _player.inventory == null:
		return
	_player.inventory.sort_slots()
	_refresh()


# ---------------------------------------------------------------- Вкладка крафта

func _refresh_craft() -> void:
	if _craft_list == null or _player == null:
		return
	for child in _craft_list.get_children():
		_craft_list.remove_child(child)
		child.queue_free()
	_rebuild_craft_tabs()
	# В списке — только рецепты выбранной вкладки: «Обычные» или одно ремесло.
	# Подзаголовки по группам рецептов («Материалы», «Инструменты», «Оружие»…).
	var recipes: Array = RecipeDB.get_at_station("hand", _craft_group)
	for group_entry in RecipeDB.get_grouped(recipes):
		_craft_list.add_child(_build_group_header(String(group_entry.get("group", ""))))
		for r in (group_entry.get("recipes", []) as Array):
			_craft_list.add_child(_build_recipe_row(r))


## Подзаголовок группы рецептов в списке крафта.
func _build_group_header(title: String) -> Control:
	var label: Label = Label.new()
	label.text = title
	label.custom_minimum_size = Vector2(0, UiTheme.px(28))
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.add_theme_font_size_override("font_size", UiTheme.fs(17))
	label.modulate = Color(0.45, 0.30, 0.12)
	return label


func _build_recipe_row(r: Dictionary) -> Control:
	var row: PanelContainer = PanelContainer.new()
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_bottom", 4)
	row.add_child(margin)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	margin.add_child(hbox)

	var out: Dictionary = r["output"]
	var out_id: String = String(out["item"])
	var out_count: int = int(out["count"])
	var out_icon: TextureRect = TextureRect.new()
	out_icon.texture = UiTheme.item_icon(out_id)
	out_icon.custom_minimum_size = Vector2(UiTheme.px(48), UiTheme.px(48))
	out_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	out_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	out_icon.mouse_filter = Control.MOUSE_FILTER_STOP
	out_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	out_icon.tooltip_text = UiTheme.item_tooltip(out_id, "Результат ×%d" % out_count)
	hbox.add_child(out_icon)

	var soft: Color = UiTheme.palette()["font_soft"]
	var inputs_box: HBoxContainer = HBoxContainer.new()
	inputs_box.add_theme_constant_override("separation", 4)
	inputs_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inputs_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(inputs_box)
	for item_id in r["inputs"].keys():
		var qty: int = int(r["inputs"][item_id])
		var in_id: String = String(item_id)
		var cell: VBoxContainer = VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		inputs_box.add_child(cell)
		var in_icon: TextureRect = TextureRect.new()
		in_icon.texture = UiTheme.item_icon(in_id)
		in_icon.custom_minimum_size = Vector2(UiTheme.px(32), UiTheme.px(32))
		in_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		in_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		in_icon.mouse_filter = Control.MOUSE_FILTER_STOP
		in_icon.tooltip_text = UiTheme.item_tooltip(in_id, "Нужно: %d" % qty)
		cell.add_child(in_icon)
		var count_label: Label = Label.new()
		count_label.text = "×%d" % qty
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_label.add_theme_font_size_override("font_size", UiTheme.fs(10))
		count_label.modulate = soft
		cell.add_child(count_label)

	var reason: String = RecipeDB.get_block_reason(r["id"], _player.inventory, _player.skills, "hand")
	var actions: VBoxContainer = VBoxContainer.new()
	actions.add_theme_constant_override("separation", 2)
	actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(actions)
	var button: Button = Button.new()
	button.text = "Создать"
	button.custom_minimum_size = Vector2(UiTheme.px(84), UiTheme.px(32))
	button.add_theme_font_size_override("font_size", UiTheme.fs(14))
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = (reason != "")
	button.tooltip_text = reason
	button.pressed.connect(_on_craft_pressed.bind(r["id"]))
	actions.add_child(button)
	if reason != "":
		var block_label: Label = Label.new()
		block_label.text = reason
		block_label.add_theme_font_size_override("font_size", UiTheme.fs(12))
		block_label.modulate = Color(0.62, 0.20, 0.14)
		block_label.custom_minimum_size = Vector2(UiTheme.px(84), 0)
		block_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		actions.add_child(block_label)

	return row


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
		quality = clampi(60 + _player.skills.get_level(&"survival") * 2, 0, 100)

	var count: int = 1
	if Input.is_key_pressed(KEY_SHIFT):
		count = 99
		var inputs: Dictionary = r.get("inputs", {})
		for in_id in inputs.keys():
			var need: int = maxi(1, int(inputs[in_id]))
			var have: int = _player.inventory.get_count(in_id) if _player != null and _player.inventory != null else 0
			count = mini(count, int(floor(float(have) / float(need))))
		if count <= 0:
			_craft_feedback.text = RecipeDB.get_block_reason(recipe_id, _player.inventory, _player.skills, "hand")
			_craft_feedback.modulate = Color(0.62, 0.20, 0.14)
			return

	var made: int = 0
	for i in range(count):
		if not RecipeDB.craft_with_quality(recipe_id, _player.inventory, _player.skills, "hand", quality):
			break
		made += 1
	if made <= 0:
		_craft_feedback.text = RecipeDB.get_block_reason(recipe_id, _player.inventory, _player.skills, "hand")
		_craft_feedback.modulate = Color(0.62, 0.20, 0.14)
		_refresh()
		return
	if made == 1:
		_craft_feedback.text = "Создано: %s — качество %d%%" % [ItemDB.get_item_name(item_id), quality]
	else:
		_craft_feedback.text = "Создано: %s ×%d — качество %d%%" % [ItemDB.get_item_name(item_id), made, quality]
	_craft_feedback.modulate = Color(0.16, 0.45, 0.18)
	_refresh()
