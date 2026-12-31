class_name DialogPanel
extends CanvasLayer
## Окно диалога с жителем (открывается по ПКМ по НПС).
##
## Показывает имя, фракцию, занятие, отношение (-100…+100) и описание.
## Кнопки:
##   «Поговорить» — короткая реплика жителя, отношение немного растёт;
##   «Подарить еду» — отдать 1 еду из инвентаря: отношение растёт сильнее;
##   «Торговать» — только у торговца: открывает окно торговли (если оно есть в игре);
##   «До свидания» — закрыть.
## Esc / Tab — закрыть. Пока окно открыто, курсор виден, игрок и камера стоят.

const LAYER: int = 19
## Сколько отношения даёт подаренная еда.
const GIFT_ATTITUDE: int = 8
## Квест финального выбора концовки.
const ENDING_QUEST_ID: String = "q33_final_choice"
## Обучать ремёслам у мастеров больше не нужно: все 8 ремёсел изучены с начала игры.
## Блок «Профессии» (Обучиться/Забыть) выключен, «Передать знание» жителям остался.
const TRAINING_ENABLED: bool = false
## Сколько нужно палочек и древесины, чтобы научить жителя добывать огонь.
const FIRE_STICKS: int = 4
const FIRE_WOOD: int = 2

var _root: Control = null
var _panel: PanelContainer = null
var _scroll: ScrollContainer = null
var _name_label: Label = null
var _info_label: Label = null
var _bio_label: Label = null
var _teach_title: Label = null
var _teach_box: VBoxContainer = null
var _teach_hint: Label = null
var _attitude_bar: ProgressBar = null
var _attitude_label: Label = null
var _desc_label: Label = null
var _speech_label: Label = null
var _talk_btn: Button = null
var _gift_btn: Button = null
var _trade_btn: Button = null
var _village_btn: Button = null
var _quest_title: Label = null
var _quest_box: VBoxContainer = null
var _train_title: Label = null
var _train_box: VBoxContainer = null
var _train_hint: Label = null
var _special_title: Label = null
var _special_box: VBoxContainer = null
var _special_hint: Label = null

var _open: bool = false
var _npc: Npc = null
var _player: Actor = null
var _fit_w: float = 0.0
var _endings: RefCounted = null


func _ready() -> void:
	layer = LAYER
	visible = false
	add_to_group("dialog_panel")
	_build_ui()
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor


# ---------------------------------------------------------------- Публичное API

func open_for(npc: Npc) -> void:
	if npc == null or not is_instance_valid(npc):
		return
	_npc = npc
	_set_open(true)
	_refresh(true)


func is_open_for(npc: Node) -> bool:
	return _open and _npc == npc


func close_for(npc: Node) -> void:
	if _npc == npc:
		_set_open(false)


func is_open() -> bool:
	return _open


# ---------------------------------------------------------------- Построение UI

