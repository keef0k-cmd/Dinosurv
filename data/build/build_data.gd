extends RefCounted
## ФАЙЛ ДАННЫХ СТРОИТЕЛЬСТВА.
## ELEMENTS[id] = {title, footprint: Vector2i, size: Vector3, socket, requires, hp, hotkey, color, cost: {item_id: count}}.
## socket: "foundation" | "edge" | "center" | "ground"; requires: "foundation" или "".
## Цены (cost) — ПРЕДВАРИТЕЛЬНЫЕ заглушки, согласовать с пользователем (см. docs/QUESTIONS.md).

const ELEMENTS: Dictionary = {
	&"foundation": {"title": "Фундамент", "footprint": Vector2i(2, 2), "size": Vector3(4.0, 0.4, 4.0), "socket": "ground", "requires": "", "hp": 500.0, "hotkey": 1, "color": Color(0.55, 0.52, 0.48, 1.0), "cost": {"wood": 40}},
	&"wall": {"title": "Стена", "footprint": Vector2i(2, 1), "size": Vector3(4.0, 2.5, 0.3), "socket": "edge", "requires": "foundation", "hp": 300.0, "hotkey": 2, "color": Color(0.62, 0.48, 0.32, 1.0), "cost": {"wood": 25}},
	&"door_wall": {"title": "Дверной проём", "footprint": Vector2i(2, 1), "size": Vector3(4.0, 2.5, 0.3), "socket": "edge", "requires": "foundation", "hp": 300.0, "hotkey": 3, "color": Color(0.62, 0.48, 0.32, 1.0), "cost": {"wood": 25}},
	&"door": {"title": "Дверь", "footprint": Vector2i(1, 1), "size": Vector3(1.0, 2.2, 0.15), "socket": "edge", "requires": "foundation", "hp": 150.0, "hotkey": 4, "color": Color(0.45, 0.32, 0.2, 1.0), "cost": {"wood": 15}},
	&"ceiling": {"title": "Потолок", "footprint": Vector2i(2, 2), "size": Vector3(4.0, 0.3, 4.0), "socket": "center", "requires": "foundation", "hp": 300.0, "hotkey": 5, "color": Color(0.58, 0.45, 0.3, 1.0), "cost": {"wood": 30}},
	&"pillar": {"title": "Опора", "footprint": Vector2i(1, 1), "size": Vector3(0.4, 2.5, 0.4), "socket": "ground", "requires": "", "hp": 250.0, "hotkey": 6, "color": Color(0.5, 0.42, 0.3, 1.0), "cost": {"wood": 10}},
	&"stairs": {"title": "Лестница", "footprint": Vector2i(1, 2), "size": Vector3(2.0, 2.5, 4.0), "socket": "edge", "requires": "foundation", "hp": 250.0, "hotkey": 7, "color": Color(0.6, 0.47, 0.31, 1.0), "cost": {"wood": 25}},
	&"roof": {"title": "Крыша", "footprint": Vector2i(2, 2), "size": Vector3(4.0, 0.8, 4.0), "socket": "center", "requires": "foundation", "hp": 200.0, "hotkey": 8, "color": Color(0.5, 0.36, 0.24, 1.0), "cost": {"wood": 20}},
	&"shalash": {"title": "Шалаш", "footprint": Vector2i(1, 1), "size": Vector3(2.4, 2.0, 2.4), "socket": "ground", "requires": "", "hp": 120.0, "hotkey": 9, "color": Color(0.55, 0.45, 0.25, 1.0), "cost": {"wood": 15, "sticks": 10}},
	&"campfire": {"title": "Костёр", "footprint": Vector2i(1, 1), "size": Vector3(1.2, 0.6, 1.2), "socket": "ground", "requires": "", "hp": 80.0, "hotkey": 0, "color": Color(0.4, 0.3, 0.2, 1.0), "cost": {"wood": 8, "small_stone": 6}},
	&"workbench": {"title": "Верстак", "footprint": Vector2i(1, 1), "size": Vector3(2.0, 1.0, 1.0), "socket": "ground", "requires": "", "hp": 100.0, "hotkey": 0, "color": Color(0.52, 0.4, 0.26, 1.0), "cost": {"wood": 20, "stone": 10}},
	&"bed": {"title": "Кровать", "footprint": Vector2i(1, 2), "size": Vector3(1.0, 0.5, 2.0), "socket": "ground", "requires": "", "hp": 60.0, "hotkey": 0, "color": Color(0.5, 0.4, 0.3, 1.0), "cost": {"wood": 10, "sticks": 6, "cloth": 3}},
}

const ID_ORDER: Array = [&"foundation", &"wall", &"door_wall", &"door", &"ceiling", &"pillar", &"stairs", &"roof", &"shalash", &"campfire", &"workbench", &"bed"]

const REFUND: float = 0.5

static func get_element(id: StringName) -> Dictionary:
	return ELEMENTS.get(id, {})

static func has_element(id: StringName) -> bool:
	return ELEMENTS.has(id)

static func get_ids() -> Array:
	return ID_ORDER

static func cost_text(element: Dictionary) -> String:
	var cost: Dictionary = element.get("cost", {})
	var parts: Array = []
	for item_id in cost:
		var item_name: String = String(item_id)
		var db: Node = Engine.get_main_loop().root.get_node_or_null("ItemDB") if Engine.get_main_loop() != null else null
		if db != null and db.has_method("get_item_name"):
			item_name = String(db.call("get_item_name", item_id))
		parts.append("%s %d" % [item_name, int(cost[item_id])])
	return ", ".join(parts)

static func refund_of(element: Dictionary) -> Dictionary:
	var cost: Dictionary = element.get("cost", {})
	var result: Dictionary = {}
	for item_id in cost:
		var amount: int = int(floor(float(cost[item_id]) * REFUND))
		if amount > 0:
			result[item_id] = amount
	return result
