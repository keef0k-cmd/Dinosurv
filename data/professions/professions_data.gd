extends RefCounted
## ФАЙЛ ДАННЫХ РЕМЁСЕЛ И ЭПОХ.
##
## Игра идёт от пещерных людей к цивилизации. Эпохи открываются по уровню
## навыка «civilization» (он растёт от любых ремёсел и построек).
## Каждое ремесло привязано к эпохе и требует навык, чтобы открыться.
##
## stage — id эпохи; requires — что нужно, чтобы ремесло стало доступным;
## trains — какой навык растёт, когда этим ремеслом занимаются;
## recipes — рецепты, которые ремесло открывает (id из recipes_data.gd).

func get_stages() -> Array:
	return [
		{
			"id": "stone_age",
			"name": "Каменный век",
			"desc": "Пещерные люди. Огонь трением, палки и камни, охота на мамонтов.",
		},
		{
			"id": "tribal",
			"name": "Племя",
			"desc": "Первые ремёсла: выделка шкур, травы, керамика.",
		},
		{
			"id": "bronze_age",
			"name": "Бронзовый век",
			"desc": "Кузнечное дело и литьё, первые инструменты из металла.",
		},
		{
			"id": "iron_age",
			"name": "Железный век",
			"desc": "Железо, механизмы, инженерное дело.",
		},
	]


func get_professions() -> Dictionary:
	return {
		# --- Каменный век ---
		"mammoth_hunt": {
			"name": "Охота на мамонта",
			"stage": "stone_age",
			"trains": "hunting",
			"requires": {},
			"recipes": [],
			"desc": "Пещерные люди загоняют мамонта всей группой. Даёт мясо, шкуры и кости.",
		},
		"fire_making": {
			"name": "Добыча огня",
			"stage": "stone_age",
			"trains": "survival",
			"requires": {},
			"recipes": ["campfire"],
			"desc": "Трение палочек и трут. Первое умение, которое человек принёс из будущего.",
		},

		# --- Племя ---
		"leatherworking": {
			"name": "Кожевничество",
			"stage": "tribal",
			"trains": "crafting",
			"requires": {"hunting": 1},
			"recipes": [],
			"desc": "Выделка шкур, ремни и мешки. Нужна охота: без шкур выделывать нечего.",
		},
		"herbalism": {
			"name": "Травничество",
			"stage": "tribal",
			"trains": "survival",
			"requires": {"gathering": 2},
			"recipes": [],
			"desc": "Сбор трав, настои и припарки. Лечит и снижает голод.",
		},
		"pottery": {
			"name": "Гончарное дело",
			"stage": "tribal",
			"trains": "crafting",
			"requires": {"crafting": 2},
			"recipes": [],
			"desc": "Глиняная посуда для воды и хранения запасов.",
		},
		"carpentry": {
			"name": "Плотницкое дело",
			"stage": "tribal",
			"trains": "building",
			"requires": {"woodcutting": 2},
			"recipes": ["sawmill", "chest", "fence", "wall", "door", "stairs"],
			"desc": "Доски, каркасы и крепкие постройки.",
		},
		"weaving": {
			"name": "Ткачество",
			"stage": "tribal",
			"trains": "crafting",
			"requires": {"gathering": 1},
			"recipes": ["backpack", "rope"],
			"desc": "Волокна, верёвки и ткань. Рюкзак — первое изделие.",
		},
		"irrigation": {
			"name": "Водоснабжение",
			"stage": "tribal",
			"trains": "building",
			"requires": {"crafting": 4, "building": 2},
			"recipes": ["trough", "trap"],
			"desc": "Баки с водой и ловушки для зверья. Вода всегда под рукой.",
		},

		# --- Бронза ---
		"blacksmithing": {
			"name": "Кузнечное дело",
			"stage": "bronze_age",
			"trains": "crafting",
			"requires": {"crafting": 4, "mining": 2},
			"recipes": ["iron_ingot"],
			"desc": "Горн, наковальня и молот. Инструменты из металла вместо камня.",
		},

		# --- Железо ---
		"engineering": {
			"name": "Инженерное дело",
			"stage": "iron_age",
			"trains": "building",
			"requires": {"crafting": 5, "research": 2},
			"recipes": ["iron_axe", "iron_pickaxe", "iron_door", "iron_trap"],
			"desc": "Механизмы, рычаги, водяные колёса. То, что человек помнит из 2026 года.",
		},
	}
