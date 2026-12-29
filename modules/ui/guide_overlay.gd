extends CanvasLayer

const CFG_PATH := "user://settings.cfg"
const CFG_SECTION := "guide"
const KEY_INTRO := "intro_seen"
const KEY_ITEM := "hint_item"
const KEY_CRAFT := "hint_craft"
const KEY_BUILD := "hint_build"
const KEY_FIRE := "hint_fire"

const INTRO_CARDS: Array[Dictionary] = [
	{"title": "Добро пожаловать в ORIGIN", "body": "Собирайте ресурсы и стройте: B — строительство, ПКМ — взаимодействие."},
	{"title": "Огонь и костёр", "body": "Разожгите костёр: ПКМ — готовить еду и подкинуть дров. Спать — в шалаше или кровати ночью."},
	{"title": "Колония и торговля", "body": "Основывайте колонию и торгуйте с чужими деревнями."},
	{"title": "Эпохи", "body": "Эпохи растут за навыками и заданиями — следите за подсказками."},
]

var _root: Control
var _center: CenterContainer
var _panel: PanelContainer
var _vbox: VBoxContainer
var _title_label: Label
var _body_label: Label
var _footer_label: Label
var _intro_shown: bool = false
var _intro_active: bool = false
var _intro_index: int = 0
var _hint_mode: bool = false
var _hint_token: int = 0


func _enter_tree() -> void:
	Events.item_added.connect(_on_item_added)
	Events.recipe_crafted.connect(_on_recipe_crafted)
	Events.building_placed.connect(_on_building_placed)
	Events.campfire_lit.connect(_on_campfire_lit)
	Events.epoch_changed.connect(_on_epoch_changed)
	Events.game_loaded.connect(_on_game_loaded)
	Events.player_respawned.connect(_on_player_respawned)


func _exit_tree() -> void:
	Events.item_added.disconnect(_on_item_added)
	Events.recipe_crafted.disconnect(_on_recipe_crafted)
	Events.building_placed.disconnect(_on_building_placed)
	Events.campfire_lit.disconnect(_on_campfire_lit)
	Events.epoch_changed.disconnect(_on_epoch_changed)
	Events.game_loaded.disconnect(_on_game_loaded)
	Events.player_respawned.disconnect(_on_player_respawned)


func _ready() -> void:
	layer = 45
	add_to_group("guide_overlay")
	process_mode = Node.PROCESS_MODE_ALWAYS

	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_center = CenterContainer.new()
	_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_center)

	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.custom_minimum_size = Vector2(520, 0)
	_center.add_child(_panel)

	_vbox = VBoxContainer.new()
	_panel.add_child(_vbox)

	_title_label = Label.new()
	_vbox.add_child(_title_label)

	_body_label = Label.new()
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vbox.add_child(_body_label)

	_footer_label = Label.new()
	_footer_label.add_theme_font_size_override("font_size", 12)
	_vbox.add_child(_footer_label)

	if UiTheme != null:
		UiTheme.apply_window(_root)

	set_process(false)
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_try_show_intro_if_ready()


func _on_player_respawned() -> void:
	_try_show_intro_if_ready()


func _on_game_loaded(_slot: int) -> void:
	_try_show_intro_if_ready.call_deferred()


func _try_show_intro_if_ready() -> void:
	if _is_menu_visible() or not _has_player():
		return
	_try_show_intro()


func _start_hint_timeout(seconds: float) -> void:
	var token: int = _hint_token
	var timer: SceneTreeTimer = get_tree().create_timer(seconds)
	timer.timeout.connect(_on_hint_timeout.bind(token))


func _on_hint_timeout(token: int) -> void:
	if not is_inside_tree() or token != _hint_token or not _hint_mode:
		return
	if _is_menu_visible():
		_start_hint_timeout(0.2)
		return
	_hide_card()


func _try_show_intro() -> void:
	if _intro_shown or _cfg_get_bool(KEY_INTRO):
		_intro_shown = true
		return
	_intro_shown = true
	_intro_index = 0
	_intro_active = true
	_show_intro_card(0)


