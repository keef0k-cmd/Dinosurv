extends RefCounted
## Общая логика ремонта построек: расчёт шага, тексты, списание материалов.

const REPAIR_STEP: float = 0.25
const BuildData := preload("res://data/build/build_data.gd")


static func step_cost(cost: Dictionary, hp: float, max_hp: float) -> Dictionary:
	var need: Dictionary = {}
	if max_hp <= 0.0:
		return need
	var heal: float = minf(max_hp * REPAIR_STEP, max_hp - hp)
	if heal <= 0.0:
		return need
	var frac: float = heal / max_hp
	for raw_id in cost:
		var count: int = int(ceil(float(cost[raw_id]) * frac))
		if count > 0:
			need[raw_id] = count
	return need


static func cost_text(need: Dictionary) -> String:
	if need.is_empty():
		return ""
	return BuildData.cost_text({"cost": need})


static func inventory_of(actor: Node) -> Node:
	var inv: Node = null
	if actor != null and is_instance_valid(actor):
		inv = actor.get("inventory") as Node
	if inv == null and actor != null and is_instance_valid(actor) and actor.is_inside_tree():
		var player: Node = actor.get_tree().get_first_node_in_group("player")
		if player != null and is_instance_valid(player):
			inv = player.get("inventory") as Node
	if inv != null and is_instance_valid(inv) and inv.has_method("has_item"):
		return inv
	return null


static func try_repair(actor: Node, cost: Dictionary, hp: float, max_hp: float) -> float:
	if cost.is_empty():
		Events.action_failed.emit("Нет рецепта для ремонта")
		return -1.0
	if max_hp - hp <= 0.01:
		Events.action_failed.emit("Постройка цела")
		return -1.0
	var inv: Node = inventory_of(actor)
	if inv == null:
		Events.action_failed.emit("Нужен инвентарь для ремонта")
		return -1.0
	var need: Dictionary = step_cost(cost, hp, max_hp)
	if need.is_empty():
		Events.action_failed.emit("Постройка цела")
		return -1.0
	for raw_id in need:
		if not bool(inv.call("has_item", StringName(String(raw_id)), int(need[raw_id]))):
			Events.action_failed.emit("Нужны материалы для ремонта: " + cost_text(need))
			return -1.0
	var spent: Array = []
	for raw_id in need:
		var item_id: StringName = StringName(String(raw_id))
		var count: int = int(need[raw_id])
		if not bool(inv.call("remove_item", item_id, count)):
			for done in spent:
				inv.call("add_item", done["id"], done["n"])
			Events.action_failed.emit("Нужны материалы для ремонта: " + cost_text(need))
			return -1.0
		spent.append({"id": item_id, "n": count})
	return minf(max_hp, hp + max_hp * REPAIR_STEP)


static func hint(hp: float, max_hp: float, cost: Dictionary) -> String:
	if max_hp - hp <= 0.01 or cost.is_empty():
		return ""
	var need: Dictionary = step_cost(cost, hp, max_hp)
	if need.is_empty():
		return ""
	return " · R — починить (%s)" % cost_text(need)
