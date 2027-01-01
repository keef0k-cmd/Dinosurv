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
	"main_menu", "help_panel", "inventory_panel", "map_panel",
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
const FPS_LIMITS: Array[int] = [30, 60, 90, 120, 144, 0]
const SHADOW_NAMES: Array[String] = ["Выкл", "Среднее", "Высокое"]
const SHADOW_DISTANCES: Array[float] = [0.0, 200.0, 300.0]
const MSAA_NAMES: Array[String] = ["Выкл", "2x", "4x"]
const QUALITY_NAMES: Array[String] = ["Низко", "Средне", "Высоко", "Своё"]
const PRESET_SHADOWS: Array[int] = [0, 1, 2]
const PRESET_MSAA: Array[int] = [0, 1, 2]
const PRESET_BLUR: Array[bool] = [false, true, true]
const PRESET_TAA: Array[bool] = [false, true, true]
const PRESET_RENDER_SCALES: Array[float] = [0.75, 1.0, 1.5]
const RENDER_SCALE_MIN: float = 0.5
const RENDER_SCALE_MAX: float = 2.0
const RENDER_SCALE_STEP: float = 0.05
const LOC_PATH: String = "res://data/loc/loc.gd"
const LANG_IDS: Array[String] = ["ru", "en"]
const LANG_NAMES: Array[String] = ["Русский", "English"]
const ACTION_TITLES: Dictionary = {
	"move_up": "Вверх",
	"move_down": "Вниз",
	"move_left": "Влево",
	"move_right": "Вправо",
	"jump": "Прыжок",
	"dive": "Нырять",
	"sprint": "Бег",
	"interact": "Взаимодействие",
	"attack": "Удар / использовать",
	"inventory": "Инвентарь",
	"craft": "Крафт",
	"craft_hit": "Удар по наковальне",
	"eat": "Съесть",
	"build": "Строительство",
	"skills": "Навыки",
	"quests": "Задания",
	"map": "Карта",
	"mount": "Сесть верхом",
	"quick_save": "Сохранить",
	"quick_load": "Загрузить",
	"repair": "Починить",
	"help": "Памятка",
	"creative": "Креатив (вкл/выкл)",
}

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
var _continue_slot_btn: Button = null
var _theme_option: OptionButton = null
var _slot_buttons: Array = []
var _music_slider: HSlider = null
var _music_value: Label = null
var _sfx_slider: HSlider = null
var _sfx_value: Label = null
var _fullscreen_check: CheckButton = null
var _vsync_check: CheckButton = null
var _fps_option: OptionButton = null
var _help_label: Label = null
var _quality_option: OptionButton = null
var _shadow_option: OptionButton = null
var _msaa_option: OptionButton = null
var _motion_blur_check: CheckButton = null
var _taa_check: CheckButton = null
var _render_scale_slider: HSlider = null
var _render_scale_value: Label = null

var _mouse_sensitivity: float = SENS_DEFAULT
var _camera_fov: float = FOV_DEFAULT
var _invert_y: bool = false
var _volume: float = VOLUME_DEFAULT
var _music: float = VOLUME_DEFAULT
var _sfx: float = VOLUME_DEFAULT
var _fullscreen: bool = false
var _motion_blur: bool = true
var _vsync: bool = true
var _fps_limit: int = 0
var _shadow_quality: int = 2
var _msaa_level: int = 2
var _taa_enabled: bool = true
var _quality_preset: int = 2
var _render_scale: float = 1.5
var _lang: String = "ru"


