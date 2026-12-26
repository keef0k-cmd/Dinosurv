extends CanvasLayer
## HUD: счётчики предметов, прочность инструментов, навыки,
## полоски потребностей, подсказка взаимодействия и сообщения.

@onready var counter_label: Label = $CounterLabel
@onready var prompt_label: Label = $PromptLabel

var _player: Actor = null
var _message_label: Label = null
var _message_time: float = 0.0

var _needs_box: VBoxContainer = null
var _need_bars: Dictionary = {}
var _need_labels: Dictionary = {}
var _need_titles: Dictionary = {}

var _epoch_label: Label = null
var _epoch_progress_label: Label = null
var _epoch_refresh_timer: float = 0.0

var _village_label: Label = null

var _quest_label: Label = null
var _quest_refresh_timer: float = 0.0
## Тревога осады: «ОСАДА! Горит хижин: 2 — туши пожар (ПКМ)».
var _siege_label: Label = null


func _ready() -> void:
	Events.inventory_changed.connect(_refresh_counters)
	Events.interact_target_changed.connect(_on_target_changed)
	Events.action_failed.connect(_on_action_failed)
	Events.tool_broken.connect(_on_tool_broken)
	Events.skill_level_changed.connect(_on_skill_level_changed)
	Events.notice.connect(_on_notice)
	Events.epoch_changed.connect(_on_epoch_changed)
	prompt_label.text = ""
	_build_message_label()
	_build_controls_hint()
	_build_needs_panel()
	_build_epoch_panel()
	_build_village_panel()
	_build_quest_panel()
	_build_siege_panel()
	call_deferred("_find_player")


## Строка с управлением внизу экрана: новичку не нужно вспоминать клавиши.
func _build_controls_hint() -> void:
	var hint: Label = Label.new()
	hint.text = "WASD — идти · Shift — бег · Пробел — прыжок · ЛКМ — удар · ПКМ — действие · Tab — инвентарь и крафт · H — навыки · J — задания · B — поставить · F — съесть"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_constant_override("outline_size", 4)
	hint.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	hint.modulate = Color(0.93, 0.95, 0.85)
	hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hint.offset_left = 20.0
	hint.offset_right = -20.0
	hint.offset_top = 4.0
	hint.offset_bottom = 26.0
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)


## Уголок эпохи в правом верхнем углу: название текущей эпохи и что нужно
## для перехода к следующей. Обновляется и при смене уровня навыка, и по таймеру.
func _build_epoch_panel() -> void:
	_epoch_label = Label.new()
	_epoch_label.anchor_left = 1.0
	_epoch_label.anchor_right = 1.0
	_epoch_label.offset_left = -420.0
	_epoch_label.offset_right = -20.0
	_epoch_label.offset_top = 32.0
	_epoch_label.offset_bottom = 60.0
	_epoch_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_epoch_label.add_theme_font_size_override("font_size", 22)
	_epoch_label.add_theme_constant_override("outline_size", 5)
	_epoch_label.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.08))
	_epoch_label.add_theme_color_override("font_color", Color(0.98, 0.9, 0.62))
	_epoch_label.text = "Эпоха: —"
	add_child(_epoch_label)

	_epoch_progress_label = Label.new()
	_epoch_progress_label.anchor_left = 1.0
	_epoch_progress_label.anchor_right = 1.0
	_epoch_progress_label.offset_left = -520.0
	_epoch_progress_label.offset_right = -20.0
	_epoch_progress_label.offset_top = 62.0
	_epoch_progress_label.offset_bottom = 100.0
	_epoch_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_epoch_progress_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_epoch_progress_label.add_theme_font_size_override("font_size", 14)
	_epoch_progress_label.add_theme_constant_override("outline_size", 4)
	_epoch_progress_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_epoch_progress_label.modulate = Color(0.9, 0.92, 0.88)
	_epoch_progress_label.text = ""
	add_child(_epoch_progress_label)


