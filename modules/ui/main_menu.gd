extends CanvasLayer
## Главное меню при запуске: создание мира (название, тип, сид) или загрузка сохранённых слотов.

const DEFAULT_SLOT: int = 1

var _root: Control = null
var _panel: PanelContainer = null
var _name_edit: LineEdit = null
var _type_option: OptionButton = null
var _seed_edit: LineEdit = null
var _continue_btn: Button = null
var _slot_buttons: Array[Button] = []
var _status_label: Label = null
var _overwrite_dialog: ConfirmationDialog = null
var _settings_panel: PauseMenu = null


func _ready() -> void:
	layer = 40
	add_to_group("main_menu")
	if WorldGenConfig.skip_menu_once:
		WorldGenConfig.skip_menu_once = false
		visible = false
		return
	_build_ui()
	_refresh_slot_buttons()
	visible = true
	var rig: CameraRig = _find_rig()
	if rig != null:
		rig.hold_ui(self)
	else:
		call_deferred("_hold_rig")


func _hold_rig() -> void:
	if not visible:
		return
	var rig: CameraRig = _find_rig()
	if rig != null:
		rig.hold_ui(self)


func _find_rig() -> CameraRig:
	return get_tree().get_first_node_in_group("camera_rig") as CameraRig


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	_panel = panel
	panel.custom_minimum_size = Vector2(UiTheme.px(520), 0)
	center.add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(vbox)

	var title: Label = Label.new()
	title.text = "ORIGIN"
	title.add_theme_font_size_override("font_size", UiTheme.fs(24))
	vbox.add_child(title)

	var subtitle: Label = Label.new()
	subtitle.text = "Создание мира"
	subtitle.add_theme_font_size_override("font_size", UiTheme.fs(16))
	vbox.add_child(subtitle)

	var name_label: Label = Label.new()
	name_label.text = "Название"
	name_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	vbox.add_child(name_label)

	_name_edit = LineEdit.new()
	_name_edit.text = "Новый мир"
	_name_edit.custom_minimum_size = Vector2(0, 36)
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(_name_edit)

	var type_label: Label = Label.new()
	type_label.text = "Тип мира"
	type_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	vbox.add_child(type_label)

	_type_option = OptionButton.new()
	_type_option.custom_minimum_size = Vector2(240, 36)
	_type_option.focus_mode = Control.FOCUS_NONE
	var keys: Array = WorldGenConfig.WORLD_TYPES.keys()
	for i in range(keys.size()):
		var key: String = String(keys[i])
		_type_option.add_item(String(WorldGenConfig.WORLD_TYPES[key]), i)
	if _type_option.item_count > 0:
		_type_option.selected = 0
	vbox.add_child(_type_option)

	var seed_label: Label = Label.new()
	seed_label.text = "Сид"
	seed_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	vbox.add_child(seed_label)

	var seed_row: HBoxContainer = HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 12)
	vbox.add_child(seed_row)

	_seed_edit = LineEdit.new()
	_seed_edit.placeholder_text = "Случайный"
	_seed_edit.custom_minimum_size = Vector2(0, 42)
	_seed_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_row.add_child(_seed_edit)

	var random_btn: Button = Button.new()
	random_btn.text = "Случайный"
	random_btn.custom_minimum_size = Vector2(148, 42)
	random_btn.add_theme_font_size_override("font_size", UiTheme.fs(16))
	random_btn.pressed.connect(_on_random_seed_pressed)
	seed_row.add_child(random_btn)

	var start_btn: Button = Button.new()
	start_btn.text = "Начать игру"
	start_btn.custom_minimum_size = Vector2(148, 42)
	start_btn.add_theme_font_size_override("font_size", UiTheme.fs(16))
	start_btn.pressed.connect(_on_start_pressed)
	vbox.add_child(start_btn)

	var load_title: Label = Label.new()
	load_title.text = "Загрузка"
	load_title.add_theme_font_size_override("font_size", UiTheme.fs(16))
	vbox.add_child(load_title)

	_slot_buttons.clear()
	var slots_count: int = SaveManager.SLOT_COUNT if SaveManager != null else 0
	for s in range(1, slots_count + 1):
		var slot_btn: Button = Button.new()
		slot_btn.custom_minimum_size = Vector2(148, 36)
		slot_btn.focus_mode = Control.FOCUS_NONE
		slot_btn.add_theme_font_size_override("font_size", UiTheme.fs(16))
		slot_btn.pressed.connect(_on_load_slot_pressed.bind(s))
		vbox.add_child(slot_btn)
		_slot_buttons.append(slot_btn)

	_continue_btn = Button.new()
	_continue_btn.text = "Продолжить последнее"
	_continue_btn.custom_minimum_size = Vector2(148, 42)
	_continue_btn.add_theme_font_size_override("font_size", UiTheme.fs(16))
	_continue_btn.pressed.connect(_on_continue_pressed)
	vbox.add_child(_continue_btn)

	_status_label = Label.new()
	_status_label.text = ""
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_font_size_override("font_size", UiTheme.fs(15))
	vbox.add_child(_status_label)

	var settings_btn: Button = Button.new()
	settings_btn.text = "Настройки"
	settings_btn.custom_minimum_size = Vector2(148, 42)
	settings_btn.add_theme_font_size_override("font_size", UiTheme.fs(16))
	settings_btn.pressed.connect(_on_settings_pressed)
	vbox.add_child(settings_btn)

	var quit_btn: Button = Button.new()
	quit_btn.text = "Выход"
	quit_btn.custom_minimum_size = Vector2(148, 42)
	quit_btn.add_theme_font_size_override("font_size", UiTheme.fs(16))
	quit_btn.pressed.connect(_on_quit_pressed)
	vbox.add_child(quit_btn)

	_overwrite_dialog = ConfirmationDialog.new()
	_overwrite_dialog.title = "Подтверждение"
	_overwrite_dialog.dialog_text = "Слот %d будет перезаписан. Начать новую игру?" % DEFAULT_SLOT
	_overwrite_dialog.ok_button_text = "Начать"
	_overwrite_dialog.cancel_button_text = "Отмена"
	_overwrite_dialog.confirmed.connect(_on_overwrite_confirmed)
	_root.add_child(_overwrite_dialog)

	UiTheme.apply_window(_root)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size.x = maxf(UiTheme.fit_rect(vp, Vector2(UiTheme.px(520), 0.0)).x, 240.0)


