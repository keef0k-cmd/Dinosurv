extends Node
## Временные эффекты от еды и лекарств: скорость, расход голода, лечение со временем.

const EffectsData = preload("res://data/effects/effects_data.gd")
const EFFECTS: Dictionary = EffectsData.EFFECTS

var _active: Dictionary = {}
var _heal_acc: float = 0.0


func apply(item_id: StringName) -> bool:
	var key: String = str(item_id)
	if not EFFECTS.has(key):
		return false
	_active[key] = {"time": float(EFFECTS[key]["duration"])}
	return true


func tick(delta: float, needs: Node) -> void:
	if _active.is_empty():
		return
	var heal_step: float = 0.0
	for id in _active.keys():
		_active[id]["time"] = float(_active[id]["time"]) - delta
		if float(_active[id]["time"]) <= 0.0:
			_active.erase(id)
			continue
		var e: Dictionary = EFFECTS[id]
		heal_step += float(e.get("heal_rate", 0.0)) * delta
	if heal_step > 0.0 and needs != null and needs.has_method("heal"):
		_heal_acc += heal_step
		while _heal_acc >= 1.0:
			needs.heal(1.0)
			_heal_acc -= 1.0
	if _active.is_empty():
		_heal_acc = 0.0


func has_effect(item_id: StringName) -> bool:
	return _active.has(str(item_id))


func get_remaining(item_id: StringName) -> float:
	return float(_active.get(str(item_id), {}).get("time", 0.0))


func get_active_ids() -> Array:
	return _active.keys()


func get_speed_multiplier() -> float:
	var m: float = 1.0
	for id in _active.keys():
		m = maxf(m, float(EFFECTS[id].get("speed", 1.0)))
	return m


func get_hunger_drain_multiplier() -> float:
	var m: float = 1.0
	for id in _active.keys():
		m = minf(m, float(EFFECTS[id].get("hunger_drain", 1.0)))
	return m


func clear() -> void:
	_active.clear()
	_heal_acc = 0.0


func get_save_data() -> Dictionary:
	return {"active": _active.duplicate(true)}


func load_save_data(data: Dictionary) -> void:
	_active.clear()
	_heal_acc = 0.0
	var a: Variant = data.get("active", {})
	if a is Dictionary:
		for k in a.keys():
			var key: String = str(k)
			if not EFFECTS.has(key):
				continue
			if not (a[k] is Dictionary):
				continue
			_active[key] = {"time": maxf(float(a[k].get("time", 0.0)), 0.0)}
