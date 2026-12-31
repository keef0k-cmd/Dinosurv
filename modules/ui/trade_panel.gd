class_name TradePanel
extends CanvasLayer
## Окно торговли с жителем-торговцем (открывается из диалога кнопкой «Торговать»).
##
## Слева — товары торговца (кнопка «Купить»), справа — ваш инвентарь
## (кнопка «Продать»). Внизу — «Продать всё сырьё» и монеты с обеих сторон.
## Цены считает Economy: они зависят от эпохи и от навыка «Торговля».
## Esc / Tab — закрыть.

const FEEDBACK_INFO: Color = Color(0.50, 0.32, 0.06)
const FEEDBACK_ERROR: Color = Color(0.62, 0.20, 0.14)
const FEEDBACK_OK: Color = Color(0.16, 0.45, 0.18)

var _root: Control = null
var _panel: PanelContainer = null
var _left_scroll: ScrollContainer = null
var _right_scroll: ScrollContainer = null
var _title: Label = null
var _shop_info: Label = null
var _player_info: Label = null
var _shop_grid: GridContainer = null
var _player_grid: GridContainer = null
var _feedback: Label = null

var _open: bool = false
var _npc: Npc = null
var _player: Actor = null
var _refresh_queued: bool = false


func _ready() -> void:
	layer = 19
	visible = false
	add_to_group("trade_panel")
	_build_ui()
	Events.inventory_changed.connect(_request_refresh)
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Actor


func _npc_village_id() -> String:
	if _npc == null:
		return ""
	var v: Variant = _npc.get("village_id")
	return String(v) if v != null else ""


## Цена продажи count штук торговцу: у чужой деревни — с учётом спроса (рынок 0v).
func _sell_price_for(item_id: StringName, count: int, fv: ForeignVillage = null) -> int:
	if _npc == null:
		return 0
	var vid: String = _npc_village_id()
	if vid == "" or Economy == null:
		return _npc.get_sell_price(item_id) * count
	if fv == null:
		return Economy.get_sell_price_in(vid, item_id) * count
	return Economy.get_sell_total_in(vid, item_id, count)


func _market_village() -> ForeignVillage:
	var vid: String = _npc_village_id()
	if vid == "" or ForeignVillages == null:
		return null
	return ForeignVillages.get_village(vid)


func _trader_coins(fv: ForeignVillage = null) -> int:
	if _npc == null:
		return 0
	if fv == null and _npc_village_id() != "":
		fv = _market_village()
	if fv != null and fv.has_method("get_trader_coins"):
		var raw: Variant = fv.call("get_trader_coins")
		if raw != null:
			return int(raw)
	return _npc.trader_coins


func _has_id(list: Array, item_id: StringName) -> bool:
	var key: String = String(item_id)
	for raw in list:
		if String(raw) == key:
			return true
	return false


func _rep_required(fv: ForeignVillage, item_id: StringName) -> int:
	if fv == null:
		return 0
	if _has_id(fv.trade_sells_60, item_id):
		return Economy.REP_THRESHOLD_HIGH
	if _has_id(fv.trade_sells_30, item_id):
		return Economy.REP_THRESHOLD_MID
	return 0


func _fail_feedback(text: String) -> void:
	if _feedback != null:
		_feedback.text = text
		_feedback.modulate = FEEDBACK_ERROR
	if not _open or _feedback == null:
		Events.action_failed.emit(text)


func _stock_text(fv: ForeignVillage, item_id: StringName) -> String:
	return "сток: %d/%d" % [fv.get_market_stock(item_id), ForeignVillage.MARKET_STOCK_CAP]


