extends CanvasLayer

const GRID_N: int = 97
const HALF: int = 48
const STEP: float = 10.0
const CELL_PX: float = 4.0
const MAP_PX: float = GRID_N * CELL_PX
const FOG_RADIUS: int = 8
const MAX_FOG_CELLS: int = 40000
const COLOR_CACHE_MAX: int = 16384
const PICK_RADIUS: float = 8.0
const PAD_L: float = 44.0
const PAD_B: float = 20.0
const SHADE_LEVELS: int = 9
const SHADE_DARK: float = 0.70
const SHADE_LIGHT: float = 1.16
const FOG_COLOR: Color = Color(0.08, 0.09, 0.1, 1.0)
const GRASS_COLOR: Color = Color(0.36, 0.56, 0.26, 1.0)
const BIOME_COLORS: Dictionary = {
	"grass": Color(0.36, 0.56, 0.26, 1.0),
	"forest": Color(0.17, 0.36, 0.19, 1.0),
	"dirt": Color(0.52, 0.42, 0.30, 1.0),
	"sand": Color(0.82, 0.76, 0.52, 1.0),
	"stone": Color(0.55, 0.56, 0.58, 1.0),
	"snow": Color(0.90, 0.93, 0.96, 1.0),
	"water": Color(0.15, 0.35, 0.58, 1.0),
	"river": Color(0.22, 0.48, 0.66, 1.0),
}
const OTHER_GROUPS: Array[String] = ["inventory_panel", "storage_panel", "crafting_menu", "skills_panel", "pause_menu", "help_panel", "quest_panel", "dialog_panel", "trade_panel", "main_menu"]
const RACE_COLORS: Dictionary = {
	"marsh": Color(0.45, 0.66, 0.38, 1.0),
	"mountain": Color(0.72, 0.52, 0.38, 1.0),
	"forest": Color(0.26, 0.52, 0.24, 1.0),
	"coast": Color(0.35, 0.62, 0.82, 1.0),
}
const RACE_COLOR_DEFAULT: Color = Color(0.80, 0.72, 0.42, 1.0)
const REP_HOSTILE_COLOR: Color = Color(0.88, 0.22, 0.22, 1.0)
const REP_NEUTRAL_COLOR: Color = Color(0.80, 0.80, 0.80, 1.0)
const REP_FRIENDLY_COLOR: Color = Color(0.95, 0.80, 0.25, 1.0)
const REP_ALLY_COLOR: Color = Color(0.35, 0.85, 0.45, 1.0)
const REP_HOSTILE_SIGN: String = "!"
const REP_NEUTRAL_SIGN: String = "~"
const REP_FRIENDLY_SIGN: String = "+"
const REP_ALLY_SIGN: String = "*"

var _root: Control = null
var _panel: PanelContainer = null
var _player_label: Label = null
var _map_wrap: Control = null
var _map_view: TextureRect = null
var _list_title: Label = null
var _hint_label: Label = null
var _list_box: VBoxContainer = null
var _list_btns: Array[Button] = []
var _teleport_btn: Button = null
var _delete_btn: Button = null
var _form: PanelContainer = null
var _name_edit: LineEdit = null
var _x_spin: SpinBox = null
var _z_spin: SpinBox = null

var _open: bool = false
var _image: Image = null
var _map_texture: ImageTexture = null
var _origin: Vector2i = Vector2i.ZERO
var _fog: Dictionary = {}
var _waypoints: Array[Dictionary] = []
static var _color_cache: Dictionary = {}
static var _cache_seed: int = -1

var _selected: int = -1


