extends CanvasLayer
## HUD: строка деревни и времени, подсказка задания, тревога осады,
## полоски потребностей, подсказка взаимодействия и сообщения.

@onready var prompt_label: Label = $PromptLabel

var _player: Actor = null
var _message_label: Label = null
var _message_time: float = 0.0

var _needs_box: VBoxContainer = null
var _needs_bg: Panel = null
var _need_bars: Dictionary = {}
var _need_labels: Dictionary = {}
var _need_titles: Dictionary = {}

var _ui_refresh_timer: float = 0.0

var _village_label: Label = null
var _effects_label: Label = null
var _fps_label: Label = null

var _quest_label: Label = null
var _quest_refresh_timer: float = 0.0
## Тревога осады: «ОСАДА! Горит хижин: 2 — туши пожар (ПКМ)».
var _siege_label: Label = null

var _build_label: Label = null
var _build_last_text: String = ""
var _build_last_color: Color = Color(0, 0, 0, 0)
var _build_last_visible: bool = false
var _build_list: VBoxContainer = null
var _build_rows: Array[Label] = []

const BuildData := preload("res://data/build/build_data.gd")


func _ready() -> void:
	Events.interact_target_changed.connect(_on_target_changed)
	Events.action_failed.connect(_on_action_failed)
	Events.tool_broken.connect(_on_tool_broken)
	Events.skill_level_changed.connect(_on_skill_level_changed)
	Events.notice.connect(_on_notice)
	Events.epoch_changed.connect(_on_epoch_changed)
	prompt_label.text = ""
	_build_message_label()
	_build_needs_panel()
	_build_village_panel()
	_build_effects_label()
	_build_fps_label()
	_build_quest_panel()
	_build_siege_panel()
	_build_build_panel()
	apply_theme()
	call_deferred("_find_player")


## Панель строительства: название элемента, стоимость и подсказки. Видна только в режиме строительства.
func _build_build_panel() -> void:
	_build_label = Label.new()
	_build_label.anchor_left = 0.5
	_build_label.anchor_right = 0.5
	_build_label.anchor_top = 1.0
	_build_label.anchor_bottom = 1.0
	_build_label.offset_left = -420.0
	_build_label.offset_right = 420.0
	_build_label.offset_top = -150.0
	_build_label.offset_bottom = -90.0
	_build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_build_label.add_theme_font_size_override("font_size", 18)
	_build_label.add_theme_constant_override("outline_size", 5)
	_build_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_build_label.add_theme_color_override("font_color", Color(0.94, 0.94, 0.88))
	_build_label.text = ""
	_build_label.visible = false
	add_child(_build_label)
	_build_list = VBoxContainer.new()
	_build_list.anchor_left = 1.0
	_build_list.anchor_right = 1.0
	_build_list.anchor_top = 1.0
	_build_list.anchor_bottom = 1.0
	_build_list.offset_left = -330.0
	_build_list.offset_right = -16.0
	_build_list.offset_top = -470.0
	_build_list.offset_bottom = -170.0
	_build_list.add_theme_constant_override("separation", 1)
	_build_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_list.visible = false
	add_child(_build_list)
	_build_rows.clear()
	for id in BuildData.get_ids():
		var row: Label = Label.new()
		row.add_theme_font_size_override("font_size", 14)
		row.add_theme_constant_override("outline_size", 4)
		row.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
		row.add_theme_color_override("font_color", Color(0.82, 0.82, 0.78))
		row.text = ""
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_build_list.add_child(row)
		_build_rows.append(row)