func _ready() -> void:
	layer = 30
	visible = false
	add_to_group("pause_menu")
	_load_settings()
	_build_ui()
	_apply_volume()
	_apply_audio_buses()
	_apply_display()
	_apply_graphics()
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
	_panel.custom_minimum_size = Vector2(UiTheme.px(700), 0)
	center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 18)
	_panel.add_child(margin)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.custom_minimum_size = Vector2(0, UiTheme.px(420))
	margin.add_child(_scroll)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(vbox)

	var title: Label = Label.new()
	title.text = "Меню"
	title.add_theme_font_size_override("font_size", UiTheme.fs(27))
	vbox.add_child(title)

	var settings_title: Label = Label.new()
	settings_title.text = "Настройки"
	settings_title.add_theme_font_size_override("font_size", UiTheme.fs(19))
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

	var music_row: Array = _add_slider_row(vbox, "Музыка", 0.0, 100.0, 1.0, _music, _on_music_changed)
	_music_slider = music_row[0] as HSlider
	_music_value = music_row[1] as Label
	_update_music_text()

	var sfx_row: Array = _add_slider_row(vbox, "Эффекты", 0.0, 100.0, 1.0, _sfx, _on_sfx_changed)
	_sfx_slider = sfx_row[0] as HSlider
	_sfx_value = sfx_row[1] as Label
	_update_sfx_text()

	var theme_row: HBoxContainer = HBoxContainer.new()
	theme_row.add_theme_constant_override("separation", 12)
	vbox.add_child(theme_row)
	var theme_label: Label = Label.new()
	theme_label.text = "Тема интерфейса"
	theme_label.custom_minimum_size = Vector2(230, 0)
	theme_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	theme_row.add_child(theme_label)
	var theme_option: OptionButton = OptionButton.new()
	_theme_option = theme_option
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
	invert_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	invert_row.add_child(invert_label)
	_invert_btn = Button.new()
	_invert_btn.custom_minimum_size = Vector2(110, 34)
	_invert_btn.focus_mode = Control.FOCUS_NONE
	_invert_btn.pressed.connect(_on_invert_pressed)
	invert_row.add_child(_invert_btn)
	_sync_invert_button()

	var display_title: Label = Label.new()
	display_title.text = "Экран"
	display_title.add_theme_font_size_override("font_size", UiTheme.fs(19))
	vbox.add_child(display_title)

	_fullscreen_check = _add_check_row(vbox, "Полный экран", _fullscreen, _on_fullscreen_toggled)
	_vsync_check = _add_check_row(vbox, "Вертикальная синхронизация", _vsync, _on_vsync_toggled)

	var fps_row: HBoxContainer = HBoxContainer.new()
	fps_row.add_theme_constant_override("separation", 12)
	vbox.add_child(fps_row)
	var fps_label: Label = Label.new()
	fps_label.text = "Лимит FPS"
	fps_label.custom_minimum_size = Vector2(230, 0)
	fps_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	fps_row.add_child(fps_label)
	_fps_option = OptionButton.new()
	_fps_option.custom_minimum_size = Vector2(240, 32)
	_fps_option.focus_mode = Control.FOCUS_NONE
	for i in range(FPS_LIMITS.size()):
		var limit: int = FPS_LIMITS[i]
		_fps_option.add_item("Без лимита" if limit <= 0 else "%d" % limit, i)
	var fps_idx: int = FPS_LIMITS.find(_fps_limit)
	_fps_option.selected = fps_idx if fps_idx >= 0 else FPS_LIMITS.size() - 1
	_fps_option.item_selected.connect(_on_fps_selected)
	fps_row.add_child(_fps_option)

	var graphics_title: Label = Label.new()
	graphics_title.text = "Графика"
	graphics_title.add_theme_font_size_override("font_size", UiTheme.fs(19))
	vbox.add_child(graphics_title)

	var quality_option: OptionButton = _add_option_row(vbox, "Качество графики")
	for i in range(QUALITY_NAMES.size()):
		quality_option.add_item(QUALITY_NAMES[i], i)
	quality_option.selected = clampi(_quality_preset, 0, QUALITY_NAMES.size() - 1)
	quality_option.item_selected.connect(_on_quality_selected)
	_quality_option = quality_option

	var shadow_option: OptionButton = _add_option_row(vbox, "Качество теней")
	for i in range(SHADOW_NAMES.size()):
		shadow_option.add_item(SHADOW_NAMES[i], i)
	shadow_option.selected = clampi(_shadow_quality, 0, SHADOW_NAMES.size() - 1)
	shadow_option.item_selected.connect(_on_shadow_selected)
	_shadow_option = shadow_option

	var msaa_option: OptionButton = _add_option_row(vbox, "Сглаживание (MSAA)")
	for i in range(MSAA_NAMES.size()):
		msaa_option.add_item(MSAA_NAMES[i], i)
	msaa_option.selected = clampi(_msaa_level, 0, MSAA_NAMES.size() - 1)
	msaa_option.item_selected.connect(_on_msaa_selected)
	_msaa_option = msaa_option

	_motion_blur_check = _add_check_row(vbox, "Размытие в движении", _motion_blur, _on_motion_blur_toggled)
	_taa_check = _add_check_row(vbox, "TAA", _taa_enabled, _on_taa_toggled)

	var render_scale_row: Array = _add_slider_row(vbox, "Масштаб рендера", RENDER_SCALE_MIN, RENDER_SCALE_MAX, RENDER_SCALE_STEP, _render_scale, _on_render_scale_changed)
	_render_scale_slider = render_scale_row[0] as HSlider
	_render_scale_value = render_scale_row[1] as Label
	_update_render_scale_text()

	var lang_title: Label = Label.new()
	lang_title.text = "Язык"
	lang_title.add_theme_font_size_override("font_size", UiTheme.fs(19))
	vbox.add_child(lang_title)

	var lang_option: OptionButton = _add_option_row(vbox, "Язык интерфейса")
	for i in range(LANG_IDS.size()):
		lang_option.add_item(LANG_NAMES[i] if i < LANG_NAMES.size() else LANG_IDS[i], i)
	var lang_idx: int = LANG_IDS.find(_lang)
	lang_option.selected = lang_idx if lang_idx >= 0 else 0
	lang_option.item_selected.connect(_on_lang_selected)

	var controls_title: Label = Label.new()
	controls_title.text = "Управление"
	controls_title.add_theme_font_size_override("font_size", UiTheme.fs(19))
	vbox.add_child(controls_title)

	GameInput.ensure_defaults()
	for action_name in InputMap.get_actions():
		var id: String = str(action_name)
		if id.begins_with("ui_"):
			continue
		var keys_line: Label = Label.new()
		keys_line.text = "%s — %s" % [_action_title(id), _action_keys_text(action_name)]
		keys_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		keys_line.add_theme_font_size_override("font_size", UiTheme.fs(15))
		keys_line.modulate = Color(0.42, 0.34, 0.26)
		vbox.add_child(keys_line)

	_help_label = Label.new()
	_help_label.text = HelpPanel.single_line()
	_help_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help_label.custom_minimum_size = Vector2(UiTheme.px(640), 0)
	_help_label.add_theme_font_size_override("font_size", UiTheme.fs(14))
	_help_label.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(_help_label)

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

	var load_title: Label = Label.new()
	load_title.text = "Загрузка"
	load_title.add_theme_font_size_override("font_size", UiTheme.fs(19))
	vbox.add_child(load_title)

	_continue_slot_btn = Button.new()
	_continue_slot_btn.custom_minimum_size = Vector2(0, 38)
	_continue_slot_btn.focus_mode = Control.FOCUS_NONE
	_continue_slot_btn.add_theme_font_size_override("font_size", UiTheme.fs(16))
	_continue_slot_btn.pressed.connect(_on_continue_pressed)
	vbox.add_child(_continue_slot_btn)

	_slot_buttons.clear()
	var slots_count: int = SaveManager.SLOT_COUNT if SaveManager != null else 0
	for s in range(1, slots_count + 1):
		var slot_btn: Button = Button.new()
		slot_btn.custom_minimum_size = Vector2(0, 36)
		slot_btn.focus_mode = Control.FOCUS_NONE
		slot_btn.add_theme_font_size_override("font_size", UiTheme.fs(16))
		slot_btn.pressed.connect(_on_load_slot_pressed.bind(s))
		vbox.add_child(slot_btn)
		_slot_buttons.append(slot_btn)
	_refresh_slot_buttons()

	var hint: Label = Label.new()
	hint.text = "Esc — закрыть меню. «Выйти из мира» сохраняет игру в текущий слот и начинает новый мир с нуля: деревня, задания, время и профессии сбросятся."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", UiTheme.fs(14))
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	_status_label = Label.new()
	_status_label.text = ""
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_font_size_override("font_size", UiTheme.fs(15))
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
	_panel.custom_minimum_size.x = maxf(UiTheme.fit_rect(vp, Vector2(UiTheme.px(700), 0.0)).x, 240.0)
	_scroll.custom_minimum_size.y = UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(420))
	if _help_label != null:
		_help_label.custom_minimum_size.x = minf(UiTheme.px(640), _panel.custom_minimum_size.x - 2.0 * UiTheme.px(24))