func _ready() -> void:
	layer = 18
	visible = false
	add_to_group("map_panel")
	GameInput.ensure_defaults()
	_build_ui()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)
	if not get_viewport().size_changed.is_connected(_on_viewport_size_changed):
		get_viewport().size_changed.connect(_on_viewport_size_changed)
	if not Events.player_respawned.is_connected(_on_player_respawned):
		Events.player_respawned.connect(_on_player_respawned)
	if not Events.game_loaded.is_connected(_on_game_loaded):
		Events.game_loaded.connect(_on_game_loaded)


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.42)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(UiTheme.px(900.0), UiTheme.px(520.0))
	center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 12)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)

	var title: Label = Label.new()
	title.text = "Карта мира"
	title.add_theme_font_size_override("font_size", UiTheme.fs(24))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	_player_label = Label.new()
	_player_label.add_theme_font_size_override("font_size", UiTheme.fs(15))
	header.add_child(_player_label)

	var close_btn: Button = Button.new()
	close_btn.text = "Закрыть"
	close_btn.custom_minimum_size = Vector2(UiTheme.px(120.0), UiTheme.px(34.0))
	close_btn.pressed.connect(_on_close_pressed)
	header.add_child(close_btn)

	var body: HBoxContainer = HBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(body)

	_map_wrap = Control.new()
	_map_wrap.custom_minimum_size = Vector2(UiTheme.px(PAD_L) + MAP_PX, MAP_PX + UiTheme.px(PAD_B))
	_map_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(_map_wrap)

	_map_view = TextureRect.new()
	_map_view.position = Vector2(UiTheme.px(PAD_L), 0.0)
	_map_view.size = Vector2(MAP_PX, MAP_PX)
	_map_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_view.stretch_mode = TextureRect.STRETCH_SCALE
	_map_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_map_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_map_view.gui_input.connect(_on_map_gui_input)
	_map_wrap.add_child(_map_view)

	var right: VBoxContainer = VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(right)

	_list_title = Label.new()
	_list_title.text = "Метки (ПКМ по карте — новая метка)"
	_list_title.add_theme_font_size_override("font_size", UiTheme.fs(16))
	_list_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_list_title)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0.0, UiTheme.px(120.0))
	right.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.add_theme_constant_override("separation", 6)
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list_box)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	right.add_child(actions)

	_teleport_btn = Button.new()
	_teleport_btn.text = "Телепорт"
	_teleport_btn.custom_minimum_size = Vector2(UiTheme.px(150.0), UiTheme.px(38.0))
	_teleport_btn.pressed.connect(_on_teleport_pressed)
	actions.add_child(_teleport_btn)

	_delete_btn = Button.new()
	_delete_btn.text = "Удалить"
	_delete_btn.custom_minimum_size = Vector2(UiTheme.px(150.0), UiTheme.px(38.0))
	_delete_btn.pressed.connect(_on_delete_pressed)
	actions.add_child(_delete_btn)

	_form = PanelContainer.new()
	_form.visible = false
	right.add_child(_form)

	var fm: MarginContainer = MarginContainer.new()
	fm.add_theme_constant_override("margin_left", 10)
	fm.add_theme_constant_override("margin_top", 8)
	fm.add_theme_constant_override("margin_right", 10)
	fm.add_theme_constant_override("margin_bottom", 8)
	_form.add_child(fm)

	var fv: VBoxContainer = VBoxContainer.new()
	fv.add_theme_constant_override("separation", 6)
	fm.add_child(fv)

	var form_title: Label = Label.new()
	form_title.text = "Новая метка"
	form_title.add_theme_font_size_override("font_size", UiTheme.fs(18))
	fv.add_child(form_title)

	var name_row: HBoxContainer = HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	fv.add_child(name_row)

	var name_lbl: Label = Label.new()
	name_lbl.text = "Название"
	name_lbl.custom_minimum_size = Vector2(UiTheme.px(90.0), 0)
	name_row.add_child(name_lbl)

	_name_edit = LineEdit.new()
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(_name_edit)

	var coords_row: HBoxContainer = HBoxContainer.new()
	coords_row.add_theme_constant_override("separation", 8)
	fv.add_child(coords_row)

	var x_lbl: Label = Label.new()
	x_lbl.text = "X"
	coords_row.add_child(x_lbl)

	_x_spin = SpinBox.new()
	_x_spin.min_value = -100000.0
	_x_spin.max_value = 100000.0
	_x_spin.step = 1.0
	_x_spin.custom_minimum_size = Vector2(UiTheme.px(130.0), 0)
	coords_row.add_child(_x_spin)

	var z_lbl: Label = Label.new()
	z_lbl.text = "Z"
	coords_row.add_child(z_lbl)

	_z_spin = SpinBox.new()
	_z_spin.min_value = -100000.0
	_z_spin.max_value = 100000.0
	_z_spin.step = 1.0
	_z_spin.custom_minimum_size = Vector2(UiTheme.px(130.0), 0)
	coords_row.add_child(_z_spin)

	var form_btns: HBoxContainer = HBoxContainer.new()
	form_btns.add_theme_constant_override("separation", 8)
	fv.add_child(form_btns)

	var create_btn: Button = Button.new()
	create_btn.text = "Создать"
	create_btn.custom_minimum_size = Vector2(UiTheme.px(140.0), UiTheme.px(36.0))
	create_btn.pressed.connect(_on_create_pressed)
	form_btns.add_child(create_btn)

	var cancel_btn: Button = Button.new()
	cancel_btn.text = "Отмена"
	cancel_btn.custom_minimum_size = Vector2(UiTheme.px(140.0), UiTheme.px(36.0))
	cancel_btn.pressed.connect(_on_cancel_pressed)
	form_btns.add_child(cancel_btn)

	_hint_label = Label.new()
	_hint_label.text = "M / Esc — закрыть.   ПКМ по карте — новая метка, ЛКМ по метке — выбрать.   Туман открывается вокруг вас."
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_label.add_theme_font_size_override("font_size", UiTheme.fs(14))
	_hint_label.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(_hint_label)

	_apply_viewport_fit()
	UiTheme.apply_window(_root)


