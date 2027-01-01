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
var _fishing_bar: ProgressBar = null

var _event_log: Control = null

var _village_label: Label = null
var _village_info_label: Label = null
var _village_info_last_text: String = ""
var _village_growth_summary: String = ""
var _village_growth_time: String = ""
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
const EventLogScript := preload("res://modules/ui/event_log.gd")

const TICK_SEC: float = 0.2

var _village_ref: Node = null
var _build_manager: BuildManager = null
var _build_ids: Array = []
var _build_meta: Array = []
var _build_ui_active: StringName = &""
var _npc_residents: int = 0
var _npc_villagers: int = 0
var _npc_guards: int = 0
var _last_scan_frame: int = -1
const NPC_CACHE_TTL: float = 2.0
var _npc_cache_timer: float = 0.0
var _quest_last_text: String = ""
var _village_last_text: String = ""
var _effects_last_text: String = ""
var _fps_last_text: String = ""
var _siege_last_text: String = ""
var _viewport: Viewport = null


func _ready() -> void:
	_connect_events()
	prompt_label.text = ""
	_build_message_label()
	_build_needs_panel()
	_build_village_panel()
	_build_village_info_panel()
	_build_effects_label()
	_build_fps_label()
	_build_quest_panel()
	_build_event_log()
	_build_siege_panel()
	_build_build_panel()
	_build_fishing_bar()
	apply_theme()
	_connect_viewport()
	call_deferred("_find_player")


func _connect_events() -> void:
	if not Events.interact_target_changed.is_connected(_on_target_changed):
		Events.interact_target_changed.connect(_on_target_changed)
	if not Events.action_failed.is_connected(_on_action_failed):
		Events.action_failed.connect(_on_action_failed)
	if not Events.tool_broken.is_connected(_on_tool_broken):
		Events.tool_broken.connect(_on_tool_broken)
	if not Events.skill_level_changed.is_connected(_on_skill_level_changed):
		Events.skill_level_changed.connect(_on_skill_level_changed)
	if not Events.notice.is_connected(_on_notice):
		Events.notice.connect(_on_notice)
	if not Events.village_grew.is_connected(_on_village_grew_record):
		Events.village_grew.connect(_on_village_grew_record)
	if not Events.player_respawned.is_connected(_on_player_respawned):
		Events.player_respawned.connect(_on_player_respawned)
	if not Events.fishing_state.is_connected(_on_fishing_state):
		Events.fishing_state.connect(_on_fishing_state)
	if not Events.fishing_bite.is_connected(_on_fishing_bite):
		Events.fishing_bite.connect(_on_fishing_bite)


func _exit_tree() -> void:
	_disconnect_events()
	if _viewport != null and is_instance_valid(_viewport) and _viewport.size_changed.is_connected(_relayout_all):
		_viewport.size_changed.disconnect(_relayout_all)
	_viewport = null


func _disconnect_events() -> void:
	if Events.interact_target_changed.is_connected(_on_target_changed):
		Events.interact_target_changed.disconnect(_on_target_changed)
	if Events.action_failed.is_connected(_on_action_failed):
		Events.action_failed.disconnect(_on_action_failed)
	if Events.tool_broken.is_connected(_on_tool_broken):
		Events.tool_broken.disconnect(_on_tool_broken)
	if Events.skill_level_changed.is_connected(_on_skill_level_changed):
		Events.skill_level_changed.disconnect(_on_skill_level_changed)
	if Events.notice.is_connected(_on_notice):
		Events.notice.disconnect(_on_notice)
	if Events.village_grew.is_connected(_on_village_grew_record):
		Events.village_grew.disconnect(_on_village_grew_record)
	if Events.player_respawned.is_connected(_on_player_respawned):
		Events.player_respawned.disconnect(_on_player_respawned)
	if Events.fishing_state.is_connected(_on_fishing_state):
		Events.fishing_state.disconnect(_on_fishing_state)
	if Events.fishing_bite.is_connected(_on_fishing_bite):
		Events.fishing_bite.disconnect(_on_fishing_bite)


func _connect_viewport() -> void:
	_viewport = get_viewport()
	if _viewport != null and not _viewport.size_changed.is_connected(_relayout_all):
		_viewport.size_changed.connect(_relayout_all)
	_relayout_all()