func _join_names(ids: Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for raw in ids:
		parts.append(ItemDB.get_item_name(StringName(String(raw))))
	return ", ".join(parts)


# ---------------------------------------------------------------- Публичное API

func open_for(npc: Npc, player: Actor = null) -> void:
	if npc == null or not is_instance_valid(npc):
		return
	_npc = npc
	if player != null:
		_player = player
	_set_open(true)
	_refresh()


func is_open_for(npc: Node) -> bool:
	return _open and _npc == npc


func is_open() -> bool:
	return _open


func close_panel() -> void:
	_set_open(false)


# ---------------------------------------------------------------- UI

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
	_panel.custom_minimum_size = Vector2(UiTheme.px(1160), UiTheme.px(560))
	center.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 16)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	_title = Label.new()
	_title.text = "Торговля"
	_title.add_theme_font_size_override("font_size", UiTheme.fs(28))
	vbox.add_child(_title)

	var hint: Label = Label.new()
	hint.text = "Клик по товару — купить. Клик по своему предмету — продать. Esc или Tab — закрыть."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", UiTheme.fs(15))
	hint.modulate = Color(0.42, 0.34, 0.26)
	vbox.add_child(hint)

	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(columns)

	# --- Левая колонка: товары торговца ---
	var left: VBoxContainer = VBoxContainer.new()
	left.add_theme_constant_override("separation", 8)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)

	_shop_info = Label.new()
	_shop_info.add_theme_font_size_override("font_size", UiTheme.fs(18))
	_shop_info.modulate = Color(0.42, 0.34, 0.26)
	left.add_child(_shop_info)
	_shop_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_left_scroll = ScrollContainer.new()
	_left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_left_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_left_scroll.custom_minimum_size = Vector2(UiTheme.px(540), UiTheme.px(330))
	left.add_child(_left_scroll)

	_shop_grid = GridContainer.new()
	_shop_grid.columns = 1
	_shop_grid.add_theme_constant_override("v_separation", 6)
	_shop_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_scroll.add_child(_shop_grid)

	# --- Правая колонка: инвентарь игрока ---
	var right: VBoxContainer = VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(right)

	_player_info = Label.new()
	_player_info.add_theme_font_size_override("font_size", UiTheme.fs(18))
	_player_info.modulate = Color(0.42, 0.34, 0.26)
	right.add_child(_player_info)

	_right_scroll = ScrollContainer.new()
	_right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_right_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_right_scroll.custom_minimum_size = Vector2(UiTheme.px(540), UiTheme.px(330))
	right.add_child(_right_scroll)

	_player_grid = GridContainer.new()
	_player_grid.columns = 1
	_player_grid.add_theme_constant_override("v_separation", 6)
	_player_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_scroll.add_child(_player_grid)

	var bottom: HBoxContainer = HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 10)
	vbox.add_child(bottom)

	_feedback = Label.new()
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.add_theme_font_size_override("font_size", UiTheme.fs(17))
	_feedback.modulate = FEEDBACK_INFO
	_feedback.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(_feedback)

	var sell_all: Button = Button.new()
	sell_all.text = "Продать всё сырьё"
	sell_all.custom_minimum_size = Vector2(UiTheme.px(190), UiTheme.px(42))
	sell_all.focus_mode = Control.FOCUS_NONE
	sell_all.pressed.connect(_on_sell_all_pressed)
	bottom.add_child(sell_all)

	var close_btn: Button = Button.new()
	close_btn.text = "Закрыть (Tab)"
	close_btn.custom_minimum_size = Vector2(UiTheme.px(150), UiTheme.px(42))
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(close_panel)
	bottom.add_child(close_btn)

	UiTheme.apply_window(_root)
	_apply_viewport_fit()
	if not get_viewport().size_changed.is_connected(_apply_viewport_fit):
		get_viewport().size_changed.connect(_apply_viewport_fit)


func _apply_viewport_fit() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size = UiTheme.fit_rect(vp, Vector2(UiTheme.px(1160), UiTheme.px(560)))
	var scroll_size: Vector2 = Vector2(minf(UiTheme.px(540), vp.x * 0.40), UiTheme.fit_height(vp, 200.0, 180.0, UiTheme.px(330)))
	if _left_scroll != null:
		_left_scroll.custom_minimum_size = scroll_size
	if _right_scroll != null:
		_right_scroll.custom_minimum_size = scroll_size


# ---------------------------------------------------------------- Ввод и открытие

func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory"):
		_set_open(false)
		get_viewport().set_input_as_handled()


func _set_open(value: bool) -> void:
	if _open == value:
		return
	_open = value
	visible = _open
	var rig: CameraRig = get_tree().get_first_node_in_group("camera_rig") as CameraRig
	if rig != null:
		if _open:
			rig.hold_ui(self)
		else:
			rig.release_ui(self)
	if _open:
		_apply_viewport_fit()
		if _player == null:
			_find_player()
		_feedback.text = ""
		_feedback.modulate = FEEDBACK_INFO
	else:
		_npc = null


# ---------------------------------------------------------------- Обновление

func _request_refresh() -> void:
	if not _open or _refresh_queued:
		return
	_refresh_queued = true
	call_deferred("_do_deferred_refresh")


func _do_deferred_refresh() -> void:
	_refresh_queued = false
	if _open:
		_refresh()