func _apply_viewport_fit() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var fit: Vector2 = UiTheme.fit_rect(vp, Vector2(UiTheme.px(900.0), UiTheme.px(520.0)))
	_panel.custom_minimum_size = fit
	var inner_w: float = fit.x - 2.0 * UiTheme.px(18.0)
	if _hint_label != null:
		_hint_label.custom_minimum_size.x = inner_w
	if _list_title != null and _map_wrap != null:
		_list_title.custom_minimum_size.x = maxf(inner_w - _map_wrap.custom_minimum_size.x - UiTheme.px(12.0), UiTheme.px(120.0))


func is_open() -> bool:
	return _open


func _is_other_menu_open() -> bool:
	for group in OTHER_GROUPS:
		for node in get_tree().get_nodes_in_group(group):
			if node is CanvasLayer and (node as CanvasLayer).visible:
				return true
	return false


func _rig_busy() -> bool:
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	return rig != null and rig.is_ui_mode()


func _can_open() -> bool:
	if _is_other_menu_open() or _rig_busy():
		return false
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null and (player.get("_placing") == true or (player.has_method("is_build_mode") and bool(player.call("is_build_mode")))):
		return false
	return true


func _unhandled_input(event: InputEvent) -> void:
	if InputMap.has_action(&"map") and event.is_action_pressed(&"map"):
		if not _open and not _can_open():
			return
		_set_open(not _open)
		get_viewport().set_input_as_handled()
		return
	if _open and event.is_action_pressed(&"ui_cancel"):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _set_open(value: bool) -> void:
	if _open == value:
		return
	if value and not _can_open():
		return
	_open = value
	visible = _open
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if rig != null:
		if _open:
			rig.hold_ui(self)
		else:
			rig.release_ui(self)
	if _form != null:
		_form.visible = false
	_selected = -1
	if _open:
		_refresh_map()
		_refresh_lists()


func _on_close_pressed() -> void:
	_set_open(false)


func _on_player_respawned() -> void:
	if _open:
		_set_open(false)


func _on_game_loaded(_slot: int) -> void:
	_color_cache.clear()
	_cache_seed = -1
	if _open:
		_set_open(false)