## Тревожная строка осады: видна только когда идёт осада (дикари жгут деревню).
func _build_siege_panel() -> void:
	_siege_label = Label.new()
	_siege_label.anchor_left = 0.5
	_siege_label.anchor_right = 0.5
	_siege_label.offset_left = -360.0
	_siege_label.offset_right = 360.0
	_siege_label.offset_top = 34.0
	_siege_label.offset_bottom = 62.0
	_siege_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_siege_label.add_theme_font_size_override("font_size", 22)
	_siege_label.add_theme_constant_override("outline_size", 6)
	_siege_label.add_theme_color_override("font_outline_color", Color(0.12, 0.02, 0.02))
	_siege_label.add_theme_color_override("font_color", Color(1.0, 0.55, 0.35))
	_siege_label.text = ""
	_siege_label.visible = false
	add_child(_siege_label)


func _update_siege_ui() -> void:
	if _siege_label == null:
		return
	if RaidManager == null or not RaidManager.is_siege_active():
		_siege_label.visible = false
		return
	var burning: int = 0
	var village: Node = get_tree().get_first_node_in_group("village")
	if village != null and is_instance_valid(village) and village.has_method("get_burning_huts"):
		burning = int(village.call("get_burning_huts"))
	if burning > 0:
		_siege_label.text = "ОСАДА! Горит хижин: %d — туши пожар (ПКМ по огню)!" % burning
	else:
		_siege_label.text = "ОСАДА! Дикари идут жечь деревню — бей их!"
	_siege_label.visible = true


## Строка о деревне: название, сколько жителей и сколько лежит на складе.
## Стоит под строкой эпохи в правом верхнем углу, чтобы не мешать подсказке управления.
func _build_village_panel() -> void:
	_village_label = Label.new()
	_village_label.anchor_left = 1.0
	_village_label.anchor_right = 1.0
	_village_label.offset_left = -520.0
	_village_label.offset_right = -20.0
	_village_label.offset_top = 104.0
	_village_label.offset_bottom = 130.0
	_village_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_village_label.add_theme_font_size_override("font_size", 15)
	_village_label.add_theme_constant_override("outline_size", 4)
	_village_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_village_label.modulate = Color(0.9, 0.93, 0.88)
	_village_label.text = ""
	add_child(_village_label)


## Подсказка по текущему заданию: что делать прямо сейчас. Слева, под счётчиками предметов.
func _build_quest_panel() -> void:
	_quest_label = Label.new()
	_quest_label.anchor_left = 0.0
	_quest_label.anchor_right = 0.0
	_quest_label.anchor_top = 0.0
	_quest_label.offset_left = 20.0
	_quest_label.offset_right = 420.0
	_quest_label.offset_top = 260.0
	_quest_label.offset_bottom = 400.0
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_label.add_theme_font_size_override("font_size", 15)
	_quest_label.add_theme_constant_override("outline_size", 5)
	_quest_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_quest_label.modulate = Color(1.0, 0.94, 0.72)
	_quest_label.text = ""
	add_child(_quest_label)


func _update_quest_ui() -> void:
	if _quest_label == null or QuestManager == null:
		return
	var lines: Array[String] = QuestManager.get_tracker_lines(4)
	_quest_label.text = "\n".join(lines)


