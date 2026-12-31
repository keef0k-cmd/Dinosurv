class_name QuestPanel
extends CanvasLayer
## Журнал заданий на клавише J.
##
## Слева — список заданий: «Активные», «Доступные», «Выполненные».
## Справа — подробности выбранного задания: кто выдал, зачем, что сделать
## (с прогрессом «сделано / нужно») и что дадут в награду.
##
## Кнопка «Взять» доступна, если задание уже готово к выдаче; обычно задания
## берут и сдают в диалоге с жителем (ПКМ по нему).
## Esc / J / Tab — закрыть.

enum Filter { ACTIVE, AVAILABLE, DONE, LORE }

const FILTER_NAMES: Array[String] = ["Активные", "Доступные", "Выполненные", "Лор"]

var _root: Control = null
var _panel: PanelContainer = null
var _left_scroll: ScrollContainer = null
var _right_scroll: ScrollContainer = null
var _list_box: VBoxContainer = null
var _detail_title: Label = null
var _detail_giver: Label = null
var _detail_desc: Label = null
var _detail_objectives: VBoxContainer = null
var _objectives_title: Label = null
var _detail_rewards: Label = null
var _detail_status: Label = null
var _take_btn: Button = null
var _filter_bar: HBoxContainer = null
var _empty_label: Label = null

var _open: bool = false
var _filter: Filter = Filter.ACTIVE
var _selected: String = ""
var _player: Actor = null
var _chapters: RefCounted = null
var _lore_data: RefCounted = null


func _ready() -> void:
	layer = 18
	visible = false
	add_to_group("quest_panel")
	_build_ui()
	Events.quest_progress.connect(_on_quest_changed)
	Events.quest_accepted.connect(_on_quest_changed)
	Events.quest_completed.connect(_on_quest_changed)
	Events.inventory_changed.connect(_on_inventory_changed)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor


# ---------------------------------------------------------------- Публичное API

func is_open() -> bool:
	return _open


func open_panel() -> void:
	_set_open(true)


func close_panel() -> void:
	_set_open(false)


# ---------------------------------------------------------------- Построение UI

func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(UiTheme.px(1100), UiTheme.px(620))
	center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 14)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	var header: HBoxContainer = HBoxContainer.new()
	vbox.add_child(header)

	var title: Label = Label.new()
	title.text = "Журнал заданий"
	title.add_theme_font_size_override("font_size", UiTheme.fs(27))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_btn: Button = Button.new()
	close_btn.text = "Закрыть (J)"
	close_btn.custom_minimum_size = Vector2(UiTheme.px(150), UiTheme.px(38))
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(close_panel)
	header.add_child(close_btn)

	_filter_bar = HBoxContainer.new()
	_filter_bar.add_theme_constant_override("separation", 8)
	vbox.add_child(_filter_bar)
	for i in range(FILTER_NAMES.size()):
		_add_filter_button(FILTER_NAMES[i], i)

	var hint: Label = Label.new()
	hint.text = "Задания берут и сдают в диалоге с жителем (ПКМ по нему). Зелёный значок над жителем — есть что сдать, жёлтый — есть новое задание."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", UiTheme.fs(14))
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 18)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(columns)

	# --- Левая колонка: список ---
	_left_scroll = ScrollContainer.new()
	_left_scroll.custom_minimum_size = Vector2(UiTheme.px(360), UiTheme.px(430))
	_left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(_left_scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 6)
	_left_scroll.add_child(_list_box)

	# --- Правая колонка: подробности ---
	var right_scroll: ScrollContainer = ScrollContainer.new()
	right_scroll.custom_minimum_size = Vector2(UiTheme.px(360), UiTheme.px(430))
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_right_scroll = right_scroll
	columns.add_child(right_scroll)

	var right: VBoxContainer = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	right_scroll.add_child(right)

	_detail_title = Label.new()
	_detail_title.add_theme_font_size_override("font_size", UiTheme.fs(25))
	_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_detail_title)

	_detail_giver = Label.new()
	_detail_giver.add_theme_font_size_override("font_size", UiTheme.fs(15))
	_detail_giver.modulate = Color(0.50, 0.32, 0.06)
	right.add_child(_detail_giver)

	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.add_theme_font_size_override("font_size", UiTheme.fs(15))
	_detail_desc.modulate = Color(0.42, 0.34, 0.26)
	right.add_child(_detail_desc)

	var obj_title: Label = Label.new()
	obj_title.text = "Что сделать:"
	obj_title.add_theme_font_size_override("font_size", UiTheme.fs(17))
	right.add_child(obj_title)
	_objectives_title = obj_title

	_detail_objectives = VBoxContainer.new()
	_detail_objectives.add_theme_constant_override("separation", 2)
	right.add_child(_detail_objectives)

	_empty_label = Label.new()
	_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty_label.add_theme_font_size_override("font_size", UiTheme.fs(15))
	_empty_label.modulate = Color(0.42, 0.34, 0.26)
	right.add_child(_empty_label)

	_detail_rewards = Label.new()
	_detail_rewards.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_rewards.add_theme_font_size_override("font_size", UiTheme.fs(15))
	_detail_rewards.modulate = Color(0.16, 0.45, 0.18)
	right.add_child(_detail_rewards)

	_detail_status = Label.new()
	_detail_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_status.add_theme_font_size_override("font_size", UiTheme.fs(16))
	right.add_child(_detail_status)

	_take_btn = Button.new()
	_take_btn.text = "Взять задание"
	_take_btn.custom_minimum_size = Vector2(UiTheme.px(200), UiTheme.px(42))
	_take_btn.focus_mode = Control.FOCUS_NONE
	_take_btn.pressed.connect(_on_take_pressed)
	right.add_child(_take_btn)

	UiTheme.apply_window(_root)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size = UiTheme.fit_rect(vp, Vector2(UiTheme.px(1100), UiTheme.px(620)))
	if _left_scroll != null:
		_left_scroll.custom_minimum_size = Vector2(minf(UiTheme.px(360), vp.x * 0.30), UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(430)))
	if _right_scroll != null:
		_right_scroll.custom_minimum_size = Vector2(minf(UiTheme.px(360), vp.x * 0.30), UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(430)))


