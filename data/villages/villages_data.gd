extends RefCounted
## ФАЙЛ ДАННЫХ ЧУЖИХ ДЕРЕВЕНЬ.
##
## Чужие деревни стоят вокруг колонии игрока и развиваются медленнее неё.
##   race — раса жителей (data/races/races_data.gd);
##   offset — сдвиг деревни от центра колонии (метры, Vector3);
##   radius — радиус деревни (метры);
##   work_mult — скорость работы жителей (множитель);
##   learning_mult — скорость обучения жителей (множитель);
##   growth_mult — во сколько раз медленнее растёт деревня (доля от эпохи игрока);
##   coins — стартовые монеты деревни (кошелёк торговца);
##   epochs — предельная эпоха, до которой может вырасти деревня;
##   produce — что деревня производит сама (здесь дёшево купить);
##   goods — чего деревне не хватает (скупает у игрока);
##   sells — товары на продажу сразу (репутация ниже 30);
##   sells_rep30 — товары, открываемые с репутацией 30 и выше;
##   sells_rep60 — товары, открываемые с репутацией 60 и выше;
##   route — направление от колонии (подсказка игроку);
##   residents — кто живёт в деревне: {"npc_id", "name", "job", "offset": Vector3, "trader": bool}.
##               Имена внутри одной деревни не повторяются, один торговец на деревню.