func _update_village_ui() -> void:
	if _village_label == null:
		return
	# Новое начало: пока колония не основана — вместо строки деревни показываем шаг колонии.
	if ColonyManager != null and not ColonyManager.is_colony_founded():
		_village_label.text = "%s  ·  %s" % [ColonyManager.get_stage_title(), ColonyManager.get_status_text()]
		return
	var village: Node = get_tree().get_first_node_in_group("village")
	# Деревня может существовать только в колонии: пока её нет — показываем статус колонии.
	if village == null or not is_instance_valid(village):
		if ColonyManager != null:
			_village_label.text = "%s  ·  %s" % [ColonyManager.get_stage_title(), ColonyManager.get_status_text()]
		else:
			_village_label.text = ""
		return
	var title: String = "Деревня"
	if ColonyManager != null and ColonyManager.get_stage() >= ColonyManager.Stage.COLONY and ColonyManager.get_stage() < ColonyManager.Stage.VILLAGE:
		title = "Колония"
	if village.has_method("get_village_name"):
		title = String(village.call("get_village_name"))
	var villagers: int = 0
	for node in get_tree().get_nodes_in_group("npc"):
		if node is Node3D and node.get("faction") == "tribe":
			villagers += 1
	var stored: int = 0
	if village.has_method("get_storage_total"):
		stored = int(village.call("get_storage_total"))
	var huts: int = 0
	var beds: int = 0
	if village.has_method("get_huts"):
		huts = (village.call("get_huts") as Array).size()
	# Спальные места: по хижине на 2 жителей (hut_beds).
	if village.has_method("get_total_beds"):
		beds = int(village.call("get_total_beds"))
	_village_label.text = "%s  ·  жителей племени: %d  ·  жилищ: %d (мест: %d)  ·  на складе: %d" % [title, villagers, huts, beds, stored]
	if village.has_method("get_burning_huts"):
		var burning: int = int(village.call("get_burning_huts"))
		if burning > 0:
			_village_label.text += "  ·  ПОДЖОГ: %d" % burning
	if WorldClock != null:
		_village_label.text += "  ·  %s" % WorldClock.get_full_text()


func _update_epoch_ui() -> void:
	if EpochManager == null or _epoch_label == null:
		return
	_epoch_label.text = "Эпоха: %s" % EpochManager.get_current_name()
	if _epoch_progress_label == null:
		return
	var skills = null
	if _player != null and is_instance_valid(_player):
		skills = _player.skills
	_epoch_progress_label.text = "%s  ·  сложность крафта ×%.2f" % [
		EpochManager.get_progress_text(skills),
		EpochManager.get_craft_difficulty()
	]


func _build_message_label() -> void:
	_message_label = Label.new()
	_message_label.position = Vector2(340, 80)
	_message_label.size = Vector2(600, 50)
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.add_theme_font_size_override("font_size", 26)
	_message_label.add_theme_constant_override("outline_size", 6)
	_message_label.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.08))
	_message_label.visible = false
	add_child(_message_label)


func _build_needs_panel() -> void:
	_needs_box = VBoxContainer.new()
	_needs_box.position = Vector2(12, 548)
	_needs_box.size = Vector2(280, 176)
	_needs_box.add_theme_constant_override("separation", 3)
	# Кремовая подложка из набора Cozy Pixel UI: светлый текст «Здоровье 43» на ней читается.
	var bg: Panel = Panel.new()
	bg.show_behind_parent = true
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_theme_stylebox_override("panel", UiTheme.style("Panel_Inset", 16))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.offset_left = -10.0
	bg.offset_top = -8.0
	bg.offset_right = 10.0
	bg.offset_bottom = 8.0
	_needs_box.add_child(bg)
	add_child(_needs_box)

	_add_need_row(&"health", "Здоровье", Color("#D9534F"))
	_add_need_row(&"hunger", "Голод", Color("#D9A441"))
	_add_need_row(&"thirst", "Жажда", Color("#4AA3D9"))
	_add_need_row(&"warmth", "Тепло", Color("#E0783C"))


func _add_need_row(key: StringName, title: String, color: Color) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_needs_box.add_child(row)

	var label: Label = Label.new()
	label.custom_minimum_size = Vector2(122, 22)
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(UiTheme.FONT))
	label.text = "%s 100" % title
	row.add_child(label)

	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(126, 16)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.step = 0.1
	bar.show_percentage = false

	# Кремовая рамка и пустая часть полосы из набора Cozy Pixel UI, цвет — свой.
	bar.add_theme_stylebox_override("background", UiTheme.style("Bar_Health_0", 8))
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(4)
	fill.set_content_margin_all(-3.0)
	bar.add_theme_stylebox_override("fill", fill)

	row.add_child(bar)
	_need_bars[key] = bar
	_need_labels[key] = label
	_need_titles[key] = title