func _refresh_map() -> void:
	if _map_view == null:
		return
	var center_pos: Vector3 = Terrain.spawn_center
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player != null and is_instance_valid(player):
		center_pos = player.global_position
	var ccell: Vector2i = Vector2i(floori(center_pos.x / STEP), floori(center_pos.z / STEP))
	_origin = ccell - Vector2i(HALF, HALF)
	_reveal_fog(ccell)
	if _image == null:
		_image = Image.create(GRID_N, GRID_N, false, Image.FORMAT_RGBA8)
		_map_texture = ImageTexture.create_from_image(_image)
	_image.fill(FOG_COLOR)
	if _color_cache.size() >= COLOR_CACHE_MAX or _cache_seed != Terrain.world_seed:
		_color_cache.clear()
		_cache_seed = Terrain.world_seed
	for iz in range(GRID_N):
		for ix in range(GRID_N):
			var cell: Vector2i = Vector2i(_origin.x + ix, _origin.y + iz)
			if not _fog.has(cell):
				continue
			var ckey: int = (cell.x << 32) ^ (cell.y & 0xFFFFFFFF)
			var col: Color = FOG_COLOR
			if _color_cache.has(ckey):
				col = _color_cache[ckey]
			else:
				var wx: float = float(cell.x) * STEP + STEP * 0.5
				var wz: float = float(cell.y) * STEP + STEP * 0.5
				col = _cell_color(wx, wz)
				if _color_cache.size() < COLOR_CACHE_MAX:
					_color_cache[ckey] = col
			_image.set_pixel(ix, iz, col)
	_map_texture.update(_image)
	_map_view.texture = _map_texture
	_refresh_axes()
	_refresh_map_objects()
	_refresh_villages()


func _cell_color(wx: float, wz: float) -> Color:
	var h: float = Terrain.height_at(wx, wz)
	var biome: String = Terrain.biome_at_height(wx, wz, h)
	var base: Color = GRASS_COLOR
	if BIOME_COLORS.has(biome):
		base = BIOME_COLORS[biome]
	var shade: float = clampf((h - Terrain.MIN_HEIGHT) / (Terrain.MAX_HEIGHT - Terrain.MIN_HEIGHT), 0.0, 1.0)
	var k: int = int(round(shade * float(SHADE_LEVELS - 1)))
	var f: float = lerpf(SHADE_DARK, SHADE_LIGHT, float(k) / float(SHADE_LEVELS - 1))
	if f < 1.0:
		return base.darkened(1.0 - f)
	return base.lightened(f - 1.0)


func _reveal_fog(ccell: Vector2i) -> void:
	var cells: Array[Vector2i] = []
	var fresh: int = 0
	for dx in range(-FOG_RADIUS, FOG_RADIUS + 1):
		for dz in range(-FOG_RADIUS, FOG_RADIUS + 1):
			if dx * dx + dz * dz > FOG_RADIUS * FOG_RADIUS:
				continue
			var cell: Vector2i = Vector2i(ccell.x + dx, ccell.y + dz)
			cells.append(cell)
			if not _fog.has(cell):
				fresh += 1
	if _fog.size() + fresh > MAX_FOG_CELLS:
		return
	for cell in cells:
		_fog[cell] = true


func _world_to_map(wx: float, wz: float) -> Vector2:
	var fx: float = (wx - float(_origin.x) * STEP) / STEP * CELL_PX
	var fz: float = (wz - float(_origin.y) * STEP) / STEP * CELL_PX
	return Vector2(fx, fz)


func _map_to_world(point: Vector2) -> Vector2:
	var wx: float = float(_origin.x) * STEP + point.x / CELL_PX * STEP
	var wz: float = float(_origin.y) * STEP + point.y / CELL_PX * STEP
	return Vector2(wx, wz)


func _in_map(point: Vector2) -> bool:
	return point.x >= 0.0 and point.x <= MAP_PX and point.y >= 0.0 and point.y <= MAP_PX


