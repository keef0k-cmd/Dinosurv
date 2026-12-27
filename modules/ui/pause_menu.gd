class_name PauseMenu
extends CanvasLayer
## Меню на Esc: настройки, сохранение, «Выйти из мира» (начать новый мир с нуля)
## и «Выйти из игры».
##
## Открывается по Esc, только когда в игре не открыто другое окно и не идёт
## установка постройки. Пока меню открыто, мышь свободна (rig.hold_ui).
## Настройки запоминаются в user://settings.cfg и применяются при старте мира.

## Окна, поверх которых Esc-меню не открывается (сначала пусть закроются они).
const OTHER_GROUPS: Array[String] = [
	"crafting_menu", "skills_panel", "quest_panel",
	"dialog_panel", "trade_panel", "storage_panel",
]

const SETTINGS_PATH: String = UiTheme.SETTINGS_PATH
const SENS_DEFAULT: float = 0.0022
const SENS_MIN: float = 0.0006
const SENS_MAX: float = 0.006
const SENS_STEP: float = 0.0002
const FOV_DEFAULT: float = 70.0
const FOV_MIN: float = 55.0
const FOV_MAX: float = 100.0
const VOLUME_DEFAULT: float = 80.0

var _root: Control = null
var _panel: PanelContainer = null
var _scroll: ScrollContainer = null
var _open: bool = false
var _sens_slider: HSlider = null
var _sens_value: Label = null
var _fov_slider: HSlider = null
var _fov_value: Label = null
var _invert_btn: Button = null
var _volume_slider: HSlider = null
var _volume_value: Label = null
var _status_label: Label = null

var _mouse_sensitivity: float = SENS_DEFAULT
var _camera_fov: float = FOV_DEFAULT
var _invert_y: bool = false
var _volume: float = VOLUME_DEFAULT


func _ready() -> void:
	layer = 30
	visible = false
	add_to_group("pause_menu")
	_load_settings()
	_build_ui()
	_apply_volume()
	call_deferred("_apply_to_rig")


func is_open() -> bool:
	return _open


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
	_panel.custom_minimum_size = Vector2(700, 0)
	center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 18)
	_panel.add_child(margin)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.custom_minimum_size = Vector2(0, 420)
	margin.add_child(_scroll)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(vbox)

	var title: Label = Label.new()
	title.text = "Меню"
	title.add_theme_font_size_override("font_size", 27)
	vbox.add_child(title)

	var settings_title: Label = Label.new()
	settings_title.text = "Настройки"
	settings_title.add_theme_font_size_override("font_size", 19)
	vbox.add_child(settings_title)

	var sens_row: Array = _add_slider_row(vbox, "Чувствительность мыши", SENS_MIN, SENS_MAX, SENS_STEP, _mouse_sensitivity, _on_sensitivity_changed)
	_sens_slider = sens_row[0] as HSlider
	_sens_value = sens_row[1] as Label
	_update_sens_text()

	var fov_row: Array = _add_slider_row(vbox, "Обзор (FOV)", FOV_MIN, FOV_MAX, 1.0, _camera_fov, _on_fov_changed)
	_fov_slider = fov_row[0] as HSlider
	_fov_value = fov_row[1] as Label
	_update_fov_text()

	var volume_row: Array = _add_slider_row(vbox, "Громкость", 0.0, 100.0, 1.0, _volume, _on_volume_changed)
	_volume_slider = volume_row[0] as HSlider
	_volume_value = volume_row[1] as Label
	_update_volume_text()

	var theme_row: HBoxContainer = HBoxContainer.new()
	theme_row.add_theme_constant_override("separation", 12)
	vbox.add_child(theme_row)
	var theme_label: Label = Label.new()
	theme_label.text = "Тема интерфейса"
	theme_label.custom_minimum_size = Vector2(230, 0)
	theme_label.add_theme_font_size_override("font_size", 16)
	theme_row.add_child(theme_label)
	var theme_option: OptionButton = OptionButton.new()
	theme_option.custom_minimum_size = Vector2(240, 32)
	theme_option.focus_mode = Control.FOCUS_NONE
	for i in range(UiTheme.THEMES.size()):
		theme_option.add_item(UiTheme.THEMES[i].capitalize(), i)
	UiTheme.ensure_theme()
	var theme_idx: int = UiTheme.THEMES.find(UiTheme.current)
	theme_option.selected = theme_idx if theme_idx >= 0 else 0
	theme_option.item_selected.connect(_on_theme_selected)
	theme_row.add_child(theme_option)

	var invert_row: HBoxContainer = HBoxContainer.new()
	invert_row.add_theme_constant_override("separation", 12)
	vbox.add_child(invert_row)
	var invert_label: Label = Label.new()
	invert_label.text = "Инверсия обзора по Y"
	invert_label.custom_minimum_size = Vector2(230, 0)
	invert_label.add_theme_font_size_override("font_size", 16)
	invert_row.add_child(invert_label)
	_invert_btn = Button.new()
	_invert_btn.custom_minimum_size = Vector2(110, 34)
	_invert_btn.focus_mode = Control.FOCUS_NONE
	_invert_btn.pressed.connect(_on_invert_pressed)
	invert_row.add_child(_invert_btn)
	_sync_invert_button()

	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	vbox.add_child(buttons)

	var resume_btn: Button = Button.new()
	resume_btn.text = "Продолжить"
	resume_btn.custom_minimum_size = Vector2(148, 42)
	resume_btn.pressed.connect(_on_resume_pressed)
	buttons.add_child(resume_btn)

	var save_btn: Button = Button.new()
	save_btn.text = "Сохранить"
	save_btn.custom_minimum_size = Vector2(148, 42)
	save_btn.pressed.connect(_on_save_pressed)
	buttons.add_child(save_btn)

	var exit_world_btn: Button = Button.new()
	exit_world_btn.text = "Выйти из мира"
	exit_world_btn.custom_minimum_size = Vector2(148, 42)
	exit_world_btn.pressed.connect(_on_exit_world_pressed)
	buttons.add_child(exit_world_btn)

	var quit_btn: Button = Button.new()
	quit_btn.text = "Выйти из игры"
	quit_btn.custom_minimum_size = Vector2(148, 42)
	quit_btn.pressed.connect(_on_quit_pressed)
	buttons.add_child(quit_btn)

	var hint: Label = Label.new()
	hint.text = "Esc — закрыть меню. «Выйти из мира» начнёт новый мир с нуля: деревня, задания, время и профессии сбросятся (сохранение в слоте 1 останется)."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	_status_label = Label.new()
	_status_label.text = ""
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_font_size_override("font_size", 15)
	_status_label.modulate = Color(0.16, 0.45, 0.18)
	vbox.add_child(_status_label)

	UiTheme.apply_window(_root)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _panel == null or _scroll == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size.x = maxf(minf(700.0, vp.x - 48.0), 240.0)
	_scroll.custom_minimum_size.y = clampf(vp.y - 180.0, 180.0, 520.0)