func _process(delta: float) -> void:
	if _message_time > 0.0:
		_message_time -= delta
		if _message_time <= 0.0 and _message_label != null:
			_message_label.visible = false
	_update_needs_ui()
	_epoch_refresh_timer -= delta
	if _epoch_refresh_timer <= 0.0:
		_epoch_refresh_timer = 0.25
		_update_epoch_ui()
		_update_village_ui()
		_update_quest_ui()
		_update_siege_ui()


func _update_needs_ui() -> void:
	if _player == null or _player.needs == null:
		return
	var n: NeedsComponent = _player.needs
	_set_need(&"health", n.health, n.max_health)
	_set_need(&"hunger", n.hunger, n.max_hunger)
	_set_need(&"thirst", n.thirst, n.max_thirst)
	_set_need(&"warmth", n.warmth, n.max_warmth)


func _set_need(key: StringName, value: float, maximum: float) -> void:
	var bar: ProgressBar = _need_bars.get(key, null)
	var label: Label = _need_labels.get(key, null)
	if bar == null or label == null:
		return
	bar.max_value = maximum
	bar.value = value
	label.text = "%s %d" % [String(_need_titles.get(key, "")), int(round(value))]


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor
	_refresh_counters()
	_update_epoch_ui()


func _refresh_counters() -> void:
	var counts: Dictionary = {}
	var tool_lines: Array[String] = []

	if _player != null and _player.inventory != null:
		for slot in _player.inventory.get_slots():
			var id: StringName = slot["id"]
			if ItemDB.is_tool(id):
				var data: Dictionary = slot.get("data", {})
				var dur: int = int(data.get("durability", 0))
				var max_dur: int = ItemDB.get_max_durability(id)
				tool_lines.append("%s  %d/%d" % [ItemDB.get_item_name(id), dur, max_dur])
			else:
				var key: String = String(id)
				counts[key] = int(counts.get(key, 0)) + int(slot["count"])

	var parts: Array[String] = []
	for id_str in ItemDB.get_all_ids():
		if counts.has(String(id_str)):
			parts.append("%s: %d" % [
				ItemDB.get_item_name(StringName(String(id_str))),
				int(counts[String(id_str)])
			])

	var lines: Array[String] = []
	if not parts.is_empty():
		lines.append("  ".join(parts))
	for t in tool_lines:
		lines.append(t)

	if _player != null and _player.skills != null:
		var skill_parts: Array[String] = []
		for id in SkillDB.get_all_ids():
			var lvl: int = _player.skills.get_level(StringName(String(id)))
			if lvl > 0:
				skill_parts.append("%s %d" % [SkillDB.get_skill_name(StringName(String(id))), lvl])
		if not skill_parts.is_empty():
			lines.append("Навыки: " + ", ".join(skill_parts))

	counter_label.text = "\n".join(lines)


func _on_target_changed(target: Node3D) -> void:
	if target == null or not is_instance_valid(target):
		prompt_label.text = ""
		return
	if target.has_method("get_interaction_prompt"):
		prompt_label.text = target.get_interaction_prompt(_player)
	else:
		prompt_label.text = "ПКМ — взаимодействовать"


func _show_message(text: String, color: Color) -> void:
	if _message_label == null:
		return
	_message_label.text = text
	_message_label.modulate = color
	_message_label.visible = true
	_message_time = 2.6


func _on_action_failed(message: String) -> void:
	_show_message(message, Color(1.0, 0.72, 0.62))


func _on_notice(message: String) -> void:
	_show_message(message, Color(0.95, 0.95, 0.85))


func _on_tool_broken(item_id: StringName) -> void:
	_show_message("Инструмент сломался: %s" % ItemDB.get_item_name(item_id), Color(1.0, 0.72, 0.62))


func _on_skill_level_changed(skill_id: StringName, level: int) -> void:
	_show_message("Навык повышен: %s — уровень %d" % [SkillDB.get_skill_name(skill_id), level], Color(0.8, 1.0, 0.75))
	_update_epoch_ui()


func _on_epoch_changed(_epoch_id: String, _epoch_index: int, epoch_name: String) -> void:
	_update_epoch_ui()
	_show_message("Новая эпоха: %s" % epoch_name, Color(1.0, 0.88, 0.5))
