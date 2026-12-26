class_name UiTheme
extends RefCounted
## Единый «уютный» стиль интерфейса из набора Cozy Pixel UI (Cream, x2).
## Набор пиксельный: текстуры растягиваются через Nine Patch (края 16 px у x2),
## фильтр — ближайший пиксель. Текст тёмно-коричневый — на кремовых панелях
## светлый не читался бы.
##
## Как применять:
##   - окно/меню: UiTheme.apply_window(root_control) — тема для всех кнопок,
##     вкладок, полос, прокрутки + кремовые панели + тёмный текст;
##   - горячая панель HUD: отдельные стили UiTheme.slot_style() / selected_style().

const DIR: String = "res://assets/ui/cozy/"
const CORNER: int = 16
const FONT: String = "#3B2A1E"
const FONT_SOFT: String = "#6B5140"
const FONT_ACCENT: String = "#FFF8E8"
const FONT_DISABLED: String = "#8C7A66"

static var _cache: Dictionary = {}
static var _theme: Theme = null


static func tex(name: String) -> Texture2D:
	if _cache.has(name):
		return _cache[name]
	var path: String = DIR + name + ".png"
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		t = load(path) as Texture2D
	_cache[name] = t
	return t


static func style(name: String, margin: int = CORNER, pad_x: float = 0.0, pad_y: float = 0.0) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	var t: Texture2D = tex(name)
	sb.texture = t
	if t == null:
		return sb
	if margin == 0:
		margin = CORNER
	sb.texture_margin_left = margin
	sb.texture_margin_top = margin
	sb.texture_margin_right = margin
	sb.texture_margin_bottom = margin
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


## Общая тема: кнопки, вкладки, полосы, подсказки, прокрутка.
static func get_theme() -> Theme:
	if _theme != null:
		return _theme
	var t: Theme = Theme.new()
	t.default_font_size = 16

	# --- Обычная кнопка ---
	t.set_stylebox("normal", "Button", style("Button_Normal", CORNER, 12, 5))
	t.set_stylebox("hover", "Button", style("Button_Hover", CORNER, 12, 5))
	t.set_stylebox("pressed", "Button", style("Button_Pressed", CORNER, 12, 5))
	t.set_stylebox("disabled", "Button", style("Button_Disabled", CORNER, 12, 5))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Color(FONT))
	t.set_color("font_hover_color", "Button", Color(FONT))
	t.set_color("font_pressed_color", "Button", Color(FONT))
	t.set_color("font_focus_color", "Button", Color(FONT))
	t.set_color("font_hover_pressed_color", "Button", Color(FONT))
	t.set_color("font_disabled_color", "Button", Color(FONT_DISABLED))
	# Акцентная кнопка (красная) — главное действие: «Создать», «Купить» и т.п.
	t.set_type_variation("AccentButton", "Button")
	t.set_stylebox("normal", "AccentButton", style("Button_Accent_Normal", CORNER, 12, 5))
	t.set_stylebox("hover", "AccentButton", style("Button_Accent_Hover", CORNER, 12, 5))
	t.set_stylebox("pressed", "AccentButton", style("Button_Accent_Pressed", CORNER, 12, 5))
	t.set_stylebox("disabled", "AccentButton", style("Button_Accent_Disabled", CORNER, 12, 5))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "AccentButton", Color(FONT_ACCENT))

	# --- Полоса прогресса ---
	t.set_stylebox("background", "ProgressBar", style("Bar_Health_0", 8))
	t.set_stylebox("fill", "ProgressBar", style("Bar_Health_4", 8))
	t.set_color("font_color", "ProgressBar", Color(FONT))

	# --- Прокрутка ---
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = Color(0.80, 0.73, 0.60, 0.45)
	track.set_corner_radius_all(4)
	t.set_stylebox("scroll", "VScrollBar", track)
	t.set_stylebox("grabber", "VScrollBar", style("Button_Normal", 8))
	t.set_stylebox("grabber_highlight", "VScrollBar", style("Button_Hover", 8))
	t.set_stylebox("grabber_pressed", "VScrollBar", style("Button_Pressed", 8))
	t.set_stylebox("scroll", "HScrollBar", track)
	t.set_stylebox("grabber", "HScrollBar", style("Button_Normal", 8))
	t.set_stylebox("grabber_highlight", "HScrollBar", style("Button_Hover", 8))
	t.set_stylebox("grabber_pressed", "HScrollBar", style("Button_Pressed", 8))

	# --- Прочее ---
	t.set_stylebox("panel", "TooltipPanel", style("Tooltip", CORNER, 8, 4))
	t.set_color("font_color", "TooltipLabel", Color(FONT))
	t.set_stylebox("panel", "PopupMenu", style("Panel"))
	t.set_stylebox("panel", "PanelContainer", style("Panel"))
	t.set_stylebox("panel", "Panel", style("Panel"))
	_theme = t
	return t


## Стиль слота (для хотбара и т.п.).
static func slot_style() -> StyleBoxTexture:
	return style("Slot", CORNER)


static func slot_selected_style() -> StyleBoxTexture:
	return style("Slot_Selected", CORNER)