func _relayout_all() -> void:
	_layout_needs_panel()
	_layout_quest_label()
	_layout_status_labels()
	_layout_event_log()
	_layout_village_info()


## Панель строительства: название элемента, стоимость и подсказки. Видна только в режиме строительства.
func _build_build_panel() -> void:
	_build_label = Label.new()
	_build_label.anchor_left = 0.5
	_build_label.anchor_right = 0.5
	_build_label.anchor_top = 1.0
	_build_label.anchor_bottom = 1.0
	_build_label.offset_left = -UiTheme.px(420.0)
	_build_label.offset_right = UiTheme.px(420.0)
	_build_label.offset_top = -UiTheme.px(150.0)
	_build_label.offset_bottom = -UiTheme.px(90.0)
	_build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_build_label.add_theme_font_size_override("font_size", UiTheme.fs(18))
	_build_label.add_theme_constant_override("outline_size", 5)
	_build_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_build_label.add_theme_color_override("font_color", Color(0.94, 0.94, 0.88))
	_build_label.text = ""
	_build_label.visible = false
	add_child(_build_label)
	_build_list = VBoxContainer.new()
	_build_list.anchor_left = 0.0
	_build_list.anchor_right = 0.0
	_build_list.anchor_top = 0.0
	_build_list.anchor_bottom = 0.0
	_build_list.offset_left = UiTheme.px(20.0)
	_build_list.offset_right = UiTheme.px(350.0)
	_build_list.offset_top = UiTheme.px(210.0)
	_build_list.offset_bottom = UiTheme.px(510.0)
	_build_list.add_theme_constant_override("separation", 1)
	_build_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_list.visible = false
	add_child(_build_list)
	_build_rows.clear()
	_build_ids = BuildData.get_ids()
	_build_meta.clear()
	for id in _build_ids:
		var el: Dictionary = BuildData.get_element(id)
		var hotkey: int = int(el.get("hotkey", 0))
		var prefix: String = "%d. " % hotkey if hotkey > 0 else "   "
		var cost: String = BuildData.cost_text(el)
		var title: String = String(el.get("title", ""))
		var body: String = "%s — %s" % [title, cost] if cost != "" else title
		_build_meta.append({
			"id": id,
			"prefix": prefix,
			"base": body,
			"cost": el.get("cost", {}),
		})
		var row: Label = Label.new()
		row.add_theme_font_size_override("font_size", UiTheme.fs(14))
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
	var in_build: bool = false
	if player != null and is_instance_valid(player) and player.has_method("is_build_mode"):
		in_build = bool(player.call("is_build_mode"))
	var manager: BuildManager = _build_manager
	if not in_build or manager == null or not is_instance_valid(manager):
		_hide_build_ui()
		return
	var active: StringName = manager.active_id()
	var element: Dictionary = BuildData.get_element(active)
	if element.is_empty():
		_hide_build_ui()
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
	var list_hidden: bool = _build_list != null and not _build_list.visible
	if list_hidden:
		_build_list.visible = true
		_layout_village_info()
	if active != _build_ui_active or list_hidden:
		_build_ui_active = active
		_update_build_list(active, player, pal)


func _hide_build_ui() -> void:
	_apply_build_label("", _build_last_color, false)
	if _build_ui_active != &"":
		_build_ui_active = &""
	if _build_list != null and _build_list.visible:
		_build_list.visible = false
		_layout_village_info()


