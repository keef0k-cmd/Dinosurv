extends Control
## Лог последних событий: 5 строк, обновляется только по сигналам Events.

const MAX_LINES: int = 5
const ROW_H_BASE: float = 24.0
const PAD_X_BASE: float = 8.0
const PAD_Y_BASE: float = 8.0
const FONT_BASE: int = 14
const WIDTH_BASE: float = 380.0
const BuildData := preload("res://data/build/build_data.gd")

var _lines: Array[String] = []
var _rows: Array[Label] = []
var _bg: Panel = null
var _box: VBoxContainer = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	_connect_events()


func _exit_tree() -> void:
	_disconnect_events()


func _build() -> void:
	_bg = Panel.new()
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.show_behind_parent = true
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)
	var pad_x: float = UiTheme.px(PAD_X_BASE)
	var pad_y: float = UiTheme.px(PAD_Y_BASE)
	_box = VBoxContainer.new()
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_box.offset_left = pad_x
	_box.offset_right = -pad_x
	_box.offset_top = pad_y
	_box.offset_bottom = -pad_y
	_box.add_theme_constant_override("separation", int(UiTheme.px(2.0)))
	add_child(_box)
	_rows.clear()
	for i in range(MAX_LINES):
		var row: Label = Label.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.custom_minimum_size = Vector2(UiTheme.px(WIDTH_BASE) - pad_x * 2.0, UiTheme.px(ROW_H_BASE))
		row.add_theme_font_size_override("font_size", UiTheme.fs(FONT_BASE))
		row.add_theme_constant_override("outline_size", 3)
		row.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.08))
		row.clip_text = true
		row.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		row.text = ""
		_box.add_child(row)
		_rows.append(row)
	apply_theme()


func apply_theme() -> void:
	if _bg != null:
		_bg.add_theme_stylebox_override("panel", UiTheme.style("Panel_Inset", 16))
	var pal: Dictionary = UiTheme.palette()
	var color: Color = Color(pal["font"])
	for row in _rows:
		if row == null:
			continue
		row.add_theme_color_override("font_color", color)


func place_view(vp_sz: Vector2, top: float) -> void:
	var pad: float = UiTheme.px(20.0)
	var w: float = minf(UiTheme.px(WIDTH_BASE), maxf(UiTheme.px(160.0), vp_sz.x - pad * 2.0))
	var h: float = UiTheme.px(ROW_H_BASE) * float(MAX_LINES) + UiTheme.px(PAD_Y_BASE) * 2.0 + UiTheme.px(4.0)
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = -pad - w
	offset_right = -pad
	offset_top = top
	offset_bottom = top + h


func add_event(text: String) -> void:
	var s: String = text.strip_edges()
	if s.is_empty():
		return
	_lines.append(s)
	while _lines.size() > MAX_LINES:
		_lines.remove_at(0)
	_refresh()


func get_lines() -> Array[String]:
	var out: Array[String] = []
	for line in _lines:
		out.append(line)
	return out


func get_rows_text() -> Array[String]:
	var out: Array[String] = []
	for row in _rows:
		if row != null and row.text != "":
			out.append(row.text)
	return out


func _refresh() -> void:
	for i in range(_rows.size()):
		var row: Label = _rows[i]
		if row == null:
			continue
		row.text = _lines[i] if i < _lines.size() else ""


func _connect_events() -> void:
	if not Events.trade_completed.is_connected(_on_trade_completed):
		Events.trade_completed.connect(_on_trade_completed)
	if not Events.building_removed.is_connected(_on_building_removed):
		Events.building_removed.connect(_on_building_removed)
	if not Events.quest_completed.is_connected(_on_quest_completed):
		Events.quest_completed.connect(_on_quest_completed)
	if not Events.creature_killed.is_connected(_on_creature_killed):
		Events.creature_killed.connect(_on_creature_killed)
	if not Events.village_grew.is_connected(_on_village_grew):
		Events.village_grew.connect(_on_village_grew)
	if not Events.epoch_changed.is_connected(_on_epoch_changed):
		Events.epoch_changed.connect(_on_epoch_changed)


func _disconnect_events() -> void:
	if Events.trade_completed.is_connected(_on_trade_completed):
		Events.trade_completed.disconnect(_on_trade_completed)
	if Events.building_removed.is_connected(_on_building_removed):
		Events.building_removed.disconnect(_on_building_removed)
	if Events.quest_completed.is_connected(_on_quest_completed):
		Events.quest_completed.disconnect(_on_quest_completed)
	if Events.creature_killed.is_connected(_on_creature_killed):
		Events.creature_killed.disconnect(_on_creature_killed)
	if Events.village_grew.is_connected(_on_village_grew):
		Events.village_grew.disconnect(_on_village_grew)
	if Events.epoch_changed.is_connected(_on_epoch_changed):
		Events.epoch_changed.disconnect(_on_epoch_changed)


func _name_of(item_id: StringName) -> String:
	if ItemDB != null and ItemDB.has_item(item_id):
		var n: String = String(ItemDB.get_item_name(item_id))
		if n != "":
			return n
	var el: Dictionary = BuildData.get_element(item_id)
	if not el.is_empty():
		var title: String = String(el.get("title", ""))
		if title != "":
			return title
	return String(item_id)


func _building_name(building: Node) -> String:
	if building == null or not is_instance_valid(building):
		return ""
	var raw_id: String = ""
	if building.has_meta("origin_item_id"):
		raw_id = String(building.get_meta("origin_item_id"))
	if raw_id == "" and "piece_id" in building:
		var pid: Variant = building.get("piece_id")
		if pid != null:
			raw_id = String(pid)
	if raw_id == "" and building.has_meta("origin_build_id"):
		raw_id = String(building.get_meta("origin_build_id"))
	if raw_id == "":
		return ""
	return _name_of(StringName(raw_id))


func _on_trade_completed(_npc: Node, item_id: StringName, count: int, bought: bool) -> void:
	var title: String = _name_of(item_id)
	var body: String = ("Куплено: %s ×%d" % [title, count]) if bought else ("Продано: %s ×%d" % [title, count])
	add_event(body)


func _on_building_removed(building: Node) -> void:
	var title: String = _building_name(building)
	if title == "":
		title = "постройка"
	add_event("Снесено: %s" % title)


func _on_quest_completed(quest_id: String) -> void:
	var title: String = quest_id
	if QuestManager != null:
		var q: Dictionary = QuestManager.get_quest(quest_id)
		if not q.is_empty():
			title = String(q.get("name", quest_id))
	add_event("Задание выполнено: %s" % title)


func _on_creature_killed(creature_id: StringName, _killer: Node) -> void:
	var title: String = String(creature_id)
	if CreatureDB != null:
		title = String(CreatureDB.get_creature_name(creature_id))
	add_event("Убито существо: %s" % title)


func _on_village_grew(_epoch_id: String, summary: String) -> void:
	var s: String = summary.strip_edges()
	add_event("Деревня выросла: %s" % s if s != "" else "Деревня выросла")


func _on_epoch_changed(_epoch_id: String, _epoch_index: int, epoch_name: String) -> void:
	add_event("Новая эпоха: %s" % epoch_name)