func _update_build_ui() -> void:
	if _build_label == null:
		return
	var player: Node = _player
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
	if player == null or not player.has_method("is_build_mode") or not bool(player.call("is_build_mode")):
		_apply_build_label("", _build_last_color, false)
		if _build_list != null:
			_build_list.visible = false
		return
	var manager: BuildManager = get_tree().get_first_node_in_group("build_manager") as BuildManager
	if manager == null:
		_apply_build_label("", _build_last_color, false)
		if _build_list != null:
			_build_list.visible = false
		return
	var element: Dictionary = BuildData.get_element(manager.active_id())
	if element.is_empty():
		_apply_build_label("", _build_last_color, false)
		if _build_list != null:
			_build_list.visible = false
		return
	var text: String = "Строительство: %s — %s\nЛКМ — повернуть · ПКМ — поставить · X — снести · колесо — элемент · 1–9 — выбор · Esc — выход" % [
		String(element.get("title", "")), BuildData.cost_text(element)
	]
	var pal: Dictionary = UiTheme.palette()
	var valid: bool = manager.is_preview_valid()
	var color: Color = Color(pal["font"])
	if not valid:
		var reason: String = manager.last_reason()
		if reason != "":
			text += "\n⛔ " + reason
		color = Color(1.0, 0.55, 0.45) if bool(pal["dark_fix"]) else Color(0.72, 0.22, 0.16)
	_apply_build_label(text, color, true)
	_update_build_list(manager.active_id(), player, pal)


func _update_build_list(active: StringName, player: Node, pal: Dictionary) -> void:
	if _build_list == null:
		return
	_build_list.visible = true
	var ids: Array = BuildData.get_ids()
	var inv: Variant = player.get("inventory") if player != null else null
	var active_color: Color = Color(pal["font"])
	var normal_color: Color = Color(0.82, 0.82, 0.78)
	var lack_color: Color = Color(0.75, 0.45, 0.40)
	for i in range(_build_rows.size()):
		var row: Label = _build_rows[i]
		if row == null:
			continue
		if i >= ids.size():
			row.text = ""
			continue
		var id: StringName = ids[i]
		var el: Dictionary = BuildData.get_element(id)
		if el.is_empty():
			row.text = ""
			continue
		var hotkey: int = int(el.get("hotkey", 0))
		var prefix: String = "%d. " % hotkey if hotkey > 0 else "   "
		var cost: String = BuildData.cost_text(el)
		var title: String = String(el.get("title", ""))
		var body: String = "%s — %s" % [title, cost] if cost != "" else title
		var is_active: bool = id == active
		row.text = ("▶ " + prefix + body) if is_active else (prefix + body)
		var lack: bool = false
		if inv != null:
			var cost_map: Dictionary = el.get("cost", {})
			for item_id in cost_map.keys():
				if not bool(inv.call("has_item", item_id, int(cost_map[item_id]))):
					lack = true
					break
		row.add_theme_color_override("font_color", lack_color if lack else (active_color if is_active else normal_color))


func _apply_build_label(text: String, color: Color, shown: bool) -> void:
	if _build_label == null:
		return
	if shown:
		if text != _build_last_text:
			_build_last_text = text
			_build_label.text = text
		if color != _build_last_color:
			_build_last_color = color
			_build_label.add_theme_color_override("font_color", color)
	if shown != _build_last_visible:
		_build_last_visible = shown
		_build_label.visible = shown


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
## Стоит в правом верхнем углу, под ней — время суток.
func _build_village_panel() -> void:
	_village_label = Label.new()
	_village_label.anchor_left = 1.0
	_village_label.anchor_right = 1.0
	_village_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_village_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_village_label.add_theme_font_size_override("font_size", 15)
	_village_label.add_theme_constant_override("outline_size", 4)
	_village_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_village_label.modulate = Color(0.9, 0.93, 0.88)
	_village_label.text = ""
	add_child(_village_label)
	_layout_status_labels()
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_layout_status_labels):
		vp.size_changed.connect(_layout_status_labels)


## Ширина и высота статуса справа сверху пересчитываются при ресайзе окна:
## статус растёт вниз под длинный текст, эффекты и FPS сдвигаются под него.
func _layout_status_labels() -> void:
	if _village_label == null:
		return
	var vp: Viewport = get_viewport()
	var vp_w: float = vp.get_visible_rect().size.x if vp != null else 1280.0
	var w: float = clampf(vp_w * 0.45, 240.0, 560.0)
	var top: float = 14.0
	_village_label.offset_left = -20.0 - w
	_village_label.offset_right = -20.0
	_village_label.offset_top = top
	_village_label.offset_bottom = top + clampf(w / 4.0, 96.0, 140.0)
	if _effects_label != null:
		var et: float = _village_label.offset_bottom + 4.0
		_effects_label.offset_top = et
		_effects_label.offset_bottom = et + 24.0
		if _fps_label != null:
			var ft: float = _effects_label.offset_bottom + 4.0
			_fps_label.offset_top = ft
			_fps_label.offset_bottom = ft + 24.0