func _update_build_list(active: StringName, player: Node, pal: Dictionary) -> void:
	if _build_list == null:
		return
	_build_list.visible = true
	var inv: Variant = player.get("inventory") if player != null else null
	var active_color: Color = Color(pal["font"])
	var normal_color: Color = Color(0.82, 0.82, 0.78)
	var lack_color: Color = Color(0.75, 0.45, 0.40)
	for i in range(_build_rows.size()):
		var row: Label = _build_rows[i]
		if row == null:
			continue
		if i >= _build_meta.size():
			if row.text != "":
				row.text = ""
			continue
		var meta: Dictionary = _build_meta[i]
		var is_active: bool = StringName(meta["id"]) == active
		var prefix: String = String(meta["prefix"])
		var body: String = String(meta["base"])
		var new_text: String = ("▶ " + prefix + body) if is_active else (prefix + body)
		if row.text != new_text:
			row.text = new_text
		var lack: bool = false
		if inv != null:
			var cost_map: Dictionary = meta["cost"]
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
	_siege_label.offset_left = -UiTheme.px(360.0)
	_siege_label.offset_right = UiTheme.px(360.0)
	_siege_label.offset_top = UiTheme.px(34.0)
	_siege_label.offset_bottom = UiTheme.px(62.0)
	_siege_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_siege_label.add_theme_font_size_override("font_size", UiTheme.fs(22))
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
		if _siege_label.visible:
			_siege_label.visible = false
		return
	var burning: int = 0
	var village: Node = _village_ref
	if village != null and is_instance_valid(village) and village.has_method("get_burning_huts"):
		burning = int(village.call("get_burning_huts"))
	var text: String = "ОСАДА! Дикари идут жечь деревню — бей их!"
	if burning > 0:
		text = "ОСАДА! Горит хижин: %d — туши пожар (ПКМ по огню)!" % burning
	if text != _siege_last_text:
		_siege_last_text = text
		_siege_label.text = text
	if not _siege_label.visible:
		_siege_label.visible = true


## Строка о деревне: название, сколько жителей и сколько лежит на складе.
## Стоит в правом верхнем углу, под ней — время суток.
func _build_village_panel() -> void:
	_village_label = Label.new()
	_village_label.anchor_left = 1.0
	_village_label.anchor_right = 1.0
	_village_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_village_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_village_label.add_theme_font_size_override("font_size", UiTheme.fs(15))
	_village_label.add_theme_constant_override("outline_size", 4)
	_village_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_village_label.modulate = Color(0.9, 0.93, 0.88)
	_village_label.clip_text = false
	_village_label.text = ""
	add_child(_village_label)
	_layout_status_labels()


## Ширина и высота статуса справа сверху пересчитываются при ресайзе окна:
## статус растёт вниз под длинный текст, эффекты и FPS сдвигаются под него.
func _layout_status_labels() -> void:
	if _village_label == null:
		return
	var vp: Viewport = _viewport if _viewport != null and is_instance_valid(_viewport) else get_viewport()
	var vp_sz: Vector2 = vp.get_visible_rect().size if vp != null else Vector2(1280.0, 720.0)
	var pad_x: float = UiTheme.px(20.0)
	var w: float = clampf(vp_sz.x * 0.45, UiTheme.px(240.0), UiTheme.px(560.0))
	var top: float = UiTheme.px(14.0)
	_village_label.offset_left = -pad_x - w
	_village_label.offset_right = -pad_x
	_village_label.offset_top = top
	_village_label.offset_bottom = top + clampf(w / 4.0, UiTheme.px(96.0), UiTheme.px(140.0))
	if _effects_label != null:
		var et: float = _village_label.offset_bottom + UiTheme.px(4.0)
		_effects_label.offset_left = -minf(UiTheme.px(520.0), vp_sz.x - pad_x * 2.0)
		_effects_label.offset_top = et
		_effects_label.offset_bottom = et + UiTheme.px(24.0)
		_effects_label.anchor_top = 0.0
		_effects_label.anchor_bottom = 0.0
		if _fps_label != null:
			var ft: float = _effects_label.offset_bottom + UiTheme.px(4.0)
			_fps_label.offset_left = -minf(UiTheme.px(160.0), vp_sz.x - pad_x * 2.0)
			_fps_label.offset_top = ft
			_fps_label.offset_bottom = ft + UiTheme.px(24.0)
			_fps_label.anchor_top = 0.0
			_fps_label.anchor_bottom = 0.0
	if _event_log != null:
		_layout_event_log()