## Стиль окна целиком: тема + кремовые панели + тёмный текст.
## tabs — кнопки-вкладки окна (активная получает Tab_Active, остальные Tab_Inactive).
static func apply_window(root_control: Control, tabs: Array = [], active_tab: Button = null) -> void:
	if root_control == null:
		return
	root_control.theme = get_theme()
	_dress(root_control, 0, tabs, active_tab)
	_fix_label_colors(root_control)


## Докрасить заново созданные элементы (списки рецептов, задания, товары, слоты).
## Вызывать в конце _refresh() у окон.
static func refresh(root_control: Control) -> void:
	if root_control == null:
		return
	_dress(root_control, 1)
	_fix_label_colors(root_control)


## Перекрасить кнопки-вкладки (вызывать при переключении вкладки).
static func refresh_tabs(tabs: Array, active_tab: Button) -> void:
	for raw in tabs:
		var b: Button = raw as Button
		if b == null:
			continue
		var on: bool = b == active_tab
		b.add_theme_stylebox_override("normal", style("Tab_Active" if on else "Tab_Inactive", CORNER, 12, 6))
		b.add_theme_stylebox_override("hover", style("Tab_Active", CORNER, 12, 6))
		b.add_theme_stylebox_override("pressed", style("Tab_Active", CORNER, 12, 6))
		b.modulate = Color(1, 1, 1)


## Главные действия — красные акцентные кнопки.
const ACCENT_PREFIXES: Array[String] = ["Создать", "Купить", "Взять всё", "Принять задание", "! Взять", "✓ Сдать", "Взять задание", "Сдать задание"]


static func _dress(node: Node, depth: int, tabs: Array = [], active_tab: Button = null) -> void:
	if node is PanelContainer:
		var pc: PanelContainer = node as PanelContainer
		pc.add_theme_stylebox_override("panel", style("Panel" if depth <= 0 else "Panel_Inset"))
	elif node is Button:
		var b: Button = node as Button
		b.focus_mode = Control.FOCUS_NONE
		_hook_click(b)
		if tabs.has(b):
			var on: bool = b == active_tab or (active_tab == null and tabs.find(b) == 0)
			b.add_theme_stylebox_override("normal", style("Tab_Active" if on else "Tab_Inactive", CORNER, 12, 6))
			b.add_theme_stylebox_override("hover", style("Tab_Active", CORNER, 12, 6))
			b.add_theme_stylebox_override("pressed", style("Tab_Active", CORNER, 12, 6))
		elif b.custom_minimum_size.x <= 135.0 and b.custom_minimum_size.y >= 60.0:
			# Слот инвентаря/склада: рамка-ячейка из набора.
			b.add_theme_stylebox_override("normal", style("Slot", CORNER, 4, 4))
			b.add_theme_stylebox_override("hover", style("Slot_Selected", CORNER, 4, 4))
			b.add_theme_stylebox_override("pressed", style("Slot_Selected", CORNER, 4, 4))
			b.add_theme_stylebox_override("disabled", style("Panel_Inset", CORNER, 4, 4))
		else:
			for pref in ACCENT_PREFIXES:
				if String(b.text).begins_with(pref):
					b.theme_type_variation = &"AccentButton"
					if pref.begins_with("✓") or pref.begins_with("Сдать") or pref.begins_with("Создать") or pref.begins_with("Купить") or pref.begins_with("Взять всё") or pref.begins_with("Принять") or pref.begins_with("Взять зад"):
						b.modulate = Color(1, 1, 1)
					break
	for child in node.get_children():
		_dress(child, depth + 1, tabs, active_tab)


## Перекрашивает светлые подписи в тёмные (они писались под тёмный фон).
## Насыщенные цвета (зелёный «успех», красный «ошибка», золото) темнеет,
## сохраняя оттенок; серый/белый становится мягким коричневым.
static func _fix_label_colors(node: Node) -> void:
	if node is Label:
		var l: Label = node as Label
		var m: Color = l.modulate
		var mx: float = maxf(m.r, maxf(m.g, m.b))
		var mn: float = minf(m.r, minf(m.g, m.b))
		if mx > 0.55:
			var sat: float = (mx - mn) / maxf(mx, 0.001)
			var out: Color = Color(FONT_SOFT)
			if sat > 0.18:
				var h: float = m.h
				out = Color.from_hsv(h, clampf(sat * 0.9, 0.25, 0.75), clampf(mx * 0.42, 0.2, 0.5))
			out.a = m.a
			l.modulate = out
	for child in node.get_children():
		_fix_label_colors(child)


## Звук клика и наведения на кнопки. Подключается один раз: повторная покраска не дублирует.
static func _hook_click(b: Button) -> void:
	if b.has_meta("audio_click"):
		return
	b.set_meta("audio_click", true)
	b.pressed.connect(_on_ui_pressed)
	b.mouse_entered.connect(_on_ui_hover)


static func _on_ui_pressed() -> void:
	var audio: Node = _audio()
	if audio != null:
		audio.call("play_click")


static func _on_ui_hover() -> void:
	var audio: Node = _audio()
	if audio != null:
		audio.call("play", &"ui_rollover", -16.0, 0.05)


## Автозагрузка Audio (в static-функции берём через дерево, не завися от порядка загрузки).
static func _audio() -> Node:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	if loop == null:
		return null
	return loop.root.get_node_or_null("Audio")
