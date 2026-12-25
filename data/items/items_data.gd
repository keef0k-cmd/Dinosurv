extends RefCounted
## ФАЙЛ ДАННЫХ ПРЕДМЕТОВ.
## type: "resource" | "tool" | "placeable" | "upgrade" | "currency".
## food: {"hunger": .., "thirst": .., "health": ..} — можно есть (F или из инвентаря).
## place_scene: путь к сцене для type "placeable" (ставится клавишей B).
## inventory_bonus: для type "upgrade" — на сколько слотов расширяет инвентарь.
## price: сколько монет даёт/стоит предмет. Базовая цена, от неё считает Economy:
##   купить у торговца = price × множитель эпохи × (1 − скидка от навыка «Торговля»),
##   продать торговцу  = price × курс эпохи (trade_sell_rate).
## Если price не указан — Economy считает цену сама по редкости (см. economy.gd).

func get_items() -> Dictionary:
	return {
		# --- Деньги ---
		"coin": {"name": "Монета", "type": "currency", "stack": 999, "price": 1,
			"desc": "Деньги племени. Ракушки, просверленные кости и красивые камни — всё это монета."},

		# --- Сырьё ---
		"sticks": {"name": "Палочки", "type": "resource", "stack": 50, "price": 1,
			"desc": "Тонкие ветки. Основа верёвок и грубых инструментов."},
		"small_stone": {"name": "Малый камень", "type": "resource", "stack": 50, "price": 1,
			"desc": "Обломки камней, подбираются руками."},
		"vine": {"name": "Лиана", "type": "resource", "stack": 50, "price": 2,
			"desc": "Растительные волокна. Из них вьют верёвку и шьют рюкзак."},
		"berry": {"name": "Ягоды", "type": "resource", "stack": 50, "price": 2,
			"food": {"hunger": 8.0, "thirst": 4.0, "health": 2.0},
			"desc": "Лесные ягоды. Немного утоляют голод и жажду."},
		"meat": {"name": "Мясо", "type": "resource", "stack": 20, "price": 4,
			"food": {"hunger": 22.0, "thirst": 0.0, "health": 4.0},
			"desc": "Сырое мясо с охоты. Съесть можно и так, но на костре лучше."},
		"hide": {"name": "Шкура", "type": "resource", "stack": 30, "price": 5,
			"desc": "Снята с туши. Основа кожевничества: ремни, мешки, тёплая одежда."},
		"bone": {"name": "Кость", "type": "resource", "stack": 30, "price": 3,
			"desc": "Крепкая кость. Иглы, наконечники, рукояти."},
		"herb": {"name": "Трава", "type": "resource", "stack": 40, "price": 3,
			"food": {"hunger": 2.0, "thirst": 1.0, "health": 6.0},
			"desc": "Лечебные травы. Пригодятся травнику для настоев и припарок."},
		"rope": {"name": "Верёвка", "type": "resource", "stack": 30, "price": 6,
			"desc": "Свита из волокон. Связывает детали инструментов и станков."},
		"wood": {"name": "Древесина", "type": "resource", "stack": 50, "price": 2,
			"desc": "Нужен топор. Топливо для костра и печи."},
		"plank": {"name": "Доска", "type": "resource", "stack": 40, "price": 4,
			"desc": "Распиленная древесина. Из доски строгают палочки, позже — постройки."},
		"stone": {"name": "Камень", "type": "resource", "stack": 50, "price": 3,
			"desc": "Нужна кирка. Строительный материал."},
		"iron_ore": {"name": "Железная руда", "type": "resource", "stack": 50, "price": 8,
			"desc": "Добывается каменной киркой. Плавится в печи в слитки."},
		"iron_ingot": {"name": "Железный слиток", "type": "resource", "stack": 30, "price": 20,
			"desc": "Выплавлен в печи. Из него делают железные инструменты."},

		# --- Устанавливаемые объекты ---
		"campfire": {"name": "Костёр", "type": "placeable", "stack": 1, "price": 14,
			"place_scene": "res://modules/building/campfire.tscn",
			"desc": "Складной набор для костра. Поставьте (B) и разожгите (ПКМ), нужны дрова."},
		"sawmill": {"name": "Пилорама", "type": "placeable", "stack": 1, "price": 40,
			"place_scene": "res://modules/building/sawmill.tscn",
			"desc": "Станция для распила брёвен. Открывает рецепт «Доски»."},
		"workbench": {"name": "Верстак", "type": "placeable", "stack": 1, "price": 32,
			"place_scene": "res://modules/building/workbench.tscn",
			"desc": "Станция для тонкой работы. Открывает рецепт «Факел» и будущие механизмы."},
		"furnace": {"name": "Печь", "type": "placeable", "stack": 1, "price": 38,
			"place_scene": "res://modules/building/furnace.tscn",
			"desc": "Станция для плавки руды. Открывает слитки и железные инструменты."},
		"chest": {"name": "Сундук", "type": "placeable", "stack": 1, "price": 22,
			"place_scene": "res://modules/building/chest.tscn",
			"desc": "Контейнер на 18 слотов. Поставьте (B) и откройте ПКМ."},
		"torch": {"name": "Факел", "type": "placeable", "stack": 5, "price": 4,
			"place_scene": "res://modules/building/torch.tscn",
			"desc": "Переносной свет. Со временем прогорает."},

		# --- Блоки и механизмы (эпохи: племя → железо) ---
		"wall": {"name": "Стена", "type": "placeable", "stack": 5, "price": 12,
			"place_scene": "res://modules/building/wall.tscn",
			"desc": "Частокол из брёвен. Защищает деревню от незваных гостей."},
		"fence": {"name": "Забор", "type": "placeable", "stack": 5, "price": 6,
			"place_scene": "res://modules/building/fence.tscn",
			"desc": "Лёгкое ограждение. Обозначает границу участка."},
		"door": {"name": "Дверь", "type": "placeable", "stack": 1, "price": 18,
			"place_scene": "res://modules/building/door.tscn",
			"desc": "Деревянная дверь. ПКМ — открыть и закрыть."},
		"stairs": {"name": "Лестница", "type": "placeable", "stack": 1, "price": 16,
			"place_scene": "res://modules/building/stairs.tscn",
			"desc": "Поднимает на высоту больше двух метров. Просто идите по ней вверх."},
		"trough": {"name": "Бак с водой", "type": "placeable", "stack": 1, "price": 22,
			"place_scene": "res://modules/building/trough.tscn",
			"desc": "Корыто с водой. ПКМ — напиться. Вода понемногу набирается сама."},
		"trap": {"name": "Ловушка", "type": "placeable", "stack": 3, "price": 20,
			"place_scene": "res://modules/building/trap.tscn",
			"desc": "Шипы на земле. Ранит всех, кто наступит. ПКМ — взвести или снять."},

		# --- Улучшения ---
		"backpack": {"name": "Рюкзак", "type": "upgrade", "stack": 1, "price": 30,
			"inventory_bonus": 9,
			"desc": "Сшит из волокон и верёвки. Сразу добавляет 9 слотов инвентаря."},

		# --- Оружие ---
		# weapon_class — какую модель рисует WeaponVisual: "club", "spear", "knife", "axe", "pickaxe".
		# damage — урон за удар по существу (если нет — берётся attack_damage игрока).
		"club": {"name": "Дубина", "type": "tool", "weapon_class": "club", "weapon_kind": "club", "damage": 14.0,
			"tier": 1, "durability": 70, "stack": 1, "price": 12,
			"desc": "Толстая палка с камнем на конце. Бьёт сильнее кулака."},
		"spear": {"name": "Копьё", "type": "tool", "weapon_class": "spear", "weapon_kind": "spear", "damage": 18.0,
			"tier": 1, "durability": 80, "stack": 1, "price": 18,
			"desc": "Длинное древко с каменным наконечником. Бьёт далеко."},
		"stone_knife": {"name": "Каменный нож", "type": "tool", "weapon_class": "knife", "weapon_kind": "knife", "damage": 10.0,
			"tier": 2, "durability": 60, "stack": 1, "price": 10,
			"desc": "Острый каменный нож. Слабый в бою, зато режет шкуры."},
		"bone_spear": {"name": "Костяное копьё", "type": "tool", "weapon_class": "spear", "weapon_kind": "spear", "damage": 24.0,
			"tier": 2, "durability": 130, "stack": 1, "price": 36,
			"desc": "Крепкое копьё с костяным наконечником. Против волка и налётчика."},
		"iron_sword": {"name": "Железный меч", "type": "tool", "weapon_class": "knife", "weapon_kind": "knife", "damage": 36.0,
			"tier": 3, "durability": 260, "stack": 1, "price": 110,
			"desc": "В моём мире его звали бы «меч» — длинный железный клинок. Бьёт сильно и долго служит."},
		"iron_spear": {"name": "Железное копьё", "type": "tool", "weapon_class": "spear", "weapon_kind": "spear", "damage": 42.0,
			"tier": 3, "durability": 240, "stack": 1, "price": 120,
			"desc": "Копьё с железным наконечником. Пробивает даже медведя."},

		# --- Грубые инструменты (уровень 1) ---
		"crude_axe": {"name": "Грубый топор", "type": "tool", "tool_class": "axe",
			"tier": 1, "durability": 40, "stack": 1, "price": 16,
			"desc": "Рубит обычные деревья. Ломается."},
		"crude_pickaxe": {"name": "Грубая кирка", "type": "tool", "tool_class": "pickaxe",
			"tier": 1, "durability": 35, "stack": 1, "price": 18,
			"desc": "Добывает камень. Ломается."},

		# --- Каменные инструменты (уровень 2) ---
		"stone_axe": {"name": "Каменный топор", "type": "tool", "tool_class": "axe",
			"tier": 2, "durability": 90, "stack": 1, "price": 30,
			"desc": "Прочнее и эффективнее грубого."},
		"stone_pickaxe": {"name": "Каменная кирка", "type": "tool", "tool_class": "pickaxe",
			"tier": 2, "durability": 80, "stack": 1, "price": 32,
			"desc": "Прочнее и эффективнее грубой. Добывает железную руду."},

		# --- Железные инструменты (уровень 3) ---
		# --- Броня (снижает урон от ударов) ---
		"hide_armor": {"name": "Шкура на плечи", "type": "armor", "armor": 0.10, "stack": 1, "price": 30,
			"desc": "Звериная шкура на плечах. Урон −10%."},
		"bone_armor": {"name": "Костяная броня", "type": "armor", "armor": 0.20, "stack": 1, "price": 60,
			"desc": "Рёбра и клыки на ремнях. Урон −20%."},
		"iron_armor": {"name": "Железная броня", "type": "armor", "armor": 0.32, "stack": 1, "price": 120,
			"desc": "Железные пластины на коже. Урон −32%."},
		"iron_axe": {"name": "Железный топор", "type": "tool", "tool_class": "axe",
			"tier": 3, "durability": 220, "stack": 1, "price": 90,
			"desc": "Для твёрдой древесины и дальних биомов."},
		"iron_pickaxe": {"name": "Железная кирка", "type": "tool", "tool_class": "pickaxe",
			"tier": 3, "durability": 200, "stack": 1, "price": 92,
			"desc": "Для руды и твёрдых пород."},
	}
