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
const ICON_DIR: String = "res://assets/ui/icons/"
const ICON_SIZE: int = 64
const CORNER: int = 16
const UI_SCALE: float = 0.72
const FONT_MIN: int = 12
const FONT: String = "#3B2A1E"
const FONT_SOFT: String = "#6B5140"
const FONT_ACCENT: String = "#FFF8E8"
const FONT_DISABLED: String = "#8C7A66"

const THEMES: Array[String] = ["cozy", "mint", "night"]
const SETTINGS_PATH: String = "user://settings.cfg"
const SETTINGS_SECTION: String = "ui"
const SETTINGS_KEY: String = "theme"
static var current: String = ""
static var theme_version: int = 0
static var _cache: Dictionary = {}
static var _icons: Dictionary = {}
static var _theme: Theme = null
static var _pal: Dictionary = {}
static var _pal_name: String = ""


static func set_theme(theme_name: String) -> void:
	var n: String = String(theme_name).strip_edges().to_lower()
	if not THEMES.has(n):
		n = "cozy"
	current = n
	_theme = null
	theme_version += 1


static func ensure_theme() -> void:
	if current != "":
		return
	var n: String = THEMES[0]
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		n = String(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY, THEMES[0]))
	set_theme(n)


## Текущая палитра темы (с кэшем по имени темы).
static func palette() -> Dictionary:
	ensure_theme()
	return _palette()


static func _palette() -> Dictionary:
	if current == "":
		ensure_theme()
	if _pal_name == current and not _pal.is_empty():
		return _pal
	_pal_name = current
	if current == "mint":
		_pal = {
			"tint": Color(0.82, 0.96, 0.90, 1.0),
			"font": Color("#123B33"),
			"font_soft": Color("#2E6358"),
			"font_accent": Color("#F3FFF9"),
			"font_disabled": Color("#6E9189"),
			"scroll": Color(0.62, 0.86, 0.78, 0.80),
			"slot_tint": Color(0.86, 0.98, 0.93, 1.0),
			"dark_fix": false,
		}
	elif current == "night":
		_pal = {
			"tint": Color(0.25, 0.29, 0.40, 1.0),
			"font": Color("#E4EAF5"),
			"font_soft": Color("#A8B4CA"),
			"font_accent": Color("#0F1622"),
			"font_disabled": Color("#5B6780"),
			"scroll": Color(0.42, 0.48, 0.66, 0.80),
			"slot_tint": Color(0.32, 0.37, 0.50, 1.0),
			"dark_fix": true,
		}
	else:
		_pal = {
			"tint": Color(1, 1, 1, 1),
			"font": Color(FONT),
			"font_soft": Color(FONT_SOFT),
			"font_accent": Color(FONT_ACCENT),
			"font_disabled": Color(FONT_DISABLED),
			"scroll": Color(0.64, 0.55, 0.42, 0.80),
			"slot_tint": Color(1, 1, 1, 1),
			"dark_fix": false,
		}
	return _pal


static func tex(name: String) -> Texture2D:
	if _cache.has(name):
		return _cache[name]
	var path: String = DIR + name + ".png"
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		t = load(path) as Texture2D
	_cache[name] = t
	return t


static func px(base: float) -> float:
	return maxf(1.0, roundf(base * UI_SCALE))


static func fs(base: int) -> int:
	return maxi(FONT_MIN, roundi(base * UI_SCALE))


static func fit_rect(vp: Vector2, base: Vector2, margin: float = 24.0) -> Vector2:
	return Vector2(maxf(base.x if base.x < vp.x - margin * 2.0 else vp.x - margin * 2.0, 0.5), maxf(base.y if base.y < vp.y - margin * 2.0 else vp.y - margin * 2.0, 0.5))


static func fit_height(vp: Vector2, keep: float = 200.0, floor_v: float = 180.0, ceil_v: float = 560.0) -> float:
	return clampf(vp.y - keep, floor_v, ceil_v)


