class_name SkillsPanel
extends CanvasLayer
## Дерево прокачки на клавише H.
##
## Опыт приходит от добычи ресурсов, охоты и боя. Уровни повышаются сами,
## а каждый уровень даёт бонус, который читают другие системы через
## SkillComponent.get_modifier_total("имя_бонуса").
##
## Ветки: Добыча, Строительство, Бой, Цивилизация.

const BRANCHES: Array = [
	{"title": "Добыча", "skills": ["gathering", "woodcutting", "mining", "hunting", "skinning", "fishing"]},
	{"title": "Строительство", "skills": ["building"]},
	{"title": "Бой", "skills": ["combat", "survival"]},
	{"title": "Цивилизация", "skills": ["research", "trade"]},
]

const PROF_ICONS: Dictionary = {"gathering": "berry", "woodcutting": "crude_axe", "mining": "stone_pickaxe", "hunting": "hunting_bow", "skinning": "skinning_knife", "cooking": "stew", "leatherworking": "leather", "tailoring": "cloth", "blacksmithing": "iron_ingot", "carpentry": "plank", "engineering": "nails", "alchemy": "herbal_tea", "jewelcrafting": "gem", "survival": "campfire", "taming": "egg", "dino_keeping": "dino_egg", "fishing": "fishing_rod"}

const PROF_GROUPS: Array = [
	{"category": "gathering", "title": "Добыча"},
	{"category": "craft", "title": "Ремёсла"},
	{"category": "service", "title": "Умения"},
]

var _root: Control = null
var _panel: PanelContainer = null
var _columns: HBoxContainer = null
var _body: HBoxContainer = null
var _scroll: ScrollContainer = null
var _mode: String = "skills"
var _selected_prof: String = ""
var _mode_bar: HBoxContainer = null
var _open: bool = false
var _player: Actor = null


func _ready() -> void:
	layer = 18
	visible = false
	add_to_group("skills_panel")
	_build_ui()
	Events.skill_level_changed.connect(_on_skill_changed)
	Events.skill_xp_gained.connect(_on_xp_gained)
	Events.profession_learned.connect(_on_profession_changed)
	Events.profession_forgotten.connect(_on_profession_changed)
	Events.profession_skill_changed.connect(_on_profession_skill_changed)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor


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
	_panel.custom_minimum_size = Vector2(UiTheme.px(960), UiTheme.px(580))
	center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 16)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title: Label = Label.new()
	title.text = "Дерево навыков"
	title.add_theme_font_size_override("font_size", UiTheme.fs(28))
	vbox.add_child(title)

	_mode_bar = HBoxContainer.new()
	_mode_bar.add_theme_constant_override("separation", 8)
	vbox.add_child(_mode_bar)
	_add_mode_button("Навыки", "skills")
	_add_mode_button("Профессии", "professions")

	var hint: Label = Label.new()
	hint.text = "Опыт даёт добыча ресурсов, охота и бой. Уровни растут сами, бонусы вступают в силу сразу.  H / Esc / Tab — закрыть."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", UiTheme.fs(15))
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	vbox.add_child(_scroll)

	_columns = HBoxContainer.new()
	_columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_columns.add_theme_constant_override("separation", 18)
	_scroll.add_child(_columns)

	UiTheme.apply_window(_root)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size = UiTheme.fit_rect(vp, Vector2(UiTheme.px(960), UiTheme.px(580)))
	if _scroll != null:
		_scroll.custom_minimum_size = Vector2(0.0, UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(420)))


func _add_mode_button(text: String, mode: String) -> void:
	var btn: Button = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(UiTheme.px(150), UiTheme.px(36))
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_set_mode.bind(mode))
	_mode_bar.add_child(btn)