## Панель деревни: имя, население, склад, стража и движение — короткими строками.
## Слева между списком стройки и полосками потребностей, текст переносится без обрезки.
func _build_village_info_panel() -> void:
	_village_info_label = Label.new()
	_village_info_label.anchor_left = 0.0
	_village_info_label.anchor_right = 0.0
	_village_info_label.anchor_top = 0.0
	_village_info_label.anchor_bottom = 0.0
	_village_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_village_info_label.clip_text = false
	_village_info_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	_village_info_label.add_theme_constant_override("outline_size", 4)
	_village_info_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_village_info_label.add_theme_color_override("font_color", Color(0.94, 0.92, 0.82))
	_village_info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_village_info_label.text = ""
	_village_info_label.visible = false
	add_child(_village_info_label)
	_layout_village_info()


## Левый столбец: под подсказкой задания. В режиме стройки список стройки занимает
## px(210..510) — панель уходит под него, но не заходит на полоски потребностей.
func _layout_village_info() -> void:
	if _village_info_label == null:
		return
	var vp: Viewport = _viewport if _viewport != null and is_instance_valid(_viewport) else get_viewport()
	var vp_sz: Vector2 = vp.get_visible_rect().size if vp != null else Vector2(1280.0, 720.0)
	var margin: float = UiTheme.px(24.0)
	var base_size: Vector2 = Vector2(UiTheme.px(400.0), UiTheme.px(140.0))
	var fit: Vector2 = UiTheme.fit_rect(vp_sz, base_size, margin)
	var left: float = UiTheme.px(20.0)
	var top: float = UiTheme.px(210.0)
	if _quest_label != null:
		top = maxf(top, _quest_label.offset_bottom + UiTheme.px(8.0))
	if _build_list != null and _build_list.visible:
		var list_bottom: float = maxf(_build_list.offset_bottom, _build_list.position.y + _build_list.size.y)
		top = maxf(top, list_bottom + UiTheme.px(6.0))
	if _needs_box != null:
		var limit: float = _needs_box.position.y - UiTheme.px(6.0)
		fit.y = minf(fit.y, maxf(limit - top, UiTheme.px(40.0)))
	_village_info_label.offset_left = left
	_village_info_label.offset_right = left + fit.x
	_village_info_label.offset_top = top
	_village_info_label.offset_bottom = top + fit.y


## Имя/ID, население/потолок, склад, стража и последнее движение деревни.
## Скрыта, если рядом нет деревни или игрок вне её радиуса.
func _update_village_info_ui() -> void:
	if _village_info_label == null:
		return
	var village: Node = _village_ref
	if village != null and not is_instance_valid(village):
		_village_ref = null
		village = null
	if village == null:
		_apply_village_info("", false)
		return
	var center: Vector3 = Vector3.ZERO
	if village is Node3D:
		center = (village as Node3D).global_position
	if village.has_method("get_center"):
		center = village.call("get_center")
	var radius: float = 40.0
	if village.has_method("get_radius"):
		radius = maxf(float(village.call("get_radius")), 1.0)
	var player: Node = _player
	if player is Node3D:
		var d: float = (player as Node3D).global_position.distance_to(center)
		if d > radius * 1.6:
			_apply_village_info("", false)
			return
	var title: String = "Деревня"
	if village.has_method("get_village_name"):
		title = String(village.call("get_village_name"))
	var vid: String = ""
	if village.has_method("get_village_id"):
		vid = String(village.call("get_village_id"))
	elif village.get("village_id") != null:
		vid = String(village.get("village_id"))
	var head: String = title if vid == "" else "%s  ·  ID: %s" % [title, vid]

	var residents: int = _npc_residents
	var guards: int = _npc_guards
	var cap: int = 0
	if village.has_method("get_total_beds"):
		cap = int(village.call("get_total_beds"))
	if cap <= 0:
		cap = maxi(residents, 1)
	var pop_line: String = "Население: %d/%d  ·  стража: %d" % [residents, cap, guards]

	var stored: int = 0
	if village.has_method("get_storage_total"):
		stored = int(village.call("get_storage_total"))
	var storage_cap: int = 0
	if village.has_method("get_depot"):
		var depot: Variant = village.call("get_depot")
		if depot != null and is_instance_valid(depot) and depot.has_method("get_storage"):
			var inv: Variant = depot.call("get_storage")
			if inv != null and is_instance_valid(inv) and inv.has_method("get_capacity"):
				storage_cap = int(inv.call("get_capacity"))
	var store_line: String = ("Склад: %d/%d" % [stored, storage_cap]) if storage_cap > 0 else ("Склад: %d" % stored)

	var move_line: String = "Движение: тихо"
	if _village_growth_summary != "":
		move_line = "Движение: %s" % _village_growth_summary
	elif _village_growth_time != "":
		move_line = "Движение: выросла, %s" % _village_growth_time
	var lines: Array[String] = [head, pop_line, store_line, move_line]
	_apply_village_info("\n".join(lines), true)