func _refresh_axes() -> void:
	for child in _map_wrap.get_children():
		if child.has_meta("axis"):
			_map_wrap.remove_child(child)
			child.queue_free()
	var start_x: int = _origin.x * int(STEP)
	var end_x: int = start_x + int(float(GRID_N) * STEP)
	var wx_i: int = int(ceilf(float(start_x) / 100.0)) * 100
	while wx_i <= end_x:
		var px: float = (float(wx_i - start_x) / STEP) * CELL_PX
		var lbl: Label = Label.new()
		lbl.text = str(wx_i)
		lbl.add_theme_font_size_override("font_size", UiTheme.fs(12))
		lbl.position = Vector2(PAD_L + px - 14.0, MAP_PX + 2.0)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.set_meta("axis", true)
		_map_wrap.add_child(lbl)
		wx_i += 100
	var start_z: int = _origin.y * int(STEP)
	var end_z: int = start_z + int(float(GRID_N) * STEP)
	var wz_i: int = int(ceilf(float(start_z) / 100.0)) * 100
	while wz_i <= end_z:
		var py: float = (float(wz_i - start_z) / STEP) * CELL_PX
		var lbl_z: Label = Label.new()
		lbl_z.text = str(wz_i)
		lbl_z.add_theme_font_size_override("font_size", UiTheme.fs(12))
		lbl_z.position = Vector2(0.0, py - 8.0)
		lbl_z.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl_z.set_meta("axis", true)
		_map_wrap.add_child(lbl_z)
		wz_i += 100


func _add_marker(point: Vector2, size_px: float, col: Color) -> void:
	var dot: ColorRect = ColorRect.new()
	dot.color = col
	dot.size = Vector2(size_px, size_px)
	dot.position = point - Vector2(size_px, size_px) * 0.5
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.set_meta("marker", true)
	_map_view.add_child(dot)


func _refresh_markers() -> void:
	if _map_view == null:
		return
	for child in _map_view.get_children():
		if child.has_meta("marker"):
			_map_view.remove_child(child)
			child.queue_free()
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player != null and is_instance_valid(player):
		var ppos: Vector3 = player.global_position
		var pv: Vector2 = _world_to_map(ppos.x, ppos.z)
		if _in_map(pv):
			_add_marker(pv, 8.0, Color(0.95, 0.25, 0.2, 1.0))
	for i in range(_waypoints.size()):
		var wp: Dictionary = _waypoints[i]
		var wpos: Vector3 = wp["pos"]
		var mv: Vector2 = _world_to_map(wpos.x, wpos.z)
		if not _in_map(mv):
			continue
		var sel: bool = i == _selected
		_add_marker(mv, 10.0 if sel else 6.0, Color(1.0, 1.0, 1.0, 1.0) if sel else Color(1.0, 0.84, 0.2, 1.0))


func _refresh_map_objects() -> void:
	_refresh_markers()
	_refresh_caves()
	_refresh_dinos()


func _on_viewport_size_changed() -> void:
	if _open:
		_refresh_map_objects()
		_refresh_villages()


func _race_color(race_id: String) -> Color:
	if RACE_COLORS.has(race_id):
		return RACE_COLORS[race_id]
	return RACE_COLOR_DEFAULT


func _rep_color(rep: int) -> Color:
	if rep < 0:
		return REP_HOSTILE_COLOR
	if rep < Economy.REP_THRESHOLD_MID:
		return REP_NEUTRAL_COLOR
	if rep < Economy.REP_THRESHOLD_HIGH:
		return REP_FRIENDLY_COLOR
	return REP_ALLY_COLOR


func _rep_sign(rep: int) -> String:
	if rep < 0:
		return REP_HOSTILE_SIGN
	if rep < Economy.REP_THRESHOLD_MID:
		return REP_NEUTRAL_SIGN
	if rep < Economy.REP_THRESHOLD_HIGH:
		return REP_FRIENDLY_SIGN
	return REP_ALLY_SIGN


func _mark_village_child(key: String, vid: String, node: Control) -> void:
	node.set_meta("village_mark", true)
	node.set_meta("village_key", key)
	node.set_meta("village_id", vid)
	_map_view.add_child(node)


func _update_village_part(node: Control, pos: Vector2, rep: int, col: Color, sign_text: String) -> void:
	node.position = pos
	if node is ColorRect:
		(node as ColorRect).color = col
	elif node is Label:
		var lbl: Label = node as Label
		if sign_text != "":
			lbl.text = sign_text
			lbl.add_theme_color_override("font_color", _rep_color(rep))
	node.visible = true


