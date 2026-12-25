extends Node
## Events — общая шина сигналов PROJECT: ORIGIN.

# --- Игрок и взаимодействие ---
signal interact_target_changed(target: Node3D)
signal action_failed(message: String)
signal notice(message: String)

# --- Ресурсы и инвентарь ---
signal resource_gathered(resource_id: StringName, amount: int)
signal item_added(item_id: StringName, amount: int)
signal item_removed(item_id: StringName, amount: int)
signal inventory_changed()
signal tool_broken(item_id: StringName)

# --- Крафт и навыки ---
signal recipe_crafted(recipe_id: StringName, count: int)
signal skill_xp_gained(skill_id: StringName, amount: float)
signal skill_level_changed(skill_id: StringName, level: int)

# --- Выживание ---
signal health_changed(current: float, maximum: float)
signal died()
signal player_respawned()
signal needs_changed(hunger: float, thirst: float, warmth: float)

# --- Мир и время ---
signal day_started(day: int)
signal day_ended(day: int)
## Наступила ночь / утро (WorldClock).
signal night_began(day: int)
signal day_began(day: int)

# --- Строительство, жители, технологии ---
signal building_placed(building: Node)
signal npc_spawned(npc: Node)
signal technology_unlocked(tech_id: StringName)

# --- Эпохи, жители, торговля, деревня ---
## Эпоха сменилась: id, номер по порядку (0 — каменный век), название.
signal epoch_changed(epoch_id: String, epoch_index: int, epoch_name: String)
## Игрок заговорил с жителем.
signal npc_talked(npc: Node, player: Node)
## Житель погиб (killer может быть null).
signal npc_died(npc: Node, killer: Node)
## Сделка с торговцем: куплено (bought = true) или продано.
signal trade_completed(npc: Node, item_id: StringName, count: int, bought: bool)
## Житель принёс ресурсы на склад деревни.
signal village_resource_delivered(village: Node, item_id: StringName, count: int)

# --- Задания (квесты) ---
## Задание взято.
signal quest_accepted(quest_id: String)
## Задание сдано.
signal quest_completed(quest_id: String)
## Условия задания изменились (quest_id пустой — перерисовать всё).
signal quest_progress(quest_id: String)

# --- Ночь и задания ---
## Игрок поспал у костра: сколько часов прошло.
signal player_slept(hours: int)

# --- Рост деревни ---
## Эпоха сменилась — деревня выросла (что именно добавилось — в тексте).
signal village_grew(epoch_id: String, summary: String)

# --- Налёты дикарей ---
## Налёт начался: номер налёта, размер первой волны.
signal raid_started(raid_index: int, wave_size: int)
## Вышла очередная волна: её номер и сколько налётчиков.
signal raid_wave_started(wave_index: int, wave_size: int)
## Налёт окончен: номер, отбит ли, убито налётчиков, погибло жителей племени.
signal raid_ended(raid_index: int, repelled: bool, raiders_killed: int, villagers_lost: int)

# --- Профессии (ремёсла) в духе WoW ---
## Игрок изучил ремесло (profession_id из professions_data.gd).
signal profession_learned(profession_id: String)
## Навык ремесла вырос: id, новый уровень навыка, старый уровень.
signal profession_skill_changed(profession_id: String, skill: int, old_skill: int)
## Игрок забыл ремесло.
signal profession_forgotten(profession_id: String)

# --- Колония (новое начало: один в лесу → дружба → колония) ---
## Основана колония: имя основателя-друга.
signal colony_founded(founder_name: String)
## Этап колонии сменился: номер (1 — дружба, 2 — первый огонь, 3 — деревня) и название.
signal colony_stage_changed(stage: int, title: String)
## В костре колонии впервые разожгли огонь.
signal colony_campfire_lit()
## Разожгли костёр (игрок подкинул дров в первый раз или поджёг).
signal campfire_lit(campfire: Node)

# --- Существа и охота ---
signal creature_killed(creature_id: StringName, killer: Node)
signal creature_spawned(creature: Node)

# --- Сохранение ---
signal request_save(slot: int)
signal request_load(slot: int)
signal game_saved(slot: int)
signal game_loaded(slot: int)