func _set_mode(mode: String) -> void:
	_mode = mode
	_selected_prof = ""
	if _mode_bar != null:
		var modes: Array[String] = ["skills", "professions"]
		for i in range(_mode_bar.get_child_count()):
			var btn: Button = _mode_bar.get_child(i) as Button
			if btn == null:
				continue
			btn.modulate = Color(1.0, 1.0, 1.0) if modes[i] == mode else Color(0.7, 0.7, 0.72)
	_rebuild()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skills"):
		if _open:
			_set_open(false)
		elif _can_open():
			_set_open(true)
		get_viewport().set_input_as_handled()
		return
	if _open and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory")):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _can_open() -> bool:
	for group in ["inventory_panel", "storage_panel", "crafting_menu", "quest_panel", "dialog_panel", "trade_panel", "main_menu", "pause_menu", "help_panel", "map_panel"]:
		for node in get_tree().get_nodes_in_group(group):
			if node is CanvasLayer and (node as CanvasLayer).visible:
				return false
	return true


func _set_open(value: bool) -> void:
	_open = value
	_selected_prof = ""
	visible = _open
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if rig != null:
		if _open:
			rig.hold_ui(self)
		else:
			rig.release_ui(self)
	if _open:
		if _player == null:
			_find_player()
		_set_mode(_mode)
		_rebuild()


func is_open() -> bool:
	return _open


func _on_skill_changed(_skill_id: StringName, _level: int) -> void:
	if _open:
		_rebuild()


func _on_xp_gained(_skill_id: StringName, _amount: float) -> void:
	if _open:
		_rebuild()


func _on_profession_changed(_profession_id: String) -> void:
	if _open:
		_rebuild()


func _on_profession_skill_changed(_profession_id: String, _skill: int, _old_skill: int) -> void:
	if _open:
		_rebuild()


func _rebuild() -> void:
	if _columns == null:
		return
	for child in _columns.get_children():
		_columns.remove_child(child)
		child.queue_free()

	if _mode == "professions":
		if _selected_prof != "":
			_build_profession_detail(_selected_prof)
		else:
			_build_professions()
		return

	for branch in BRANCHES:
		_columns.add_child(_build_branch(branch))
	UiTheme.refresh(_root)


func _prof_icon_item(profession_id: String) -> String:
	return String(PROF_ICONS.get(profession_id, ""))


func _prof_has_icon_png(profession_id: String) -> bool:
	var item_id: String = _prof_icon_item(profession_id)
	return item_id != "" and ResourceLoader.exists(UiTheme.ICON_DIR + item_id + ".png")


func _build_prof_icon(profession_id: String, px_size: int) -> Control:
	if _prof_has_icon_png(profession_id):
		var icon: TextureRect = TextureRect.new()
		icon.name = "Icon"
		icon.texture = UiTheme.item_icon(_prof_icon_item(profession_id))
		icon.custom_minimum_size = Vector2(UiTheme.px(px_size), UiTheme.px(px_size))
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return icon
	var emoji: Label = Label.new()
	emoji.name = "IconEmoji"
	emoji.text = ProfessionDB.get_icon(profession_id)
	emoji.custom_minimum_size = Vector2(UiTheme.px(px_size), UiTheme.px(px_size))
	emoji.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	emoji.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	emoji.add_theme_font_size_override("font_size", UiTheme.fs(px_size - 12))
	emoji.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return emoji


func _prof_skill(profession_id: String) -> int:
	if ProfessionDB.is_main_profession(profession_id):
		return ProfessionDB.get_skill(profession_id)
	return ProfessionDB.get_skill_from_skills(profession_id, _player.skills if _player != null else null)


func _build_prof_grid(ids: Array) -> GridContainer:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	for raw_id in ids:
		var card: Control = _build_prof_grid_card(String(raw_id))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(card)
	return grid