func get_villages() -> Dictionary:
	return {
		# --- Болотные ---
		"marsh_huts": {
			"name": "Болотные хижины",
			"race": "marsh",
			"offset": Vector3(-65, 0, 0),
			"radius": 12.0,
			"work_mult": 0.7,
			"learning_mult": 0.7,
			"growth_mult": 0.7,
			"coins": 110,
			"epochs": 3,
			"produce": ["meat", "dried_meat", "egg", "berry", "rope", "herb", "bait_worm", "bait_lure_1"],
			"goods": ["wood", "plank", "stone", "flint", "cloth", "iron_ore", "charcoal"],
			"sells": ["meat", "egg", "berry", "rope"],
			"sells_rep30": ["dried_meat", "herb"],
			"sells_rep60": ["herbal_tea", "healing_salve"],
			"route": "к топям на западе",
			"desc": "Хижины на сваях у края болота. Народ осторожный, но торговать любят.",
			"residents": [
				{"npc_id": "foreign_marsh", "name": "Ил", "job": "trader", "trader": true, "offset": Vector3(-2.6, 0, 3.0)},
				{"npc_id": "foreign_marsh", "name": "Тина", "job": "gatherer", "trader": false, "offset": Vector3(-2.2, 0, -8.6)},
				{"npc_id": "foreign_marsh", "name": "Осока", "job": "hunter", "trader": false, "offset": Vector3(7.0, 0, -1.2)},
				{"npc_id": "foreign_marsh", "name": "Ряска", "job": "idle", "trader": false, "offset": Vector3(2.4, 0, 2.2)},
			],
		},
		# --- Горные ---
		"mountain_mine": {
			"name": "Горный рудник",
			"race": "mountain",
			"offset": Vector3(65, 0, 0),
			"radius": 12.0,
			"work_mult": 0.7,
			"learning_mult": 0.7,
			"growth_mult": 0.7,
			"coins": 90,
			"epochs": 3,
			"produce": ["charcoal", "iron_ore", "stone", "stone_axe", "bait_worm", "bait_lure_1", "bait_lure_2"],
			"goods": ["meat", "dried_meat", "cooked_meat", "torch", "cloth", "rope", "wood"],
			"sells": ["stone", "charcoal", "iron_ore"],
			"sells_rep30": ["stone_axe"],
			"sells_rep60": ["iron_ingot", "nails"],
			"route": "к руднику на востоке",
			"desc": "Лагерь рудокопов у подножия скал. Суровы, торгуются жёстко.",
			"residents": [
				{"npc_id": "foreign_mountain", "name": "Кремень", "job": "trader", "trader": true, "offset": Vector3(-2.3, 0, 3.2)},
				{"npc_id": "foreign_mountain", "name": "Гранит", "job": "gatherer", "trader": false, "offset": Vector3(-9.8, 0, -1.8)},
				{"npc_id": "foreign_mountain", "name": "Утёс", "job": "hunter", "trader": false, "offset": Vector3(8.2, 0, -0.6)},
				{"npc_id": "foreign_mountain", "name": "Кряж", "job": "idle", "trader": false, "offset": Vector3(2.6, 0, 1.8)},
			],
		},
		# --- Лесные ---
		"forest_camp": {
			"name": "Лесной стан",
			"race": "forest",
			"offset": Vector3(0, 0, -65),
			"radius": 12.0,
			"work_mult": 0.7,
			"learning_mult": 0.7,
			"growth_mult": 0.7,
			"coins": 120,
			"epochs": 3,
			"produce": ["wood", "sticks", "plank", "rope", "hide", "cloth", "bait_worm", "bait_lure_1", "bait_lure_2"],
			"goods": ["meat", "dried_meat", "egg", "berry", "flint", "fat", "iron_ore"],
			"sells": ["sticks", "wood", "plank", "rope"],
			"sells_rep30": ["hide", "cloth"],
			"sells_rep60": ["hunting_bow", "leather"],
			"route": "к лесу на севере",
			"desc": "Стан лесорубов в чаще. Мирный народ, дерево и верёвки — их ремесло.",
			"residents": [
				{"npc_id": "foreign_forest", "name": "Лоза", "job": "trader", "trader": true, "offset": Vector3(-2.9, 0, 2.7)},
				{"npc_id": "foreign_forest", "name": "Кедр", "job": "gatherer", "trader": false, "offset": Vector3(-1.8, 0, -8.4)},
				{"npc_id": "foreign_forest", "name": "Белка", "job": "hunter", "trader": false, "offset": Vector3(7.4, 0, -2.2)},
				{"npc_id": "foreign_forest", "name": "Ясень", "job": "idle", "trader": false, "offset": Vector3(2.0, 0, 2.8)},
			],
		},
		# --- Береговые ---
		"coast_camp": {
			"name": "Береговой лагерь",
			"race": "coast",
			"offset": Vector3(0, 0, 65),
			"radius": 12.0,
			"work_mult": 0.7,
			"learning_mult": 0.7,
			"growth_mult": 0.7,
			"coins": 100,
			"epochs": 3,
			"produce": ["flint", "fat", "stone_pickaxe", "torch", "bait_worm", "bait_lure_1", "bait_lure_2", "bait_lure_3"],
			"goods": ["meat", "dried_meat", "berry", "wood", "sticks", "cloth", "rope", "iron_ore"],
			"sells": ["flint", "fat", "torch"],
			"sells_rep30": ["stone_pickaxe"],
			"sells_rep60": ["flint_hatchet", "arrow"],
			"route": "к берегу на юге",
			"desc": "Лагерь у самой воды. Общительные, любят новости и крепкий обмен.",
			"residents": [
				{"npc_id": "foreign_coast", "name": "Камыш", "job": "trader", "trader": true, "offset": Vector3(-2.6, 0, 3.0)},
				{"npc_id": "foreign_coast", "name": "Ракуш", "job": "gatherer", "trader": false, "offset": Vector3(-10.2, 0, -1.4)},
				{"npc_id": "foreign_coast", "name": "Чайка", "job": "hunter", "trader": false, "offset": Vector3(7.0, 0, -1.2)},
				{"npc_id": "foreign_coast", "name": "Солёный", "job": "idle", "trader": false, "offset": Vector3(2.4, 0, 2.2)},
			],
		},
		# --- Пещерные ---
		"cave_shelter": {
			"name": "Пещерное убежище",
			"race": "cave",
			"type": "cave",
			"offset": Vector3(-220, 0, 220),
			"radius": 12.0,
			"work_mult": 0.7,
			"learning_mult": 0.7,
			"growth_mult": 0.7,
			"coins": 85,
			"epochs": 3,
			"produce": ["bone", "bone_knife", "stone_lamp", "flint_knapped", "gem", "amber", "bait_worm", "bait_lure_1"],
			"goods": ["meat", "dried_meat", "hide", "cloth", "rope", "wood"],
			"sells": ["bone", "bone_knife", "stone_lamp"],
			"sells_rep30": ["bone_spear", "amber"],
			"sells_rep60": ["gem", "healing_salve"],
			"route": "к пещерам на юго-западе",
			"desc": "Убежище в скалах у входа в пещеру. Скрытные, но к обмену привычные.",
			"residents": [
				{"npc_id": "foreign_cave", "name": "Темень", "job": "trader", "trader": true, "offset": Vector3(-2.6, 0, 3.0)},
				{"npc_id": "foreign_cave", "name": "Сумрак", "job": "gatherer", "trader": false, "offset": Vector3(-2.2, 0, -8.6)},
				{"npc_id": "foreign_cave", "name": "Костяш", "job": "hunter", "trader": false, "offset": Vector3(7.0, 0, -1.2)},
				{"npc_id": "foreign_cave", "name": "Глина", "job": "idle", "trader": false, "offset": Vector3(2.4, 0, 2.2)},
			],
		},
		# --- Глубинные ---
		"deep_cave_grotto": {
			"name": "Глубинный грот",
			"race": "deep_cave",
			"type": "cave",
			"offset": Vector3(220, 0, -220),
			"radius": 12.0,
			"work_mult": 0.7,
			"learning_mult": 0.7,
			"growth_mult": 0.7,
			"coins": 80,
			"epochs": 3,
			"produce": ["amber", "charcoal", "bone_spear", "bone_club", "hide", "bait_worm", "bait_lure_1"],
			"goods": ["meat", "dried_meat", "cooked_meat", "stew", "torch", "cloth", "wood", "berry"],
			"sells": ["amber", "charcoal", "bone_knife"],
			"sells_rep30": ["bone_spear", "dried_hide"],
			"sells_rep60": ["bone_club", "leather"],
			"route": "к глубоким пещерам на северо-востоке",
			"desc": "Грот в глубине скал. Нелюдимый народ, но янтарь и костяное оружие у них дешевле.",
			"residents": [
				{"npc_id": "foreign_deep_cave", "name": "Глубень", "job": "trader", "trader": true, "offset": Vector3(-2.6, 0, 3.0)},
				{"npc_id": "foreign_deep_cave", "name": "Уголёк", "job": "gatherer", "trader": false, "offset": Vector3(-2.2, 0, -8.6)},
				{"npc_id": "foreign_deep_cave", "name": "Янтарь", "job": "hunter", "trader": false, "offset": Vector3(7.0, 0, -1.2)},
				{"npc_id": "foreign_deep_cave", "name": "Тусклый", "job": "idle", "trader": false, "offset": Vector3(2.4, 0, 2.2)},
			],
		},
	}