static func style(name: String, margin: int = CORNER, pad_x: float = 0.0, pad_y: float = 0.0, tint_override: Variant = null) -> StyleBoxTexture:
	ensure_theme()
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	var t: Texture2D = tex(name)
	sb.texture = t
	sb.modulate_color = tint_override if tint_override != null else _palette()["tint"]
	if t == null:
		return sb
	if margin == 0:
		margin = CORNER
	var m: float = px(float(margin))
	sb.texture_margin_left = m
	sb.texture_margin_top = m
	sb.texture_margin_right = m
	sb.texture_margin_bottom = m
	sb.content_margin_left = px(pad_x)
	sb.content_margin_right = px(pad_x)
	sb.content_margin_top = px(pad_y)
	sb.content_margin_bottom = px(pad_y)
	return sb


## Общая тема: кнопки, вкладки, полосы, подсказки, прокрутка.
static func get_theme() -> Theme:
	ensure_theme()
	if _theme != null:
		return _theme
	var pal: Dictionary = _palette()
	var c_font: Color = pal["font"]
	var c_accent: Color = pal["font_accent"]
	var c_disabled: Color = pal["font_disabled"]
	var t: Theme = Theme.new()
	t.default_font_size = fs(16)

	# --- Обычная кнопка ---
	t.set_stylebox("normal", "Button", style("Button_Normal", CORNER, 12, 5))
	t.set_stylebox("hover", "Button", style("Button_Hover", CORNER, 12, 5))
	t.set_stylebox("pressed", "Button", style("Button_Pressed", CORNER, 12, 5))
	t.set_stylebox("disabled", "Button", style("Button_Disabled", CORNER, 12, 5))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", c_font)
	t.set_color("font_hover_color", "Button", c_font)
	t.set_color("font_pressed_color", "Button", c_font)
	t.set_color("font_focus_color", "Button", c_font)
	t.set_color("font_hover_pressed_color", "Button", c_font)
	t.set_color("font_disabled_color", "Button", c_disabled)
	# Акцентная кнопка (красная) — главное действие: «Создать», «Купить» и т.п.
	t.set_type_variation("AccentButton", "Button")
	t.set_stylebox("normal", "AccentButton", style("Button_Accent_Normal", CORNER, 12, 5))
	t.set_stylebox("hover", "AccentButton", style("Button_Accent_Hover", CORNER, 12, 5))
	t.set_stylebox("pressed", "AccentButton", style("Button_Accent_Pressed", CORNER, 12, 5))
	t.set_stylebox("disabled", "AccentButton", style("Button_Accent_Disabled", CORNER, 12, 5))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "AccentButton", c_accent)

	# --- Полоса прогресса ---
	t.set_stylebox("background", "ProgressBar", style("Bar_Health_0", 8))
	t.set_stylebox("fill", "ProgressBar", style("Bar_Health_4", 8))
	t.set_color("font_color", "ProgressBar", c_font)

	# --- Прокрутка ---
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = pal["scroll"]
	track.set_corner_radius_all(int(px(4)))
	track.content_margin_left = px(9)
	track.content_margin_right = px(9)
	track.content_margin_top = px(9)
	track.content_margin_bottom = px(9)
	var grabber: StyleBoxTexture = style("Button_Normal", 8)
	grabber.modulate_color = Color(1.0, 0.94, 0.80, 1.0) if not bool(pal["dark_fix"]) else Color(1.25, 1.25, 1.35, 1.0)
	var grabber_hi: StyleBoxTexture = style("Button_Hover", 8)
	grabber_hi.modulate_color = Color(1.0, 1.0, 1.0, 1.0) if not bool(pal["dark_fix"]) else Color(1.45, 1.45, 1.55, 1.0)
	var grabber_pr: StyleBoxTexture = style("Button_Pressed", 8)
	grabber_pr.modulate_color = Color(0.92, 0.86, 0.72, 1.0) if not bool(pal["dark_fix"]) else Color(1.05, 1.05, 1.15, 1.0)
	t.set_stylebox("scroll", "VScrollBar", track)
	t.set_stylebox("grabber", "VScrollBar", grabber)
	t.set_stylebox("grabber_highlight", "VScrollBar", grabber_hi)
	t.set_stylebox("grabber_pressed", "VScrollBar", grabber_pr)
	t.set_stylebox("scroll", "HScrollBar", track.duplicate())
	t.set_stylebox("grabber", "HScrollBar", grabber.duplicate())
	t.set_stylebox("grabber_highlight", "HScrollBar", grabber_hi.duplicate())
	t.set_stylebox("grabber_pressed", "HScrollBar", grabber_pr.duplicate())

	# --- Прочее ---
	t.set_stylebox("panel", "TooltipPanel", style("Tooltip", CORNER, 8, 4))
	t.set_color("font_color", "TooltipLabel", c_font)
	t.set_stylebox("panel", "PopupMenu", style("Panel"))
	t.set_stylebox("panel", "PanelContainer", style("Panel"))
	t.set_stylebox("panel", "Panel", style("Panel"))
	_theme = t
	return t


