extends RefCounted
## ФАЙЛ ДАННЫХ РАС НПС.
##
## Раса — внешность и нрав чужих жителей:
##   skin_tint / clothes_tint — оттенок кожи и одежды (цвет RRGGBB, умножается
##     на текстуру модели: "FFFFFF" — как есть, темнее — темнее оттенок);
##   accessory — аксессуар модели по расе (reeds, horns, leaves, shells, bones,
##     skull; "пусто" — без аксессуара);
##   buy_mult — во сколько раз чужие продают дороже (цена покупки × buy_mult);
##   sell_mult — доля цены, которую платят за проданный предмет (0.35 = 35%);
##   rep_rate — сколько репутации прибавляется за одну сделку с этой расой;
##   temperament — характер (описание и реплики).

func get_races() -> Dictionary:
	return {
		# --- Чужие расы ---
		"marsh": {
			"name": "Болотные",
			"skin_tint": "B7C9A0",
			"clothes_tint": "8FA0A8",
			"accessory": "reeds",
			"buy_mult": 1.3,
			"sell_mult": 0.35,
			"rep_rate": 5,
			"temperament": "осторожный",
			"desc": "Живут у топей. Мясо, яйца и болотные травы у них дешевле, чем у своих.",
		},
		"mountain": {
			"name": "Горные",
			"skin_tint": "D9A98A",
			"clothes_tint": "8C7A6B",
			"accessory": "horns",
			"buy_mult": 1.3,
			"sell_mult": 0.35,
			"rep_rate": 5,
			"temperament": "суровый",
			"desc": "Живут у рудника. Уголь, руда и камень — их хлеб.",
		},
		"forest": {
			"name": "Лесные",
			"skin_tint": "CFAE86",
			"clothes_tint": "7F9A62",
			"accessory": "leaves",
			"buy_mult": 1.3,
			"sell_mult": 0.35,
			"rep_rate": 5,
			"temperament": "мирный",
			"desc": "Лесной народ. Дерево, доски и верёвки знают лучше всех.",
		},
		"coast": {
			"name": "Береговые",
			"skin_tint": "E3B48F",
			"clothes_tint": "7FA3BF",
			"accessory": "shells",
			"buy_mult": 1.3,
			"sell_mult": 0.35,
			"rep_rate": 5,
			"temperament": "общительный",
			"desc": "Живут у берега. Кремень, жир и факелы — их ремесло.",
		},
		"cave": {
			"name": "Пещерные",
			"skin_tint": "C9B49A",
			"clothes_tint": "6E5C4A",
			"accessory": "bones",
			"buy_mult": 1.3,
			"sell_mult": 0.35,
			"rep_rate": 5,
			"temperament": "скрытный",
			"desc": "Живут в пещерах у скал. Кости, каменные лампы и самоцветы — их промысел.",
		},
		"deep_cave": {
			"name": "Глубинные",
			"skin_tint": "B9A38C",
			"clothes_tint": "5C5648",
			"accessory": "skull",
			"buy_mult": 1.3,
			"sell_mult": 0.35,
			"rep_rate": 5,
			"temperament": "нелюдимый",
			"desc": "Ушли в самые глубокие пещеры. Янтарь, уголь и костяное оружие знают лучше всех.",
		},
	}