func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.4)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(UiTheme.px(760.0), 0)
	center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 16)
	_panel.add_child(margin)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.custom_minimum_size = Vector2(0, UiTheme.px(420.0))
	margin.add_child(_scroll)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(vbox)

	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", UiTheme.fs(28))
	vbox.add_child(_name_label)

	_info_label = Label.new()
	_info_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	_info_label.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(_info_label)

	_bio_label = Label.new()
	_bio_label.add_theme_font_size_override("font_size", UiTheme.fs(15))
	_bio_label.modulate = Color(0.42, 0.34, 0.26)
	_bio_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_bio_label)

	var att_row: HBoxContainer = HBoxContainer.new()
	att_row.add_theme_constant_override("separation", 10)
	vbox.add_child(att_row)

	var att_title: Label = Label.new()
	att_title.text = "Отношение:"
	att_title.add_theme_font_size_override("font_size", UiTheme.fs(16))
	att_row.add_child(att_title)

	_attitude_bar = ProgressBar.new()
	_attitude_bar.custom_minimum_size = Vector2(UiTheme.px(300.0), UiTheme.px(18.0))
	_attitude_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_attitude_bar.min_value = -100.0
	_attitude_bar.max_value = 100.0
	_attitude_bar.step = 1.0
	_attitude_bar.show_percentage = false
	var bg: StyleBoxFlat = StyleBoxFlat.new()
	bg.bg_color = Color(0.1, 0.1, 0.12, 0.9)
	bg.set_corner_radius_all(4)
	_attitude_bar.add_theme_stylebox_override("background", bg)
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = Color(0.45, 0.8, 0.5)
	fill.set_corner_radius_all(4)
	_attitude_bar.add_theme_stylebox_override("fill", fill)
	att_row.add_child(_attitude_bar)

	_attitude_label = Label.new()
	_attitude_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	att_row.add_child(_attitude_label)

	_desc_label = Label.new()
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.add_theme_font_size_override("font_size", UiTheme.fs(15))
	_desc_label.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(_desc_label)

	_speech_label = Label.new()
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_label.custom_minimum_size = Vector2(0, UiTheme.px(66.0))
	_speech_label.add_theme_font_size_override("font_size", UiTheme.fs(19))
	_speech_label.modulate = Color(0.30, 0.20, 0.12)
	vbox.add_child(_speech_label)

	# Задания от этого жителя: взять новое или сдать выполненное.
	_quest_title = Label.new()
	_quest_title.text = "Задания"
	_quest_title.add_theme_font_size_override("font_size", UiTheme.fs(17))
	_quest_title.modulate = Color(0.50, 0.32, 0.06)
	_quest_title.visible = false
	vbox.add_child(_quest_title)

	_quest_box = VBoxContainer.new()
	_quest_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_quest_box)

	# Обучение ремёслам: этот житель — мастер своей профессии.
	# Все ремёсла изучены с начала игры (TRAINING_ENABLED = false) — блок не показываем.
	if TRAINING_ENABLED:
		_train_title = Label.new()
		_train_title.text = "Профессии"
		_train_title.add_theme_font_size_override("font_size", UiTheme.fs(17))
		_train_title.modulate = Color(0.50, 0.32, 0.06)
		_train_title.visible = false
		vbox.add_child(_train_title)

		_train_box = VBoxContainer.new()
		_train_box.add_theme_constant_override("separation", 6)
		vbox.add_child(_train_box)

		_train_hint = Label.new()
		_train_hint.text = ""
		_train_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_train_hint.add_theme_font_size_override("font_size", UiTheme.fs(14))
		_train_hint.modulate = Color(0.42, 0.34, 0.26)
		vbox.add_child(_train_hint)

	# Передача знаний: игрок учит жителя своей профессии.
	# Сами жители профессиям не учатся — только от игрока.
	_teach_title = Label.new()
	_teach_title.text = "Передать знание"
	_teach_title.add_theme_font_size_override("font_size", UiTheme.fs(17))
	_teach_title.modulate = Color(0.50, 0.32, 0.06)
	_teach_title.visible = false
	vbox.add_child(_teach_title)

	_teach_box = VBoxContainer.new()
	_teach_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_teach_box)

	_teach_hint = Label.new()
	_teach_hint.text = ""
	_teach_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_teach_hint.add_theme_font_size_override("font_size", UiTheme.fs(14))
	_teach_hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(_teach_hint)

	# Особые действия: научить Ура огню (первый огонь колонии), решить судьбу путника.
	_special_title = Label.new()
	_special_title.text = "Огонь и путники"
	_special_title.add_theme_font_size_override("font_size", UiTheme.fs(17))
	_special_title.modulate = Color(0.50, 0.32, 0.06)
	_special_title.visible = false
	vbox.add_child(_special_title)

	_special_box = VBoxContainer.new()
	_special_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_special_box)

	_special_hint = Label.new()
	_special_hint.text = ""
	_special_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_special_hint.add_theme_font_size_override("font_size", UiTheme.fs(14))
	_special_hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(_special_hint)

	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	vbox.add_child(buttons)

	_talk_btn = _make_button("Поговорить", _on_talk_pressed)
	buttons.add_child(_talk_btn)
	_gift_btn = _make_button("Подарить еду", _on_gift_pressed)
	buttons.add_child(_gift_btn)
	_trade_btn = _make_button("Торговать", _on_trade_pressed)
	buttons.add_child(_trade_btn)
	_village_btn = _make_button("Спросить о деревне", _on_village_pressed)
	buttons.add_child(_village_btn)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(spacer)

	var bye_btn: Button = _make_button("До свидания", _on_bye_pressed)
	buttons.add_child(bye_btn)

	var hint: Label = Label.new()
	hint.text = "Esc / Tab — закрыть.  «Подарить еду» — отдать 1 еду из инвентаря, житель подобреет."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", UiTheme.fs(14))
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	UiTheme.apply_window(_root)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _panel == null or _scroll == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_fit_w = maxf(UiTheme.fit_rect(vp, Vector2(UiTheme.px(760.0), 0.0)).x, UiTheme.px(240.0))
	_panel.custom_minimum_size.x = _fit_w
	_scroll.custom_minimum_size.y = UiTheme.fit_height(vp)
	_fit_children(_scroll)


