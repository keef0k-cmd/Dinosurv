extends RefCounted
## ФАЙЛ ДАННЫХ СТРОИТЕЛЬСТВА.
## ELEMENTS[id] = {title, footprint: Vector2i, size: Vector3, socket, requires, hp, hotkey, color, cost: {item_id: count}}.
## socket: "foundation" | "edge" | "center" | "ground"; requires: "foundation" или "".
## Цены подобраны по ценности материалов (9.7).

const ELEMENTS: Dictionary = {
	&"foundation": {"title": "Фундамент", "footprint": Vector2i(2, 2), "size": Vector3(4.0, 0.4, 4.0), "socket": "ground", "requires": "", "supports": ["edge"], "attach": "none", "hp": 500.0, "hotkey": 1, "color": Color(0.55, 0.52, 0.48, 1.0), "cost": {"wood": 10, "stone": 4}},
	&"wall": {"title": "Стена", "footprint": Vector2i(2, 1), "size": Vector3(4.0, 2.5, 0.3), "socket": "edge", "requires": "foundation", "supports": ["edge"], "attach": "edge", "hp": 300.0, "hotkey": 2, "color": Color(0.62, 0.48, 0.32, 1.0), "cost": {"wood": 8, "stone": 2}},
	&"door_wall": {"title": "Дверной проём", "footprint": Vector2i(2, 1), "size": Vector3(4.0, 2.5, 0.3), "socket": "edge", "requires": "foundation", "supports": ["edge"], "attach": "edge", "hp": 300.0, "hotkey": 3, "color": Color(0.62, 0.48, 0.32, 1.0), "cost": {"wood": 8, "stone": 2}},
	&"door": {"title": "Дверь", "footprint": Vector2i(1, 1), "size": Vector3(1.0, 2.2, 0.15), "socket": "edge", "requires": "foundation", "supports": ["edge"], "attach": "edge", "hp": 150.0, "hotkey": 4, "color": Color(0.45, 0.32, 0.2, 1.0), "cost": {"wood": 4, "sticks": 2}},
	&"plank_wall": {"title": "Стена из досок", "footprint": Vector2i(2, 1), "size": Vector3(4.0, 2.5, 0.3), "socket": "edge", "requires": "foundation", "supports": ["edge"], "attach": "edge", "hp": 450.0, "hotkey": 0, "color": Color(0.74, 0.6, 0.4, 1.0), "cost": {"plank": 5, "wood": 2}},
	&"plank_door_wall": {"title": "Стена с проёмом из досок", "footprint": Vector2i(2, 1), "size": Vector3(4.0, 2.5, 0.3), "socket": "edge", "requires": "foundation", "supports": ["edge"], "attach": "edge", "hp": 450.0, "hotkey": 0, "color": Color(0.74, 0.6, 0.4, 1.0), "cost": {"plank": 5, "wood": 2}},
	&"brick_wall": {"title": "Кирпичная стена", "footprint": Vector2i(2, 1), "size": Vector3(4.0, 2.5, 0.3), "socket": "edge", "requires": "foundation", "supports": ["edge"], "attach": "edge", "hp": 700.0, "hotkey": 0, "color": Color(0.62, 0.3, 0.24, 1.0), "cost": {"brick": 5, "stone": 2}},
	&"brick_door_wall": {"title": "Кирпичная стена с проёмом", "footprint": Vector2i(2, 1), "size": Vector3(4.0, 2.5, 0.3), "socket": "edge", "requires": "foundation", "supports": ["edge"], "attach": "edge", "hp": 700.0, "hotkey": 0, "color": Color(0.62, 0.3, 0.24, 1.0), "cost": {"brick": 5, "stone": 2}},
	&"ceiling": {"title": "Потолок", "footprint": Vector2i(2, 2), "size": Vector3(4.0, 0.3, 4.0), "socket": "center", "requires": "foundation", "supports": ["top"], "attach": "top", "hp": 300.0, "hotkey": 5, "color": Color(0.58, 0.45, 0.3, 1.0), "cost": {"plank": 3, "wood": 4}},
	&"pillar": {"title": "Опора", "footprint": Vector2i(1, 1), "size": Vector3(0.4, 2.5, 0.4), "socket": "ground", "requires": "", "hp": 250.0, "hotkey": 6, "color": Color(0.5, 0.42, 0.3, 1.0), "cost": {"wood": 4, "stone": 1}},
	&"stairs": {"title": "Лестница", "footprint": Vector2i(1, 2), "size": Vector3(2.0, 2.5, 4.0), "socket": "edge", "requires": "foundation", "hp": 250.0, "hotkey": 7, "color": Color(0.6, 0.47, 0.31, 1.0), "cost": {"plank": 3, "wood": 2}},
	&"roof": {"title": "Крыша", "footprint": Vector2i(2, 2), "size": Vector3(4.0, 1.28, 4.0), "socket": "center", "requires": "foundation", "supports": ["top"], "attach": "top", "hp": 200.0, "hotkey": 8, "color": Color(0.5, 0.36, 0.24, 1.0), "cost": {"plank": 2, "wood": 4, "sticks": 4}},
	&"shalash": {"title": "Шалаш", "footprint": Vector2i(1, 1), "size": Vector3(2.4, 2.0, 2.4), "socket": "ground", "requires": "", "hp": 120.0, "hotkey": 9, "color": Color(0.55, 0.45, 0.25, 1.0), "cost": {"wood": 8, "sticks": 6, "rope": 1}},
	&"campfire": {"title": "Костёр", "footprint": Vector2i(1, 1), "size": Vector3(1.2, 0.6, 1.2), "socket": "ground", "requires": "", "hp": 80.0, "hotkey": 0, "color": Color(0.4, 0.3, 0.2, 1.0), "cost": {"wood": 6, "small_stone": 6}},
	&"workbench": {"title": "Верстак", "footprint": Vector2i(1, 1), "size": Vector3(2.0, 1.0, 1.0), "socket": "ground", "requires": "", "hp": 100.0, "hotkey": 0, "color": Color(0.52, 0.4, 0.26, 1.0), "cost": {"wood": 8, "stone": 5, "plank": 2}},
	&"bed": {"title": "Кровать", "footprint": Vector2i(1, 2), "size": Vector3(1.0, 0.5, 2.0), "socket": "ground", "requires": "", "hp": 60.0, "hotkey": 0, "color": Color(0.5, 0.4, 0.3, 1.0), "cost": {"wood": 8, "plank": 2, "sticks": 4, "cloth": 2}},
	&"pen": {"title": "Загон", "footprint": Vector2i(2, 2), "size": Vector3(4.0, 1.2, 4.0), "socket": "ground", "requires": "", "supports": ["edge"], "attach": "none", "hp": 200.0, "hotkey": 0, "color": Color(0.62, 0.48, 0.32, 1.0), "cost": {"wood": 12, "sticks": 6}},
	&"storehouse": {"title": "Склад", "footprint": Vector2i(2, 2), "size": Vector3(3.0, 3.0, 3.0), "socket": "ground", "requires": "", "supports": ["edge"], "attach": "none", "hp": 400.0, "hotkey": 0, "color": Color(0.54, 0.42, 0.28, 1.0), "cost": {"wood": 30, "stone": 15, "coin": 800}},
	&"forge": {"title": "Кузница", "footprint": Vector2i(2, 2), "size": Vector3(3.0, 2.6, 3.0), "socket": "ground", "requires": "", "supports": ["edge"], "attach": "none", "hp": 450.0, "hotkey": 0, "color": Color(0.5, 0.48, 0.46, 1.0), "cost": {"stone": 25, "wood": 20, "iron_ore": 10, "coin": 1200}},
	&"tower": {"title": "Сторожевая башня", "footprint": Vector2i(2, 2), "size": Vector3(2.4, 5.0, 2.4), "socket": "ground", "requires": "", "supports": ["edge"], "attach": "none", "hp": 600.0, "hotkey": 0, "color": Color(0.48, 0.46, 0.44, 1.0), "cost": {"stone": 40, "wood": 25, "plank": 10, "coin": 2000}},
}

const ID_ORDER: Array = [&"foundation", &"wall", &"door_wall", &"door", &"plank_wall", &"plank_door_wall", &"brick_wall", &"brick_door_wall", &"ceiling", &"pillar", &"stairs", &"roof", &"shalash", &"campfire", &"workbench", &"bed", &"pen", &"storehouse", &"forge", &"tower"]

const REFUND: float = 1.0

const ITEM_HP := {&"torch": 30.0, &"chest": 60.0, &"stone_lamp": 60.0, &"drying_rack": 60.0}

static func get_element(id: StringName) -> Dictionary:
	return ELEMENTS.get(id, {})

static func has_element(id: StringName) -> bool:
	return ELEMENTS.has(id)

static func get_ids() -> Array:
	return ID_ORDER

static func get_item_hp(item_id: StringName) -> float:
	return float(ITEM_HP.get(item_id, 0.0))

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