func _add_slider_row(parent: VBoxContainer, title: String, min_value: float, max_value: float, step: float, value: float, on_changed: Callable) -> Array:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var label: Label = Label.new()
	label.text = title
	label.custom_minimum_size = Vector2(230, 0)
	label.add_theme_font_size_override("font_size", UiTheme.fs(16))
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
	value_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	row.add_child(value_label)
	return [slider, value_label]


func _add_check_row(parent: VBoxContainer, title: String, value: bool, on_toggled: Callable) -> CheckButton:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var label: Label = Label.new()
	label.text = title
	label.custom_minimum_size = Vector2(230, 0)
	label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	row.add_child(label)

	var check: CheckButton = CheckButton.new()
	check.button_pressed = value
	check.custom_minimum_size = Vector2(240, 32)
	check.focus_mode = Control.FOCUS_NONE
	check.toggled.connect(on_toggled)
	row.add_child(check)
	return check


func _add_option_row(parent: VBoxContainer, title: String) -> OptionButton:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var label: Label = Label.new()
	label.text = title
	label.custom_minimum_size = Vector2(230, 0)
	label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	row.add_child(label)

	var option: OptionButton = OptionButton.new()
	option.custom_minimum_size = Vector2(240, 32)
	option.focus_mode = Control.FOCUS_NONE
	row.add_child(option)
	return option


