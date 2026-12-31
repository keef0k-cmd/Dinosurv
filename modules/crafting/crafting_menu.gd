extends CanvasLayer
## Меню крафта по центру экрана + мини-игра «ковка в ритм».
## C — открыть/закрыть меню (работа руками, станция "hand").
## ПКМ по станции (пилорама, позже верстак/печь) — open_at_station("sawmill").
## ПРОБЕЛ — удар в мини-игре, Esc или C — отмена/закрыть.

const WORK_ACTION := "craft_hit"
const PERFECT_WINDOW := 0.08
const GOOD_WINDOW := 0.20

var _center: CenterContainer
var _panel: PanelContainer
var _scroll: ScrollContainer
var _title_label: Label
var _station_label: Label
var _tab_bar: HBoxContainer
## Выбранная вкладка у станции: "" — обычные рецепты, иначе id ремесла.
var _active_group: String = ""
var _group_buttons: Array = []
var _list: VBoxContainer
var _feedback: Label
var _open: bool = false
var _active_station: String = "hand"
## Где стоит станция, у которой открыто меню (нужно, чтобы учесть привод водяного колеса).
## Если меню открыто «в руках» — null.
var _active_station_pos: Variant = null
## Узел станции (печь/плавильня), у которой открыто меню: нужен для постановки плавки.
var _station_node: Node = null
var _player: Actor = null
var _camera_rig: CameraRig = null
var _refresh_queued: bool = false

# --- Мини-игра ---
var _work_panel: PanelContainer
var _work_title: Label
var _work_step_label: Label
var _work_result_label: Label
var _work_hint: Label
var _track: Control
var _marker: ColorRect
var _working: bool = false
var _active_recipe: StringName = &""
var _steps_total: int = 0
var _step_index: int = 0
var _score: int = 0
var _marker_pos: float = 0.0
var _marker_dir: float = 1.0
var _marker_speed: float = 0.9


func _ready() -> void:
	GameInput.ensure_defaults()
	add_to_group("crafting_menu")
	layer = 20
	visible = false
	_build_ui()
	Events.inventory_changed.connect(_request_refresh)
	Events.skill_level_changed.connect(_on_skill_level_changed)
	if ProfessionDB != null and not ProfessionDB.changed.is_connected(_on_profession_changed):
		ProfessionDB.changed.connect(_on_profession_changed)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor


# ---------------------------------------------------------------- Публичное API

## Открыть меню в режиме станции (вызывается станцией по ПКМ).
## station_pos — мировая точка станции: рядом с ней ищется водяное колесо с приводом.
func open_at_station(station_id: String, station_pos: Variant = null, station_node: Node = null) -> void:
	if _working:
		_cancel_work()
	_active_station = station_id
	_active_station_pos = station_pos
	_station_node = station_node
	# Вкладка по умолчанию: своё ремесло (если изучено), иначе первая доступная.
	_active_group = _default_group(station_id)
	_set_open(true)


## Первая вкладка, которую показываем при открытии станции: изученное ремесло этой станции,
## иначе «Обычные», иначе первое ремесло (даже не изученное — чтобы игрок видел, чему учиться).
func _default_group(station_id: String) -> String:
	var learned: Array = ProfessionDB.get_learned_ids() if ProfessionDB != null else []
	var tabs: Array = RecipeDB.get_station_tabs(station_id, learned)
	for tab in tabs:
		if not bool(tab.get("locked", false)) and String(tab.get("id", "")) != "":
			return String(tab.get("id", ""))
	for tab in tabs:
		if not bool(tab.get("locked", false)):
			return String(tab.get("id", ""))
	if not tabs.is_empty():
		return String((tabs[0] as Dictionary).get("id", ""))
	return ""


## Есть ли у станции, где открыто меню, привод от водяного колеса.
func has_power() -> bool:
	return RecipeDB.get_power_factor(_active_station_pos) < 1.0


func is_open_at(station_id: String) -> bool:
	return _open and _active_station == station_id


func get_active_station() -> String:
	return _active_station


# ---------------------------------------------------------------- Построение UI