func _refresh_villages() -> void:
	if _map_view == null:
		return
	if ForeignVillages == null:
		_hide_village_marks()
		return
	var seen: Dictionary = {}
	for raw in ForeignVillages.get_all():
		if not (raw is ForeignVillage) or not is_instance_valid(raw):
			continue
		var v: ForeignVillage = raw as ForeignVillage
		var center: Vector3 = v.get_center()
		var mv: Vector2 = _world_to_map(center.x, center.z)
		if not _in_map(mv):
			continue
		var vid: String = String(v.get_village_id())
		var race_id: String = String(v.get_race_id())
		var col: Color = _race_color(race_id)
		var rep: int = 0
		if Economy != null:
			rep = Economy.get_reputation(vid)
		var sign_text: String = _rep_sign(rep)
		var dot_key: String = vid + "|dot"
		var rep_key: String = vid + "|rep"
		var name_key: String = vid + "|name"
		seen[dot_key] = true
		seen[rep_key] = true
		seen[name_key] = true
		var dot: Control = _map_view.get_node_or_null(NodePath(dot_key)) as Control
		if dot == null:
			var ndot: ColorRect = ColorRect.new()
			ndot.name = dot_key
			ndot.size = Vector2(8.0, 8.0)
			ndot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ndot.set_meta("race_id", race_id)
			_mark_village_child(dot_key, vid, ndot)
			dot = ndot
		dot.set_meta("race_id", race_id)
		_update_village_part(dot, mv - Vector2(4.0, 4.0), rep, col, "")
		var rep_lbl: Control = _map_view.get_node_or_null(NodePath(rep_key)) as Control
		if rep_lbl == null:
			var nrep: Label = Label.new()
			nrep.name = rep_key
			nrep.add_theme_font_size_override("font_size", UiTheme.fs(14))
			nrep.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
			nrep.add_theme_constant_override("outline_size", 4)
			nrep.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_mark_village_child(rep_key, vid, nrep)
			rep_lbl = nrep
		rep_lbl.set_meta("rep_sign", sign_text)
		_update_village_part(rep_lbl, mv + Vector2(5.0, -11.0), rep, col, sign_text)
		var name_lbl: Control = _map_view.get_node_or_null(NodePath(name_key)) as Control
		if name_lbl == null:
			var nname: Label = Label.new()
			nname.name = name_key
			nname.text = v.get_village_name()
			nname.add_theme_font_size_override("font_size", UiTheme.fs(12))
			nname.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
			nname.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
			nname.add_theme_constant_override("outline_size", 4)
			nname.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_mark_village_child(name_key, vid, nname)
			name_lbl = nname
		_update_village_part(name_lbl, mv + Vector2(-18.0, 6.0), rep, col, "")
	for child in _map_view.get_children():
		if not child.has_meta("village_mark"):
			continue
		if seen.has(String(child.get_meta("village_key", ""))):
			continue
		_map_view.remove_child(child)
		child.queue_free()


func _hide_village_marks() -> void:
	for child in _map_view.get_children():
		if child.has_meta("village_mark"):
			_map_view.remove_child(child)
			child.queue_free()


func _refresh_caves() -> void:
	if _map_view == null:
		return
	if CaveManager == null:
		return
	if not CaveManager.is_built():
		return
	var cave_pos: Vector3 = CaveManager.get_entrance_pos()
	if cave_pos == Vector3.ZERO:
		return
	var mv: Vector2 = _world_to_map(cave_pos.x, cave_pos.z)
	if not _in_map(mv):
		return
	_add_marker(mv, 10.0, Color(0.35, 0.65, 0.95, 1.0))
	var lbl: Label = Label.new()
	lbl.text = "Пещера"
	lbl.add_theme_font_size_override("font_size", UiTheme.fs(12))
	lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.position = mv + Vector2(8.0, -8.0)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.set_meta("marker", true)
	_map_view.add_child(lbl)