func _apply_village_info(text: String, shown: bool) -> void:
	if _village_info_label == null:
		return
	if _village_info_label.visible != shown:
		_village_info_label.visible = shown
	if shown and text != "" and text != _village_info_last_text:
		_village_info_last_text = text
		_village_info_label.text = text


func _on_village_grew_record(_epoch_id: String, summary: String) -> void:
	var s: String = summary.strip_edges()
	_village_growth_summary = s if s != "" else "деревня выросла"
	_village_growth_time = WorldClock.get_full_text() if WorldClock != null else ""
	_layout_village_info()


func _on_player_respawned() -> void:
	_find_player()
	_refresh_caches(true)

## Строка активных эффектов еды и лекарств: под счётчиком FPS, справа.
func _build_effects_label() -> void:
	_effects_label = Label.new()
	_effects_label.anchor_left = 1.0
	_effects_label.anchor_right = 1.0
	_effects_label.offset_left = -UiTheme.px(520.0)
	_effects_label.offset_right = -UiTheme.px(20.0)
	_effects_label.offset_top = UiTheme.px(114.0)
	_effects_label.offset_bottom = UiTheme.px(138.0)
	_effects_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_effects_label.add_theme_font_size_override("font_size", UiTheme.fs(14))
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
	_fps_label.offset_left = -UiTheme.px(160.0)
	_fps_label.offset_right = -UiTheme.px(20.0)
	_fps_label.offset_top = UiTheme.px(142.0)
	_fps_label.offset_bottom = UiTheme.px(166.0)
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps_label.add_theme_font_size_override("font_size", UiTheme.fs(14))
	_fps_label.add_theme_constant_override("outline_size", 4)
	_fps_label.add_theme_color_override("font_outline_color", Color(0.9, 0.93, 0.88))
	_fps_label.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0))
	_fps_label.text = ""
	add_child(_fps_label)
	_layout_status_labels()


func _update_fps_ui() -> void:
	if _fps_label == null:
		return
	var text: String = "FPS: %d" % Engine.get_frames_per_second()
	if text != _fps_last_text:
		_fps_last_text = text
		_fps_label.text = text


## Подсказка по текущему заданию: что делать прямо сейчас. Слева, под полосками.
func _build_quest_panel() -> void:
	_quest_label = Label.new()
	_quest_label.anchor_left = 0.0
	_quest_label.anchor_right = 0.0
	_quest_label.anchor_top = 0.0
	_quest_label.anchor_bottom = 0.0
	_quest_label.offset_left = UiTheme.px(20.0)
	_quest_label.offset_right = UiTheme.px(420.0)
	_quest_label.offset_top = UiTheme.px(60.0)
	_quest_label.offset_bottom = UiTheme.px(200.0)
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_label.add_theme_font_size_override("font_size", UiTheme.fs(15))
	_quest_label.add_theme_constant_override("outline_size", 5)
	_quest_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
	_quest_label.modulate = Color(1.0, 0.94, 0.72)
	_quest_label.text = ""
	add_child(_quest_label)
	_layout_quest_label()


func _layout_quest_label() -> void:
	if _quest_label == null:
		return
	var vp: Viewport = _viewport if _viewport != null and is_instance_valid(_viewport) else get_viewport()
	var vp_sz: Vector2 = vp.get_visible_rect().size if vp != null else Vector2(1280.0, 720.0)
	var margin: float = UiTheme.px(24.0)
	var size: Vector2 = UiTheme.fit_rect(vp_sz, Vector2(UiTheme.px(400.0), UiTheme.px(140.0)), margin)
	var left: float = UiTheme.px(20.0)
	var top: float = UiTheme.px(60.0)
	_quest_label.offset_left = left
	_quest_label.offset_right = left + size.x
	_quest_label.offset_top = top
	_quest_label.offset_bottom = top + size.y


