extends RefCounted
## ФАЙЛ ДАННЫХ СУЩЕСТВ.
##
## hostile — нападает ли само. damage — урон за удар. attack_interval — пауза между ударами.
## health — запас прочности. speed — скорость бега. sight — с какого расстояния замечает.
## xp — опыт, который получает охотник за убийство (навык hunting для зверя, combat для врага).
## loot — что падает с туши: {"item": количество}. С шансом от навыка охоты выпадает больше.
## size — масштаб модели. color — основной цвет.

func get_creatures() -> Dictionary:
	return {
		# --- Дружелюбные ---
		"deer": {
			"name": "Олень",
			"hostile": false,
			"health": 40.0,
			"damage": 0.0,
			"speed": 5.0,
			"sight": 14.0,
			"size": 1.0,
			"color": "B98B5E",
			"xp": 3.0,
			"loot": {"meat": 2, "hide": 1},
			"desc": "Пугается человека и убегает. Мясо и шкура.",
		},
		"boar": {
			"name": "Кабан",
			"hostile": false,
			"health": 70.0,
			"damage": 8.0,
			"speed": 4.2,
			"sight": 10.0,
			"size": 0.85,
			"color": "6B5644",
			"xp": 5.0,
			"loot": {"meat": 3, "hide": 2},
			"desc": "Мирный, но если ударить — отвечает. Много мяса.",
		},
		"mammoth": {
			"name": "Мамонт",
			"hostile": false,
			"health": 220.0,
			"damage": 18.0,
			"speed": 2.6,
			"sight": 12.0,
			"size": 1.9,
			"color": "7A6652",
			"xp": 20.0,
			"loot": {"meat": 8, "hide": 4, "bone": 3},
			"desc": "Добыча каменного века. Один не справится — нужна удача и терпение.",
		},
		"rabbit": {
			"name": "Кролик",
			"hostile": false,
			"health": 15.0,
			"damage": 0.0,
			"speed": 5.5,
			"sight": 9.0,
			"size": 0.45,
			"color": "C9BFB0",
			"xp": 1.0,
			"loot": {"meat": 1, "hide": 1},
			"desc": "Быстрый и пугливый. Первая охота пещерного человека.",
		},

		# --- Враждебные ---
		"wolf": {
			"name": "Волк",
			"hostile": true,
			"health": 55.0,
			"damage": 10.0,
			"attack_interval": 1.2,
			"speed": 6.2,
			"sight": 16.0,
			"size": 0.8,
			"color": "5A5F66",
			"xp": 8.0,
			"loot": {"hide": 2, "meat": 2},
			"desc": "Ходит стаями. Замечает издалека и догоняет.",
		},
		"boar_angry": {
			"name": "Злой кабан",
			"hostile": true,
			"health": 90.0,
			"damage": 14.0,
			"attack_interval": 1.4,
			"speed": 4.6,
			"sight": 11.0,
			"size": 0.95,
			"color": "4F3B2C",
			"xp": 11.0,
			"loot": {"meat": 4, "hide": 2},
			"desc": "Бросается первым. Держите топор наготове.",
		},
		"cave_bear": {
			"name": "Пещерный медведь",
			"hostile": true,
			"health": 160.0,
			"damage": 22.0,
			"attack_interval": 1.6,
			"speed": 4.8,
			"sight": 13.0,
			"size": 1.25,
			"color": "3E3630",
			"xp": 25.0,
			"loot": {"meat": 6, "hide": 4, "bone": 2},
			"desc": "Хозяин пещеры. Опасен даже для подготовленного охотника.",
		},
	}
