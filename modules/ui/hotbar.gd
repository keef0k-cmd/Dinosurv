class_name Hotbar
extends CanvasLayer
## Хотбар на 9 слотов внизу экрана. Клавиши 1–9 — выбор слота.
## Показывает предмет «в руках» и его состояние (количество, прочность, качество).

const SLOT_COUNT: int = 9
const SLOT_WIDTH: float = 72.0
const SLOT_HEIGHT: float = 72.0
const SLOT_SEPARATION: int = 6

var _root: Control = null
var _bar: HBoxContainer = null
var _selected_label: Label = null
var _slots_ui: Array = []
var _selected_index: int = 0
var _player: Actor = null

var _style_normal: StyleBox = null
var _style_selected: StyleBox = null


func _ready() -> void:
	layer = 10
	add_to_group("hotbar")
	_build_styles()
	_build_ui()
	Events.inventory_changed.connect(_refresh)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor
	if _player != null and is_instance_valid(_player):
		_refresh()


# ---------------------------------------------------------------- Публичное API

func get_selected_index() -> int:
	return _selected_index


func set_selected_index(index: int) -> void:
	_selected_index = clampi(index, 0, SLOT_COUNT - 1)
	_refresh()


func get_selected_item_id() -> StringName:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _player == null or _player.inventory == null:
		return &""
	var slot: Dictionary = _player.inventory.get_slot(_selected_index)
	if slot.is_empty():
		return &""
	return slot["id"]


# ---------------------------------------------------------------- UI

func _build_styles() -> void:
	_style_normal = UiTheme.slot_style()
	_style_selected = UiTheme.slot_selected_style()


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var total_width: float = float(SLOT_COUNT) * SLOT_WIDTH + float(SLOT_COUNT - 1) * float(SLOT_SEPARATION)
	var half_width: float = total_width * 0.5

	_selected_label = Label.new()
	_selected_label.anchor_left = 0.5
	_selected_label.anchor_right = 0.5
	_selected_label.anchor_top = 1.0
	_selected_label.anchor_bottom = 1.0
	_selected_label.offset_left = -half_width
	_selected_label.offset_right = half_width
	_selected_label.offset_top = -(SLOT_HEIGHT + 16.0 + 34.0)
	_selected_label.offset_bottom = -(SLOT_HEIGHT + 16.0 + 4.0)
	_selected_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_selected_label.add_theme_font_size_override("font_size", 16)
	_selected_label.add_theme_constant_override("outline_size", 5)
	_selected_label.add_theme_color_override("font_outline_color", Color(0.06, 0.06, 0.07))
	_selected_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_selected_label)

	_bar = HBoxContainer.new()
	_bar.anchor_left = 0.5
	_bar.anchor_right = 0.5
	_bar.anchor_top = 1.0
	_bar.anchor_bottom = 1.0
	_bar.offset_left = -half_width
	_bar.offset_right = half_width
	_bar.offset_top = -(SLOT_HEIGHT + 16.0)
	_bar.offset_bottom = -16.0
	_bar.add_theme_constant_override("separation", SLOT_SEPARATION)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_bar)

	_slots_ui.clear()
	for i in range(SLOT_COUNT):
		_bar.add_child(_build_slot(i))


func _build_slot(index: int) -> Panel:
	var panel: Panel = Panel.new()
	panel.custom_minimum_size = Vector2(SLOT_WIDTH, SLOT_HEIGHT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _style_normal)

	var key_label: Label = Label.new()
	key_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	key_label.position = Vector2(6.0, 2.0)
	key_label.text = str(index + 1)
	key_label.add_theme_font_size_override("font_size", 12)
	key_label.add_theme_color_override("font_color", Color(UiTheme.FONT_SOFT))
	key_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(key_label)

	var name_label: Label = Label.new()
	name_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	name_label.offset_left = 4.0
	name_label.offset_right = -4.0
	name_label.offset_top = 18.0
	name_label.offset_bottom = -18.0
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.max_lines_visible = 2
	name_label.add_theme_font_size_override("font_size", 12)
	name_label.add_theme_color_override("font_color", Color(UiTheme.FONT))
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(name_label)

	var count_label: Label = Label.new()
	count_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	count_label.offset_left = 4.0
	count_label.offset_right = -6.0
	count_label.offset_top = -20.0
	count_label.offset_bottom = -2.0
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.add_theme_font_size_override("font_size", 12)
	count_label.add_theme_color_override("font_color", Color(UiTheme.FONT))
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(count_label)

	_slots_ui.append({"panel": panel, "name": name_label, "count": count_label, "key": key_label})
	return panel