func _add_filter_button(text: String, index: int) -> void:
	var btn: Button = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(UiTheme.px(160), UiTheme.px(34))
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_set_filter.bind(index))
	_filter_bar.add_child(btn)


func _set_filter(index: int) -> void:
	_filter = index
	if _filter_bar != null:
		for i in range(_filter_bar.get_child_count()):
			var btn: Button = _filter_bar.get_child(i) as Button
			if btn == null:
				continue
			btn.modulate = Color(1, 1, 1) if i == index else Color(0.7, 0.7, 0.72)
	_rebuild()


# ---------------------------------------------------------------- Ввод

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quests"):
		if _open:
			_set_open(false)
		elif _can_open():
			_set_open(true)
		get_viewport().set_input_as_handled()
		return
	if _open and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory")
			or event.is_action_pressed("skills")):
		_set_open(false)
		get_viewport().set_input_as_handled()


## Не открываться поверх других окон.
func _can_open() -> bool:
	for group in ["inventory_panel", "storage_panel", "crafting_menu", "skills_panel", "dialog_panel", "trade_panel", "pause_menu", "help_panel", "map_panel"]:
		for node in get_tree().get_nodes_in_group(group):
			if node is CanvasLayer and (node as CanvasLayer).visible:
				return false
	return true


func _set_open(value: bool) -> void:
	if value and _open_other_panel():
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
		_apply_viewport_fit()
		if _player == null:
			_find_player()
		_repick_selection()
		_rebuild()


func _open_other_panel() -> bool:
	for group in ["inventory_panel", "storage_panel", "crafting_menu", "skills_panel", "dialog_panel", "trade_panel", "pause_menu", "help_panel", "map_panel"]:
		for node in get_tree().get_nodes_in_group(group):
			if node is CanvasLayer and (node as CanvasLayer).visible:
				return true
	return false


# ---------------------------------------------------------------- Список

func _quests_for_filter() -> Array[String]:
	var result: Array[String] = []
	if _filter == Filter.LORE:
		var lore: RefCounted = _get_lore_data()
		if lore == null:
			return result
		var cards: Array = lore.get_cards()
		for c in cards:
			result.append(String(c.get("id", "")))
		return result
	if QuestManager == null:
		return result
	match _filter:
		Filter.ACTIVE:
			return QuestManager.get_active_quests()
		Filter.AVAILABLE:
			for q in QuestManager.get_all_quests():
				var qid: String = String(q.get("id", ""))
				if QuestManager.can_accept(qid):
					result.append(qid)
			return result
		Filter.DONE:
			return QuestManager.get_completed_quests()
	return result