## Строка активных эффектов еды и лекарств: под счётчиком FPS, справа.
func _build_effects_label() -> void:
	_effects_label = Label.new()
	_effects_label.anchor_left = 1.0
	_effects_label.anchor_right = 1.0
	_effects_label.offset_left = -520.0
	_effects_label.offset_right = -20.0
	_effects_label.offset_top = 114.0
	_effects_label.offset_bottom = 138.0
	_effects_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_effects_label.add_theme_font_size_override("font_size", 14)
	_effects_label.add_theme_constant_override("outline_size", 4)
	_effects_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_effects_label.modulate = Color(0.9, 0.93, 0.88)
	_effects_label.text = ""
	add_child(_effects_label)


## Счётчик FPS в правом верхнем углу, под строкой деревни. Всегда чёрный, темами не красится.
func _build_fps_label() -> void:
	_fps_label = Label.new()
	_fps_label.anchor_left = 1.0
	_fps_label.anchor_right = 1.0
	_fps_label.offset_left = -160.0
	_fps_label.offset_right = -20.0
	_fps_label.offset_top = 142.0
	_fps_label.offset_bottom = 166.0
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps_label.add_theme_font_size_override("font_size", 14)
	_fps_label.add_theme_constant_override("outline_size", 4)
	_fps_label.add_theme_color_override("font_outline_color", Color(0.9, 0.93, 0.88))
	_fps_label.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0))
	_fps_label.text = ""
	add_child(_fps_label)
	_layout_status_labels()


func _update_fps_ui() -> void:
	if _fps_label == null:
		return
	_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()


## Подсказка по текущему заданию: что делать прямо сейчас. Слева, под полосками.
func _build_quest_panel() -> void:
	_quest_label = Label.new()
	_quest_label.anchor_left = 0.0
	_quest_label.anchor_right = 0.0
	_quest_label.anchor_top = 0.0
	_quest_label.offset_left = 20.0
	_quest_label.offset_right = 420.0
	_quest_label.offset_top = 60.0
	_quest_label.offset_bottom = 200.0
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
	_village_label.text = "%s  ·  жителей племени: %d  ·  на складе: %d" % [title, villagers, stored]
	if village.has_method("get_burning_huts"):
		var burning: int = int(village.call("get_burning_huts"))
		if burning > 0:
			_village_label.text += "  ·  ПОДЖОГ: %d" % burning
	if WorldClock != null:
		_village_label.text += "  ·  %s" % WorldClock.get_full_text()
	if Weather != null:
		_village_label.text += "  ·  %s" % Weather.get_text()


func _update_effects_ui() -> void:
	if _effects_label == null:
		return
	var fx: Node = null
	if _player != null and is_instance_valid(_player):
		var v: Variant = _player.get("effects")
		if v is Node:
			fx = v as Node
	if fx == null or not is_instance_valid(fx):
		_effects_label.text = ""
		return
	var ids: Array = fx.call("get_active_ids") if fx.has_method("get_active_ids") else []
	if ids.is_empty():
		_effects_label.text = ""
		return
	var parts: Array[String] = []
	for id in ids:
		var key: StringName = StringName(str(id))
		var title: String = str(ItemDB.get_item_name(key)) if ItemDB != null else str(id)
		if title == "":
			title = str(id)
		var remaining: int = int(ceil(float(fx.call("get_remaining", key))))
		parts.append("%s %dс" % [title, remaining])
	_effects_label.text = "Эффекты: " + ", ".join(parts)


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
	_needs_bg = bg
	_needs_box.add_child(bg)
	add_child(_needs_box)

	_add_need_row(&"health", "Здоровье", Color("#D9534F"))
	_add_need_row(&"hunger", "Голод", Color("#D9A441"))
	_add_need_row(&"warmth", "Тепло", Color("#E0783C"))