func _action_title(action_id: String) -> String:
	return str(ACTION_TITLES.get(action_id, action_id))


func _action_keys_text(action_name: StringName) -> String:
	var events: Array = InputMap.action_get_events(action_name)
	var parts: PackedStringArray = PackedStringArray()
	for ev in events:
		if ev == null:
			continue
		var text: String = ev.as_text()
		if text != "":
			parts.append(text)
	return ", ".join(parts) if parts.size() > 0 else "—"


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
	if player != null and (player.get("_placing") == true or (player.has_method("is_build_mode") and bool(player.call("is_build_mode")))):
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
		_refresh_slot_buttons()
		_sync_theme_option()
	else:
		_clear_status()


func _sync_theme_option() -> void:
	if _theme_option == null:
		return
	UiTheme.ensure_theme()
	var idx: int = UiTheme.THEMES.find(UiTheme.current)
	if idx >= 0 and _theme_option.selected != idx:
		_theme_option.selected = idx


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


func _on_music_changed(value: float) -> void:
	_music = value
	_update_music_text()
	_apply_audio_buses()
	_save_settings()


func _on_sfx_changed(value: float) -> void:
	_sfx = value
	_update_sfx_text()
	_apply_audio_buses()
	_save_settings()


func _on_fullscreen_toggled(pressed: bool) -> void:
	_fullscreen = pressed
	_apply_display()
	_save_settings()


func _on_vsync_toggled(pressed: bool) -> void:
	_vsync = pressed
	_apply_display()
	_save_settings()


func _on_fps_selected(index: int) -> void:
	if index < 0 or index >= FPS_LIMITS.size():
		return
	_fps_limit = FPS_LIMITS[index]
	_apply_display()
	_save_settings()


