extends RefCounted
## ЗАГРУЗЧИК СТРОК ИНТЕРФЕЙСА.
## Таблицы: `data/loc/ru.gd` и `data/loc/en.gd`, константа STRINGS (ключ → строка).
## Использование: load("res://data/loc/loc.gd").t("ui.pause") — при отсутствии ключа
## возвращается русский вариант, затем переданный fallback.
## Таблицы кэшируются в _tables; clear_cache() — после правки словарей.

const RU_PATH := "res://data/loc/ru.gd"
const EN_PATH := "res://data/loc/en.gd"
const LANGS: Array[String] = ["ru", "en"]

static var _lang: String = "ru"
static var _tables: Dictionary = {}


static func _table(lang: String) -> Dictionary:
	if _tables.has(lang):
		return _tables[lang]
	var path: String = EN_PATH if lang == "en" else RU_PATH
	var script: Script = load(path)
	var data: Dictionary = {}
	if script != null:
		var map: Dictionary = script.get_script_constant_map()
		if map.has("STRINGS"):
			data = map["STRINGS"]
	_tables[lang] = data
	return data


static func set_language(lang: String) -> void:
	_lang = lang if LANGS.has(lang) else "ru"


static func get_language() -> String:
	return _lang


static func t(id: StringName, fallback: String = "") -> String:
	var key: String = str(id)
	var table: Dictionary = _table(_lang)
	if table.has(key):
		return str(table[key])
	var fb: Dictionary = _table("ru")
	if fb.has(key):
		return str(fb[key])
	return fallback if fallback != "" else key


static func clear_cache() -> void:
	_tables.clear()
