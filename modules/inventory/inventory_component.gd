class_name InventoryComponent
extends Node
## Инвентарь на слотах. Первые 9 слотов показываются в хотбаре.
## Предметы типа upgrade (например, рюкзак) применяются сразу и расширяют capacity.

signal changed
signal tool_broken(item_id: StringName)

@export var capacity: int = 9

var _slots: Array = []


func add_item(item_id: StringName, amount: int = 1, data: Dictionary = {}) -> bool:
	if amount <= 0:
		return false
	if not ItemDB.has_item(item_id):
		push_warning("InventoryComponent: неизвестный предмет %s" % String(item_id))
		return false

	# Улучшения (рюкзак) применяются сразу и не занимают слот.
	if ItemDB.is_upgrade(item_id):
		var bonus: int = ItemDB.get_inventory_bonus(item_id)
		if bonus > 0:
			capacity += bonus
			Events.item_added.emit(item_id, amount)
			_emit_changed()
			Events.notice.emit("Улучшение: %s — +%d слотов" % [ItemDB.get_item_name(item_id), bonus])
			return true

	var max_stack: int = ItemDB.get_max_stack(item_id)
	var remaining: int = amount

	while remaining > 0:
		if max_stack > 1:
			for slot in _slots:
				if slot["id"] == item_id and int(slot["count"]) < max_stack:
					var space: int = max_stack - int(slot["count"])
					var put: int = mini(space, remaining)
					slot["count"] = int(slot["count"]) + put
					remaining -= put
					if remaining <= 0:
						break
			if remaining <= 0:
				break
			if capacity > 0 and _slots.size() >= capacity:
				break
			var put_new: int = mini(max_stack, remaining)
			_slots.append({"id": item_id, "count": put_new, "data": data.duplicate(true)})
			remaining -= put_new
		else:
			if capacity > 0 and _slots.size() >= capacity:
				break
			var slot_data: Dictionary = data.duplicate(true)
			if ItemDB.is_tool(item_id) and not slot_data.has("durability"):
				slot_data["durability"] = ItemDB.get_max_durability(item_id)
			_slots.append({"id": item_id, "count": 1, "data": slot_data})
			remaining -= 1

	var added: int = amount - remaining
	if added > 0:
		_emit_changed()
		Events.item_added.emit(item_id, added)
	return remaining == 0


func remove_item(item_id: StringName, amount: int = 1) -> bool:
	if amount <= 0:
		return false
	if get_count(item_id) < amount:
		return false

	var remaining: int = amount
	var i: int = _slots.size() - 1
	while i >= 0 and remaining > 0:
		var slot: Dictionary = _slots[i]
		if slot["id"] == item_id:
			var take: int = mini(int(slot["count"]), remaining)
			slot["count"] = int(slot["count"]) - take
			remaining -= take
			if int(slot["count"]) <= 0:
				_slots.remove_at(i)
		i -= 1

	_emit_changed()
	Events.item_removed.emit(item_id, amount)
	return true


func get_count(item_id: StringName) -> int:
	var total: int = 0
	for slot in _slots:
		if slot["id"] == item_id:
			total += int(slot["count"])
	return total


func has_item(item_id: StringName, amount: int = 1) -> bool:
	return get_count(item_id) >= amount


func get_total_count() -> int:
	var total: int = 0
	for slot in _slots:
		total += int(slot["count"])
	return total


## Суммарно по предметам: {"wood": 5, ...}.
func get_all() -> Dictionary:
	var result: Dictionary = {}
	for slot in _slots:
		var id: StringName = slot["id"]
		result[id] = int(result.get(id, 0)) + int(slot["count"])
	return result


## Полный список слотов с данными (прочность, качество). Для UI и сохранения.
func get_slots() -> Array:
	return _slots.duplicate(true)


func get_capacity() -> int:
	return capacity


## Слот по индексу. Пустой словарь, если такого слота нет.
func get_slot(index: int) -> Dictionary:
	if index < 0 or index >= _slots.size():
		return {}
	return _slots[index].duplicate(true)


## Перемещает предмет в другой слот (используется при выборе из инвентаря в хотбар).
func move_slot(from_index: int, to_index: int) -> bool:
	if from_index < 0 or from_index >= _slots.size():
		return false
	if to_index < 0 or to_index >= capacity:
		return false
	if from_index == to_index:
		return false
	var item: Dictionary = _slots[from_index]
	_slots.remove_at(from_index)
	var insert_at: int = clampi(to_index, 0, _slots.size())
	_slots.insert(insert_at, item)
	_emit_changed()
	return true


