extends Node
## CreatureDB — читает res://data/creatures/creatures_data.gd.

var _creatures: Dictionary = {}


func _ready() -> void:
	_load()


func _load() -> void:
	var path: String = "res://data/creatures/creatures_data.gd"
	if not ResourceLoader.exists(path):
		push_error("CreatureDB: не найден файл данных: " + path)
		return
	var scr = load(path)
	if scr == null:
		push_error("CreatureDB: не удалось загрузить: " + path)
		return
	var data_obj = scr.new()
	if data_obj == null or not data_obj.has_method("get_creatures"):
		push_error("CreatureDB: в файле данных нет метода get_creatures()")
		return
	_creatures = data_obj.call("get_creatures")
	print("CreatureDB: загружено существ: %d" % _creatures.size())


func get_all_ids() -> Array:
	return _creatures.keys()


func get_creature(creature_id) -> Dictionary:
	return _creatures.get(String(creature_id), {})


func get_desc(creature_id) -> String:
	return String(get_creature(creature_id).get("desc", ""))


func get_creature_name(creature_id) -> String:
	return String(get_creature(creature_id).get("name", String(creature_id)))


func is_hostile(creature_id) -> bool:
	return bool(get_creature(creature_id).get("hostile", false))


## Цвет существа. В данных хранится строкой, чтобы файл читался глазами.
func get_color(creature_id) -> Color:
	var raw: String = String(get_creature(creature_id).get("color", "888888"))
	if raw.begins_with("#"):
		return Color(raw)
	return Color("#" + raw)