## Лог событий: 5 последних строк справа, под статусом/эффектами/FPS.
func _build_event_log() -> void:
	_event_log = EventLogScript.new()
	_event_log.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_event_log)
	_layout_event_log()


func _layout_event_log() -> void:
	if _event_log == null:
		return
	var vp: Viewport = _viewport if _viewport != null and is_instance_valid(_viewport) else get_viewport()
	var vp_sz: Vector2 = vp.get_visible_rect().size if vp != null else Vector2(1280.0, 720.0)
	var top: float = UiTheme.px(14.0)
	if _fps_label != null:
		top = _fps_label.offset_bottom + UiTheme.px(10.0)
	elif _village_label != null:
		top = _village_label.offset_bottom + UiTheme.px(10.0)
	_event_log.call("place_view", vp_sz, top)


func _update_quest_ui() -> void:
	if _quest_label == null or QuestManager == null:
		return
	var lines: Array[String] = QuestManager.get_tracker_lines(4)
	var text: String = "\n".join(lines)
	if text != _quest_last_text:
		_quest_last_text = text
		_quest_label.text = text


func _update_village_ui() -> void:
	if _village_label == null:
		return
	# Новое начало: пока колония не основана — вместо строки деревни показываем шаг колонии.
	if ColonyManager != null and not ColonyManager.is_colony_founded():
		_set_village_text("%s  ·  %s" % [ColonyManager.get_stage_title(), ColonyManager.get_status_text()])
		return
	var village: Node = _village_ref
	# Деревня может существовать только в колонии: пока её нет — показываем статус колонии.
	if village == null or not is_instance_valid(village):
		if ColonyManager != null:
			_set_village_text("%s  ·  %s" % [ColonyManager.get_stage_title(), ColonyManager.get_status_text()])
		else:
			_set_village_text("")
		return
	var title: String = "Деревня"
	if ColonyManager != null and ColonyManager.get_stage() >= ColonyManager.Stage.COLONY and ColonyManager.get_stage() < ColonyManager.Stage.VILLAGE:
		title = "Колония"
	if village.has_method("get_village_name"):
		title = String(village.call("get_village_name"))
	var villagers: int = _npc_villagers
	var stored: int = 0
	if village.has_method("get_storage_total"):
		stored = int(village.call("get_storage_total"))
	var text: String = "%s  ·  жителей племени: %d  ·  на складе: %d" % [title, villagers, stored]
	if village.has_method("get_burning_huts"):
		var burning: int = int(village.call("get_burning_huts"))
		if burning > 0:
			text += "  ·  ПОДЖОГ: %d" % burning
	if WorldClock != null:
		text += "  ·  %s" % WorldClock.get_full_text()
	if Weather != null:
		text += "  ·  %s" % Weather.get_text()
	_set_village_text(text)


func _set_village_text(text: String) -> void:
	if text == _village_last_text:
		return
	_village_last_text = text
	_village_label.text = text


func _update_effects_ui() -> void:
	if _effects_label == null:
		return
	var text: String = ""
	var fx: Node = null
	if _player != null and is_instance_valid(_player):
		var v: Variant = _player.get("effects")
		if v is Node:
			fx = v as Node
	if fx != null and is_instance_valid(fx):
		var ids: Array = fx.call("get_active_ids") if fx.has_method("get_active_ids") else []
		if not ids.is_empty():
			var parts: Array[String] = []
			for id in ids:
				var key: StringName = StringName(str(id))
				var title: String = str(ItemDB.get_item_name(key)) if ItemDB != null else str(id)
				if title == "":
					title = str(id)
				var remaining: int = int(ceil(float(fx.call("get_remaining", key))))
				parts.append("%s %dс" % [title, remaining])
			text = "Эффекты: " + ", ".join(parts)
	if text != _effects_last_text:
		_effects_last_text = text
		_effects_label.text = text


