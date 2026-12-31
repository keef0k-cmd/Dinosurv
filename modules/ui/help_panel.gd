class_name HelpPanel
extends CanvasLayer

const ACTION_LABELS: Array = [
	[&"move_up", "Вверх"],
	[&"move_down", "Вниз"],
	[&"move_left", "Влево"],
	[&"move_right", "Вправо"],
	[&"attack", "Удар / использовать"],
	[&"interact", "Взаимодействие"],
	[&"repair", "Починить"],
	[&"inventory", "Инвентарь"],
	[&"craft", "Крафт"],
	[&"craft_hit", "Удар по наковальне"],
	[&"jump", "Прыжок"],
	[&"dive", "Нырять"],
	[&"sprint", "Бег"],
	[&"eat", "Съесть"],
	[&"build", "Строительство"],
	[&"skills", "Навыки"],
	[&"quests", "Задания"],
	[&"quick_save", "Сохранить"],
	[&"quick_load", "Загрузить"],
	[&"help", "Памятка"],
]

const OTHER_GROUPS: Array[String] = [
	"inventory_panel", "storage_panel", "crafting_menu", "skills_panel",
	"pause_menu", "quest_panel", "dialog_panel", "trade_panel", "main_menu",
	"map_panel",
]

var _root: Control = null
var _panel: PanelContainer = null
var _scroll: ScrollContainer = null
var _lines_label: Label = null
var _open: bool = false


func _ready() -> void:
	layer = 35
	add_to_group("help_panel")
	visible = false
	_build_ui()
	UiTheme.apply_window(_root)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _panel == null or _scroll == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size.x = maxf(UiTheme.fit_rect(vp, Vector2(UiTheme.px(620), 0.0)).x, 240.0)
	_scroll.custom_minimum_size = Vector2(minf(UiTheme.px(420), _panel.custom_minimum_size.x - 2.0 * UiTheme.px(24)), UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(480)))


static func key_text(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "—"
	var parts: Array[String] = []
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var kev: InputEventKey = ev as InputEventKey
			var code: int = kev.keycode if kev.keycode != 0 else kev.physical_keycode
			parts.append(OS.get_keycode_string(code) if code != 0 else kev.as_text())
		elif ev is InputEventMouseButton:
			var mev: InputEventMouseButton = ev as InputEventMouseButton
			if mev.button_index == MOUSE_BUTTON_LEFT:
				parts.append("ЛКМ")
			elif mev.button_index == MOUSE_BUTTON_RIGHT:
				parts.append("ПКМ")
			elif mev.button_index == MOUSE_BUTTON_MIDDLE:
				parts.append("СКМ")
			else:
				parts.append(mev.as_text())
	if parts.is_empty():
		return "—"
	return " / ".join(parts)


static func multiline() -> String:
	GameInput.ensure_defaults()
	var lines: Array[String] = []
	for entry in ACTION_LABELS:
		var action: StringName = entry[0]
		var label: String = entry[1]
		lines.append("%s — %s" % [label, key_text(action)])
	lines.append("")
	lines.append("С чего начать")
	var hints: Dictionary = load("res://data/guide/guide_data.gd").new().get_hints()
	for key in hints:
		var h: Dictionary = hints[key]
		lines.append("%s — %s" % [String(h.get("title", "")), String(h.get("body", ""))])
	return "\n".join(lines)


static func single_line() -> String:
	GameInput.ensure_defaults()
	var parts: Array[String] = []
	for entry in ACTION_LABELS:
		var action: StringName = entry[0]
		var label: String = entry[1]
		parts.append("%s — %s" % [label, key_text(action)])
	parts.append("ESC — пауза")
	return " · ".join(parts)


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.35)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(UiTheme.px(620), 0)
	center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 18)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title: Label = Label.new()
	title.text = "Управление"
	title.add_theme_font_size_override("font_size", UiTheme.fs(24))
	vbox.add_child(title)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_scroll.custom_minimum_size = Vector2(UiTheme.px(420), UiTheme.px(480))
	vbox.add_child(_scroll)

	_lines_label = Label.new()
	_lines_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lines_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lines_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	_scroll.add_child(_lines_label)

	var footer: Label = Label.new()
	footer.text = "F1 / Esc — закрыть"
	footer.add_theme_font_size_override("font_size", UiTheme.fs(12))
	footer.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(footer)


func is_open() -> bool:
	return _open


func _refresh() -> void:
	GameInput.ensure_defaults()
	_lines_label.text = multiline()


func _is_other_menu_open() -> bool:
	for group in OTHER_GROUPS:
		for node in get_tree().get_nodes_in_group(group):
			if node is CanvasLayer and (node as CanvasLayer).visible:
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"help"):
		if not _open and _is_other_menu_open():
			return
		_set_open(not _open)
		get_viewport().set_input_as_handled()
		return
	if _open and event.is_action_pressed(&"ui_cancel"):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _set_open(value: bool) -> void:
	_open = value
	visible = _open
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if rig != null:
		if _open:
			rig.hold_ui(self)
		else:
			rig.release_ui(self)
	if _open:
		_refresh()