func _refresh() -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
	if _player == null or _player.inventory == null:
		return
	if _npc == null or not is_instance_valid(_npc):
		return

	for child in _shop_grid.get_children():
		_shop_grid.remove_child(child)
		child.queue_free()
	for child in _player_grid.get_children():
		_player_grid.remove_child(child)
		child.queue_free()

	_title.text = "Торговля: %s" % _npc.get_display_name()
	var v: Variant = _npc.get("village_id")
	var vid: String = String(v) if v != null else ""
	var fv: ForeignVillage = _market_village()
	var trader_coins: int = _trader_coins(fv)
	_shop_info.text = "У торговца: %d монет  ·  ваша скидка: %d%%" % [
		trader_coins, int(round(Economy.get_discount_of(_player) * 100.0))
	]
	if vid != "" and Economy != null:
		_shop_info.text += "\nРепутация у деревни: %d" % Economy.get_reputation(vid)
		if fv != null:
			var summary: Dictionary = fv.get_market_summary()
			var prod_ids: Array = summary.get("produce", [])
			if not prod_ids.is_empty():
				_shop_info.text += "\nДеревня производит: %s" % _join_names(prod_ids)
			var demand_ids: Array = summary.get("demand", [])
			if demand_ids.is_empty():
				_shop_info.text += "\nЖдут поставок: —"
			else:
				_shop_info.text += "\nЖдут поставок: %s" % _join_names(demand_ids)
	_player_info.text = "У вас: %d монет" % _player.inventory.get_count(Economy.CURRENCY_ITEM)

	for item_id in _npc.get_shop_items():
		_shop_grid.add_child(_build_shop_row(item_id, fv))

	var slots: Array = _player.inventory.get_slots()
	if slots.is_empty():
		var empty_label: Label = Label.new()
		empty_label.text = "Инвентарь пуст"
		empty_label.modulate = Color(0.42, 0.34, 0.26)
		_player_grid.add_child(empty_label)
	for i in range(slots.size()):
		_player_grid.add_child(_build_sell_row(i, fv, trader_coins))
	UiTheme.refresh(_root)


func _build_shop_row(item_id: StringName, fv: ForeignVillage = null) -> Button:
	var button: Button = Button.new()
	button.custom_minimum_size = Vector2(UiTheme.px(520), UiTheme.px(46))
	button.focus_mode = Control.FOCUS_NONE
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", UiTheme.fs(14))
	var stock: int = _npc.inventory.get_count(item_id) if _npc.inventory != null else 0
	var price: int = _npc.get_buy_price(item_id)
	var market_note: String = ""
	if fv != null:
		var parts: PackedStringArray = PackedStringArray()
		if _has_id(fv.goods, item_id):
			parts.append(_stock_text(fv, item_id))
		var mult: float = fv.get_buy_market_mult(item_id)
		if mult < 1.0:
			parts.append("дёшево здесь (×%.2f)" % mult)
		var need: int = _rep_required(fv, item_id)
		if need > 0 and Economy != null and Economy.get_reputation(fv.village_id) < need:
			parts.append("нужна репутация %d" % need)
		if not parts.is_empty():
			market_note = "\n" + "  ·  ".join(parts)
	button.text = "%s  —  %d монет   (у торговца: %d)\n%s%s" % [
		ItemDB.get_item_name(item_id), price, stock, String(ItemDB.get_item(item_id).get("desc", "")), market_note
	]
	var can_afford: bool = _player.inventory.get_count(Economy.CURRENCY_ITEM) >= price
	button.disabled = not can_afford or stock <= 0
	button.modulate = Color(1.0, 1.0, 1.0) if not button.disabled else Color(0.75, 0.72, 0.72)
	button.pressed.connect(_on_buy_pressed.bind(item_id))
	return button


func _build_sell_row(index: int, fv: ForeignVillage = null, trader_coins: int = -1) -> Button:
	var button: Button = Button.new()
	button.custom_minimum_size = Vector2(UiTheme.px(520), UiTheme.px(40))
	button.focus_mode = Control.FOCUS_NONE
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", UiTheme.fs(14))

	var slot: Dictionary = _player.inventory.get_slot(index)
	var id: StringName = slot["id"]
	var count: int = int(slot.get("count", 1))
	if id == Economy.CURRENCY_ITEM:
		button.text = "%s ×%d — это деньги, их не продают" % [ItemDB.get_item_name(id), count]
		button.disabled = true
		return button
	var price: int = _sell_price_for(id, count, fv)
	var market_note: String = ""
	if fv != null:
		var mult: float = fv.get_sell_market_mult(id)
		var parts: PackedStringArray = PackedStringArray()
		if _has_id(fv.goods, id):
			parts.append(_stock_text(fv, id))
		if mult > 1.0:
			parts.append("высокий спрос ×%.2f" % mult)
		if not parts.is_empty():
			market_note = "  (%s)" % ", ".join(parts)
	button.text = "%s ×%d  —  продать по %d%s" % [ItemDB.get_item_name(id), count, price, market_note]
	var have_coins: int = trader_coins if trader_coins >= 0 else _trader_coins(fv)
	if have_coins < price:
		button.disabled = true
		button.modulate = Color(0.75, 0.72, 0.72)
		button.tooltip_text = "У торговца не хватает монет"
	button.pressed.connect(_on_sell_pressed.bind(index))
	return button