func can_add(item_id: StringName, amount: int = 1, data: Dictionary = {}) -> bool:
	if amount <= 0:
		return false
	if not ItemDB.has_item(item_id):
		return false
	if ItemDB.is_upgrade(item_id) and ItemDB.get_inventory_bonus(item_id) > 0:
		return true
	var max_stack: int = maxi(ItemDB.get_max_stack(item_id), 1)
	var remaining: int = amount
	if max_stack > 1:
		for slot in _slots:
			if slot["id"] == item_id and int(slot["count"]) < max_stack:
				remaining -= max_stack - int(slot["count"])
				if remaining <= 0:
					return true
		var need: int = int(ceil(float(remaining) / float(max_stack)))
		if capacity <= 0:
			return true
		return _slots.size() + need <= capacity
	if capacity <= 0:
		return true
	return _slots.size() + remaining <= capacity


func swap_slots(a: int, b: int) -> bool:
	if a == b:
		return false
	if a < 0 or b < 0 or a >= capacity or b >= capacity:
		return false
	var size: int = _slots.size()
	var has_a: bool = a < size
	var has_b: bool = b < size
	if not has_a:
		return false
	if not has_b:
		var moved: Dictionary = _slots[a]
		_slots.remove_at(a)
		_slots.append(moved)
		_emit_changed()
		return true
	var slot_a: Dictionary = _slots[a]
	var slot_b: Dictionary = _slots[b]
	var id_a: StringName = slot_a["id"]
	var id_b: StringName = slot_b["id"]
	var data_a: Dictionary = slot_a.get("data", {})
	var data_b: Dictionary = slot_b.get("data", {})
	if id_a == id_b and data_a == data_b:
		var max_stack: int = maxi(ItemDB.get_max_stack(id_a), 1)
		var count_b: int = int(slot_b["count"])
		if count_b < max_stack:
			var space: int = max_stack - count_b
			var move: int = mini(space, int(slot_a["count"]))
			var left: int = int(slot_a["count"]) - move
			if left <= 0:
				var merged: Dictionary = {"id": id_a, "count": count_b + move, "data": data_b.duplicate(true)}
				if a < b:
					_slots[a] = merged
					_slots.remove_at(b)
				else:
					_slots[b] = merged
					_slots.remove_at(a)
			else:
				_slots[b]["count"] = count_b + move
				_slots[a]["count"] = left
			_emit_changed()
			return true
	_slots[a] = slot_b
	_slots[b] = slot_a
	_emit_changed()
	return true


func set_slot(index: int, slot: Dictionary) -> bool:
	if index < 0 or index >= _slots.size():
		return false
	var count: int = int(slot.get("count", 0))
	var normalized: Dictionary = {}
	if count > 0 and String(slot.get("id", "")) != "":
		var d: Variant = slot.get("data", {})
		if d is Dictionary:
			d = (d as Dictionary).duplicate(true)
		else:
			d = {}
		normalized = {
			"id": StringName(String(slot.get("id", ""))),
			"count": count,
			"data": d,
		}
	if normalized.is_empty():
		_slots.remove_at(index)
		_emit_changed()
		return true
	_slots[index] = normalized
	_emit_changed()
	return true


func clear_slot(index: int) -> bool:
	return set_slot(index, {})


func has_tool(tool_class: StringName, min_tier: int = 1) -> bool:
	for slot in _slots:
		var id: StringName = slot["id"]
		if not ItemDB.is_tool(id):
			continue
		if ItemDB.get_tool_class(id) != tool_class:
			continue
		if ItemDB.get_tool_tier(id) < min_tier:
			continue
		var data: Dictionary = slot.get("data", {})
		var dur: int = int(data.get("durability", ItemDB.get_max_durability(id)))
		if dur > 0:
			return true
	return false


## Тратит прочность лучшего подходящего инструмента. Сломавшийся удаляется.
func use_tool(tool_class: StringName, min_tier: int, durability_cost: int = 1) -> bool:
	var best_index: int = -1
	var best_tier: int = -1

	for i in range(_slots.size()):
		var slot: Dictionary = _slots[i]
		var id: StringName = slot["id"]
		if not ItemDB.is_tool(id):
			continue
		if ItemDB.get_tool_class(id) != tool_class:
			continue
		var tier: int = ItemDB.get_tool_tier(id)
		if tier < min_tier or tier <= best_tier:
			continue
		var data: Dictionary = slot.get("data", {})
		var dur: int = int(data.get("durability", ItemDB.get_max_durability(id)))
		if dur <= 0:
			continue
		best_tier = tier
		best_index = i

	if best_index < 0:
		return false

	var chosen: Dictionary = _slots[best_index]
	var chosen_id: StringName = chosen["id"]
	var chosen_data: Dictionary = chosen.get("data", {})
	if not chosen_data.has("durability"):
		chosen_data["durability"] = ItemDB.get_max_durability(chosen_id)
	chosen_data["durability"] = int(chosen_data["durability"]) - durability_cost
	chosen["data"] = chosen_data

	if int(chosen_data["durability"]) <= 0:
		_slots.remove_at(best_index)
		tool_broken.emit(chosen_id)
		Events.tool_broken.emit(chosen_id)

	_emit_changed()
	return true