## Стиль слота (для хотбара и т.п.).
static func slot_style() -> StyleBoxTexture:
	return style("Slot", CORNER, 0.0, 0.0, palette()["slot_tint"])


static func slot_selected_style() -> StyleBoxTexture:
	return style("Slot_Selected", CORNER, 0.0, 0.0, palette()["slot_tint"])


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
					if pref != "! Взять":
						var rec_b: Color = Color(1, 1, 1)
						if b.has_meta("ui_fixed"):
							rec_b = _col(b.get_meta("ui_fixed"))
						elif b.has_meta("ui_base_mod"):
							rec_b = _col(b.get_meta("ui_base_mod"))
						if _col(b.modulate) == rec_b:
							b.modulate = Color(1, 1, 1)
							b.set_meta("ui_fixed", Color(1, 1, 1))
					break
	for child in node.get_children():
		_dress(child, depth + 1, tabs, active_tab)


static func reapply_all(root_node: Node) -> void:
	if root_node == null:
		return
	if root_node.has_method("apply_theme"):
		root_node.call("apply_theme")
	if root_node is Control:
		var c: Control = root_node as Control
		if c.theme != null and int(c.get_meta("ui_reapplied", -1)) != theme_version:
			c.set_meta("ui_reapplied", theme_version)
			c.theme = get_theme()
			_dress(c, 0)
			_fix_label_colors(c)
	for child in root_node.get_children():
		reapply_all(child)


## Перекрашивает светлые подписи в тёмные (они писались под тёмный фон).
## Насыщенные цвета (зелёный «успех», красный «ошибка», золото) темнеет,
## сохраняя оттенок; серый/белый становится мягким коричневым.
## При первом визите исходный цвет сохраняется в meta `ui_base_mod`, а
## применённый нами — в meta `ui_fixed`; если код после этого выставил свой
## смысловой цвет (зелёный/красный/золотой фидбек), он не затирается.
static func _fix_label_colors(node: Node) -> void:
	if current == "":
		ensure_theme()
	var pal: Dictionary = _palette()
	var dark_fix: bool = pal["dark_fix"]
	if node is Label:
		var l: Label = node as Label
		if l.modulate.a <= 0.05:
			pass
		else:
			if not l.has_meta("ui_base_mod"):
				l.set_meta("ui_base_mod", _col(l.modulate))
			var m: Color = _col(l.get_meta("ui_base_mod"))
			var cur: Color = _col(l.modulate)
			var owned: bool = false
			if not l.has_meta("ui_fixed"):
				owned = true
			elif cur == _col(l.get_meta("ui_fixed")):
				owned = true
			if owned:
				var out: Color = m
				var mx: float = maxf(m.r, maxf(m.g, m.b))
				var mn: float = minf(m.r, minf(m.g, m.b))
				if dark_fix:
					# Тёмная тема: поднимаем яркость, сохраняя оттенок смысловых цветов.
					if mx < 0.55:
						var h: float = m.h
						var s: float = (mx - mn) / maxf(mx, 0.001)
						if s < 0.12:
							out = _col(pal["font_soft"])
						else:
							out = Color.from_hsv(h, s, maxf(0.78, mx), m.a)
						out.a = m.a
				elif mx > 0.55:
					var sat: float = (mx - mn) / maxf(mx, 0.001)
					out = _col(pal["font_soft"])
					if sat > 0.18:
						var hh: float = m.h
						out = Color.from_hsv(hh, clampf(sat * 0.9, 0.25, 0.75), clampf(mx * 0.42, 0.2, 0.5))
					out.a = m.a
				l.modulate = out
				l.set_meta("ui_fixed", _col(out))
			else:
				# Цвет выставлен кодом (зелёный/красный/золотой фидбек) — не трогаем.
				l.set_meta("ui_fixed", cur)
	for child in node.get_children():
		_fix_label_colors(child)


