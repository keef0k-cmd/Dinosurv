extends Node
## VillagesDB — читает res://data/villages/villages_data.gd.
## Отвечает на вопросы о чужих деревнях: где стоят, что производят, что скупают.

var _villages: Dictionary = {}


func _ready() -> void:
	_load()


func _load() -> void:
	var path: String = "res://data/villages/villages_data.gd"
	if not ResourceLoader.exists(path):
		push_error("VillagesDB: не найден файл данных: " + path)
		return
	var scr = load(path)
	if scr == null:
		push_error("VillagesDB: не удалось загрузить: " + path)
		return
	var data_obj = scr.new()
	if data_obj == null or not data_obj.has_method("get_villages"):
		push_error("VillagesDB: в файле данных нет метода get_villages()")
		return
	_villages = data_obj.call("get_villages")
	print("VillagesDB: загружено деревень: %d" % _villages.size())


func get_all_ids() -> Array:
	return _villages.keys()


func get_village(village_id) -> Dictionary:
	return _villages.get(String(village_id), {})


func get_desc(village_id) -> String:
	return String(get_village(village_id).get("desc", ""))


func has_village(village_id) -> bool:
	return _villages.has(String(village_id))


func get_village_name(village_id) -> String:
	return String(get_village(village_id).get("name", String(village_id)))


## Что у деревни дёшево (produce), а что дорого (goods). По 2 id, только существующие предметы.
func get_price_hint(village_id) -> Dictionary:
	var v: Dictionary = get_village(village_id)
	var cheap: Array = []
	var dear: Array = []
	for id in v.get("produce", []):
		if cheap.size() >= 2:
			break
		if ItemDB.has_item(StringName(String(id))):
			cheap.append(StringName(String(id)))
	for id in v.get("goods", []):
		if dear.size() >= 2:
			break
		if ItemDB.has_item(StringName(String(id))):
			dear.append(StringName(String(id)))
	return {"cheap": cheap, "dear": dear}