func _build_fishing_bar() -> void:
	var bar: ProgressBar = ProgressBar.new()
	bar.name = "FishingBar"
	bar.anchor_left = 0.5
	bar.anchor_right = 0.5
	bar.anchor_top = 0.5
	bar.anchor_bottom = 0.5
	bar.offset_left = -UiTheme.px(90.0)
	bar.offset_right = UiTheme.px(90.0)
	bar.offset_top = UiTheme.px(166.0)
	bar.offset_bottom = UiTheme.px(180.0)
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.step = 0.01
	bar.value = 0.0
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.visible = false
	bar.add_theme_stylebox_override("background", UiTheme.style("Bar_Health_0", 8))
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = Color(0.45, 0.85, 0.95)
	fill.set_corner_radius_all(int(UiTheme.px(4.0)))
	fill.set_content_margin_all(-UiTheme.px(3.0))
	bar.add_theme_stylebox_override("fill", fill)
	_fishing_bar = bar
	add_child(bar)


func _build_message_label() -> void:
	_message_label = Label.new()
	_message_label.position = Vector2(UiTheme.px(340.0), UiTheme.px(80.0))
	_message_label.size = Vector2(UiTheme.px(600.0), UiTheme.px(50.0))
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.add_theme_font_size_override("font_size", UiTheme.fs(26))
	_message_label.add_theme_constant_override("outline_size", 6)
	_message_label.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.08))
	_message_label.visible = false
	add_child(_message_label)


func _build_needs_panel() -> void:
	_needs_box = VBoxContainer.new()
	_needs_box.position = Vector2(UiTheme.px(12.0), UiTheme.px(548.0))
	_needs_box.size = Vector2(UiTheme.px(280.0), UiTheme.px(176.0))
	_needs_box.add_theme_constant_override("separation", int(UiTheme.px(3.0)))
	# Кремовая подложка из набора Cozy Pixel UI: светлый текст «Здоровье 43» на ней читается.
	var bg: Panel = Panel.new()
	bg.show_behind_parent = true
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_theme_stylebox_override("panel", UiTheme.style("Panel_Inset", 16))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.offset_left = -UiTheme.px(10.0)
	bg.offset_top = -UiTheme.px(8.0)
	bg.offset_right = UiTheme.px(10.0)
	bg.offset_bottom = UiTheme.px(8.0)
	_needs_bg = bg
	_needs_box.add_child(bg)
	add_child(_needs_box)
	_add_need_row(&"health", "Здоровье", Color("#D9534F"))
	_add_need_row(&"hunger", "Голод", Color("#D9A441"))
	_add_need_row(&"oxygen", "Кислород", Color("#4FA3D9"))
	_layout_needs_panel()


func _layout_needs_panel() -> void:
	if _needs_box == null:
		return
	var vp: Viewport = get_viewport()
	var vp_sz: Vector2 = vp.get_visible_rect().size if vp != null else Vector2(1280.0, 720.0)
	var box_size: Vector2 = Vector2(UiTheme.px(280.0), UiTheme.px(176.0))
	_needs_box.size = UiTheme.fit_rect(vp_sz, box_size, UiTheme.px(24.0))
	_needs_box.position = Vector2(UiTheme.px(12.0), vp_sz.y - _needs_box.size.y - UiTheme.px(4.0))


func _add_need_row(key: StringName, title: String, color: Color) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", int(UiTheme.px(8.0)))
	_needs_box.add_child(row)

	var label: Label = Label.new()
	label.custom_minimum_size = Vector2(UiTheme.px(122.0), UiTheme.px(22.0))
	label.add_theme_font_size_override("font_size", UiTheme.fs(15))
	label.add_theme_color_override("font_color", _need_label_color(UiTheme.palette()))
	label.text = "%s 100" % title
	row.add_child(label)

	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(UiTheme.px(126.0), UiTheme.px(16.0))
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.step = 0.1
	bar.show_percentage = false

	# Кремовая рамка и пустая часть полосы из набора Cozy Pixel UI, цвет — свой.
	bar.add_theme_stylebox_override("background", UiTheme.style("Bar_Health_0", 8))
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(int(UiTheme.px(4.0)))
	fill.set_content_margin_all(-UiTheme.px(3.0))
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
	_tint_hud_label(_village_info_label, pal, night)
	_tint_hud_label(_effects_label, pal, night)
	_tint_hud_label(_quest_label, pal, night)
	_tint_hud_label(_siege_label, pal, night)
	_tint_hud_label(_message_label, pal, night)
	_tint_hud_label(prompt_label, pal, night)
	_build_last_text = ""
	_build_last_color = Color(0, 0, 0, 0)
	_tint_hud_label(_build_label, pal, night)
	if _event_log != null and _event_log.has_method("apply_theme"):
		_event_log.call("apply_theme")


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
	_npc_cache_timer = maxf(0.0, _npc_cache_timer - delta)
	if _ui_refresh_timer <= 0.0:
		_ui_refresh_timer = TICK_SEC
		_tick()