func _emit_changed() -> void:
	changed.emit()
	Events.inventory_changed.emit()


func get_save_data() -> Dictionary:
	var slots_copy: Array = []
	for slot in _slots:
		var data_copy: Dictionary = slot.get("data", {}).duplicate(true)
		slots_copy.append({
			"id": String(slot["id"]),
			"count": int(slot["count"]),
			"data": data_copy,
		})
	return {"slots": slots_copy, "capacity": capacity}


func load_save_data(data: Dictionary) -> void:
	_slots.clear()
	var saved_slots: Array = data.get("slots", [])
	for s in saved_slots:
		_slots.append({
			"id": StringName(String(s.get("id", ""))),
			"count": int(s.get("count", 1)),
			"data": s.get("data", {}).duplicate(true),
		})
	if data.has("capacity"):
		capacity = int(data["capacity"])
	_emit_changed()

## Переносит предмет из слота index в другой инвентарь (сундук, игрок, склад).
## Сохраняет прочность и качество инструментов. Безопасен при переполнении:
## из исходного слота убирается ровно столько, сколько реально поместилось.
func transfer_slot_to(target, index: int) -> bool:
	if target == null:
		return false
	if index < 0 or index >= _slots.size():
		return false

	var slot: Dictionary = _slots[index]
	var id: StringName = slot["id"]
	var count: int = int(slot["count"])
	if count <= 0:
		return false
	var data: Dictionary = (slot.get("data", {}) as Dictionary).duplicate(true)

	var before_total: int = target.get_count(id)
	target.add_item(id, count, data)
	var after_total: int = target.get_count(id)
	var added: int = after_total - before_total
	if added <= 0:
		return false

	var remaining: int = int(slot["count"]) - added
	if remaining <= 0:
		_slots.remove_at(index)
	else:
		_slots[index]["count"] = remaining

	_emit_changed()
	return true


func sort_slots() -> void:
	var merged: Array = []
	var sums: Dictionary = {}
	var order: Array = []
	for slot in _slots:
		var data: Dictionary = slot.get("data", {})
		if data.is_empty():
			var id: StringName = slot["id"]
			if not sums.has(id):
				sums[id] = 0
				order.append(id)
			sums[id] = int(sums[id]) + int(slot["count"])
		else:
			merged.append(slot)
	for id in order:
		var total: int = int(sums[id])
		var max_stack: int = maxi(ItemDB.get_max_stack(id), 1)
		while total > 0:
			var put: int = mini(max_stack, total)
			merged.append({"id": id, "count": put, "data": {}})
			total -= put
	merged.sort_custom(func(a, b) -> bool:
		var ka: Array = [ItemDB.get_type(String(a["id"])), String(ItemDB.get_item(a["id"]).get("name", "")), String(a["id"])]
		var kb: Array = [ItemDB.get_type(String(b["id"])), String(ItemDB.get_item(b["id"]).get("name", "")), String(b["id"])]
		return ka < kb
	)
	_slots = merged
	_emit_changed()


func split_stack(index: int) -> bool:
	var slot: Dictionary = get_slot(index)
	if slot.is_empty():
		return false
	var count: int = int(slot.get("count", 0))
	if count <= 1:
		return false
	if capacity > 0 and _slots.size() >= capacity:
		return false
	var half: int = int(count / 2)
	_slots[index]["count"] = count - half
	_slots.append({"id": slot["id"], "count": half, "data": (slot.get("data", {}) as Dictionary).duplicate(true)})
	_emit_changed()
	return true


func split_transfer_to(target: Node, index: int) -> bool:
	var slot: Dictionary = get_slot(index)
	if slot.is_empty():
		return false
	var count: int = int(slot.get("count", 0))
	if count <= 1:
		return false
	if target == null or not target.has_method("add_item") or not target.has_method("get_count"):
		return false
	var half: int = int(count / 2)
	var id: StringName = slot["id"]
	var data: Dictionary = (slot.get("data", {}) as Dictionary).duplicate(true)
	var before: int = int(target.call("get_count", id))
	target.call("add_item", id, half, data)
	var added: int = int(target.call("get_count", id)) - before
	if added <= 0:
		return false
	_slots[index]["count"] = count - added
	if int(_slots[index]["count"]) <= 0:
		_slots.remove_at(index)
	_emit_changed()
	return true
