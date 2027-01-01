extends CanvasLayer

const CFG_PATH := "user://settings.cfg"
const CFG_SECTION := "guide"
const KEY_INTRO := "intro_seen"
const KEY_ITEM := "hint_item"
const KEY_CRAFT := "hint_craft"
const KEY_BUILD := "hint_build"
const KEY_FIRE := "hint_fire"
const KEY_HELP := "hint_help"
const KEY_NEEDS := "hint_needs"
const KEY_SLEEP := "hint_sleep"
const KEY_TALK := "hint_talk"
const KEY_COLONY := "hint_colony"
const KEY_TRADE := "hint_trade"
const LORE_HINT_SECONDS := 12.0
const LORE_QUESTS := {
	"q27_giant_track": "lore_1",
	"q28_find_nest": "lore_2",
	"q29_get_egg": "lore_3",
	"q30_bone_trophy": "lore_4",
	"q31_survive_night": "lore_3",
	"q32_make_peace": "lore_4",
}


static func is_lore_found(card_id: String) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(CFG_PATH) != OK:
		return false
	for qid in LORE_QUESTS:
		if String(LORE_QUESTS[qid]) == card_id:
			if bool(cfg.get_value(CFG_SECTION, "lore_" + String(qid), false)):
				return true
	if bool(cfg.get_value(CFG_SECTION, "lore_" + card_id, false)):
		return true
	return false


var _guide_data: RefCounted = null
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
var _lore_data: RefCounted = null
var _lore_pending: String = ""
var _lore_retries: int = 0


func _enter_tree() -> void:
	_guide_data = load("res://data/guide/guide_data.gd").new()
	Events.item_added.connect(_on_item_added)
	Events.recipe_crafted.connect(_on_recipe_crafted)
	Events.building_placed.connect(_on_building_placed)
	Events.campfire_lit.connect(_on_campfire_lit)
	Events.epoch_changed.connect(_on_epoch_changed)
	Events.game_loaded.connect(_on_game_loaded)
	Events.player_respawned.connect(_on_player_respawned)
	Events.quest_accepted.connect(_on_quest_lore)
	Events.needs_changed.connect(_on_needs_changed)
	Events.player_slept.connect(_on_player_slept)
	Events.npc_talked.connect(_on_npc_talked)
	Events.colony_founded.connect(_on_colony_founded)
	Events.trade_completed.connect(_on_trade_completed)


func _exit_tree() -> void:
	Events.item_added.disconnect(_on_item_added)
	Events.recipe_crafted.disconnect(_on_recipe_crafted)
	Events.building_placed.disconnect(_on_building_placed)
	Events.campfire_lit.disconnect(_on_campfire_lit)
	Events.epoch_changed.disconnect(_on_epoch_changed)
	Events.game_loaded.disconnect(_on_game_loaded)
	Events.player_respawned.disconnect(_on_player_respawned)
	Events.quest_accepted.disconnect(_on_quest_lore)
	Events.needs_changed.disconnect(_on_needs_changed)
	Events.player_slept.disconnect(_on_player_slept)
	Events.npc_talked.disconnect(_on_npc_talked)
	Events.colony_founded.disconnect(_on_colony_founded)
	Events.trade_completed.disconnect(_on_trade_completed)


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
	_panel.custom_minimum_size = Vector2(UiTheme.px(520), 0)
	_center.add_child(_panel)

	_vbox = VBoxContainer.new()
	_panel.add_child(_vbox)

	_title_label = Label.new()
	_vbox.add_child(_title_label)

	_body_label = Label.new()
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vbox.add_child(_body_label)

	_footer_label = Label.new()
	_footer_label.add_theme_font_size_override("font_size", UiTheme.fs(12))
	_vbox.add_child(_footer_label)

	if UiTheme != null:
		UiTheme.apply_window(_root)

	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)

	set_process(false)
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_try_show_intro_if_ready()


func _apply_viewport_fit() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size.x = maxf(UiTheme.fit_rect(vp, Vector2(UiTheme.px(520), 0.0)).x, 240.0)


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
	var cards: Array = _guide_data.get_intro_cards()
	if i < 0 or i >= cards.size():
		return
	var card: Dictionary = cards[i]
	_title_label.text = str(card.get("title", ""))
	_body_label.text = str(card.get("body", ""))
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
		if _intro_index >= _guide_data.get_intro_cards().size():
			_finish_intro()
		else:
			_show_intro_card(_intro_index)
		get_viewport().set_input_as_handled()


func _finish_intro() -> void:
	_intro_active = false
	_intro_shown = true
	_hide_card()
	_cfg_set_bool(KEY_INTRO, true)
	call_deferred("_show_hint_key", KEY_HELP)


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