func _build_professions() -> void:
	var page: VBoxContainer = VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.custom_minimum_size = Vector2(0, 0)
	page.add_theme_constant_override("separation", 8)
	_columns.add_child(page)

	var head: Label = Label.new()
	head.text = "Ваши профессии"
	head.add_theme_font_size_override("font_size", UiTheme.fs(20))
	head.modulate = Color(0.45, 0.30, 0.12)
	page.add_child(head)

	var slots_used: int = ProfessionDB.get_learned_count()
	var total_crafts: int = ProfessionDB.get_craft_ids().size()
	var slot_label: Label = Label.new()
	if slots_used >= total_crafts:
		slot_label.text = "Все ремёсла изучены (%d из %d)" % [slots_used, total_crafts]
	else:
		slot_label.text = "Изучено ремёсел: %d из %d" % [slots_used, total_crafts]
	slot_label.add_theme_font_size_override("font_size", UiTheme.fs(14))
	slot_label.modulate = Color(0.42, 0.34, 0.26)
	page.add_child(slot_label)

	var hint: Label = Label.new()
	hint.text = "Нажмите на профессию — рецепты, шаги и навык"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", UiTheme.fs(13))
	hint.modulate = Color(0.42, 0.34, 0.26)
	page.add_child(hint)

	if slots_used == 0:
		var none: Label = Label.new()
		none.text = "Пока ничего не изучено."
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.add_theme_font_size_override("font_size", UiTheme.fs(13))
		none.modulate = Color(0.42, 0.34, 0.26)
		page.add_child(none)

	var all_ids: Array = ProfessionDB.get_all_ids()
	for group in PROF_GROUPS:
		var category: String = String(group.get("category", ""))
		var group_ids: Array = []
		for raw_id in all_ids:
			if ProfessionDB.get_category(String(raw_id)) == category:
				group_ids.append(String(raw_id))
		if group_ids.is_empty():
			continue
		var group_head: Label = Label.new()
		group_head.text = String(group.get("title", ""))
		group_head.add_theme_font_size_override("font_size", UiTheme.fs(20))
		group_head.modulate = Color(0.45, 0.30, 0.12)
		page.add_child(group_head)
		page.add_child(_build_prof_grid(group_ids))
	UiTheme.refresh(_root)


func _build_prof_grid_card(profession_id: String) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var prof_name: String = ProfessionDB.get_profession_name(profession_id)
	var trainer: String = ProfessionDB.get_trainer_name(profession_id)
	card.tooltip_text = "%s · мастер: %s" % [prof_name, trainer] if trainer != "" else prof_name
	card.gui_input.connect(_on_prof_card_input.bind(profession_id))

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(margin)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)

	row.add_child(_build_prof_icon(profession_id, 44))

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(vbox)

	var name_label: Label = Label.new()
	name_label.text = prof_name
	name_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(name_label)

	var learned: bool = ProfessionDB.is_learned(profession_id)
	var main_prof: bool = ProfessionDB.is_main_profession(profession_id)
	var skill: int = _prof_skill(profession_id)
	var sub: Label = Label.new()
	sub.add_theme_font_size_override("font_size", UiTheme.fs(12))
	sub.modulate = Color(0.42, 0.34, 0.26)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not main_prof:
		sub.text = "%s · навык %d/%d" % [ProfessionDB.get_rank_name_for_skill(skill), skill, ProfessionDB.MAX_SKILL]
	elif learned:
		sub.text = "%s · навык %d/%d · мастер %s" % [ProfessionDB.get_rank_name(profession_id), skill, ProfessionDB.MAX_SKILL, trainer]
	else:
		sub.text = "Не изучена · рецептов: %d · мастер %s" % [RecipeDB.get_by_profession(profession_id).size(), trainer]
	vbox.add_child(sub)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, UiTheme.px(10))
	bar.max_value = float(ProfessionDB.MAX_SKILL)
	bar.value = float(skill)
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(bar)

	return card


func _on_prof_card_input(event: InputEvent, profession_id: String) -> void:
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		_selected_prof = profession_id
		_rebuild()


func _build_profession_detail(profession_id: String) -> void:
	var page: VBoxContainer = VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.custom_minimum_size = Vector2(0, 0)
	page.add_theme_constant_override("separation", 8)
	_columns.add_child(page)

	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	page.add_child(top)

	var back: Button = Button.new()
	back.text = "← Назад"
	back.custom_minimum_size = Vector2(UiTheme.px(110), UiTheme.px(32))
	back.pressed.connect(_on_prof_back_pressed)
	top.add_child(back)

	top.add_child(_build_prof_icon(profession_id, 40))

	var titles: VBoxContainer = VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override("separation", 2)
	top.add_child(titles)

	var trainer_label: Label = Label.new()
	trainer_label.text = "Мастер: %s" % (ProfessionDB.get_trainer_name(profession_id) if ProfessionDB.get_trainer_name(profession_id) != "" else "—")
	trainer_label.add_theme_font_size_override("font_size", UiTheme.fs(13))
	trainer_label.modulate = Color(0.42, 0.34, 0.26)
	titles.add_child(trainer_label)

	if ProfessionDB.is_main_profession(profession_id) and not ProfessionDB.is_learned(profession_id):
		page.add_child(_build_profession_card(StringName(profession_id)))
	else:
		page.add_child(_build_learned_card(profession_id))
	UiTheme.refresh(_root)


