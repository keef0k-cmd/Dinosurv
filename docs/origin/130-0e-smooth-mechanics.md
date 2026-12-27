Источник: PROJECT_ORIGIN.md, строки 427–453

## 0e. ЭТАП: плавные механики + подробный каменный век (26.12.2026)

- Плавность: `actor.gd` (ускорение 26, торможение 20, coyote/jump buffer, плавное плавание,
  `_fall_speed`/`_land_dip`), `player.gd` (сглаживание ввода, плавный разгон бега, переменная
  высота прыжка), `camera_rig.gd` (сглаживание мыши, покачивание шага, приседание при
  приземлении, FOV на бегу), `crafting_menu.gd` (плавная мини-игра, пол качества),
  `npc.gd`/`creature.gd` (вызов `update_movement_feel`).
- Каменный век: предметы `flint`, `flint_knapped`, `fat`, `dried_hide`, `dried_meat`,
  `dried_berries`, `dried_herb_early`, `herbal_tea`, `drying_rack`, `stone_lamp`,
  `leather_scraper`, `flint_axe`, `flint_pickaxe`, `flint_hatchet`, `stone_tip_spear`,
  `bone_knife`, `bone_club`; звери `fox`, `goose`; постройки `modules/building/drying_rack.*`
  (ПКМ — сушка шкуры/мяса/ягод/травы, только днём) и `stone_lamp.*` (ПКМ — зажечь с жиром,
  горит 900 с); кремень спавнится на карте (110) и в стартовом наборе (3); подсказки при
  первой добыче ресурса; 4 новых задания (`q18_flint`, `q19_tools`, `q20_hunter`, `q21_lamp`).
- Доводка каменного века: сушилка — полноценная станция (drying_rack: рецепты dried_*_early,
  dried_hide_bundle; выдёлка кожи идёт через dried_hide), скребок нужен для сушки шкур,
  копьё требует кремнёвую пластину, отвар — сушёную траву; новое задание q22_tea, q23_vest,
  рецепт hide_vest_early (Шкурная накидка) и предмет hide_vest; стена доступна в каменном
  веке (эпоха tribal на wall убрана); q16_first_fire требует разжечь костёр колонии
  (colony_fire), q3_village после первого огня, цель «дойти» ведёт к костру колонии;
  волки/кабан/медведь из сцены спят в каменном веке (RaidManager._sync_scene_creatures),
  первый налёт в день 3; подсказки HUD для ALONE/FRIEND/COLONY; dried_meat — «Сушёное мясо».
- Headless-лог чистый: ItemDB 122, RecipeDB 111, CreatureDB 9, QuestManager 23, WorldSpawner 6950.
- Автотест каменного века: 65 проверок (первая часть) и 48 проверок (доводка), 0 ошибок (`_check_tmp.*` удалены).
- Следующее: баланс первой эпохи (цены/награды), обучение новичка дальше, наполнение
  построек и боя.