func _tick() -> void:
	_refresh_caches(false)
	_update_needs_ui()
	_update_build_ui()
	_update_village_ui()
	_update_village_info_ui()
	_update_effects_ui()
	_update_quest_ui()
	_update_siege_ui()
	_update_fps_ui()


func _refresh_caches(force: bool) -> void:
	if get_tree() == null:
		return
	var frame: int = Engine.get_process_frames()
	if not force and frame == _last_scan_frame:
		return
	_last_scan_frame = frame
	var player: Node = _player
	if player == null or not is_instance_valid(player):
		_player = get_tree().get_first_node_in_group("player") as Actor
	var village: Node = _village_ref
	if village == null or not is_instance_valid(village):
		_village_ref = get_tree().get_first_node_in_group("village")
	var manager: BuildManager = _build_manager
	if manager == null or not is_instance_valid(manager):
		_build_manager = get_tree().get_first_node_in_group("build_manager") as BuildManager
	if not force and _npc_cache_timer > 0.0:
		return
	_npc_cache_timer = NPC_CACHE_TTL
	var residents: int = 0
	var villagers: int = 0
	var guards: int = 0
	var npcs: Array[Node] = get_tree().get_nodes_in_group("npc")
	for node in npcs:
		if node == null or not is_instance_valid(node):
			continue
		if not (node is Npc):
			continue
		var npc: Npc = node as Npc
		if npc.faction == "tribe":
			residents += 1
			if npc is Node3D:
				villagers += 1
			if npc.role == "guard" or npc.job == "guard":
				guards += 1
	_npc_residents = residents
	_npc_villagers = villagers
	_npc_guards = guards


func _update_needs_ui() -> void:
	if _player == null or _player.needs == null:
		return
	var n: NeedsComponent = _player.needs
	_set_need(&"health", n.health, n.max_health)
	_set_need(&"hunger", n.hunger, n.max_hunger)
	_set_need(&"oxygen", n.oxygen, n.max_oxygen)


func _set_need(key: StringName, value: float, maximum: float) -> void:
	var bar: ProgressBar = _need_bars.get(key, null)
	var label: Label = _need_labels.get(key, null)
	if bar == null or label == null:
		return
	bar.max_value = maximum
	bar.value = value
	var text: String = "%s %d" % [String(_need_titles.get(key, "")), int(round(value))]
	if label.text != text:
		label.text = text


func _find_player() -> void:
	if get_tree() == null:
		return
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


func _on_fishing_state(state: int, charge: float) -> void:
	if _fishing_bar == null:
		return
	if state == 1:
		_fishing_bar.visible = true
		_fishing_bar.value = clampf(charge, 0.0, 1.0)
		return
	if state == 3:
		_fishing_bar.visible = true
		_fishing_bar.value = 0.0
		return
	_fishing_bar.visible = false
	_fishing_bar.value = 0.0


func _on_fishing_bite() -> void:
	_show_message("Клюёт!", Color(1.0, 0.9, 0.3))


func _on_tool_broken(item_id: StringName) -> void:
	_show_message("Инструмент сломался: %s" % ItemDB.get_item_name(item_id), Color(1.0, 0.72, 0.62))


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"creative"):
		return
	GameRules.set_creative(not GameRules.is_creative())
	Events.notice.emit("Креатив: вкл" if GameRules.is_creative() else "Креатив: выкл")
	get_viewport().set_input_as_handled()


func _on_skill_level_changed(skill_id: StringName, level: int) -> void:
	_show_message("Навык повышен: %s — уровень %d" % [SkillDB.get_skill_name(skill_id), level], Color(0.8, 1.0, 0.75))
