extends CanvasLayer

var _root: Control = null
var _panel: PanelContainer = null
var _scroll: ScrollContainer = null
var _title_label: Label = null
var _subtitle_label: Label = null
var _body_label: Label = null
var _continue_button: Button = null
var _open: bool = false


func _ready() -> void:
	layer = 40
	add_to_group("ending_screen")
	visible = false
	_build_ui()
	UiTheme.apply_window(_root)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)
	if not Events.ending_reached.is_connected(_on_ending_reached):
		Events.ending_reached.connect(_on_ending_reached)


func _apply_viewport_fit() -> void:
	if _panel == null or _scroll == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size.x = maxf(UiTheme.fit_rect(vp, Vector2(UiTheme.px(720), 0.0)).x, 280.0)
	_scroll.custom_minimum_size = Vector2(minf(UiTheme.px(620), _panel.custom_minimum_size.x - 2.0 * UiTheme.px(24)), UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(420)))


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(UiTheme.px(720), 0)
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

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", UiTheme.fs(28))
	vbox.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.add_theme_font_size_override("font_size", UiTheme.fs(18))
	_subtitle_label.modulate = Color(0.85, 0.78, 0.66)
	vbox.add_child(_subtitle_label)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_scroll.custom_minimum_size = Vector2(UiTheme.px(620), UiTheme.px(420))
	vbox.add_child(_scroll)

	_body_label = Label.new()
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_label.add_theme_font_size_override("font_size", UiTheme.fs(16))
	_scroll.add_child(_body_label)

	_continue_button = Button.new()
	_continue_button.text = "Продолжить"
	_continue_button.pressed.connect(_on_continue_pressed)
	vbox.add_child(_continue_button)

	var footer: Label = Label.new()
	footer.text = "Esc — закрыть"
	footer.add_theme_font_size_override("font_size", UiTheme.fs(12))
	footer.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(footer)


func is_open() -> bool:
	return _open


func _get_endings_data() -> RefCounted:
	var script: GDScript = load("res://data/endings/endings_data.gd")
	if script == null:
		return null
	return script.new()


func _on_continue_pressed() -> void:
	_set_open(false)


func _on_ending_reached(ending_id: String) -> void:
	var data: RefCounted = _get_endings_data()
	var e: Dictionary = {}
	if data != null and data.has_method("get_ending"):
		e = data.get_ending(ending_id)
	if e.is_empty():
		e = {"title": ending_id}
	_title_label.text = String(e.get("title", ending_id))
	_subtitle_label.text = String(e.get("subtitle", ""))
	_body_label.text = String(e.get("body", ""))
	_scroll.scroll_vertical = 0
	_set_open(true)
	if Audio != null:
		Audio.play(&"level_up", -6.0)


func _unhandled_input(event: InputEvent) -> void:
	if _open and event.is_action_pressed(&"ui_cancel"):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _set_open(value: bool) -> void:
	_open = value
	visible = _open
