class_name SkillsPanel
extends CanvasLayer
## Дерево прокачки на клавише H.
##
## Опыт приходит от добычи ресурсов, охоты и боя. Уровни повышаются сами,
## а каждый уровень даёт бонус, который читают другие системы через
## SkillComponent.get_modifier_total("имя_бонуса").
##
## Ветки: Добыча, Ремесло, Бой, Цивилизация.

const BRANCHES: Array = [
	{"title": "Добыча", "skills": ["gathering", "woodcutting", "mining", "hunting"]},
	{"title": "Ремесло", "skills": ["crafting", "building"]},
	{"title": "Бой", "skills": ["combat", "survival"]},
	{"title": "Цивилизация", "skills": ["research", "trade"]},
]

var _root: Control = null
var _columns: HBoxContainer = null
var _body: HBoxContainer = null
var _scroll: ScrollContainer = null
var _mode: String = "skills"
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

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(1000, 620)
	center.add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title: Label = Label.new()
	title.text = "Дерево навыков"
	title.add_theme_font_size_override("font_size", 28)
	vbox.add_child(title)

	_mode_bar = HBoxContainer.new()
	_mode_bar.add_theme_constant_override("separation", 8)
	vbox.add_child(_mode_bar)
	_add_mode_button("Навыки", "skills")
	_add_mode_button("Ремёсла", "professions")

	var hint: Label = Label.new()
	hint.text = "Опыт даёт добыча ресурсов, охота и бой. Уровни растут сами, бонусы вступают в силу сразу.  H / Esc / Tab — закрыть."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 15)
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	_columns = HBoxContainer.new()
	_columns.add_theme_constant_override("separation", 18)
	scroll.add_child(_columns)

	UiTheme.apply_window(_root)


func _add_mode_button(text: String, mode: String) -> void:
	var btn: Button = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(150, 36)
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_set_mode.bind(mode))
	_mode_bar.add_child(btn)


func _set_mode(mode: String) -> void:
	_mode = mode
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
	for group in ["storage_panel", "crafting_menu"]:
		for node in get_tree().get_nodes_in_group(group):
			if node is CanvasLayer and (node as CanvasLayer).visible:
				return false
	return true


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


func _rebuild() -> void:
	if _columns == null:
		return
	for child in _columns.get_children():
		_columns.remove_child(child)
		child.queue_free()

	if _mode == "professions":
		_build_professions()
		return

	for branch in BRANCHES:
		_columns.add_child(_build_branch(branch))
	UiTheme.refresh(_root)


## Ремёсла по эпохам: от каменного века к железу.
func _build_professions() -> void:
	var stages: Array = ProfessionDB.get_stages()
	for stage in stages:
		var stage_id: String = String(stage.get("id", ""))
		var column: VBoxContainer = VBoxContainer.new()
		column.custom_minimum_size = Vector2(232, 0)
		column.add_theme_constant_override("separation", 8)

		var head: Label = Label.new()
		head.text = String(stage.get("name", stage_id))
		head.add_theme_font_size_override("font_size", 20)
		head.modulate = Color(0.45, 0.30, 0.12)
		column.add_child(head)

		var sub: Label = Label.new()
		sub.text = String(stage.get("desc", ""))
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.add_theme_font_size_override("font_size", 12)
		sub.modulate = Color(0.42, 0.34, 0.26)
		column.add_child(sub)

		for profession_id in ProfessionDB.get_all_ids():
			if ProfessionDB.get_stage_of(profession_id) != stage_id:
				continue
			column.add_child(_build_profession_card(StringName(String(profession_id))))

		_columns.add_child(column)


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

	var unlocked: bool = ProfessionDB.is_unlocked(profession_id, _player.skills if _player != null else null)
	var trains: StringName = ProfessionDB.get_recommended_skill(profession_id)

	var row: HBoxContainer = HBoxContainer.new()
	vbox.add_child(row)

	var name_label: Label = Label.new()
	name_label.text = ProfessionDB.get_profession_name(profession_id)
	name_label.add_theme_font_size_override("font_size", 16)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.modulate = Color(1.0, 1.0, 1.0) if unlocked else Color(0.50, 0.44, 0.38)
	row.add_child(name_label)

	var state: Label = Label.new()
	state.text = "открыто" if unlocked else "закрыто"
	state.add_theme_font_size_override("font_size", 13)
	state.modulate = Color(0.16, 0.45, 0.18) if unlocked else Color(0.62, 0.20, 0.14)
	row.add_child(state)

	var desc: Label = Label.new()
	desc.text = String(ProfessionDB.get_profession(profession_id).get("desc", ""))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 12)
	desc.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(desc)

	var train_label: Label = Label.new()
	train_label.text = "Растит навык: %s" % SkillDB.get_skill_name(trains)
	train_label.add_theme_font_size_override("font_size", 12)
	train_label.modulate = Color(0.16, 0.32, 0.50)
	vbox.add_child(train_label)

	if not unlocked:
		var reason: Label = Label.new()
		reason.text = ProfessionDB.get_lock_reason(profession_id, _player.skills if _player != null else null)
		reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		reason.add_theme_font_size_override("font_size", 12)
		reason.modulate = Color(0.62, 0.20, 0.14)
		vbox.add_child(reason)

	return card


func _build_branch(branch: Dictionary) -> Control:
	var box: VBoxContainer = VBoxContainer.new()
	box.custom_minimum_size = Vector2(230, 0)
	box.add_theme_constant_override("separation", 8)

	var head: Label = Label.new()
	head.text = String(branch.get("title", ""))
	head.add_theme_font_size_override("font_size", 21)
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
	name_label.add_theme_font_size_override("font_size", 17)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)

	var level_label: Label = Label.new()
	level_label.text = "ур. %d / %d" % [level, max_level]
	level_label.add_theme_font_size_override("font_size", 15)
	level_label.modulate = Color(0.16, 0.45, 0.18) if level > 0 else Color(0.45, 0.38, 0.30)
	row.add_child(level_label)

	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 12)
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
	effect.add_theme_font_size_override("font_size", 13)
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
		"craft_xp_bonus": "опыт ремесла",
		"build_speed_bonus": "скорость постройки",
		"hunger_rate_reduction": "меньше голода",
		"research_speed_bonus": "скорость исследований",
		"trade_discount": "скидка в торговле",
		"kill_xp_bonus": "опыт за убийство",
		"loot_bonus": "добыча с туш",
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
