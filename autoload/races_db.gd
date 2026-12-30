extends Node
## RacesDB — читает res://data/races/races_data.gd.
## Отвечает на вопросы о чужих расах: оттенки, множители цен, репутация.

var _races: Dictionary = {}


func _ready() -> void:
	_load()


func _load() -> void:
	var path: String = "res://data/races/races_data.gd"
	if not ResourceLoader.exists(path):
		push_error("RacesDB: не найден файл данных: " + path)
		return
	var scr = load(path)
	if scr == null:
		push_error("RacesDB: не удалось загрузить: " + path)
		return
	var data_obj = scr.new()
	if data_obj == null or not data_obj.has_method("get_races"):
		push_error("RacesDB: в файле данных нет метода get_races()")
		return
	_races = data_obj.call("get_races")
	print("RacesDB: загружено рас: %d" % _races.size())


func get_all_ids() -> Array:
	return _races.keys()


func get_race(race_id) -> Dictionary:
	return _races.get(String(race_id), {})


func get_desc(race_id) -> String:
	return String(get_race(race_id).get("desc", ""))


func has_race(race_id) -> bool:
	return _races.has(String(race_id))


func get_race_name(race_id) -> String:
	return String(get_race(race_id).get("name", String(race_id)))


## Оттенок кожи для перекраски модели (белый — как есть).
func get_skin_tint(race_id) -> Color:
	return _parse_color(String(get_race(race_id).get("skin_tint", "FFFFFF")), Color.WHITE)


## Оттенок одежды для перекраски модели (белый — как есть).
func get_clothes_tint(race_id) -> Color:
	return _parse_color(String(get_race(race_id).get("clothes_tint", "FFFFFF")), Color.WHITE)


## Аксессуар расы для модели ("" — без аксессуара).
func get_accessory(race_id) -> String:
	return String(get_race(race_id).get("accessory", ""))


## Во сколько раз чужие продают дороже (свои — 1.0).
func get_buy_mult(race_id) -> float:
	return float(get_race(race_id).get("buy_mult", 1.0))


## Доля цены, которую платят за проданный предмет (свои — 0.5).
func get_sell_mult(race_id) -> float:
	return float(get_race(race_id).get("sell_mult", 0.5))


## Сколько репутации прибавляется за одну сделку с этой расой.
func get_rep_rate(race_id) -> int:
	return int(get_race(race_id).get("rep_rate", 5))


func get_temperament(race_id) -> String:
	return String(get_race(race_id).get("temperament", ""))


func _parse_color(raw: String, fallback: Color) -> Color:
	if raw == "":
		return fallback
	if raw.begins_with("#"):
		return Color(raw)
	if raw.is_valid_hex_number(false) or raw.is_valid_hex_number(true):
		return Color("#" + raw)
	return fallback