static func _col(c: Color) -> Color:
	return Color(c.r, c.g, c.b, c.a)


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


## Автозагрузка ItemDB (в static-функции берём через дерево).
static func _item_db() -> Node:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	if loop == null:
		return null
	return loop.root.get_node_or_null("ItemDB")


## Иконка предмета: PNG из assets/ui/icons/<id>.png или заглушка по типу предмета.
static func item_icon(item_id: String) -> Texture2D:
	var key: String = String(item_id)
	if _icons.has(key):
		return _icons[key]
	var tex2d: Texture2D = null
	if key != "" and ResourceLoader.exists(ICON_DIR + key + ".png"):
		tex2d = load(ICON_DIR + key + ".png") as Texture2D
	if tex2d == null:
		tex2d = _make_stub_icon(key, _icon_type(key))
	_icons[key] = tex2d
	return tex2d


## Цвет заглушки по типу предмета.
static func _icon_color(type_name: String) -> Color:
	match type_name:
		"resource":
			return Color(0.45, 0.58, 0.40, 1.0)
		"tool":
			return Color(0.46, 0.52, 0.60, 1.0)
		"weapon":
			return Color(0.60, 0.36, 0.28, 1.0)
		"food":
			return Color(0.74, 0.58, 0.28, 1.0)
		"placeable", "block":
			return Color(0.55, 0.55, 0.55, 1.0)
	return Color(0.64, 0.62, 0.57, 1.0)


## Пустой id — серая заглушка, иначе тип из ItemDB (или default).
static func _icon_type(item_id: String) -> String:
	if item_id == "":
		return "gray"
	var db: Node = _item_db()
	if db == null:
		return "default"
	return String(db.call("get_type", StringName(item_id)))


static func _make_stub_icon(_item_id: String, type_name: String) -> Texture2D:
	var img: Image = Image.create(ICON_SIZE, ICON_SIZE, false, Image.FORMAT_RGBA8)
	var fill: Color = Color(0.50, 0.50, 0.50, 1.0) if type_name == "gray" else _icon_color(type_name)
	var border: Color = Color(fill.r * 0.72, fill.g * 0.72, fill.b * 0.72, fill.a)
	img.fill(fill)
	img.fill_rect(Rect2i(0, 0, ICON_SIZE, 2), border)
	img.fill_rect(Rect2i(0, ICON_SIZE - 2, ICON_SIZE, 2), border)
	img.fill_rect(Rect2i(0, 2, 2, ICON_SIZE - 4), border)
	img.fill_rect(Rect2i(ICON_SIZE - 2, 2, 2, ICON_SIZE - 4), border)
	return ImageTexture.create_from_image(img)


## Текст подсказки предмета: «Имя[ \nОписание][\nExtra]», нет предмета — сам id.
static func item_tooltip(item_id: String, extra: String = "") -> String:
	var db: Node = _item_db()
	if db == null:
		return item_id
	var id: StringName = StringName(item_id)
	if not bool(db.call("has_item", id)):
		return item_id
	var item: Dictionary = db.call("get_item", id)
	var lines: Array[String] = []
	lines.append(String(item.get("name", item_id)))
	var desc: String = String(item.get("desc", ""))
	if desc != "":
		lines.append(desc)
	if extra != "":
		lines.append(extra)
	return "\n".join(lines)