func _refresh_dinos() -> void:
	if _map_view == null:
		return
	for node in get_tree().get_nodes_in_group("dinosaur"):
		var n3: Node3D = node as Node3D
		if n3 == null:
			continue
		var p: Vector3 = n3.global_position
		var mv: Vector2 = _world_to_map(p.x, p.z)
		if not _in_map(mv):
			continue
		_add_marker(mv, 6.0, Color(0.85, 0.45, 0.15, 1.0))


func _refresh_lists() -> void:
	if _list_box == null:
		return
	for child in _list_box.get_children():
		_list_box.remove_child(child)
		child.queue_free()
	_list_btns.clear()
	for i in range(_waypoints.size()):
		var wp: Dictionary = _waypoints[i]
		var wpos: Vector3 = wp["pos"]
		var btn: Button = Button.new()
		btn.text = "%s  (%.0f, %.0f)" % [String(wp["name"]), wpos.x, wpos.z]
		btn.custom_minimum_size = Vector2(0.0, UiTheme.px(34.0))
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(_select_waypoint.bind(i))
		_list_box.add_child(btn)
		_list_btns.append(btn)
	_apply_list_modulate()
	if _waypoints.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "Меток пока нет"
		empty_lbl.add_theme_font_size_override("font_size", UiTheme.fs(15))
		_list_box.add_child(empty_lbl)
	var has_sel: bool = _selected >= 0 and _selected < _waypoints.size()
	_teleport_btn.disabled = not has_sel
	_delete_btn.disabled = not has_sel
	if _player_label != null:
		var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
		if player != null and is_instance_valid(player):
			var pp: Vector3 = player.global_position
			_player_label.text = "Вы: %.0f, %.0f" % [pp.x, pp.z]
		else:
			_player_label.text = ""
	UiTheme.refresh(_root)


func _apply_list_modulate() -> void:
	for i in range(_list_btns.size()):
		var b: Button = _list_btns[i]
		if not is_instance_valid(b):
			continue
		b.modulate = Color(1.0, 0.94, 0.7, 1.0) if i == _selected else Color(1.0, 1.0, 1.0, 1.0)


func _refresh_selection() -> void:
	_apply_list_modulate()
	var has_sel: bool = _selected >= 0 and _selected < _waypoints.size()
	if _teleport_btn != null:
		_teleport_btn.disabled = not has_sel
	if _delete_btn != null:
		_delete_btn.disabled = not has_sel
	_refresh_map_objects()


func _on_map_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if not mb.pressed:
			return
		var local: Vector2 = mb.position
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_open_form_at(local)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			_pick_waypoint(local)


func _open_form_at(local: Vector2) -> void:
	var w: Vector2 = _map_to_world(local)
	_form.visible = true
	_name_edit.text = "Метка %d" % (_waypoints.size() + 1)
	_x_spin.value = round(w.x)
	_z_spin.value = round(w.y)


func _pick_waypoint(local: Vector2) -> void:
	var best: int = -1
	var best_d: float = PICK_RADIUS
	for i in range(_waypoints.size()):
		var wp: Dictionary = _waypoints[i]
		var wpos: Vector3 = wp["pos"]
		var mv: Vector2 = _world_to_map(wpos.x, wpos.z)
		var d: float = mv.distance_to(local)
		if d <= best_d:
			best = i
			best_d = d
	if best >= 0:
		_select_waypoint(best)


func _select_waypoint(index: int) -> void:
	if index < 0 or index >= _waypoints.size():
		return
	_selected = index
	_refresh_selection()


func _on_create_pressed() -> void:
	var nm: String = _name_edit.text.strip_edges()
	var x: float = float(_x_spin.value)
	var z: float = float(_z_spin.value)
	add_waypoint(nm, Vector3(x, 0.0, z))
	_form.visible = false


func _on_cancel_pressed() -> void:
	_form.visible = false


func _on_teleport_pressed() -> void:
	teleport_to(_selected)