func _on_quality_selected(index: int) -> void:
	if index < 0 or index >= PRESET_SHADOWS.size():
		return
	_quality_preset = index
	_shadow_quality = PRESET_SHADOWS[clampi(index, 0, PRESET_SHADOWS.size() - 1)]
	_msaa_level = PRESET_MSAA[clampi(index, 0, PRESET_MSAA.size() - 1)]
	_motion_blur = PRESET_BLUR[clampi(index, 0, PRESET_BLUR.size() - 1)]
	_taa_enabled = PRESET_TAA[clampi(index, 0, PRESET_TAA.size() - 1)]
	_render_scale = PRESET_RENDER_SCALES[clampi(index, 0, PRESET_RENDER_SCALES.size() - 1)]
	_sync_graphics_widgets()
	_apply_graphics()
	_save_settings()


func _match_quality_preset() -> int:
	for i in range(PRESET_SHADOWS.size()):
		var msaa: int = PRESET_MSAA[clampi(i, 0, PRESET_MSAA.size() - 1)]
		var blur: bool = PRESET_BLUR[clampi(i, 0, PRESET_BLUR.size() - 1)]
		var taa: bool = PRESET_TAA[clampi(i, 0, PRESET_TAA.size() - 1)]
		var scale_value: float = PRESET_RENDER_SCALES[clampi(i, 0, PRESET_RENDER_SCALES.size() - 1)]
		if _shadow_quality == PRESET_SHADOWS[i] and _msaa_level == msaa and _motion_blur == blur and _taa_enabled == taa and absf(_render_scale - scale_value) < 0.01:
			return i
	return 3


func _sync_preset_from_values() -> void:
	_quality_preset = _match_quality_preset()
	if _quality_option != null:
		_quality_option.selected = _quality_preset


func _on_render_scale_changed(value: float) -> void:
	_render_scale = clampf(value, RENDER_SCALE_MIN, RENDER_SCALE_MAX)
	_update_render_scale_text()
	_sync_preset_from_values()
	_apply_graphics()
	_save_settings()


func _sync_graphics_widgets() -> void:
	_quality_preset = _match_quality_preset()
	if _quality_option != null:
		_quality_option.selected = clampi(_quality_preset, 0, QUALITY_NAMES.size() - 1)
	if _shadow_option != null:
		_shadow_option.selected = clampi(_shadow_quality, 0, SHADOW_NAMES.size() - 1)
	if _msaa_option != null:
		_msaa_option.selected = clampi(_msaa_level, 0, MSAA_NAMES.size() - 1)
	if _motion_blur_check != null:
		_motion_blur_check.set_pressed_no_signal(_motion_blur)
	if _taa_check != null:
		_taa_check.set_pressed_no_signal(_taa_enabled)
	if _render_scale_slider != null:
		_render_scale_slider.set_value_no_signal(_render_scale)
	_update_render_scale_text()


func _on_shadow_selected(index: int) -> void:
	if index < 0 or index >= SHADOW_NAMES.size():
		return
	_shadow_quality = index
	_sync_preset_from_values()
	_apply_graphics()
	_save_settings()


func _on_msaa_selected(index: int) -> void:
	if index < 0 or index >= MSAA_NAMES.size():
		return
	_msaa_level = index
	_sync_preset_from_values()
	_apply_graphics()
	_save_settings()


func _on_motion_blur_toggled(pressed: bool) -> void:
	_motion_blur = pressed
	_sync_preset_from_values()
	_save_settings()


func _on_taa_toggled(pressed: bool) -> void:
	_taa_enabled = pressed
	_sync_preset_from_values()
	_apply_graphics()
	_save_settings()


func _on_lang_selected(index: int) -> void:
	if index < 0 or index >= LANG_IDS.size():
		return
	_lang = LANG_IDS[index]
	var loc: Script = load(LOC_PATH) as Script
	if loc != null:
		loc.set_language(_lang)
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


func _update_music_text() -> void:
	if _music_value != null:
		_music_value.text = "%d%%" % int(round(_music))


func _update_sfx_text() -> void:
	if _sfx_value != null:
		_sfx_value.text = "%d%%" % int(round(_sfx))


func _update_render_scale_text() -> void:
	if _render_scale_value != null:
		_render_scale_value.text = "%d%%" % int(round(_render_scale * 100.0))