func _add_slider_row(parent: VBoxContainer, title: String, min_value: float, max_value: float, step: float, value: float, on_changed: Callable) -> Array:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var label: Label = Label.new()
	label.text = title
	label.custom_minimum_size = Vector2(230, 0)
	label.add_theme_font_size_override("font_size", 16)
	row.add_child(label)

	var slider: HSlider = HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = step
	slider.value = value
	slider.custom_minimum_size = Vector2(240, 24)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_NONE
	slider.value_changed.connect(on_changed)
	row.add_child(slider)

	var value_label: Label = Label.new()
	value_label.custom_minimum_size = Vector2(64, 0)
	value_label.add_theme_font_size_override("font_size", 16)
	row.add_child(value_label)
	return [slider, value_label]


# ---------------------------------------------------------------- Ввод

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _open:
		_set_open(false)
		get_viewport().set_input_as_handled()
		return
	if _can_open():
		_set_open(true)
		get_viewport().set_input_as_handled()


func _can_open() -> bool:
	var rig: CameraRig = _find_rig()
	if rig != null and rig.is_ui_mode():
		return false
	for group in OTHER_GROUPS:
		for node in get_tree().get_nodes_in_group(group):
			if node is CanvasLayer and (node as CanvasLayer).visible:
				return false
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null and player.get("_placing") == true:
		return false
	return true


func _set_open(value: bool) -> void:
	if _open == value:
		return
	_open = value
	visible = _open
	var rig: CameraRig = _find_rig()
	if rig != null:
		if _open:
			rig.hold_ui(self)
		else:
			rig.release_ui(self)
	if _open:
		_apply_to_rig()
	else:
		_clear_status()


# ---------------------------------------------------------------- Настройки

func _on_sensitivity_changed(value: float) -> void:
	_mouse_sensitivity = value
	_update_sens_text()
	var rig: CameraRig = _find_rig()
	if rig != null:
		rig.mouse_sensitivity = _mouse_sensitivity
	_save_settings()