func _add_need_row(key: StringName, title: String, color: Color) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_needs_box.add_child(row)

	var label: Label = Label.new()
	label.custom_minimum_size = Vector2(122, 22)
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", _need_label_color(UiTheme.palette()))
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


## Перекрасить подложку и подписи панели потребностей под текущую тему (вызывает UiTheme.reapply_all).
func apply_theme() -> void:
	var pal: Dictionary = UiTheme.palette()
	if _needs_bg != null:
		_needs_bg.add_theme_stylebox_override("panel", UiTheme.style("Panel_Inset", 16))
	for key in _need_bars.keys():
		var bar: ProgressBar = _need_bars[key]
		if bar != null:
			bar.add_theme_stylebox_override("background", UiTheme.style("Bar_Health_0", 8))
	for key in _need_labels.keys():
		var label: Label = _need_labels[key]
		if label != null:
			label.add_theme_color_override("font_color", _need_label_color(pal))
	var night: bool = bool(pal["dark_fix"])
	_tint_hud_label(_village_label, pal, night)
	_tint_hud_label(_effects_label, pal, night)
	_tint_hud_label(_quest_label, pal, night)
	_tint_hud_label(_siege_label, pal, night)
	_tint_hud_label(_message_label, pal, night)
	_tint_hud_label(prompt_label, pal, night)
	_build_last_text = ""
	_build_last_color = Color(0, 0, 0, 0)
	_tint_hud_label(_build_label, pal, night)


func _need_label_color(pal: Dictionary) -> Color:
	var font: Color = Color(pal["font"])
	var tint: Color = Color(pal["tint"])
	var lf: float = 0.299 * font.r + 0.587 * font.g + 0.114 * font.b
	var lt: float = 0.299 * tint.r + 0.587 * tint.g + 0.114 * tint.b
	if absf(lf - lt) >= 0.5:
		return font
	return Color(0.96, 0.95, 0.92) if lt < 0.5 else Color(0.23, 0.16, 0.12)


func _tint_hud_label(label: Label, pal: Dictionary, night: bool) -> void:
	if label == null:
		return
	if not label.has_meta("ui_hud_base"):
		label.set_meta("ui_hud_base", Color(label.modulate))
	var base: Color = Color(label.get_meta("ui_hud_base"))
	var cur: Color = Color(label.modulate)
	var owned: bool = cur == base
	if label.has_meta("ui_hud_fixed") and cur == Color(label.get_meta("ui_hud_fixed")):
		owned = true
	if not owned:
		label.set_meta("ui_hud_fixed", cur)
		return
	var out: Color = base
	if night:
		out = Color(pal["font"])
		out.a = base.a
	label.modulate = out
	label.set_meta("ui_hud_fixed", out)


func _process(delta: float) -> void:
	if _message_time > 0.0:
		_message_time -= delta
		if _message_time <= 0.0 and _message_label != null:
			_message_label.visible = false
	_ui_refresh_timer -= delta
	if _ui_refresh_timer <= 0.0:
		_ui_refresh_timer = 0.2
		_update_needs_ui()
		_update_build_ui()
		_update_village_ui()
		_update_effects_ui()
		_update_quest_ui()
		_update_siege_ui()
		_update_fps_ui()


func _update_needs_ui() -> void:
	if _player == null or _player.needs == null:
		return
	var n: NeedsComponent = _player.needs
	_set_need(&"health", n.health, n.max_health)
	_set_need(&"hunger", n.hunger, n.max_hunger)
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
	var cleaned: String = Events.clean_message(text)
	if cleaned.is_empty():
		return
	_message_label.text = cleaned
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


func _on_epoch_changed(_epoch_id: String, _epoch_index: int, epoch_name: String) -> void:
	_show_message("Новая эпоха: %s" % epoch_name, Color(1.0, 0.88, 0.5))