func _sync_invert_button() -> void:
	if _invert_btn != null:
		_invert_btn.text = "Вкл" if _invert_y else "Выкл"


func _apply_volume() -> void:
	var bus: int = AudioServer.get_bus_index("Master")
	if bus < 0:
		return
	if _volume <= 0.0:
		AudioServer.set_bus_mute(bus, true)
		_set_bus_volume("Master", 0.0)
		return
	AudioServer.set_bus_mute(bus, false)
	_set_bus_volume("Master", _volume)


func _apply_audio_buses() -> void:
	_set_bus_volume("Music", _music)
	_set_bus_volume("SFX", _sfx)


func _set_bus_volume(bus_name: String, percent: float) -> void:
	var bus: int = AudioServer.get_bus_index(bus_name)
	if bus < 0:
		return
	var db: float = linear_to_db(percent / 100.0) if percent > 0.0 else -80.0
	AudioServer.set_bus_volume_db(bus, db)


func _apply_display() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if _fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if _vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = _fps_limit if _fps_limit > 0 else 0


func _apply_graphics() -> void:
	var vp_scale: Viewport = get_viewport()
	if vp_scale != null:
		vp_scale.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp_scale.scaling_3d_scale = clampf(_render_scale, RENDER_SCALE_MIN, RENDER_SCALE_MAX)
	if DisplayServer.get_name() == "headless":
		return
	var scene: Node = get_tree().current_scene
	var sun: DirectionalLight3D = null if scene == null else scene.find_child("Sun", true, false) as DirectionalLight3D
	if sun != null:
		sun.shadow_enabled = _shadow_quality > 0
		if _shadow_quality > 0:
			var idx: int = clampi(_shadow_quality, 0, SHADOW_DISTANCES.size() - 1)
			sun.directional_shadow_max_distance = SHADOW_DISTANCES[idx]
	var vp: Viewport = get_viewport()
	if vp != null:
		if _msaa_level <= 0:
			vp.msaa_3d = Viewport.MSAA_DISABLED
		elif _msaa_level == 1:
			vp.msaa_3d = Viewport.MSAA_2X
		else:
			vp.msaa_3d = Viewport.MSAA_4X
		vp.use_taa = _taa_enabled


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
	_music = clampf(float(cfg.get_value("audio", "music", VOLUME_DEFAULT)), 0.0, 100.0)
	_sfx = clampf(float(cfg.get_value("audio", "sfx", VOLUME_DEFAULT)), 0.0, 100.0)
	_fullscreen = bool(cfg.get_value("video", "fullscreen", false))
	_vsync = bool(cfg.get_value("video", "vsync", true))
	_fps_limit = int(cfg.get_value("video", "fps_limit", 0))
	if not FPS_LIMITS.has(_fps_limit):
		_fps_limit = 0
	_shadow_quality = clampi(int(cfg.get_value("video", "shadow_quality", 2)), 0, SHADOW_NAMES.size() - 1)
	_msaa_level = clampi(int(cfg.get_value("video", "msaa", 2)), 0, MSAA_NAMES.size() - 1)
	_motion_blur = bool(cfg.get_value("video", "motion_blur", true))
	_quality_preset = clampi(int(cfg.get_value("video", "quality_preset", 2)), 0, 3)
	_taa_enabled = bool(cfg.get_value("video", "taa", PRESET_TAA[clampi(_quality_preset, 0, PRESET_TAA.size() - 1)]))
	_render_scale = clampf(float(cfg.get_value("video", "render_scale", 1.5)), RENDER_SCALE_MIN, RENDER_SCALE_MAX)
	_lang = String(cfg.get_value("ui", "lang", "ru"))
	if not LANG_IDS.has(_lang):
		_lang = LANG_IDS[0]
	var loc: Script = load(LOC_PATH) as Script
	if loc != null:
		loc.set_language(_lang)
	UiTheme.set_theme(String(cfg.get_value(UiTheme.SETTINGS_SECTION, UiTheme.SETTINGS_KEY, UiTheme.THEMES[0])))