func _on_prof_back_pressed() -> void:
	_selected_prof = ""
	_rebuild()


## Карточка изученной профессии: навык 1–300, ранг (Ученик → Мастер) и полоса прогресса.
func _build_learned_card(profession_id: String) -> Control:
	var card: PanelContainer = PanelContainer.new()
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)

	var main_prof: bool = ProfessionDB.is_main_profession(profession_id)
	var skill: int = _prof_skill(profession_id)
	var rank: String = ProfessionDB.get_rank_name(profession_id) if main_prof else ProfessionDB.get_rank_name_for_skill(skill)
	var row: HBoxContainer = HBoxContainer.new()
	vbox.add_child(row)
	var name_label: Label = Label.new()
	name_label.text = ProfessionDB.get_profession_name(profession_id)
	name_label.add_theme_font_size_override("font_size", UiTheme.fs(17))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	var rank_label: Label = Label.new()
	rank_label.text = "%s  ·  %d/%d" % [rank, skill, ProfessionDB.MAX_SKILL]
	rank_label.add_theme_font_size_override("font_size", UiTheme.fs(14))
	rank_label.modulate = Color(0.16, 0.45, 0.18)
	row.add_child(rank_label)

	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, UiTheme.px(12))
	bar.show_percentage = false
	bar.min_value = 0.0
	bar.max_value = float(ProfessionDB.MAX_SKILL)
	bar.step = 0.5
	bar.value = float(skill)
	vbox.add_child(bar)

	var desc: Label = Label.new()
	desc.text = ProfessionDB.get_desc(profession_id)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", UiTheme.fs(12))
	desc.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(desc)

	var how: Label = Label.new()
	if main_prof:
		how.text = "Навык растёт с каждым созданным предметом этой профессии (оранжевые рецепты — всегда, жёлтые и зелёные — медленнее, серые — уже не растут). Крафт — на станции этого ремесла, вкладка «%s»." % ProfessionDB.get_profession_name(profession_id)
	else:
		var desc_text: String = ProfessionDB.get_desc(profession_id)
		how.text = "Навык растёт от обычных действий: %s%s" % [desc_text, "" if desc_text.ends_with(".") else "."]
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	how.add_theme_font_size_override("font_size", UiTheme.fs(12))
	how.modulate = Color(0.16, 0.32, 0.50)
	vbox.add_child(how)

	# Рецепты ремесла по рангам навыка — как список рецептов в окне профессии WoW.
	for band in RecipeDB.get_profession_bands(profession_id):
		var band_rank: Dictionary = band.get("rank", {})
		var band_head: Label = Label.new()
		band_head.text = "%s  ·  %d–%d" % [String(band_rank.get("name", "")), int(band_rank.get("min", 1)), int(band_rank.get("max", 75))]
		band_head.add_theme_font_size_override("font_size", UiTheme.fs(14))
		band_head.modulate = Color(0.45, 0.30, 0.12)
		vbox.add_child(band_head)
		# Внутри ранга — подзаголовки по группам рецептов («Материалы», «Одежда и броня»…).
		for group_entry in RecipeDB.get_grouped(band.get("recipes", []) as Array):
			var sub_head: Label = Label.new()
			sub_head.text = "  " + String(group_entry.get("group", ""))
			sub_head.add_theme_font_size_override("font_size", UiTheme.fs(13))
			sub_head.modulate = Color(0.42, 0.34, 0.26)
			vbox.add_child(sub_head)
			for r in (group_entry.get("recipes", []) as Array):
				var row_box: HBoxContainer = HBoxContainer.new()
				row_box.add_theme_constant_override("separation", 4)
				vbox.add_child(row_box)
				var out: Dictionary = r.get("output", {}) as Dictionary
				var out_id: String = String(out.get("item", &""))
				var out_count: int = int(out.get("count", 1))
				var out_icon: TextureRect = TextureRect.new()
				out_icon.texture = UiTheme.item_icon(out_id)
				out_icon.custom_minimum_size = Vector2(UiTheme.px(26), UiTheme.px(26))
				out_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				out_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				out_icon.mouse_filter = Control.MOUSE_FILTER_STOP
				out_icon.tooltip_text = UiTheme.item_tooltip(out_id, "Результат ×%d  ·  навык %d" % [out_count, int(r.get("prof_skill", 0))])
				row_box.add_child(out_icon)
				var ins: Dictionary = r.get("inputs", {})
				for item_id in ins.keys():
					var qty: int = int(ins[item_id])
					var in_id: String = String(item_id)
					var in_icon: TextureRect = TextureRect.new()
					in_icon.texture = UiTheme.item_icon(in_id)
					in_icon.custom_minimum_size = Vector2(UiTheme.px(18), UiTheme.px(18))
					in_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					in_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					in_icon.mouse_filter = Control.MOUSE_FILTER_STOP
					in_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					in_icon.tooltip_text = UiTheme.item_tooltip(in_id, "Нужно: %d" % qty)
					row_box.add_child(in_icon)
				var recipe_title: String = String(r.get("name", ""))
				if recipe_title == "":
					recipe_title = ItemDB.get_item_name(StringName(out_id))
				var caption: Label = Label.new()
				caption.text = "%s  ·  %s  ·  навык %d" % [
					recipe_title,
					RecipeDB.get_station_name(String(r.get("station", "hand"))),
					int(r.get("prof_skill", 0))
				]
				caption.add_theme_font_size_override("font_size", UiTheme.fs(12))
				caption.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				if _player != null:
					caption.modulate = RecipeDB.get_prof_color(r["id"], _player.skills)
				else:
					caption.modulate = RecipeDB.get_prof_color(r["id"])
				row_box.add_child(caption)
	return card