func _show_hint_key(key: String) -> void:
	if _guide_data == null:
		return
	var h: Dictionary = _guide_data.get_hint(key)
	if h.is_empty():
		return
	_show_hint(key, String(h.get("title", "")), String(h.get("body", "")), float(h.get("seconds", 5.0)))


func _on_quest_lore(quest_id: String) -> void:
	call_deferred("show_lore_for_quest", quest_id)


func _get_lore_data() -> RefCounted:
	if _lore_data == null:
		_lore_data = load("res://data/lore/lore_data.gd").new()
	return _lore_data


func _is_card_busy() -> bool:
	return _intro_active or _hint_mode or _is_menu_visible()


func show_lore_for_quest(quest_id: String) -> bool:
	if not LORE_QUESTS.has(quest_id):
		return false
	if _title_label == null or not is_inside_tree():
		return false
	var card: Dictionary = _get_lore_data().get_card(String(LORE_QUESTS[quest_id]))
	if card.is_empty():
		return false
	var title: String = str(card.get("title", ""))
	var body: String = str(card.get("body", ""))
	if title.is_empty() or body.is_empty():
		return false
	var key: String = "lore_" + quest_id
	if _cfg_get_bool(key):
		return false
	if _is_card_busy():
		_lore_pending = quest_id
		_lore_retries = 0
		_retry_lore_pending()
		return true
	_cfg_set_bool(key, true)
	_hint_mode = true
	_hint_token += 1
	_title_label.text = title
	_body_label.text = body
	_footer_label.text = ""
	_panel.visible = true
	_start_hint_timeout(LORE_HINT_SECONDS)
	return true


func show_lore_card(card_id: String) -> bool:
	if card_id.is_empty() or not is_inside_tree():
		return false
	var card: Dictionary = _get_lore_data().get_card(card_id)
	if card.is_empty():
		return false
	var title: String = str(card.get("title", ""))
	var body: String = str(card.get("body", ""))
	if title.is_empty() or body.is_empty():
		return false
	if _title_label == null or _body_label == null or _panel == null:
		return false
	if _intro_active:
		_finish_intro()
	_hint_mode = true
	_hint_token += 1
	if _footer_label != null:
		_footer_label.text = ""
	_title_label.text = title
	_body_label.text = body
	_panel.visible = true
	_start_hint_timeout(LORE_HINT_SECONDS)
	_cfg_set_bool("lore_" + String(card_id), true)
	return true


func _retry_lore_pending() -> void:
	if _lore_pending.is_empty() or not is_inside_tree():
		return
	if _lore_retries >= 40:
		_lore_pending = ""
		return
	if _is_card_busy():
		_lore_retries += 1
		var timer: SceneTreeTimer = get_tree().create_timer(0.5)
		timer.timeout.connect(_retry_lore_pending)
		return
	var qid: String = _lore_pending
	_lore_pending = ""
	show_lore_for_quest(qid)


func _on_item_added(_id: StringName, _amount: int) -> void:
	_show_hint_key(KEY_ITEM)


func _on_recipe_crafted(_id: StringName, _count: int) -> void:
	_show_hint_key(KEY_CRAFT)


func _on_building_placed(_b: Node) -> void:
	_show_hint_key(KEY_BUILD)


func _on_campfire_lit(_c: Node) -> void:
	_show_hint_key(KEY_FIRE)


func _on_needs_changed(_hunger: float, _thirst: float, _warmth: float) -> void:
	_show_hint_key(KEY_NEEDS)


func _on_player_slept(_hours: int) -> void:
	_show_hint_key(KEY_SLEEP)


func _on_npc_talked(_npc: Node, _player: Node) -> void:
	_show_hint_key(KEY_TALK)


func _on_colony_founded(_founder_name: String) -> void:
	_show_hint_key(KEY_COLONY)


func _on_trade_completed(_npc: Node, _item_id: StringName, _count: int, _bought: bool) -> void:
	_show_hint_key(KEY_TRADE)


func _on_epoch_changed(_epoch_id: String, epoch_index: int, epoch_name: String) -> void:
	if _title_label == null:
		call_deferred("_on_epoch_changed", _epoch_id, epoch_index, epoch_name)
		return
	if _intro_active or _is_menu_visible():
		return
	_hint_mode = true
	_hint_token += 1
	_title_label.text = "Новая эпоха: %s" % epoch_name
	var unlocks: String = EpochManager.get_epoch_unlocks() if EpochManager != null else ""
	_body_label.text = "Эпоха %d" % (epoch_index + 1)
	if unlocks != "":
		_body_label.text += "\nОткрыто: %s" % unlocks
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
	var es: Node = get_tree().get_first_node_in_group("ending_screen")
	if es != null and (es as CanvasLayer).visible:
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