func _build_ui() -> void:
	_center = CenterContainer.new()
	add_child(_center)
	_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_build_list_panel()
	_build_work_panel()
	UiTheme.apply_window(_center)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size = UiTheme.fit_rect(vp, Vector2(UiTheme.px(900), UiTheme.px(620)))
	if _work_panel != null:
		_work_panel.custom_minimum_size = UiTheme.fit_rect(vp, Vector2(UiTheme.px(840), UiTheme.px(380)))
	if _scroll != null:
		_scroll.custom_minimum_size = Vector2(UiTheme.px(840), UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(420)))


func _build_list_panel() -> void:
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(UiTheme.px(900), UiTheme.px(620))
	_center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 14)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	_title_label = Label.new()
	_title_label.text = "Крафт"
	_title_label.add_theme_font_size_override("font_size", UiTheme.fs(28))
	vbox.add_child(_title_label)

	_station_label = Label.new()
	_station_label.add_theme_font_size_override("font_size", UiTheme.fs(18))
	_station_label.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(_station_label)

	var hint: Label = Label.new()
	hint.text = "Esc / Tab — закрыть.  Нажми «Создать» — начнётся ковка: бей по заготовке в ритм (ПРОБЕЛ). Точные удары повышают качество."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", UiTheme.fs(16))
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	# Вкладки: «Обычные» и отдельные вкладки ремёсел (как в окне профессии WoW).
	# Обычные крафты и крафты профессий никогда не лежат в одном списке.
	_tab_bar = HBoxContainer.new()
	_tab_bar.add_theme_constant_override("separation", 6)
	vbox.add_child(_tab_bar)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_scroll.custom_minimum_size = Vector2(UiTheme.px(840), UiTheme.px(420))
	vbox.add_child(_scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	_scroll.add_child(_list)

	_feedback = Label.new()
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.add_theme_font_size_override("font_size", UiTheme.fs(18))
	_feedback.modulate = Color(0.50, 0.32, 0.06)
	vbox.add_child(_feedback)


func _build_work_panel() -> void:
	_work_panel = PanelContainer.new()
	_work_panel.custom_minimum_size = Vector2(UiTheme.px(840), UiTheme.px(380))
	_work_panel.visible = false
	_center.add_child(_work_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 16)
	_work_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	_work_title = Label.new()
	_work_title.add_theme_font_size_override("font_size", UiTheme.fs(26))
	vbox.add_child(_work_title)

	_work_step_label = Label.new()
	_work_step_label.add_theme_font_size_override("font_size", UiTheme.fs(20))
	vbox.add_child(_work_step_label)

	_track = Control.new()
	_track.custom_minimum_size = Vector2(UiTheme.px(720), UiTheme.px(48))
	_track.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_track.clip_contents = true
	vbox.add_child(_track)

	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.14, 0.15, 0.17)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_track.add_child(bg)

	_add_track_zone(0.30, 0.70, Color(0.85, 0.72, 0.25, 0.85))
	_add_track_zone(0.42, 0.58, Color(0.35, 0.82, 0.42, 0.95))

	_marker = ColorRect.new()
	_marker.color = Color("#3B2A1E")
	_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marker.anchor_left = 0.0
	_marker.anchor_right = 0.0
	_marker.anchor_top = 0.0
	_marker.anchor_bottom = 1.0
	_marker.offset_left = 0.0
	_marker.offset_right = UiTheme.px(10.0)
	_marker.offset_top = 0.0
	_marker.offset_bottom = 0.0
	_track.add_child(_marker)

	_work_result_label = Label.new()
	_work_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_work_result_label.add_theme_font_size_override("font_size", UiTheme.fs(22))
	vbox.add_child(_work_result_label)

	_work_hint = Label.new()
	_work_hint.text = "ПРОБЕЛ — ударить.  Зелёная зона — идеально, жёлтая — нормально, мимо — брак.  Esc / Tab — отмена, материалы не тратятся."
	_work_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_work_hint.add_theme_font_size_override("font_size", UiTheme.fs(16))
	_work_hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(_work_hint)

	var cancel_btn: Button = Button.new()
	cancel_btn.text = "Отмена"
	cancel_btn.custom_minimum_size = Vector2(UiTheme.px(160), UiTheme.px(40))
	cancel_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cancel_btn.pressed.connect(_cancel_work)
	vbox.add_child(cancel_btn)