func _get_lore_data() -> RefCounted:
	if _lore_data == null:
		var lore_script: GDScript = load("res://data/lore/lore_data.gd")
		if lore_script == null:
			return null
		_lore_data = lore_script.new()
	return _lore_data


func _is_lore_found(card_id: String) -> bool:
	var guide: GDScript = load("res://modules/ui/guide_overlay.gd")
	if guide == null:
		return false
	return bool(guide.is_lore_found(card_id))


func _repick_selection() -> void:
	var ids: Array[String] = _quests_for_filter()
	if ids.is_empty():
		_selected = ""
		return
	if not ids.has(_selected):
		_selected = ids[0]


func _rebuild() -> void:
	if _list_box == null:
		return
	if QuestManager == null and _filter != Filter.LORE:
		return
	for child in _list_box.get_children():
		_list_box.remove_child(child)
		child.queue_free()

	var ids: Array[String] = _quests_for_filter()
	if ids.is_empty():
		var empty: Label = Label.new()
		match _filter:
			Filter.ACTIVE:
				empty.text = "Пока нет взятых заданий. Поговорите с жителями племени (ПКМ)."
			Filter.AVAILABLE:
				empty.text = "Новых заданий нет — растите навыки и общайтесь с жителями."
			Filter.DONE:
				empty.text = "Пока ничего не сдано."
			Filter.LORE:
				empty.text = "Записей пока нет."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size", UiTheme.fs(15))
		empty.modulate = Color(0.42, 0.34, 0.26)
		_list_box.add_child(empty)
		_selected = ""
	else:
		for qid in ids:
			_list_box.add_child(_build_list_row(qid))
		if _selected == "" or not ids.has(_selected):
			_selected = ids[0]

	_refresh_details()
	UiTheme.refresh(_root)


func _build_list_row(quest_id: String) -> Button:
	if _filter == Filter.LORE:
		var lore: RefCounted = _get_lore_data()
		var card: Dictionary = lore.get_card(quest_id) if lore != null else {}
		var lore_btn: Button = Button.new()
		lore_btn.focus_mode = Control.FOCUS_NONE
		lore_btn.custom_minimum_size = Vector2(UiTheme.px(340), UiTheme.px(48))
		lore_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lore_btn.add_theme_font_size_override("font_size", UiTheme.fs(15))
		if card.is_empty():
			lore_btn.text = "…"
		else:
			var lore_mark: String = ("✓ " if _is_lore_found(quest_id) else "• ")
			lore_btn.text = lore_mark + String(card.get("title", ""))
		lore_btn.modulate = Color(1, 1, 1) if quest_id == _selected else Color(0.78, 0.78, 0.8)
		lore_btn.pressed.connect(_select_quest.bind(quest_id))
		return lore_btn
	var q: Dictionary = QuestManager.get_quest(quest_id)
	var btn: Button = Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(UiTheme.px(340), UiTheme.px(48))
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.add_theme_font_size_override("font_size", UiTheme.fs(15))

	var mark: String = ""
	var suffix: String = ""
	if QuestManager.is_completed(quest_id):
		mark = "✓ "
	elif QuestManager.is_active(quest_id):
		if QuestManager.is_quest_ready(quest_id):
			mark = "◎ "
			suffix = "  — можно сдать"
		else:
			mark = "• "
	else:
		mark = "! "
		suffix = "  — доступно"
	btn.text = "%s%s%s" % [mark, String(q.get("name", quest_id)), suffix]
	btn.modulate = Color(1, 1, 1) if quest_id == _selected else Color(0.78, 0.78, 0.8)
	btn.pressed.connect(_select_quest.bind(quest_id))
	return btn


func _select_quest(quest_id: String) -> void:
	_selected = quest_id
	_rebuild()


# ---------------------------------------------------------------- Подробности

func _get_chapters() -> RefCounted:
	if _chapters == null:
		var ch_script: GDScript = load("res://data/lore/chapters_data.gd")
		if ch_script == null:
			return null
		_chapters = ch_script.new()
	return _chapters