func _build_profession_card(profession_id: StringName) -> Control:
	var card: PanelContainer = PanelContainer.new()
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)

	var id_str: String = String(profession_id)
	var learned: bool = ProfessionDB.is_learned(id_str)

	var row: HBoxContainer = HBoxContainer.new()
	vbox.add_child(row)

	var name_label: Label = Label.new()
	name_label.text = ProfessionDB.get_profession_name(id_str)
	name_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)

	var state: Label = Label.new()
	state.text = "изучено" if learned else "не изучена"
	state.add_theme_font_size_override("font_size", UiTheme.fs(13))
	state.modulate = Color(0.16, 0.45, 0.18) if learned else Color(0.45, 0.38, 0.30)
	row.add_child(state)

	var desc: Label = Label.new()
	desc.text = ProfessionDB.get_desc(id_str)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", UiTheme.fs(12))
	desc.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(desc)

	# Рецепты профессии: сколько и какие ранги навыка открывают.
	var total: int = 0
	var ranks_needed: Array[String] = []
	for r in RecipeDB.get_by_profession(id_str):
		total += 1
		var need: int = int(r.get("prof_skill", 0))
		if need > 0:
			var txt: String = "%d" % need
			if not ranks_needed.has(txt):
				ranks_needed.append(txt)
	var recipes_label: Label = Label.new()
	recipes_label.text = "Рецептов: %d%s" % [total, ("  ·  навык: " + ", ".join(ranks_needed)) if not ranks_needed.is_empty() else ""]
	recipes_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recipes_label.add_theme_font_size_override("font_size", UiTheme.fs(12))
	recipes_label.modulate = Color(0.16, 0.32, 0.50)
	vbox.add_child(recipes_label)

	if learned:
		var lvl: int = ProfessionDB.get_skill(id_str)
		var lvl_label: Label = Label.new()
		lvl_label.text = "%s: %d / %d" % [ProfessionDB.get_rank_name(id_str), lvl, ProfessionDB.MAX_SKILL]
		lvl_label.add_theme_font_size_override("font_size", UiTheme.fs(13))
		lvl_label.modulate = Color(0.16, 0.45, 0.18)
		vbox.add_child(lvl_label)

	return card