func _on_fov_changed(value: float) -> void:
	_camera_fov = value
	_update_fov_text()
	var rig: CameraRig = _find_rig()
	if rig != null:
		rig.camera_fov = _camera_fov
	_save_settings()


func _on_volume_changed(value: float) -> void:
	_volume = value
	_update_volume_text()
	_apply_volume()
	_save_settings()


func _on_invert_pressed() -> void:
	_invert_y = not _invert_y
	_sync_invert_button()
	var rig: CameraRig = _find_rig()
	if rig != null:
		rig.invert_y = _invert_y
	_save_settings()


func _on_theme_selected(index: int) -> void:
	if index < 0 or index >= UiTheme.THEMES.size():
		return
	UiTheme.set_theme(UiTheme.THEMES[index])
	UiTheme.reapply_all(get_tree().root)
	_save_settings()


func _update_sens_text() -> void:
	if _sens_value != null:
		_sens_value.text = "×%.1f" % (_mouse_sensitivity / SENS_DEFAULT)


func _update_fov_text() -> void:
	if _fov_value != null:
		_fov_value.text = "%d°" % int(round(_camera_fov))


func _update_volume_text() -> void:
	if _volume_value != null:
		_volume_value.text = "%d%%" % int(round(_volume))


func _sync_invert_button() -> void:
	if _invert_btn != null:
		_invert_btn.text = "Вкл" if _invert_y else "Выкл"


func _apply_volume() -> void:
	var bus: int = AudioServer.get_bus_index("Master")
	if bus < 0:
		return
	if _volume <= 0.5:
		AudioServer.set_bus_mute(bus, true)
		return
	AudioServer.set_bus_mute(bus, false)
	AudioServer.set_bus_volume_db(bus, linear_to_db(_volume / 100.0))


func _apply_to_rig() -> void:
	var rig: CameraRig = _find_rig()
	if rig == null:
		return
	rig.mouse_sensitivity = _mouse_sensitivity
	rig.invert_y = _invert_y
	rig.camera_fov = _camera_fov


func _find_rig() -> CameraRig:
	return get_tree().get_first_node_in_group("camera_rig") as CameraRig


func _load_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	_mouse_sensitivity = clampf(float(cfg.get_value("controls", "mouse_sensitivity", SENS_DEFAULT)), SENS_MIN, SENS_MAX)
	_invert_y = bool(cfg.get_value("controls", "invert_y", false))
	_camera_fov = clampf(float(cfg.get_value("video", "fov", FOV_DEFAULT)), FOV_MIN, FOV_MAX)
	_volume = clampf(float(cfg.get_value("audio", "volume", VOLUME_DEFAULT)), 0.0, 100.0)
	UiTheme.set_theme(String(cfg.get_value(UiTheme.SETTINGS_SECTION, UiTheme.SETTINGS_KEY, UiTheme.THEMES[0])))


func _save_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("controls", "mouse_sensitivity", _mouse_sensitivity)
	cfg.set_value("controls", "invert_y", _invert_y)
	cfg.set_value("video", "fov", _camera_fov)
	cfg.set_value("audio", "volume", _volume)
	cfg.set_value(UiTheme.SETTINGS_SECTION, UiTheme.SETTINGS_KEY, UiTheme.current)
	cfg.save(SETTINGS_PATH)


# ---------------------------------------------------------------- Кнопки

func _on_resume_pressed() -> void:
	_set_open(false)


func _on_save_pressed() -> void:
	if SaveManager == null:
		return
	var ok: bool = SaveManager.save_game(1)
	if _status_label != null:
		_status_label.text = "Игра сохранена (слот 1)." if ok else "Не удалось сохранить игру."


func _on_exit_world_pressed() -> void:
	_save_settings()
	if _status_label != null:
		_status_label.text = "Начинаем новый мир…"
	# Сбрасываем автозагрузки, которые помнят прогресс, и перезапускаем сцену мира.
	if ColonyManager != null:
		ColonyManager.reset_for_new_world()
	if WorldClock != null:
		WorldClock.reset_for_new_world()
	if ForeignVillages != null:
		ForeignVillages.reset_for_new_world()
	if QuestManager != null:
		QuestManager.reset_for_new_world()
	if RaidManager != null:
		RaidManager.reset_for_new_world()
	if ProfessionDB != null:
		ProfessionDB.reset()
	if EpochManager != null:
		EpochManager.reset()
	_set_open(false)
	get_tree().reload_current_scene()


func _on_quit_pressed() -> void:
	_save_settings()
	get_tree().quit()


func _clear_status() -> void:
	if _status_label != null:
		_status_label.text = ""
