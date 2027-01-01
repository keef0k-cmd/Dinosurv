# 134. Аудит мёртвых рецептов

- Дата: 01.01.2027 · HEAD `8c70a4f` · этап 134, только чтение, код и данные не менялись · аудитор: optimizer (выводы записаны scribe).
- Флаги: `VILLAGES_ENABLED=true`, `RIVERS_ENABLED=true`, `PEACEFUL_TESTING=true` (логику осады не трогаем).

## Что проверено

`data/recipes/recipes_data.gd` (128 рецептов + 1 скрытый), `data/items/items_data.gd` (143), `autoload/recipe_db.gd` (`_load_recipes:35-104`, `hidden` отсекается :98-99), `autoload/profession_db.gd` (`MAX_SKILL = 300` :28), `data/dinosaurs/dinosaurs_data.gd`, `modules/dinosaurs/dino_manager.gd:212-216`, `modules/creatures/creature.gd:277`, `tests/regress_chain.gd:247-292`.

Правила «мёртвости»: выход не потребляется нигде; ингредиент не добывается; рецепт невидим игроку; требование уровня выше потолка.

## Итог

Реально мертвы 2 рецепта из 128:

- `dye` (`recipes_data.gd:1710`) — выход `dye` не потребляет ни один рецепт (grep: только `recipes_data:1710` и `items_data:99`). Лечится одной привязкой: `dye` в ингредиенты ткани/кожи или в награду квеста.
- `house_plot` (`recipes_data.gd:1193`, `"hidden": true`) — `recipe_db.gd:98-99` не грузит, игроку не виден. Решение пользователя: оставить как есть.

## Снято с подозрения

5 dino-рецептов ВЫПОЛНИМЫ (лут этапа 116 на месте): `dino_hide` + `dino_bone` у 7 из 8 видов (`dinosaurs_data.gd:26,44,62,80,98,116,152`; нет у compsognathus :134), `dino_tooth` — raptor :98 и tyrannosaurus :116, `dino_feather` — pteranodon :152. Лут доходит до туши (`dino_manager.gd:212-216`), шкура обрабатывается (`creature.gd:277`). Рецепты: `dino_hide_dry :1950`, `dino_leather :1966`, `dino_bone_armor :1982`, `dino_tooth_necklace :1998`, `dino_feather_cloak :2014`.

## Потолок навыков

`MAX_SKILL = 300` (`profession_db.gd:28`, клампы :232, :322); `iron_armor_full :1676` требует 300 — достижим ровно в потолок. Разрывы лестницы профессий ≤ 50 (макс. `engineering 1→50 = 49`) → `prof_ladder_breaks = 0`.

## dead_ends = 10

`bed, chicken_coop, coin, dino_egg, egg, fiber, house_plot, leaf, seaweed, shell` (`tests/regress_chain.gd:270-276`).

Норма (5):

- `coin` (квесты/торговля)
- `bed` (стройка `build_data.gd:23`)
- `egg` (`station_prop.gd:114` + квесты)
- `dino_egg` (`dino.gd:364-374`)
- `house_plot` (скрытый рецепт)

Реальные тупики (5):

- `fiber`, `leaf` (бонус флоры `world_spawner.gd:832`, `resource_node.gd:66` — нигде не расходуются)
- `seaweed`, `shell` (`underwater_population.gd:383-387` — не расходуются)
- `chicken_coop` — источника нет

## Дубли выходов (норма-варианты, не трогаем)

`door` ×3 (`:1131/:1163/:1532`), `snare` ×2 (`:1322/:1338`), `trap` ×2 (`:1244/:1548`), `bone_necklace` ×3 (`:1824/:1840/:1998`), `bone_armor` ×2 (`:907/:1982`), `hide_cloak` ×2 (`:811/:2014`), `dried_hide` ×3 (`:294/:308/:1950`), `leather` ×2 (`:747/:1966`).

## Чего тест не проверяет

`tests/regress_chain.gd` считает только `dead_ends`, `no_profession_recipes`, `zero_growth_professions`, `max_prof_skill`, `prof_ladder_breaks` (:277-292). Не проверяет: достижимость ингредиентов, полезность выхода, скрытые рецепты, дубли.

Предлагаемые 2 проверки (словами):

- `chain_hidden` — число рецептов с `"hidden": true` (сейчас 1, `house_plot`);
- `chain_outputs` — выход каждого рецепта должен потребляться хотя бы где-то (рецепт/стройка/квест/торговля/лут), иначе предупреждение со списком.

## Открытый вопрос

grep даёт 129 вхождений `"id":` в `recipes_data.gd` при норме 128 рецептов; вероятно, 129-я — скрытый `house_plot` (`RecipeDB` его не грузит, поэтому в счётчике 128).