func _on_delete_pressed() -> void:
	if _selected < 0 or _selected >= _waypoints.size():
		return
	_waypoints.remove_at(_selected)
	_selected = -1
	_refresh_lists()
	_refresh_map_objects()


func add_waypoint(waypoint_name: String, pos: Vector3) -> int:
	var nm: String = waypoint_name.strip_edges()
	if nm == "":
		nm = "Метка %d" % (_waypoints.size() + 1)
	var y: float = Terrain.height_at(pos.x, pos.z)
	_waypoints.append({"name": nm, "pos": Vector3(pos.x, y, pos.z)})
	var idx: int = _waypoints.size() - 1
	_selected = idx
	if _open:
		_refresh_lists()
		_refresh_map_objects()
	return idx


func teleport_to(index: int) -> bool:
	if index < 0 or index >= _waypoints.size():
		return false
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player == null or not is_instance_valid(player):
		return false
	var wp: Dictionary = _waypoints[index]
	var wpos: Vector3 = wp["pos"]
	var x: float = wpos.x
	var z: float = wpos.z
	player.global_position = Vector3(x, Terrain.height_at(x, z) + 1.2, z)
	if player is CharacterBody3D:
		(player as CharacterBody3D).velocity = Vector3.ZERO
	if _open:
		_set_open(false)
	return true


func get_map_image() -> Image:
	return _image


func get_map_texture() -> ImageTexture:
	return _map_texture


func get_fog_count() -> int:
	return _fog.size()


func get_waypoint_count() -> int:
	return _waypoints.size()


func get_save_data() -> Dictionary:
	var points: Array = []
	for raw in _waypoints:
		var wp: Dictionary = raw as Dictionary
		var wpos: Vector3 = wp["pos"]
		points.append({"name": String(wp["name"]), "pos": [wpos.x, wpos.y, wpos.z]})
	var fog_cells: Array = []
	for raw_key in _fog.keys():
		if fog_cells.size() >= MAX_FOG_CELLS:
			break
		var key: Vector2i = raw_key
		fog_cells.append([key.x, key.y])
	return {"points": points, "fog": fog_cells}


func apply_save_data(data: Dictionary) -> void:
	_waypoints.clear()
	_fog.clear()
	_color_cache.clear()
	_selected = -1
	var points_raw: Variant = data.get("points", [])
	if typeof(points_raw) == TYPE_ARRAY:
		for raw in (points_raw as Array):
			if typeof(raw) != TYPE_DICTIONARY:
				continue
			var entry: Dictionary = raw as Dictionary
			var pos_raw: Variant = entry.get("pos", null)
			if typeof(pos_raw) != TYPE_ARRAY or (pos_raw as Array).size() < 3:
				continue
			var arr: Array = pos_raw as Array
			if typeof(arr[0]) != TYPE_FLOAT and typeof(arr[0]) != TYPE_INT:
				continue
			if typeof(arr[1]) != TYPE_FLOAT and typeof(arr[1]) != TYPE_INT:
				continue
			if typeof(arr[2]) != TYPE_FLOAT and typeof(arr[2]) != TYPE_INT:
				continue
			var nm: String = str(entry.get("name", "")).strip_edges()
			if nm == "":
				nm = "Метка %d" % (_waypoints.size() + 1)
			_waypoints.append({"name": nm, "pos": Vector3(float(arr[0]), float(arr[1]), float(arr[2]))})
	var fog_raw: Variant = data.get("fog", [])
	if typeof(fog_raw) == TYPE_ARRAY:
		for raw in (fog_raw as Array):
			if _fog.size() >= MAX_FOG_CELLS:
				break
			if typeof(raw) != TYPE_ARRAY:
				continue
			var pair: Array = raw as Array
			if pair.size() < 2:
				continue
			if typeof(pair[0]) != TYPE_INT and typeof(pair[0]) != TYPE_FLOAT:
				continue
			if typeof(pair[1]) != TYPE_INT and typeof(pair[1]) != TYPE_FLOAT:
				continue
			_fog[Vector2i(int(pair[0]), int(pair[1]))] = true
	if _open:
		_refresh_map()
		_refresh_lists()