func _on_random_seed_pressed() -> void:
	if _seed_edit != null:
		_seed_edit.text = str(WorldGenConfig.random_seed())


func _on_start_pressed() -> void:
	if SaveManager != null and SaveManager.has_save(SaveManager.DEFAULT_SLOT) and _overwrite_dialog != null:
		_overwrite_dialog.popup_centered(Vector2i(420, 160))
		return
	_start_new_game()


func _on_overwrite_confirmed() -> void:
	_start_new_game()


func _start_new_game() -> void:
	var s: int = 0
	var seed_text: String = _seed_edit.text.strip_edges() if _seed_edit != null else ""
	if seed_text.is_valid_int():
		if int(seed_text) > 0:
			s = int(seed_text)
	if s <= 0:
		s = WorldGenConfig.random_seed()

	var world_name: String = _name_edit.text.strip_edges() if _name_edit != null else ""
	if world_name == "":
		world_name = "Новый мир"

	var keys: Array = WorldGenConfig.WORLD_TYPES.keys()
	var idx: int = _type_option.selected if _type_option != null else 0
	if idx < 0 or idx >= keys.size():
		idx = 0
	var world_type: String = String(keys[idx]) if not keys.is_empty() else "standard"

	WorldGenConfig.world_name = world_name
	WorldGenConfig.world_type = world_type
	WorldGenConfig.pending_name = world_name
	WorldGenConfig.pending_type = world_type
	WorldGenConfig.pending_seed = s
	WorldGenConfig.pending_spawn = Vector3.ZERO
	WorldGenConfig.pending_active = true
	if ColonyManager != null:
		ColonyManager.reset_for_new_world()
	if WorldClock != null:
		WorldClock.reset_for_new_world()
	if ForeignVillages != null:
		ForeignVillages.reset_for_new_world()
	if Weather != null:
		Weather.reset_for_new_world()
	if SaveManager != null:
		SaveManager.reset_for_new_world()
	if QuestManager != null:
		QuestManager.reset_for_new_world()
	if RaidManager != null:
		RaidManager.reset_for_new_world()
	if DinoManager != null:
		DinoManager.reset_for_new_world()
	if CaveManager != null:
		CaveManager.reset_for_new_world()
	if ProfessionDB != null:
		ProfessionDB.reset()
	if EpochManager != null:
		EpochManager.reset()
	if Audio != null:
		Audio.release_all()
	_hide_menu()
	WorldGenConfig.skip_menu_once = true
	get_tree().reload_current_scene()


