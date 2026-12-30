extends Node
## ItemDB — читает res://data/items/items_data.gd и отвечает на вопросы о предметах.

var _items: Dictionary = {}


func _ready() -> void:
	_load_items()


func _load_items() -> void:
	var path: String = "res://data/items/items_data.gd"
	if not ResourceLoader.exists(path):
		push_error("ItemDB: не найден файл данных: " + path)
		return
	var scr = load(path)
	if scr == null:
		push_error("ItemDB: не удалось загрузить: " + path)
		return
	var data_obj = scr.new()
	if data_obj == null or not data_obj.has_method("get_items"):
		push_error("ItemDB: в файле данных нет метода get_items()")
		return
	_items = data_obj.call("get_items")
	print("ItemDB: загружено предметов: %d" % _items.size())


func has_item(item_id: StringName) -> bool:
	return _items.has(String(item_id))


func get_item(item_id: StringName) -> Dictionary:
	return _items.get(String(item_id), {})


func get_desc(item_id: StringName) -> String:
	return String(get_item(item_id).get("desc", ""))


func get_item_name(item_id: StringName) -> String:
	var item: Dictionary = get_item(item_id)
	return String(item.get("name", String(item_id)))


func get_type(item_id: StringName) -> String:
	return String(get_item(item_id).get("type", "resource"))


func is_tool(item_id: StringName) -> bool:
	return get_type(item_id) == "tool"


func is_placeable(item_id: StringName) -> bool:
	return get_type(item_id) == "placeable"


func is_upgrade(item_id: StringName) -> bool:
	return get_type(item_id) == "upgrade"


func is_currency(item_id: StringName) -> bool:
	return get_type(item_id) == "currency"


## Базовая цена предмета в монетах. Если в данных нет price — считаем по редкости.
func get_price(item_id: StringName) -> int:
	var item: Dictionary = get_item(item_id)
	if item.has("price"):
		return maxi(1, int(item["price"]))
	# Запасной расчёт: инструменты дороже сырья, постройки — дороже инструментов.
	match get_type(item_id):
		"tool":
			return maxi(4, get_tool_tier(item_id) * 12)
		"placeable":
			return 20
		"upgrade":
			return maxi(10, get_inventory_bonus(item_id) * 3)
		"currency":
			return 1
	return maxi(1, get_max_stack(item_id) / 10)


func get_place_scene(item_id: StringName) -> String:
	return String(get_item(item_id).get("place_scene", ""))


func get_inventory_bonus(item_id: StringName) -> int:
	return int(get_item(item_id).get("inventory_bonus", 0))


func is_food(item_id: StringName) -> bool:
	return get_item(item_id).has("food")


func get_food_stats(item_id: StringName) -> Dictionary:
	return get_item(item_id).get("food", {})


func get_tool_class(item_id: StringName) -> StringName:
	return StringName(String(get_item(item_id).get("tool_class", "")))


## Вид оружия для модели в руке: "club", "spear", "knife", "axe", "pickaxe".
## Если weapon_class нет — берётся tool_class (у топора и кирки они совпадают).
func get_weapon_class(item_id: StringName) -> StringName:
	var item: Dictionary = get_item(item_id)
	var cls: String = String(item.get("weapon_class", ""))
	if cls == "":
		cls = String(item.get("tool_class", ""))
	return StringName(cls)


## Урон оружия за один удар. 0 — это не оружие, бьём кулаком.
func get_weapon_damage(item_id: StringName) -> float:
	return float(get_item(item_id).get("damage", 0.0))


## Является ли предмет оружием/инструментом, который можно взять в руку.
func is_weapon(item_id: StringName) -> bool:
	if not is_tool(item_id):
		return false
	return get_weapon_class(item_id) != &""


func get_tool_tier(item_id: StringName) -> int:
	return int(get_item(item_id).get("tier", 0))


func get_max_durability(item_id: StringName) -> int:
	return int(get_item(item_id).get("durability", 0))


func get_max_stack(item_id: StringName) -> int:
	return maxi(1, int(get_item(item_id).get("stack", 1)))


func get_all_ids() -> Array:
	return _items.keys()


# ---------------------------------------------------------------- Экипировка и характеристики

## Можно ли надеть предмет (есть поле equip_slot: голова, грудь, кольцо, спина…).
func is_equipment(item_id: StringName) -> bool:
	return String(get_item(item_id).get("equip_slot", "")) != ""


func get_equip_slot(item_id: StringName) -> String:
	return String(get_item(item_id).get("equip_slot", ""))


func get_slot_name(item_id: StringName) -> String:
	return String(get_item(item_id).get("slot_name", "Слот"))


## Характеристики предмета: {"armor": 4, "stamina": 3, "strength": 1, ...}.
func get_stats(item_id: StringName) -> Dictionary:
	return get_item(item_id).get("stats", {})


## Тип редкости: "poor", "common", "uncommon", "rare", "epic".
func get_quality(item_id: StringName) -> String:
	return String(get_item(item_id).get("quality", "common"))


## Названия характеристик и цвет текста для интерфейса.
static func stat_display_name(key: String) -> String:
	match key:
		"armor":
			return "Броня"
		"stamina":
			return "Выносливость"
		"strength":
			return "Сила"
		"agility":
			return "Ловкость"
		"intellect":
			return "Интеллект"
		"spirit":
			return "Дух"
		"crit":
			return "Крит. удар"
		"haste":
			return "Скорость удара"
		"regen":
			return "Восстановление"
	return key


static func format_stat(key: String, value: float) -> String:
	if key == "crit" or key == "haste":
		return "+%d%% %s" % [int(round(value * 100.0)), stat_display_name(key)]
	if key == "regen":
		return "+%.1f/с %s" % [value, stat_display_name(key)]
	if key == "armor":
		return "+%d %s" % [int(round(value)), stat_display_name(key)]
	return "+%d %s" % [int(round(value)), stat_display_name(key)]


## Весь список характеристик одной строкой (для подсказок).
func get_stats_text(item_id: StringName) -> String:
	var s: Dictionary = get_stats(item_id)
	if s.is_empty():
		return ""
	var parts: Array[String] = []
	for key in s.keys():
		parts.append(ItemDB.format_stat(String(key), float(s[key])))
	return ", ".join(parts)


func get_tool_class_name(tool_class: StringName) -> String:
	match String(tool_class):
		"axe":
			return "Топор"
		"pickaxe":
			return "Кирка"
		"knife":
			return "Нож"
		"hammer":
			return "Молот"
		"bow":
			return "Лук"
	return String(tool_class)