func _refresh_details() -> void:
	if QuestManager == null and _filter != Filter.LORE:
		return
	if _detail_objectives != null:
		for child in _detail_objectives.get_children():
			_detail_objectives.remove_child(child)
			child.queue_free()

	if _selected == "":
		_detail_title.text = ""
		_detail_giver.text = ""
		_detail_desc.text = ""
		_detail_rewards.text = ""
		_detail_status.text = ""
		_take_btn.visible = false
		if _empty_label != null:
			_empty_label.visible = false
		return

	if _filter == Filter.LORE:
		var lore: RefCounted = _get_lore_data()
		var card: Dictionary = lore.get_card(_selected) if lore != null else {}
		_detail_title.text = String(card.get("title", ""))
		_detail_giver.text = "Найдено" if _is_lore_found(_selected) else "Ещё не найдено"
		_detail_desc.text = String(card.get("body", ""))
		if _objectives_title != null:
			_objectives_title.visible = false
		if _detail_objectives != null:
			_detail_objectives.visible = false
		if _empty_label != null:
			_empty_label.visible = false
		_detail_rewards.visible = false
		_detail_status.visible = false
		_take_btn.visible = false
		return

	if _objectives_title != null:
		_objectives_title.visible = true
	if _detail_objectives != null:
		_detail_objectives.visible = true
	_detail_rewards.visible = true
	_detail_status.visible = true

	var q: Dictionary = QuestManager.get_quest(_selected)
	_detail_title.text = String(q.get("name", _selected))
	var giver: String = QuestManager.get_giver_text(_selected)
	var era_id: String = String(q.get("era", "stone_age"))
	var era_name: String = EpochManager.get_epoch_name_by_id(era_id) if EpochManager != null else era_id
	_detail_giver.text = "Выдаёт: %s  ·  Эпоха: %s" % [giver, era_name]
	var ch_data: RefCounted = _get_chapters()
	var chapter: Dictionary = ch_data.get_chapter_for_quest(_selected) if ch_data != null else {}
	if not chapter.is_empty():
		_detail_giver.text += "  ·  Глава %d: %s" % [int(chapter.get("number", 0)), String(chapter.get("title", ""))]
	_detail_desc.text = String(q.get("desc", ""))
	if _empty_label != null:
		_empty_label.visible = false

	var objectives: Array = QuestManager.get_objective_lines(_selected)
	for line in objectives:
		var row: Label = Label.new()
		var current: int = int(line.get("current", 0))
		var need: int = int(line.get("need", 1))
		var done: bool = bool(line.get("done", false))
		var prefix: String = "✓ " if done else "• "
		row.text = "%s%s   (%d/%d)" % [prefix, String(line.get("text", "")), current, need]
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_theme_font_size_override("font_size", UiTheme.fs(16))
		row.modulate = Color(0.16, 0.45, 0.18) if done else Color(0.95, 0.95, 0.92)
		_detail_objectives.add_child(row)

	_detail_rewards.text = "Награда: " + QuestManager.get_rewards_text(_selected)

	var status: String = ""
	var color: Color = Color(0.9, 0.9, 0.9)
	if QuestManager.is_completed(_selected):
		status = "Задание выполнено."
		color = Color(0.16, 0.45, 0.18)
	elif QuestManager.is_active(_selected):
		if QuestManager.is_quest_ready(_selected):
			status = "Всё сделано! Сдайте задание: поговорите с %s." % giver
			color = Color(0.16, 0.45, 0.18)
		else:
			status = "В процессе. Сдать задание можно у %s." % giver
			color = Color(0.95, 0.92, 0.75)
	else:
		var reason: String = QuestManager.get_lock_reason(_selected)
		if reason == "":
			status = "Задание готово к выдаче — возьмите его в диалоге с %s." % giver
			color = Color(0.95, 0.92, 0.75)
		else:
			status = "Закрыто: %s" % reason
			color = Color(1.0, 0.78, 0.68)
	_detail_status.text = status
	_detail_status.modulate = color

	_take_btn.visible = QuestManager.can_accept(_selected)
	_take_btn.disabled = not QuestManager.can_accept(_selected)


# ---------------------------------------------------------------- Кнопка «Взять»

func _on_take_pressed() -> void:
	if _selected == "" or QuestManager == null:
		return
	if not QuestManager.accept_quest(_selected):
		return
	Events.notice.emit("Задание взято: %s" % String(QuestManager.get_quest(_selected).get("name", "")))
	_set_filter(int(Filter.ACTIVE))


# ---------------------------------------------------------------- События

func _on_quest_changed(_quest_id: String) -> void:
	if _open:
		_repick_selection()
		_rebuild()


func _on_inventory_changed() -> void:
	if _open and _filter == Filter.ACTIVE:
		_rebuild()