func _save_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("controls", "mouse_sensitivity", _mouse_sensitivity)
	cfg.set_value("controls", "invert_y", _invert_y)
	cfg.set_value("video", "fov", _camera_fov)
	cfg.set_value("video", "fullscreen", _fullscreen)
	cfg.set_value("video", "vsync", _vsync)
	cfg.set_value("video", "fps_limit", _fps_limit)
	cfg.set_value("video", "shadow_quality", _shadow_quality)
	cfg.set_value("video", "msaa", _msaa_level)
	cfg.set_value("video", "motion_blur", _motion_blur)
	cfg.set_value("video", "taa", _taa_enabled)
	cfg.set_value("video", "quality_preset", _quality_preset)
	cfg.set_value("video", "render_scale", _render_scale)
	cfg.set_value("ui", "lang", _lang)
	cfg.set_value("audio", "volume", _volume)
	cfg.set_value("audio", "music", _music)
	cfg.set_value("audio", "sfx", _sfx)
	cfg.set_value(UiTheme.SETTINGS_SECTION, UiTheme.SETTINGS_KEY, UiTheme.current)
	cfg.save(SETTINGS_PATH)


# ---------------------------------------------------------------- Кнопки

func _on_resume_pressed() -> void:
	_set_open(false)


func _refresh_slot_buttons() -> void:
	var has_valid: bool = false
	for i in range(_slot_buttons.size()):
		var slot: int = i + 1
		var btn: Button = _slot_buttons[i] as Button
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
			btn.text = "Загрузить: слот %d — %s%s" % [slot, str(info.get("saved_at", "")), " (резерв)" if backup else ""]
			btn.disabled = false
		elif exists:
			btn.text = "Слот %d — повреждён" % slot
			btn.disabled = true
		else:
			btn.text = "Слот %d — пусто" % slot
			btn.disabled = true
	if _continue_slot_btn != null:
		_continue_slot_btn.visible = has_valid
		_continue_slot_btn.text = "Загрузить последнее"


func _best_slot() -> int:
	if SaveManager == null:
		return 0
	var best_slot: int = 0
	var best_unix: float = -1.0
	for s in range(1, SaveManager.SLOT_COUNT + 1):
		var info: Dictionary = SaveManager.get_slot_info(s)
		if not (bool(info.get("exists", false)) and (bool(info.get("valid", false)) or bool(info.get("backup", false)))):
			continue
		var u: float = float(info.get("unix", 0.0))
		if u > best_unix:
			best_unix = u
			best_slot = s
	return best_slot


func _on_continue_pressed() -> void:
	var best: int = _best_slot()
	if best <= 0:
		return
	_on_load_slot_pressed(best)


func _on_load_slot_pressed(slot: int) -> void:
	if SaveManager == null:
		return
	if SaveManager.load_game(slot):
		_set_open(false)
	else:
		if _status_label != null:
			_status_label.text = "Не удалось загрузить слот %d." % slot
	_refresh_slot_buttons()


func _on_save_pressed() -> void:
	if SaveManager == null:
		return
	var slot: int = SaveManager.get_current_slot()
	var ok: bool = SaveManager.save_game(slot)
	if _status_label != null:
		_status_label.text = "Игра сохранена (слот %d)." % slot if ok else "Не удалось сохранить игру."
	_refresh_slot_buttons()


func _on_exit_world_pressed() -> void:
	_save_settings()
	if SaveManager != null:
		SaveManager.autosave_now()
	if _status_label != null:
		_status_label.text = "Начинаем новый мир…"
	# Сбрасываем автозагрузки, которые помнят прогресс, и перезапускаем сцену мира.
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
	_set_open(false)
	get_tree().reload_current_scene()


func _on_quit_pressed() -> void:
	_save_settings()
	if SaveManager != null:
		SaveManager.autosave_now()
	if Audio != null:
		Audio.release_all()
	get_tree().quit()


func _clear_status() -> void:
	if _status_label != null:
		_status_label.text = ""
