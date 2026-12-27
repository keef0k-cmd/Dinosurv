extends Node
## NpcDB — читает res://data/npcs/npcs_data.gd.
## Отвечает на вопросы о жителях: кто это, из какой фракции, что продаёт.

var _npcs: Dictionary = {}


func _ready() -> void:
	_load()


func _load() -> void:
	var path: String = "res://data/npcs/npcs_data.gd"
	if not ResourceLoader.exists(path):
		push_error("NpcDB: не найден файл данных: " + path)
		return
	var scr = load(path)
	if scr == null:
		push_error("NpcDB: не удалось загрузить: " + path)
		return
	var data_obj = scr.new()
	if data_obj == null or not data_obj.has_method("get_npcs"):
		push_error("NpcDB: в файле данных нет метода get_npcs()")
		return
	_npcs = data_obj.call("get_npcs")
	print("NpcDB: загружено жителей: %d" % _npcs.size())


func get_all_ids() -> Array:
	return _npcs.keys()


func get_npc(npc_id) -> Dictionary:
	return _npcs.get(String(npc_id), {})


func has_npc(npc_id) -> bool:
	return _npcs.has(String(npc_id))


func get_npc_name(npc_id) -> String:
	return String(get_npc(npc_id).get("name", String(npc_id)))


func get_faction(npc_id) -> String:
	return String(get_npc(npc_id).get("faction", "tribe"))


## Раса жителя (для чужих деревень); пустая строка — обычный житель.
func get_race(npc_id) -> String:
	return String(get_npc(npc_id).get("race_id", ""))


func is_hostile(npc_id) -> bool:
	return bool(get_npc(npc_id).get("hostile", false))


func is_trader(npc_id) -> bool:
	return bool(get_npc(npc_id).get("trader", false))


func get_job(npc_id) -> String:
	return String(get_npc(npc_id).get("job", "idle"))


func get_shop(npc_id) -> Array:
	return get_npc(npc_id).get("shop", [])


func get_buys(npc_id) -> Array:
	return get_npc(npc_id).get("buys", ["*"])


func get_desc(npc_id) -> String:
	return String(get_npc(npc_id).get("desc", ""))


## Цвет жителя. В данных хранится строкой, чтобы файл читался глазами.
func get_color(npc_id) -> Color:
	return _parse_color(String(get_npc(npc_id).get("color", "8B5A2B")), Color("#8B5A2B"))


func get_skin(npc_id) -> Color:
	return _parse_color(String(get_npc(npc_id).get("skin", "E0AC7E")), Color("#E0AC7E"))


func _parse_color(raw: String, fallback: Color) -> Color:
	if raw == "":
		return fallback
	if raw.begins_with("#"):
		return Color(raw)
	if raw.is_valid_hex_number(false) or raw.is_valid_hex_number(true):
		return Color("#" + raw)
	return fallback