# ---------------------------------------------------------------- Кнопки

func _on_buy_pressed(item_id: StringName) -> void:
	if _npc == null or _player == null:
		return
	var price: int = _npc.get_buy_price(item_id)
	var fv: ForeignVillage = _market_village()
	if _npc.inventory == null or _npc.inventory.get_count(item_id) <= 0:
		_fail_feedback("Нет товара у торговца: %s" % ItemDB.get_item_name(item_id))
		return
	if fv != null:
		var need: int = _rep_required(fv, item_id)
		var rep: int = Economy.get_reputation(fv.village_id) if Economy != null else 0
		if need > 0 and rep < need:
			_fail_feedback("Мало репутации: нужно %d, сейчас %d" % [need, rep])
			return
		if _has_id(fv.goods, item_id) and fv.get_market_stock(item_id) <= 0:
			_fail_feedback("Дефицит: %s" % _stock_text(fv, item_id))
			return
	var coins: int = _player.inventory.get_count(Economy.CURRENCY_ITEM)
	if coins < price:
		_fail_feedback("Мало монет: нужно %d, у вас %d" % [price, coins])
		return
	if _npc.trader_coins < 0:
		_npc.trader_coins = 0
	var v: Variant = _npc.get("village_id")
	var vid: String = String(v) if v != null else ""
	var reason: String = Economy.buy(_player, item_id, 1, vid)
	if reason != "":
		_fail_feedback(reason)
		return
	# Товар уходит со склада торговца, монеты — к нему.
	_npc.inventory.remove_item(item_id, 1)
	_npc.trader_coins += price
	_npc.improve_attitude(1)
	_feedback.text = "Куплено: %s за %d монет" % [ItemDB.get_item_name(item_id), price]
	_feedback.modulate = FEEDBACK_OK
	if _player.has_method("add_xp"):
		_player.add_xp(&"trade", 2.0)
	_refresh()


func _on_sell_pressed(index: int) -> void:
	if _npc == null or _player == null:
		return
	var slot: Dictionary = _player.inventory.get_slot(index)
	if slot.is_empty():
		return
	var id: StringName = slot["id"]
	var count: int = int(slot.get("count", 1))
	var fv_click: ForeignVillage = _market_village()
	var price: int = _sell_price_for(id, count, fv_click)
	var have_coins: int = _trader_coins(fv_click)
	if have_coins < price:
		_fail_feedback("У торговца мало монет: нужно %d, есть %d" % [price, have_coins])
		return
	var v: Variant = _npc.get("village_id")
	var vid: String = String(v) if v != null else ""
	var before: int = _player.inventory.get_count(id)
	var coins_before: int = _player.inventory.get_count(Economy.CURRENCY_ITEM)
	var reason: String = Economy.sell(_player, id, count, vid)
	if reason != "":
		_fail_feedback(reason)
		return
	var sold: int = maxi(0, before - _player.inventory.get_count(id))
	var paid: int = maxi(0, _player.inventory.get_count(Economy.CURRENCY_ITEM) - coins_before)
	if fv_click == null:
		_npc.trader_coins -= paid
	# Купленное торговец выставляет на продажу.
	if _npc.inventory != null and sold > 0:
		_npc.inventory.add_item(id, sold)
	_npc.improve_attitude(1)
	_feedback.text = "Продано: %s ×%d за %d монет" % [ItemDB.get_item_name(id), sold, paid]
	_feedback.modulate = FEEDBACK_OK
	if _player.has_method("add_xp"):
		_player.add_xp(&"trade", 2.0)
	_refresh()


func _on_sell_all_pressed() -> void:
	if _npc == null or _player == null:
		return
	var v: Variant = _npc.get("village_id")
	var vid: String = String(v) if v != null else ""
	var result: Array = Economy.sell_all_junk(_player, vid)
	var coins: int = int(result[0])
	var items: int = int(result[1])
	if items <= 0:
		_feedback.text = "Продавать нечего"
		_feedback.modulate = FEEDBACK_INFO
		return
	if _market_village() == null:
		_npc.trader_coins = maxi(0, _npc.trader_coins - coins)
	_feedback.text = "Продано предметов: %d, получено %d монет" % [items, coins]
	_feedback.modulate = FEEDBACK_OK
	if _player.has_method("add_xp"):
		_player.add_xp(&"trade", float(items))
	_refresh()