func _add_track_zone(left_anchor: float, right_anchor: float, color: Color) -> void:
	var rect: ColorRect = ColorRect.new()
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.anchor_left = left_anchor
	rect.anchor_right = right_anchor
	rect.anchor_top = 0.0
	rect.anchor_bottom = 1.0
	rect.offset_left = 0.0
	rect.offset_right = 0.0
	rect.offset_top = 0.0
	rect.offset_bottom = 0.0
	_track.add_child(rect)


# ---------------------------------------------------------------- Ввод и процесс

func _process(delta: float) -> void:
	if not _working:
		return
	_marker_pos += _marker_dir * _marker_speed * delta
	if _marker_pos >= 1.0:
		_marker_pos = 1.0
		_marker_dir = -1.0
	elif _marker_pos <= 0.0:
		_marker_pos = 0.0
		_marker_dir = 1.0

	if _track != null and _marker != null and _track.size.x > 20.0:
		# Плавное движение маркера: у краёв он чуть замедляется (мягкий разворот, а не рывок).
		var edge_soft: float = clampf(minf(_marker_pos, 1.0 - _marker_pos) * 10.0, 0.55, 1.0)
		var usable: float = maxf(1.0, _track.size.x - _marker.size.x)
		var target_x: float = _marker_pos * usable
		_marker.position.x = lerpf(_marker.position.x, target_x, clampf(delta * 30.0 * edge_soft, 0.0, 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if _working:
		if event.is_action_pressed(WORK_ACTION):
			_do_hit()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory"):
			_cancel_work()
			get_viewport().set_input_as_handled()
			return
		return

	# Меню открывается только станциями (ПКМ по постройке).
	# Крафт «в руках» живёт на вкладке Tab.
	if _open and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory")):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _set_open(value: bool) -> void:
	if not value and _working:
		_cancel_work()
	_open = value
	visible = _open
	if _camera_rig == null or not is_instance_valid(_camera_rig):
		_camera_rig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	var rig: CameraRig = _camera_rig
	if rig != null:
		if _open:
			rig.hold_ui(self)
		else:
			rig.release_ui(self)
	if _open:
		_apply_viewport_fit()
		if _player == null or not is_instance_valid(_player):
			_find_player()
		_feedback.text = ""
		_panel.visible = true
		_work_panel.visible = false
		_update_header()
		_refresh()
	else:
		_working = false
		_active_station = "hand"
		_active_station_pos = null
		_station_node = null
		_active_group = ""
		_panel.visible = true
		_work_panel.visible = false


func _update_header() -> void:
	if _title_label != null:
		if _active_station == "hand":
			_title_label.text = "Крафт"
		else:
			_title_label.text = "Работа на станции"
	if _station_label != null:
		var power_text: String = "  ·  водяной привод: крафт легче" if has_power() else ""
		_station_label.text = "Станция: %s%s" % [RecipeDB.get_station_name(_active_station), power_text]


# ---------------------------------------------------------------- Список рецептов

func _request_refresh() -> void:
	if not _open or _refresh_queued or _working:
		return
	_refresh_queued = true
	call_deferred("_do_deferred_refresh")


func _do_deferred_refresh() -> void:
	_refresh_queued = false
	if _open and not _working:
		_refresh()


func _on_skill_level_changed(_skill_id, _level) -> void:
	_request_refresh()


func _on_profession_changed() -> void:
	_request_refresh()


func _refresh() -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	if _player == null:
		return
	_rebuild_tabs()
	# Вкладку забыли/профессия пропала — переключаемся на доступную, чтобы не остаться на закрытой.
	if not _is_group_available(_active_group):
		_active_group = _default_group(_active_station)
		_refresh_tabs()
	var recipes: Array = RecipeDB.get_at_station(_active_station, _active_group)
	if recipes.is_empty() and _active_group != "":
		# Профессию забыли — возвращаемся на первую вкладку.
		_active_group = _default_group(_active_station)
		_refresh_tabs()
		recipes = RecipeDB.get_at_station(_active_station, _active_group)
	# Подзаголовки по группам рецептов («Материалы», «Оружие», «Постройки»…).
	for group_entry in RecipeDB.get_grouped(recipes):
		_list.add_child(_build_group_header(String(group_entry.get("group", ""))))
		for r in (group_entry.get("recipes", []) as Array):
			_list.add_child(_build_recipe_row(r))
	UiTheme.refresh(_center)


## Подзаголовок группы рецептов в списке.
func _build_group_header(title: String) -> Control:
	var label: Label = Label.new()
	label.text = title
	label.custom_minimum_size = Vector2(0, UiTheme.px(30))
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.add_theme_font_size_override("font_size", UiTheme.fs(18))
	label.modulate = Color(0.45, 0.30, 0.12)
	return label


## Пересобрать вкладки станции: «Обычные» + по вкладке на ремесло.
func _rebuild_tabs() -> void:
	if _tab_bar == null:
		return
	for child in _tab_bar.get_children():
		_tab_bar.remove_child(child)
		child.queue_free()
	_group_buttons.clear()
	var learned: Array = ProfessionDB.get_learned_ids() if ProfessionDB != null else []
	var tabs: Array = RecipeDB.get_station_tabs(_active_station, learned)
	for tab in tabs:
		var group_id: String = String(tab.get("id", ""))
		var btn: Button = Button.new()
		btn.text = String(tab.get("title", "Обычные"))
		btn.custom_minimum_size = Vector2(0, UiTheme.px(36))
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", UiTheme.fs(15))
		btn.disabled = bool(tab.get("locked", false))
		btn.pressed.connect(_on_group_pressed.bind(group_id))
		_tab_bar.add_child(btn)
		_group_buttons.append({"id": group_id, "button": btn})
	_refresh_tabs()


func _refresh_tabs() -> void:
	var buttons: Array = []
	var active: Button = null
	for entry in _group_buttons:
		var btn: Button = entry.get("button") as Button
		if btn == null:
			continue
		buttons.append(btn)
		if String(entry.get("id", "")) == _active_group:
			active = btn
	if buttons.is_empty():
		return
	if active == null:
		active = buttons[0] as Button
	UiTheme.refresh_tabs(buttons, active)
	for entry in _group_buttons:
		var btn: Button = entry.get("button") as Button
		if btn != null and btn.disabled:
			btn.modulate = Color(0.62, 0.56, 0.50)


## Доступна ли вкладка: она есть в панели и не закрыта (профессия изучена).
func _is_group_available(group_id: String) -> bool:
	for entry in _group_buttons:
		if String(entry.get("id", "")) == group_id:
			var btn: Button = entry.get("button") as Button
			return btn != null and not btn.disabled
	if _group_buttons.is_empty():
		return group_id == ""
	return false


func _on_group_pressed(group_id: String) -> void:
	_active_group = group_id
	_feedback.text = ""
	_refresh()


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

	var reason: String = RecipeDB.get_block_reason(r["id"], _player.inventory, _player.skills, _active_station)
	var actions: VBoxContainer = VBoxContainer.new()
	actions.add_theme_constant_override("separation", 2)
	actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(actions)
	var button: Button = Button.new()
	button.text = "Создать"
	button.custom_minimum_size = Vector2(UiTheme.px(92), UiTheme.px(34))
	button.add_theme_font_size_override("font_size", UiTheme.fs(14))
	button.disabled = (reason != "")
	button.tooltip_text = reason
	button.pressed.connect(_on_start_pressed.bind(r["id"]))
	actions.add_child(button)
	if reason != "":
		var block_label: Label = Label.new()
		block_label.text = reason
		block_label.add_theme_font_size_override("font_size", UiTheme.fs(12))
		block_label.modulate = Color(0.62, 0.20, 0.14)
		block_label.custom_minimum_size = Vector2(UiTheme.px(92), 0)
		block_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		actions.add_child(block_label)

	return row


# ---------------------------------------------------------------- Мини-игра

func _on_start_pressed(recipe_id: StringName) -> void:
	_start_work(recipe_id, Input.is_key_pressed(KEY_SHIFT))


func _start_work(recipe_id: StringName, force_bulk: bool = false) -> void:
	if _player == null:
		return
	var reason: String = RecipeDB.get_block_reason(recipe_id, _player.inventory, _player.skills, _active_station)
	if reason != "":
		_feedback.text = reason
		_feedback.modulate = Color(0.62, 0.20, 0.14)
		return
	var bulk: bool = force_bulk or Input.is_key_pressed(KEY_SHIFT)
	var recipe: Dictionary = RecipeDB.get_recipe(recipe_id)
	var count: int = 1
	if bulk:
		count = 99
		var inputs: Dictionary = recipe.get("inputs", {})
		for item_id in inputs.keys():
			var need: int = maxi(1, int(inputs[item_id]))
			var have: int = _player.inventory.get_count(item_id) if _player.inventory != null else 0
			count = mini(count, int(floor(float(have) / float(need))))
		if count <= 0:
			_feedback.text = reason if reason != "" else "Не хватает материалов"
			_feedback.modulate = Color(0.62, 0.20, 0.14)
			return

	if RecipeDB.normalize_station(str(_active_station)) == "furnace" and is_instance_valid(_station_node) and _station_node.has_method("enqueue_smelt"):
		var smelt_name: String = str(recipe.get("name", str(recipe_id)))
		var smelt_reason: String = ""
		var smelt_done: int = 0
		for i in range(count):
			smelt_reason = _station_node.enqueue_smelt(recipe_id, _player.inventory, _player.skills)
			if smelt_reason != "":
				break
			smelt_done += 1
		if smelt_done > 0:
			Events.notice.emit("Поставлено в печь: %s%s" % [smelt_name, "" if smelt_done == 1 else " ×%d" % smelt_done])
			_feedback.text = "Поставлено в печь" if smelt_done == 1 else "Поставлено в печь: %d" % smelt_done
			_feedback.modulate = Color(0.16, 0.45, 0.18)
			_set_open(false)
		else:
			_feedback.text = smelt_reason
			_feedback.modulate = Color(0.62, 0.20, 0.14)
		return

	if RecipeDB.normalize_station(str(_active_station)) == "kitchen" and is_instance_valid(_station_node) and _station_node.has_method("enqueue_cook"):
		var cook_name: String = str(recipe.get("name", str(recipe_id)))
		var cook_reason: String = ""
		var cook_done: int = 0
		for i in range(count):
			cook_reason = _station_node.enqueue_cook(StringName(str(recipe_id)), _player.inventory, _player.skills)
			if cook_reason != "":
				break
			cook_done += 1
		if cook_done > 0:
			Events.notice.emit("Поставлено на костёр: %s%s" % [cook_name, "" if cook_done == 1 else " ×%d" % cook_done])
			_feedback.text = "Поставлено на костёр" if cook_done == 1 else "Поставлено на костёр: %d" % cook_done
			_feedback.modulate = Color(0.16, 0.45, 0.18)
			_set_open(false)
		else:
			_feedback.text = cook_reason
			_feedback.modulate = Color(0.62, 0.20, 0.14)
		return

	if bulk and count > 1:
		var bulk_skill_bonus: float = 0.0
		if _player.skills != null:
			bulk_skill_bonus = float(_player.skills.get_level(&"survival")) * 2.0
		var bulk_quality: int = clampi(int(round(20.0 + bulk_skill_bonus)), 0, 100)
		var bulk_done: int = 0
		for i in range(count):
			if not RecipeDB.craft_with_quality(recipe_id, _player.inventory, _player.skills, _active_station, bulk_quality):
				break
			bulk_done += 1
		if bulk_done > 0:
			var bulk_out: Dictionary = recipe.get("output", {})
			var bulk_item: StringName = bulk_out.get("item", &"")
			_feedback.text = "Создано: %s ×%d — качество %d%%" % [ItemDB.get_item_name(bulk_item), bulk_done, bulk_quality]
			_feedback.modulate = Color(0.16, 0.45, 0.18)
		else:
			_feedback.text = RecipeDB.get_block_reason(recipe_id, _player.inventory, _player.skills, _active_station)
			_feedback.modulate = Color(0.62, 0.20, 0.14)
		_request_refresh()
		return

	var r: Dictionary = recipe
	_active_recipe = recipe_id
	_steps_total = RecipeDB.get_work_steps(recipe_id)
	_step_index = 0
	_score = 0
	_marker_pos = 0.0
	_marker_dir = 1.0
	_marker_speed = 0.75 + 0.30 * RecipeDB.get_work_difficulty(recipe_id, _active_station_pos)
	_working = true

	_panel.visible = false
	_work_panel.visible = true

	_work_title.text = "Работа: %s" % String(r.get("name", ""))
	_work_step_label.text = "Удар %d из %d" % [1, _steps_total]
	_work_result_label.text = ""
	_work_result_label.modulate = Color(1, 1, 1)


func _do_hit() -> void:
	if not _working:
		return

	var distance: float = absf(_marker_pos - 0.5)
	var points: int = 0
	var note: String = "Мимо"
	var note_color: Color = Color(0.62, 0.20, 0.14)

	if distance <= PERFECT_WINDOW:
		points = 3
		note = "Идеально!"
		note_color = Color(0.70, 1.0, 0.72)
	elif distance <= GOOD_WINDOW:
		points = 2
		note = "Хорошо"
		note_color = Color(1.0, 0.93, 0.65)

	_score += points
	_step_index += 1
	_marker_pos = 0.0
	_marker_dir = 1.0
	_marker_speed *= 1.06

	if _step_index >= _steps_total:
		_work_result_label.text = note
		_work_result_label.modulate = note_color
		_finish_work()
		return

	_work_step_label.text = "Удар %d из %d" % [_step_index + 1, _steps_total]
	_work_result_label.text = note
	_work_result_label.modulate = note_color


func _finish_work() -> void:
	_working = false
	var recipe_id: StringName = _active_recipe
	_active_recipe = &""
	var recipe: Dictionary = RecipeDB.get_recipe(recipe_id)

	var max_score: float = float(_steps_total * 3)
	var raw_quality: float = 0.0
	if max_score > 0.0:
		raw_quality = float(_score) / max_score * 100.0

	var skill_bonus: float = 0.0
	if _player != null and _player.skills != null:
		skill_bonus = float(_player.skills.get_level(&"survival")) * 2.0

	# Плавность: если ни один удар не попал в зону, не казним сразу — даём «мастерство рук».
	# Опытный ремесленник всегда делает вещь не хуже 35% качества.
	var floor_quality: float = 20.0 + skill_bonus
	var quality: int = clampi(int(round(maxf(raw_quality + skill_bonus, floor_quality))), 0, 100)
	# Удерживаем плавный рост: одна вещь поднимает качество не больше чем на 100.
	quality = clampi(quality, 0, 100)

	_work_panel.visible = false
	_panel.visible = true

	var ok: bool = RecipeDB.craft_with_quality(recipe_id, _player.inventory, _player.skills, _active_station, quality)
	if not ok:
		_feedback.text = RecipeDB.get_block_reason(recipe_id, _player.inventory, _player.skills, _active_station)
		_feedback.modulate = Color(0.62, 0.20, 0.14)
		_request_refresh()
		return

	var out: Dictionary = recipe.get("output", {})
	var item_id: StringName = out.get("item", &"")
	if ItemDB.is_tool(item_id):
		var max_dur: int = ItemDB.get_max_durability(item_id)
		var durability: int = maxi(1, int(round(float(max_dur) * (0.6 + 0.4 * float(quality) / 100.0))))
		_feedback.text = "Создано: %s — качество %d%%, прочность %d/%d" % [
			ItemDB.get_item_name(item_id), quality, durability, max_dur
		]
	else:
		_feedback.text = "Создано: %s — качество %d%%" % [
			ItemDB.get_item_name(item_id), quality
		]
	_feedback.modulate = Color(0.16, 0.45, 0.18)
	_request_refresh()


func _cancel_work() -> void:
	if not _working:
		return
	_working = false
	_active_recipe = &""
	_work_panel.visible = false
	_panel.visible = true
	_feedback.text = "Работа отменена — материалы не потрачены."
	_feedback.modulate = Color(0.50, 0.32, 0.06)
	_request_refresh()