func _build_branch(branch: Dictionary) -> Control:
	var box: VBoxContainer = VBoxContainer.new()
	box.custom_minimum_size = Vector2(UiTheme.px(212), 0)
	box.add_theme_constant_override("separation", 8)

	var head: Label = Label.new()
	head.text = String(branch.get("title", ""))
	head.add_theme_font_size_override("font_size", UiTheme.fs(21))
	head.modulate = Color(0.45, 0.30, 0.12)
	box.add_child(head)

	for skill_id in branch.get("skills", []):
		var id: StringName = StringName(String(skill_id))
		if SkillDB.get_skill(id).is_empty():
			continue
		box.add_child(_build_skill_card(id))

	return box


func _build_skill_card(skill_id: StringName) -> Control:
	var card: PanelContainer = PanelContainer.new()
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)

	var level: int = 0
	var xp: float = 0.0
	if _player != null and _player.skills != null:
		level = _player.skills.get_level(skill_id)
		xp = _player.skills.get_xp(skill_id)
	var max_level: int = SkillDB.get_max_level(skill_id)

	var row: HBoxContainer = HBoxContainer.new()
	vbox.add_child(row)

	var name_label: Label = Label.new()
	name_label.text = SkillDB.get_skill_name(skill_id)
	name_label.add_theme_font_size_override("font_size", UiTheme.fs(17))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)

	var level_label: Label = Label.new()
	level_label.text = "ур. %d / %d" % [level, max_level]
	level_label.add_theme_font_size_override("font_size", UiTheme.fs(15))
	level_label.modulate = Color(0.16, 0.45, 0.18) if level > 0 else Color(0.45, 0.38, 0.30)
	row.add_child(level_label)

	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, UiTheme.px(12))
	bar.show_percentage = false
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.step = 0.001
	bar.value = _level_progress(skill_id, level, xp)

	var bg: StyleBoxFlat = StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.13, 0.15, 0.9)
	bg.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = Color(0.44, 0.78, 0.52)
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill)
	vbox.add_child(bar)

	var effect: Label = Label.new()
	effect.text = _describe_effect(skill_id, level)
	effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	effect.add_theme_font_size_override("font_size", UiTheme.fs(13))
	effect.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(effect)

	return card


func _level_progress(skill_id: StringName, level: int, xp: float) -> float:
	var max_level: int = SkillDB.get_max_level(skill_id)
	if level >= max_level:
		return 1.0
	var from_xp: float = SkillDB.total_xp_for_level(skill_id, level)
	var to_xp: float = SkillDB.total_xp_for_level(skill_id, level + 1)
	var span: float = to_xp - from_xp
	if span <= 0.0:
		return 1.0
	return clampf((xp - from_xp) / span, 0.0, 1.0)


## Человеческое описание бонуса: что даёт каждый уровень и что уже накоплено.
func _describe_effect(skill_id: StringName, level: int) -> String:
	var eff: Dictionary = SkillDB.get_effect_per_level(skill_id)
	if eff.is_empty():
		return ""
	var names: Dictionary = {
		"gather_bonus": "сбор",
		"wood_yield_bonus": "древесина",
		"ore_yield_bonus": "руда",
		"tool_save_chance": "сохранность инструмента",
		"craft_xp_bonus": "опыт за изготовление",
		"build_speed_bonus": "скорость постройки",
		"hunger_rate_reduction": "меньше голода",
		"research_speed_bonus": "скорость исследований",
		"trade_discount": "скидка в торговле",
		"kill_xp_bonus": "опыт за убийство",
		"loot_bonus": "добыча с туш",
		"tame_chance_plus": "шанс приручения",
		"egg_extra_chance": "шанс второго яйца",
	}
	var parts: Array[String] = []
	for key in eff.keys():
		var per_level: float = float(eff[key])
		var total: float = per_level * float(level)
		var label: String = String(names.get(String(key), String(key)))
		parts.append("+%d%% %s за уровень, сейчас +%d%%" % [
			int(round(per_level * 100.0)), label, int(round(total * 100.0))
		])
	return "\n".join(parts)
