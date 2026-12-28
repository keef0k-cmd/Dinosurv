extends RefCounted
## Механика плавки: топливо, очередь, время. Общая для печи и плавильни (smelter).

const SmeltingData = preload("res://data/crafting/smelting_data.gd")
const FUEL_PER_WOOD: float = 60.0
const SMELT_TIME_DEFAULT: float = SmeltingData.SMELT_TIME_DEFAULT
const SMELT_TIMES := SmeltingData.SMELT_TIMES

var fuel: float = 0.0
var fuel_max: float = 300.0
var queue: Array[StringName] = []
var current_time: float = 0.0


func add_fuel_seconds(sec: float) -> void:
	fuel = minf(fuel + sec, fuel_max)


func duration_for(recipe_id: StringName) -> float:
	return float(SMELT_TIMES.get(str(recipe_id), SMELT_TIME_DEFAULT))


func enqueue(recipe_id: StringName) -> void:
	queue.append(recipe_id)


func tick(delta: float) -> Array:
	var done: Array = []
	var left: float = maxf(delta, 0.0)
	while left > 0.0 and not queue.is_empty():
		if fuel <= 0.0:
			break
		var dur: float = maxf(duration_for(queue[0]), 0.01)
		var need: float = dur - current_time
		var step: float = maxf(minf(left, need), 0.0)
		if fuel < step:
			if fuel <= 0.0:
				break
			step = fuel
		fuel = maxf(fuel - step, 0.0)
		current_time += step
		left -= step
		if current_time >= dur - 0.0001:
			current_time = 0.0
			done.append(queue.pop_front())
		else:
			break
	return done


func is_busy() -> bool:
	return not queue.is_empty()


func get_progress() -> float:
	return 0.0 if queue.is_empty() else clampf(current_time / maxf(duration_for(queue[0]), 0.01), 0.0, 1.0)


func get_save_data() -> Dictionary:
	return {"fuel": fuel, "queue": queue.duplicate(), "time": current_time}


func load_save_data(d: Dictionary) -> void:
	if not (d is Dictionary):
		return
	var fv: Variant = d.get("fuel", 0.0)
	fuel = clampf(float(fv) if (fv is float or fv is int) else 0.0, 0.0, fuel_max)
	queue.clear()
	var qv: Variant = d.get("queue", [])
	if qv is Array:
		for q in qv:
			var rid: StringName = StringName(str(q))
			if not RecipeDB.get_recipe(rid).is_empty():
				queue.append(rid)
	var tv: Variant = d.get("time", 0.0)
	var tval: float = float(tv) if (tv is float or tv is int) else 0.0
	current_time = clampf(tval, 0.0, duration_for(queue[0])) if not queue.is_empty() else 0.0