## Перестроить стили и цвета под текущую тему (вызывает UiTheme.reapply_all).
func apply_theme() -> void:
	_build_styles()
	var pal: Dictionary = UiTheme.palette()
	for i in range(_slots_ui.size()):
		var ui: Dictionary = _slots_ui[i]
		var panel: Panel = ui["panel"]
		panel.add_theme_stylebox_override("panel", _style_selected if i == _selected_index else _style_normal)
		var name_label: Label = ui["name"]
		name_label.add_theme_color_override("font_color", pal["font"])
		var count_label: Label = ui["count"]
		count_label.add_theme_color_override("font_color", pal["font"])
		var key_label: Label = ui["key"]
		key_label.add_theme_color_override("font_color", pal["font_soft"])


# ---------------------------------------------------------------- Обновление

func _refresh() -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
		if _player == null:
			return
	if _player.inventory == null:
		return

	for i in range(_slots_ui.size()):
		var ui: Dictionary = _slots_ui[i]
		var panel: Panel = ui["panel"]
		var name_label: Label = ui["name"]
		var count_label: Label = ui["count"]

		panel.add_theme_stylebox_override(
			"panel",
			_style_selected if i == _selected_index else _style_normal
		)

		var slot: Dictionary = _player.inventory.get_slot(i)
		if slot.is_empty():
			name_label.text = ""
			count_label.text = ""
			continue

		var id: StringName = slot["id"]
		name_label.text = ItemDB.get_item_name(id)
		if ItemDB.is_tool(id):
			var data: Dictionary = slot.get("data", {})
			var dur: int = int(data.get("durability", 0))
			var max_dur: int = maxi(1, ItemDB.get_max_durability(id))
			count_label.text = "%d/%d" % [dur, max_dur]
		else:
			count_label.text = "×%d" % int(slot.get("count", 1))

	_update_selected_label()


func _update_selected_label() -> void:
	if _selected_label == null:
		return
	var idx: int = _selected_index
	if _player == null or _player.inventory == null:
		_selected_label.text = "Слот %d пуст" % (idx + 1)
		return
	var slot: Dictionary = _player.inventory.get_slot(idx)
	if slot.is_empty():
		_selected_label.text = "Слот %d пуст  •  1–9 — выбор слота" % (idx + 1)
		return
	var id: StringName = slot["id"]
	if ItemDB.is_tool(id):
		var data: Dictionary = slot.get("data", {})
		var dur: int = int(data.get("durability", 0))
		var max_dur: int = maxi(1, ItemDB.get_max_durability(id))
		var q: int = int(data.get("quality", 0))
		_selected_label.text = "В руке: %s  %d/%d  •  качество %d%%" % [
			ItemDB.get_item_name(id), dur, max_dur, q
		]
	else:
		_selected_label.text = "В руке: %s ×%d" % [
			ItemDB.get_item_name(id), int(slot.get("count", 1))
		]


# ---------------------------------------------------------------- Ввод

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _player != null and _player.has_method("is_build_mode") and bool(_player.call("is_build_mode")):
		return
	if not (event is InputEventKey):
		return
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if rig != null and rig.is_ui_mode():
		return
	var key: InputEventKey = event as InputEventKey
	if not key.pressed or key.echo:
		return
	var code: int = key.physical_keycode
	if code == 0:
		code = key.keycode
	if code >= KEY_1 and code <= KEY_9:
		set_selected_index(code - KEY_1)
		get_viewport().set_input_as_handled()