func _fitted_width(base: float) -> float:
	var base_w: float = UiTheme.px(base)
	if _fit_w <= 0.0:
		return base_w
	return minf(base_w, _fit_w - 2.0 * UiTheme.px(24.0))


func _set_btn_size(btn: Button, base_w: float, base_h: float) -> void:
	btn.set_meta("fit_w", base_w)
	btn.custom_minimum_size = Vector2(_fitted_width(base_w), UiTheme.px(base_h))


func _fit_children(node: Node) -> void:
	for child in node.get_children():
		if child is Button and child.has_meta("fit_w"):
			(child as Button).custom_minimum_size.x = _fitted_width(float(child.get_meta("fit_w")))
		_fit_children(child)


func _make_button(text: String, handler: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	_set_btn_size(btn, 150.0, 40.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(handler)
	return btn


# ---------------------------------------------------------------- Ввод

func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory"):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _set_open(value: bool) -> void:
	if _open == value:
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
	else:
		var npc: Npc = _npc
		_npc = null
		if npc != null and is_instance_valid(npc) and npc.has_method("on_dialog_closed"):
			npc.call("on_dialog_closed")


# ---------------------------------------------------------------- Кнопки

func _on_talk_pressed() -> void:
	if _npc == null or not is_instance_valid(_npc):
		return
	_speech_label.text = "«%s»" % _npc.get_small_talk()
	_refresh(false)


func _on_gift_pressed() -> void:
	if _npc == null or not is_instance_valid(_npc) or _player == null or _player.inventory == null:
		return
	var food_id: StringName = _find_food_in_inventory()
	if food_id == &"":
		_speech_label.text = "У вас нет еды, чтобы угостить."
		return
	if not _player.inventory.remove_item(food_id, 1):
		_speech_label.text = "У вас нет еды, чтобы угостить."
		return
	_npc.improve_attitude(GIFT_ATTITUDE)
	var stats: Dictionary = ItemDB.get_food_stats(food_id)
	if _npc.needs != null:
		_npc.needs.eat(float(stats.get("hunger", 0.0)), float(stats.get("thirst", 0.0)), float(stats.get("health", 0.0)))
	_speech_label.text = "«%s» (%s +%d к отношению)" % [
		_npc.get_greeting(), ItemDB.get_item_name(food_id), GIFT_ATTITUDE
	]
	_refresh(false)


func _on_trade_pressed() -> void:
	if _npc == null or not is_instance_valid(_npc) or not _npc.is_trader():
		return
	var trade_panel: Node = get_tree().get_first_node_in_group("trade_panel")
	if trade_panel != null and trade_panel.has_method("open_for"):
		var npc: Npc = _npc
		var player: Actor = _player
		_set_open(false)
		trade_panel.call("open_for", npc, player)
	else:
		_speech_label.text = "«%s»" % _npc.get_trade_line()
		Events.action_failed.emit("Торговля скоро появится")


func _on_village_pressed() -> void:
	if _npc == null or not is_instance_valid(_npc):
		return
	_speech_label.text = _village_line()
	_refresh(false)


func _village_line() -> String:
	var vid: String = String(_npc.village_id)
	if vid == "":
		vid = String(_npc.home_id)
	var village: Node3D = null
	if vid != "" and ForeignVillages != null:
		village = ForeignVillages.get_village(vid)
	if village == null and _npc.has_method("_find_village"):
		var found: Variant = _npc.call("_find_village")
		if found is Node3D and is_instance_valid(found):
			village = found as Node3D
	if village == null and (vid == "" or VillagesDB == null or not VillagesDB.has_village(vid)):
		return "Он не из здешней деревни."
	var village_name: String = ""
	if village != null:
		if village.has_method("get_village_name"):
			village_name = String(village.call("get_village_name"))
		else:
			var raw_name: Variant = village.get("village_name")
			if raw_name != null:
				village_name = String(raw_name)
		if vid == "" and village.has_method("get_village_id"):
			vid = String(village.call("get_village_id"))
	elif VillagesDB != null:
		village_name = VillagesDB.get_village_name(vid)
	var residents: Array = []
	if village != null and village.has_method("get_residents"):
		var raw_residents: Variant = village.call("get_residents")
		if raw_residents is Array:
			residents = raw_residents as Array
	var population: int = _village_population(village, vid, residents)
	var guards: int = _village_guards(village, vid, residents)
	var rep: int = Economy.get_reputation(vid) if vid != "" and Economy != null else 0
	return "Деревня: %s\nЖителей: %d  ·  Стража: %d  ·  Репутация: %d" % [village_name, population, guards, rep]


func _is_guard_node(node: Variant) -> bool:
	if node == null:
		return false
	return String(node.get("role")) == "guard" or String(node.get("job")) == "guard"


func _village_population(village: Node3D, vid: String, residents: Array = []) -> int:
	if village != null:
		if village.has_method("get_residents"):
			var alive: int = 0
			for node in residents:
				if is_instance_valid(node):
					alive += 1
			return alive
		if village.has_method("_count_tribe_residents"):
			return int(village.call("_count_tribe_residents"))
	if vid == "" or VillagesDB == null:
		return 0
	var data: Dictionary = VillagesDB.get_village(vid)
	var plan: Variant = data.get("residents", [])
	return (plan as Array).size() if plan is Array else 0


func _village_guards(village: Node3D, vid: String, residents: Array = []) -> int:
	if village != null and village.has_method("get_residents"):
		var guards: int = 0
		for node in residents:
			if is_instance_valid(node) and _is_guard_node(node):
				guards += 1
		if guards > 0 or not residents.is_empty():
			return guards
	if vid != "" and get_tree() != null:
		var in_group: int = 0
		for node in get_tree().get_nodes_in_group("fv_" + vid):
			if is_instance_valid(node) and _is_guard_node(node):
				in_group += 1
		if in_group > 0:
			return in_group
	if vid == "" or VillagesDB == null:
		return 0
	var data: Dictionary = VillagesDB.get_village(vid)
	var plan: Variant = data.get("residents", [])
	if not (plan is Array):
		return 0
	var count: int = 0
	for entry in (plan as Array):
		if entry is Dictionary:
			var job: String = String((entry as Dictionary).get("job", ""))
			var role_id: String = String((entry as Dictionary).get("role", ""))
			if job == "guard" or role_id == "guard":
				count += 1
	return count


func _on_bye_pressed() -> void:
	_set_open(false)


func _find_food_in_inventory() -> StringName:
	if _player == null or _player.inventory == null:
		return &""
	for slot in _player.inventory.get_slots():
		var id: StringName = slot["id"]
		if ItemDB.is_food(id):
			return id
	return &""


# ---------------------------------------------------------------- Обновление

func _refresh(first: bool) -> void:
	if _npc == null or not is_instance_valid(_npc):
		return
	_name_label.text = _npc.get_display_name()
	_info_label.text = "Фракция: %s  ·  Занятие: %s  ·  Сейчас: %s" % [
		_npc.get_faction_name(), _npc.get_job_name(), _npc.get_state_name()
	]
	_attitude_bar.value = float(_npc.attitude)
	_attitude_label.text = "%s  (%s)" % [_npc.get_attitude_text(), _npc.get_attitude_title()]
	var fill: StyleBoxFlat = _attitude_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill != null:
		if _npc.attitude < 0:
			fill.bg_color = Color(0.85, 0.35, 0.3)
		elif _npc.attitude >= Npc.ATTITUDE_FRIEND:
			fill.bg_color = Color(0.45, 0.8, 0.5)
		else:
			fill.bg_color = Color(0.85, 0.72, 0.35)
	_desc_label.text = _npc.get_description()
	_bio_label.text = "%s\nЗнает: %s" % [_npc.get_bio_text(), _npc.get_professions_text()]
	_trade_btn.visible = _npc.is_trader()
	_gift_btn.disabled = _find_food_in_inventory() == &""
	if first:
		var opening: String = _npc.get_greeting()
		if _npc.has_method("get_dialog_line"):
			opening = String(_npc.call("get_dialog_line"))
		_speech_label.text = "«%s»" % opening
		var quest_hint: String = _quest_greeting_hint()
		if quest_hint != "":
			_speech_label.text = quest_hint
	_refresh_quests()
	_refresh_training()
	_refresh_teaching()
	_refresh_special()
	UiTheme.refresh(_root)


# ---------------------------------------------------------------- Передача знаний жителю

## Кнопки «Научить: …» для профессий, которые знает игрок, а житель ещё нет.
## Навык передаётся равным уровню игрока (но не ниже 1) — дальше растёт от работы.
func _refresh_teaching() -> void:
	if _teach_box == null:
		return
	for child in _teach_box.get_children():
		_teach_box.remove_child(child)
		child.queue_free()
	var has_any: bool = false
	if ProfessionDB != null and _npc != null and is_instance_valid(_npc) and _npc.faction == "tribe":
		if _player == null or not is_instance_valid(_player):
			_find_player()
		var learned: Array[String] = ProfessionDB.get_learned_ids()
		var own_names: Array[String] = []
		for id in learned:
			own_names.append("%s %d" % [ProfessionDB.get_profession_name(id), ProfessionDB.get_skill(id)])
		if own_names.is_empty():
			_teach_hint.text = "Вы пока не знаете ни одной основной профессии — учиться у мастеров, потом передавайте знания жителям."
		else:
			_teach_hint.text = "Ваши профессии: %s. Житель перенимает профессию с вашим навыком и растёт, работая за станком (смекалка %d — быстрее)." % [", ".join(own_names), _npc.wit]
		for id in learned:
			var id_str: String = String(id)
			if _npc.knows_profession(id_str):
				has_any = true
				var lbl: Label = Label.new()
				lbl.text = "✓ %s — %d / %d" % [ProfessionDB.get_profession_name(id_str), _npc.get_profession_skill(id_str), ProfessionDB.MAX_SKILL]
				lbl.add_theme_font_size_override("font_size", UiTheme.fs(16))
				lbl.modulate = Color(0.16, 0.45, 0.18)
				_teach_box.add_child(lbl)
			else:
				has_any = true
				var btn: Button = _make_button("Научить: %s (%d)" % [ProfessionDB.get_profession_name(id_str), ProfessionDB.get_skill(id_str)], _on_teach_pressed.bind(id_str))
				_set_btn_size(btn, 360.0, 40.0)
				btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				btn.tooltip_text = ProfessionDB.get_desc(id_str)
				_teach_box.add_child(btn)
	_teach_title.visible = has_any
	_teach_box.visible = has_any
	_teach_hint.visible = has_any


func _on_teach_pressed(profession_id: String) -> void:
	if _npc == null or not is_instance_valid(_npc) or ProfessionDB == null:
		return
	var skill: int = ProfessionDB.get_skill(profession_id)
	if _npc.teach_profession(profession_id, skill, true):
		_npc.improve_attitude(5)
		_speech_label.text = "«%s»\nВы передали знание: %s (навык %d). Теперь житель сможет работать по этой профессии." % [
			_npc.get_greeting(), ProfessionDB.get_profession_name(profession_id), skill
		]
	_refresh(false)


# ---------------------------------------------------------------- Огонь и путники

## Особые дела: научить друга добывать огонь (первый огонь колонии) или решить судьбу путника.
func _refresh_special() -> void:
	if _special_box == null:
		return
	for child in _special_box.get_children():
		_special_box.remove_child(child)
		child.queue_free()
	var has_any: bool = false
	var hint: String = ""
	if _npc == null or not is_instance_valid(_npc):
		_special_title.visible = false
		_special_box.visible = false
		_special_hint.visible = false
		return
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _is_fire_teacher_target():
		has_any = true
		var sticks: int = _inv_count(&"sticks")
		var wood: int = _inv_count(&"wood")
		var btn: Button = _make_button("Научить добывать огонь (%d палочек + %d древесины)" % [FIRE_STICKS, FIRE_WOOD], _on_teach_fire_pressed)
		_set_btn_size(btn, 460.0, 40.0)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		btn.disabled = sticks < FIRE_STICKS or wood < FIRE_WOOD
		btn.tooltip_text = "Житель сам сложит костёр и зажжёт его — колония будет основана."
		_special_box.add_child(btn)
		if sticks < FIRE_STICKS or wood < FIRE_WOOD:
			hint = "Нужны палочки (%d из %d) и древесина (%d из %d)." % [sticks, FIRE_STICKS, wood, FIRE_WOOD]
		else:
			hint = "Он сложит костёр сам — и у огня соберётся племя."
	elif _npc.is_in_group("wanderer"):
		has_any = true
		var hint_lbl: Label = Label.new()
		hint_lbl.text = "Путник забрёл на свет. Он боится огня, но голод сильнее."
		hint_lbl.add_theme_font_size_override("font_size", UiTheme.fs(15))
		hint_lbl.modulate = Color(0.30, 0.20, 0.12)
		_special_box.add_child(hint_lbl)
		var accept_btn: Button = _make_button("Принять в племя", _on_wanderer_accept_pressed)
		_set_btn_size(accept_btn, 240.0, 40.0)
		accept_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		accept_btn.tooltip_text = "Путник станет жителем деревни и будет собирать ресурсы."
		_special_box.add_child(accept_btn)
		var release_btn: Button = _make_button("Отпустить", _on_wanderer_release_pressed)
		_set_btn_size(release_btn, 240.0, 40.0)
		release_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		release_btn.tooltip_text = "Путник уйдёт в лес и больше не вернётся."
		_special_box.add_child(release_btn)
	_special_title.visible = has_any
	_special_box.visible = has_any
	_special_hint.visible = has_any and hint != ""
	_special_hint.text = hint


## Учит ли этот житель огонь: друг колонии до первого огня, ещё не умеет.
func _is_fire_teacher_target() -> bool:
	if ColonyManager == null or _npc == null or not is_instance_valid(_npc):
		return false
	if _npc.knows_fire() or _npc.is_making_campfire():
		return false
	if ColonyManager.get_stage() != ColonyManager.Stage.FRIEND:
		return false
	return ColonyManager.get_friend() == _npc


func _inv_count(item_id: StringName) -> int:
	if _player == null or not is_instance_valid(_player) or _player.inventory == null:
		return 0
	return _player.inventory.get_count(item_id)


func _on_teach_fire_pressed() -> void:
	if _npc == null or not is_instance_valid(_npc) or _player == null or _player.inventory == null:
		return
	var npc: Npc = _npc
	if npc.knows_fire() or npc.is_making_campfire():
		_refresh(false)
		return
	if _player.inventory.get_count(&"sticks") < FIRE_STICKS or _player.inventory.get_count(&"wood") < FIRE_WOOD:
		_speech_label.text = "Нужны палочки (%d) и древесина (%d)." % [FIRE_STICKS, FIRE_WOOD]
		_refresh(false)
		return
	if not npc.order_make_campfire():
		return
	_player.inventory.remove_item(&"sticks", FIRE_STICKS)
	_player.inventory.remove_item(&"wood", FIRE_WOOD)
	Events.fire_taught.emit(npc)
	Events.notice.emit("Вы научили %s добывать огонь — он складывает костёр." % npc.get_display_name())
	_set_open(false)


func _on_wanderer_accept_pressed() -> void:
	if _npc == null or not is_instance_valid(_npc):
		return
	var npc: Npc = _npc
	var npc_name: String = npc.get_display_name()
	_set_open(false)
	npc.join_tribe()
	Events.notice.emit("%s остался в племени! Теперь он живёт в деревне." % npc_name)


func _on_wanderer_release_pressed() -> void:
	if _npc == null or not is_instance_valid(_npc):
		return
	var npc: Npc = _npc
	var npc_name: String = npc.get_display_name()
	_set_open(false)
	npc.queue_free()
	Events.notice.emit("%s ушёл в лес." % npc_name)


# ---------------------------------------------------------------- Обучение у мастера

func _get_trainer_npc_id() -> String:
	if _npc == null or not is_instance_valid(_npc):
		return ""
	return String(_npc.npc_id)


## Кнопки «Обучиться: …» для профессий, которым учит этот житель (по npc_id).
## Основные профессии (изготавливающие) — через обучение; добывающие доступны всегда.
## Можно знать не больше ProfessionDB.MAX_ACTIVE (2) основных ремёсел.
func _refresh_training() -> void:
	if _train_box == null:
		return
	if not TRAINING_ENABLED:
		_train_title.visible = false
		_train_hint.visible = false
		return
	for child in _train_box.get_children():
		_train_box.remove_child(child)
		child.queue_free()
	var has_any: bool = false
	var hint_parts: Array[String] = []
	if ProfessionDB != null and _npc != null and is_instance_valid(_npc):
		var npc_id: String = String(_npc.npc_id)
		var disp: String = String(_npc.display_name)
		for prof_id in ProfessionDB.professions_for_trainer(npc_id, disp):
			has_any = true
			var id_str: String = String(prof_id)
			if ProfessionDB.is_learned(id_str):
				var lvl: int = ProfessionDB.get_skill(id_str)
				var rank_name: String = ProfessionDB.get_rank_name(id_str)
				var row: HBoxContainer = HBoxContainer.new()
				var lbl: Label = Label.new()
				lbl.text = "✓ %s — %d / %d (%s)" % [ProfessionDB.get_profession_name(id_str), lvl, ProfessionDB.MAX_SKILL, rank_name]
				lbl.add_theme_font_size_override("font_size", UiTheme.fs(16))
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lbl.modulate = Color(0.16, 0.45, 0.18)
				row.add_child(lbl)
				var forget_btn: Button = _make_button("Забыть", _on_forget_pressed.bind(id_str))
				_set_btn_size(forget_btn, 90.0, 30.0)
				row.add_child(forget_btn)
				_train_box.add_child(row)
			else:
				var reason: String = ProfessionDB.get_learn_reason(id_str)
				var btn: Button = _make_button("Обучиться: %s" % ProfessionDB.get_profession_name(id_str), _on_learn_pressed.bind(id_str))
				_set_btn_size(btn, 360.0, 40.0)
				btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				btn.disabled = (reason != "")
				btn.tooltip_text = "%s" % ProfessionDB.get_desc(id_str)
				_train_box.add_child(btn)
				if reason != "":
					hint_parts.append("%s — %s" % [ProfessionDB.get_profession_name(id_str), reason])
		if has_any:
			var learned: Array[String] = ProfessionDB.get_learned_ids()
			var learned_text: String = "нет"
			if not learned.is_empty():
				var names: Array[String] = []
				for lid in learned:
					names.append("%s %d/%d" % [ProfessionDB.get_profession_name(lid), ProfessionDB.get_skill(lid), ProfessionDB.MAX_SKILL])
				learned_text = ", ".join(names)
			var hint: String = "Ваши профессии: %s." % learned_text
			if not hint_parts.is_empty():
				hint += "\n" + "; ".join(hint_parts)
			_train_hint.text = hint
		else:
			_train_hint.text = ""
	_train_title.visible = has_any
	_train_hint.visible = has_any


func _on_learn_pressed(profession_id: String) -> void:
	if _npc == null or not is_instance_valid(_npc) or ProfessionDB == null:
		return
	var reason: String = ProfessionDB.get_learn_reason(profession_id)
	if reason != "":
		_speech_label.text = "«%s»" % reason
		return
	if ProfessionDB.learn(profession_id):
		_npc.improve_attitude(3)
		_speech_label.text = "«%s»\nВы изучили профессию: %s. Теперь она растёт с каждым созданным предметом (до 300)." % [
			_npc.get_greeting(), ProfessionDB.get_profession_name(profession_id)
		]
	_refresh(false)


func _on_forget_pressed(profession_id: String) -> void:
	if ProfessionDB == null:
		return
	if ProfessionDB.forget(profession_id):
		_speech_label.text = "Вы забыли профессию: %s." % ProfessionDB.get_profession_name(profession_id)
	_refresh(false)


## Что житель скажет про задания при встрече.
func _quest_greeting_hint() -> String:
	if QuestManager == null or _npc == null or not is_instance_valid(_npc):
		return ""
	var turnin: Array[String] = QuestManager.turnin_for_npc(_npc)
	if not turnin.is_empty():
		var q: Dictionary = QuestManager.get_quest(turnin[0])
		return "«%s»\n(Можно сдать: %s)" % [String(q.get("text_done", "")), String(q.get("name", turnin[0]))]
	var avail: Array[String] = QuestManager.available_for_npc(_npc)
	if not avail.is_empty():
		var q2: Dictionary = QuestManager.get_quest(avail[0])
		return "«%s»\n(Новое задание: %s)" % [String(q2.get("text_start", "")), String(q2.get("name", avail[0]))]
	return ""


# ---------------------------------------------------------------- Задания

## Кнопки заданий этого жителя: «! Взять: …» и «✓ Сдать: …».
func _refresh_quests() -> void:
	if _quest_box == null:
		return
	for child in _quest_box.get_children():
		_quest_box.remove_child(child)
		child.queue_free()
	var has_any: bool = false
	if QuestManager != null and _npc != null and is_instance_valid(_npc):
		var turnin: Array[String] = QuestManager.turnin_for_npc(_npc)
		for qid in turnin:
			var q: Dictionary = QuestManager.get_quest(qid)
			var btn: Button = _make_button("✓ Сдать: %s" % String(q.get("name", qid)), _on_quest_turnin_pressed.bind(qid))
			_set_btn_size(btn, 420.0, 36.0)
			btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			btn.modulate = Color(0.16, 0.45, 0.18)
			btn.tooltip_text = "Награда: %s" % QuestManager.get_rewards_text(qid)
			_quest_box.add_child(btn)
			has_any = true
		var avail: Array[String] = QuestManager.available_for_npc(_npc)
		for qid in avail:
			var q2: Dictionary = QuestManager.get_quest(qid)
			var btn2: Button = _make_button("! Взять: %s" % String(q2.get("name", qid)), _on_quest_accept_pressed.bind(qid))
			_set_btn_size(btn2, 420.0, 36.0)
			btn2.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			btn2.modulate = Color(1.0, 0.92, 0.6)
			btn2.tooltip_text = String(q2.get("desc", ""))
			_quest_box.add_child(btn2)
			has_any = true
		if QuestManager.is_completed(ENDING_QUEST_ID) and not QuestManager.has_ending():
			var end_q: Dictionary = QuestManager.get_quest(ENDING_QUEST_ID)
			for raw_choice in (end_q.get("choices", []) as Array):
				if typeof(raw_choice) != TYPE_DICTIONARY:
					continue
				var c: Dictionary = raw_choice as Dictionary
				var cid: String = String(c.get("id", ""))
				if cid == "":
					continue
				var btn3: Button = _make_button("★ %s" % String(c.get("name", cid)), _on_ending_choice_pressed.bind(cid))
				_set_btn_size(btn3, 420.0, 36.0)
				btn3.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				btn3.modulate = Color(0.86, 0.72, 0.96)
				btn3.tooltip_text = String(c.get("text", ""))
				_quest_box.add_child(btn3)
				has_any = true
	_quest_title.visible = has_any


func _on_ending_choice_pressed(ending_id: String) -> void:
	if QuestManager == null:
		return
	if not QuestManager.choose_ending(ending_id):
		return
	Events.notice.emit("Выбран финал: %s" % _ending_title(ending_id))
	_refresh(false)


func _ending_title(ending_id: String) -> String:
	var q: Dictionary = QuestManager.get_quest(ENDING_QUEST_ID)
	for raw_choice in (q.get("choices", []) as Array):
		if typeof(raw_choice) != TYPE_DICTIONARY:
			continue
		if String((raw_choice as Dictionary).get("id", "")) == ending_id:
			return String((raw_choice as Dictionary).get("name", ending_id))
	var data: RefCounted = _get_endings()
	if data != null:
		var e: Dictionary = data.get_ending(ending_id)
		if not e.is_empty():
			return String(e.get("title", ending_id))
	return ending_id


func _get_endings() -> RefCounted:
	if _endings == null:
		var scr: GDScript = load("res://data/endings/endings_data.gd")
		if scr == null:
			return null
		_endings = scr.new()
	return _endings


func _on_quest_accept_pressed(quest_id: String) -> void:
	if _npc == null or not is_instance_valid(_npc) or QuestManager == null:
		return
	if not QuestManager.accept_quest(quest_id):
		return
	var q: Dictionary = QuestManager.get_quest(quest_id)
	_speech_label.text = "«%s»" % String(q.get("text_start", ""))
	_refresh(false)


func _on_quest_turnin_pressed(quest_id: String) -> void:
	if _npc == null or not is_instance_valid(_npc) or QuestManager == null:
		return
	var q: Dictionary = QuestManager.get_quest(quest_id)
	var reward_text: String = QuestManager.get_rewards_text(quest_id)
	if not QuestManager.complete_quest(quest_id, _npc):
		_refresh(false)
		return
	_speech_label.text = "«%s»\nНаграда: %s" % [String(q.get("text_done", "")), reward_text]
	Events.notice.emit("Задание выполнено: %s" % String(q.get("name", quest_id)))
	_refresh(false)