func _on_continue_pressed() -> void:
	var slot: int = _best_slot()
	if slot <= 0:
		_set_status("Нет сохранений для загрузки")
		return
	_load_slot(slot)


func _best_slot() -> int:
	if SaveManager == null:
		return 0
	var best_slot: int = 0
	var best_unix: float = -1.0
	for s in range(1, SaveManager.SLOT_COUNT + 1):
		var info: Dictionary = SaveManager.get_slot_info(s)
		if not (bool(info.get("exists", false)) and (bool(info.get("valid", false)) or bool(info.get("backup", false)))):
			continue
		var unix: float = float(info.get("unix", 0.0))
		if unix > best_unix:
			best_unix = unix
			best_slot = s
	return best_slot


func _on_load_slot_pressed(slot: int) -> void:
	_load_slot(slot)


func _load_slot(slot: int) -> void:
	if SaveManager == null:
		return
	if not SaveManager.has_save(slot):
		_set_status("Слот %d — пусто" % slot)
		_refresh_slot_buttons()
		return
	if SaveManager.load_game(slot):
		_set_status("")
		_hide_menu()
	else:
		_set_status("Не удалось загрузить слот %d" % slot)
		_refresh_slot_buttons()


func _refresh_slot_buttons() -> void:
	var has_valid: bool = false
	for i in range(_slot_buttons.size()):
		var slot: int = i + 1
		var btn: Button = _slot_buttons[i]
		if btn == null:
			continue
		var info: Dictionary = {}
		if SaveManager != null:
			info = SaveManager.get_slot_info(slot)
		var exists: bool = bool(info.get("exists", false))
		var backup: bool = bool(info.get("backup", false))
		var ok: bool = exists and (bool(info.get("valid", false)) or backup)
		if ok:
			has_valid = true
			btn.text = "Продолжить: слот %d — %s%s" % [slot, str(info.get("saved_at", "")), " (резерв)" if backup else ""]
			btn.disabled = false
		elif exists:
			btn.text = "Слот %d — повреждён" % slot
			btn.disabled = true
		else:
			btn.text = "Слот %d — пусто" % slot
			btn.disabled = true
	if _continue_btn != null:
		_continue_btn.visible = has_valid


func _set_status(text: String) -> void:
	if _status_label != null:
		_status_label.text = text


func _on_quit_pressed() -> void:
	if Audio != null:
		Audio.release_all()
	get_tree().quit()


func _on_settings_pressed() -> void:
	if _settings_panel == null:
		var ps: PackedScene = load("res://modules/ui/pause_menu.tscn") as PackedScene
		if ps == null:
			return
		_settings_panel = ps.instantiate() as PauseMenu
		if _settings_panel == null:
			return
		add_child(_settings_panel)
		_settings_panel.layer = 50
	_settings_panel._set_open(true)


func _hide_menu() -> void:
	if _settings_panel != null:
		_settings_panel._set_open(false)
		_settings_panel.queue_free()
		_settings_panel = null
	visible = false
	var rig: CameraRig = _find_rig()
	if rig != null:
		rig.release_ui(self)
