extends RefCounted
## ФАЙЛ ДАННЫХ ПРЕДМЕТОВ.
## type: "resource" | "tool" | "placeable" | "upgrade".
## food: {"hunger": .., "thirst": .., "health": ..} — можно есть (F или из инвентаря).
## place_scene: путь к сцене для type "placeable" (ставится клавишей B).
## inventory_bonus: для type "upgrade" — на сколько слотов расширяет инвентарь.

func get_items() -> Dictionary:
	return {
		# --- Сырьё ---
		"sticks": {"name": "Палочки", "type": "resource", "stack": 50,
			"desc": "Тонкие ветки. Основа верёвок и грубых инструментов."},
		"small_stone": {"name": "Малый камень", "type": "resource", "stack": 50,
			"desc": "Обломки камней, подбираются руками."},
		"vine": {"name": "Лиана", "type": "resource", "stack": 50,
			"desc": "Растительные волокна. Из них вьют верёвку и шьют рюкзак."},
		"berry": {"name": "Ягоды", "type": "resource", "stack": 50,
			"food": {"hunger": 8.0, "thirst": 4.0, "health": 2.0},
			"desc": "Лесные ягоды. Немного утоляют голод и жажду."},
		"meat": {"name": "Мясо", "type": "resource", "stack": 20,
			"food": {"hunger": 22.0, "thirst": 0.0, "health": 4.0},
			"desc": "Сырое мясо с охоты. Съесть можно и так, но на костре лучше."},
		"hide": {"name": "Шкура", "type": "resource", "stack": 30,
			"desc": "Снята с туши. Основа кожевничества: ремни, мешки, тёплая одежда."},
		"bone": {"name": "Кость", "type": "resource", "stack": 30,
			"desc": "Крепкая кость. Иглы, наконечники, рукояти."},
		"herb": {"name": "Трава", "type": "resource", "stack": 40,
			"food": {"hunger": 2.0, "thirst": 1.0, "health": 6.0},
			"desc": "Лечебные травы. Пригодятся травнику для настоев и припарок."},
		"rope": {"name": "Верёвка", "type": "resource", "stack": 30,
			"desc": "Свита из волокон. Связывает детали инструментов и станков."},
		"wood": {"name": "Древесина", "type": "resource", "stack": 50,
			"desc": "Нужен топор. Топливо для костра и печи."},
		"plank": {"name": "Доска", "type": "resource", "stack": 40,
			"desc": "Распиленная древесина. Из доски строгают палочки, позже — постройки."},
		"stone": {"name": "Камень", "type": "resource", "stack": 50,
			"desc": "Нужна кирка. Строительный материал."},
		"iron_ore": {"name": "Железная руда", "type": "resource", "stack": 50,
			"desc": "Добывается каменной киркой. Плавится в печи в слитки."},
		"iron_ingot": {"name": "Железный слиток", "type": "resource", "stack": 30,
			"desc": "Выплавлен в печи. Из него делают железные инструменты."},

		# --- Устанавливаемые объекты ---
		"campfire": {"name": "Костёр", "type": "placeable", "stack": 1,
			"place_scene": "res://modules/building/campfire.tscn",
			"desc": "Складной набор для костра. Поставьте (B) и разожгите (ПКМ), нужны дрова."},
		"sawmill": {"name": "Пилорама", "type": "placeable", "stack": 1,
			"place_scene": "res://modules/building/sawmill.tscn",
			"desc": "Станция для распила брёвен. Открывает рецепт «Доски»."},
		"workbench": {"name": "Верстак", "type": "placeable", "stack": 1,
			"place_scene": "res://modules/building/workbench.tscn",
			"desc": "Станция для тонкой работы. Открывает рецепт «Факел» и будущие механизмы."},
		"furnace": {"name": "Печь", "type": "placeable", "stack": 1,
			"place_scene": "res://modules/building/furnace.tscn",
			"desc": "Станция для плавки руды. Открывает слитки и железные инструменты."},
		"chest": {"name": "Сундук", "type": "placeable", "stack": 1,
			"place_scene": "res://modules/building/chest.tscn",
			"desc": "Контейнер на 18 слотов. Поставьте (B) и откройте ПКМ."},
		"torch": {"name": "Факел", "type": "placeable", "stack": 5,
			"place_scene": "res://modules/building/torch.tscn",
			"desc": "Переносной свет. Со временем прогорает."},

		# --- Улучшения ---
		"backpack": {"name": "Рюкзак", "type": "upgrade", "stack": 1,
			"inventory_bonus": 9,
			"desc": "Сшит из волокон и верёвки. Сразу добавляет 9 слотов инвентаря."},

		# --- Грубые инструменты (уровень 1) ---
		"crude_axe": {"name": "Грубый топор", "type": "tool", "tool_class": "axe",
			"tier": 1, "durability": 40, "stack": 1,
			"desc": "Рубит обычные деревья. Ломается."},
		"crude_pickaxe": {"name": "Грубая кирка", "type": "tool", "tool_class": "pickaxe",
			"tier": 1, "durability": 35, "stack": 1,
			"desc": "Добывает камень. Ломается."},

		# --- Каменные инструменты (уровень 2) ---
		"stone_axe": {"name": "Каменный топор", "type": "tool", "tool_class": "axe",
			"tier": 2, "durability": 90, "stack": 1,
			"desc": "Прочнее и эффективнее грубого."},
		"stone_pickaxe": {"name": "Каменная кирка", "type": "tool", "tool_class": "pickaxe",
			"tier": 2, "durability": 80, "stack": 1,
			"desc": "Прочнее и эффективнее грубой. Добывает железную руду."},

		# --- Железные инструменты (уровень 3) ---
		"iron_axe": {"name": "Железный топор", "type": "tool", "tool_class": "axe",
			"tier": 3, "durability": 220, "stack": 1,
			"desc": "Для твёрдой древесины и дальних биомов."},
		"iron_pickaxe": {"name": "Железная кирка", "type": "tool", "tool_class": "pickaxe",
			"tier": 3, "durability": 200, "stack": 1,
			"desc": "Для руды и твёрдых пород."},
	}