func _show_intro_card(i: int) -> void:
	_hint_mode = false
	_title_label.text = str(INTRO_CARDS[i]["title"])
	_body_label.text = str(INTRO_CARDS[i]["body"])
	_footer_label.text = "Пробел / Enter — далее, Esc — пропустить"
	_panel.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if not _intro_active:
		return
	if event.is_action_pressed("ui_cancel"):
		_finish_intro()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		_intro_index += 1
		if _intro_index >= INTRO_CARDS.size():
			_finish_intro()
		else:
			_show_intro_card(_intro_index)
		get_viewport().set_input_as_handled()


func _finish_intro() -> void:
	_intro_active = false
	_hide_card()
	_cfg_set_bool(KEY_INTRO, true)


func _hide_card() -> void:
	_hint_token += 1
	_panel.visible = false
	_hint_mode = false


func _show_hint(key: String, title: String, body: String, seconds: float = 5.0) -> void:
	if _title_label == null:
		call_deferred("_show_hint", key, title, body, seconds)
		return
	if _intro_active or not _intro_shown or _is_menu_visible():
		return
	if _cfg_get_bool(key):
		return
	_cfg_set_bool(key, true)
	_hint_mode = true
	_hint_token += 1
	_title_label.text = title
	_body_label.text = body
	_footer_label.text = ""
	_panel.visible = true
	_start_hint_timeout(seconds)


func _on_item_added(_id: StringName, _amount: int) -> void:
	_show_hint(KEY_ITEM, "Сбор", "Ресурсы складываются в инвентарь — Tab.")


func _on_recipe_crafted(_id: StringName, _count: int) -> void:
	_show_hint(KEY_CRAFT, "Крафт", "Крафт — вкладка в меню Tab и станции (ПКМ).")


func _on_building_placed(_b: Node) -> void:
	_show_hint(KEY_BUILD, "Строительство", "Постройки ставятся по B; разбор и ремонт — во взаимодействии.")


func _on_campfire_lit(_c: Node) -> void:
	_show_hint(KEY_FIRE, "Огонь", "ПКМ у костра — готовить еду и подкинуть дров. Спать — в шалаше или кровати ночью.")


func _on_epoch_changed(_epoch_id: String, epoch_index: int, epoch_name: String) -> void:
	if _title_label == null:
		call_deferred("_on_epoch_changed", _epoch_id, epoch_index, epoch_name)
		return
	if _intro_active or _is_menu_visible():
		return
	_hint_mode = true
	_hint_token += 1
	_title_label.text = "Новая эпоха: %s" % epoch_name
	_body_label.text = "Эпоха %d" % (epoch_index + 1)
	_footer_label.text = ""
	_panel.visible = true
	_start_hint_timeout(4.0)


func _cfg_get_bool(key: String) -> bool:
	var cfg := ConfigFile.new()
	var err: int = cfg.load(CFG_PATH)
	if err == OK:
		return bool(cfg.get_value(CFG_SECTION, key, false))
	if err != ERR_FILE_NOT_FOUND:
		push_warning("GuideOverlay: не удалось прочитать настройки (%s)" % error_string(err))
	return false


func _cfg_set_bool(key: String, value: bool) -> void:
	var cfg := ConfigFile.new()
	var err: int = cfg.load(CFG_PATH)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		push_warning("GuideOverlay: не удалось прочитать настройки (%s)" % error_string(err))
	cfg.set_value(CFG_SECTION, key, value)
	var save_err: int = cfg.save(CFG_PATH)
	if save_err != OK:
		push_warning("GuideOverlay: не удалось сохранить настройки (%s)" % error_string(save_err))


func _is_menu_visible() -> bool:
	var mm: Node = get_tree().get_first_node_in_group("main_menu")
	if mm != null and (mm as CanvasLayer).visible:
		return true
	var pm: Node = get_tree().get_first_node_in_group("pause_menu")
	return pm != null and (pm as CanvasLayer).visible


func _has_player() -> bool:
	return get_tree().get_first_node_in_group("player") != null


func is_panel_visible() -> bool:
	return _panel != null and _panel.visible


func get_title_text() -> String:
	return _title_label.text if _title_label != null else ""


func get_body_text() -> String:
	return _body_label.text if _body_label != null else ""


func get_intro_active() -> bool:
	return _intro_active


func skip_intro() -> void:
	if _intro_active:
		_finish_intro()
